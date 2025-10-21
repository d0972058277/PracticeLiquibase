# Liquibase SQL 檔案格式指南

## 基本格式要求

### 必須包含的標頭

每個 SQL 檔案**必須**以這兩行開頭：

```sql
-- liquibase formatted sql
-- changeset author:changeset-id
```

### 範例：最簡單的格式

```sql
-- liquibase formatted sql
-- changeset john:001-create-users-table

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

## 詳細說明

### 1. 第一行：格式宣告（必須）
```sql
-- liquibase formatted sql
```
- 告訴 Liquibase 這是 SQL 格式的 changelog
- **必須是檔案的第一行**
- 大小寫敏感，必須完全一致

### 2. 第二行：Changeset 定義（必須）
```sql
-- changeset author:changeset-id
```

**參數說明：**
- `author`: 作者名稱（建議用團隊慣用的識別方式）
- `changeset-id`: 唯一的變更識別碼（建議用檔名或描述）

**範例：**
```sql
-- changeset alice:001-initial-schema
-- changeset bob:add-user-email-index
-- changeset team:2024-01-15-create-posts
```

### 3. SQL 內容
- 第二行之後就是正常的 SQL 語句
- 可以包含多個 SQL 語句
- 支援 PostgreSQL 的所有語法
- 可以使用註解

```sql
-- liquibase formatted sql
-- changeset john:002-create-posts-table

-- 創建文章表
CREATE TABLE posts (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL,
    title VARCHAR(200) NOT NULL,
    content TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- 創建索引
CREATE INDEX idx_posts_user_id ON posts(user_id);
CREATE INDEX idx_posts_created_at ON posts(created_at);
```

## 進階功能

### 1. Rollback 語句（建議）

提供回滾邏輯，方便出問題時復原：

```sql
-- liquibase formatted sql
-- changeset alice:003-add-user-status

ALTER TABLE users ADD COLUMN status VARCHAR(20) DEFAULT 'active';

-- rollback ALTER TABLE users DROP COLUMN status;
```

### 2. 前置條件（可選）

確保資料庫狀態符合預期才執行：

```sql
-- liquibase formatted sql
-- changeset bob:004-add-index
-- preconditions onFail:MARK_RAN
-- precondition-sql-check expectedResult:1 SELECT COUNT(*) FROM information_schema.tables WHERE table_name='users'

CREATE INDEX idx_user_email ON users(email);
```

### 3. Changeset 屬性（可選）

```sql
-- liquibase formatted sql
-- changeset john:005-insert-data
-- runOnChange:true
-- runInTransaction:false
-- context:dev,test

INSERT INTO users (username, email) VALUES ('admin', 'admin@example.com');
```

**常用屬性：**
- `runOnChange:true` - 檔案有變更時重新執行
- `runInTransaction:false` - 不使用交易執行（某些 DDL 需要）
- `failOnError:false` - 失敗時不中斷
- `context:dev,test` - 只在特定環境執行
- `splitStatements:false` - 不自動分割 SQL 語句

### 4. 多個 Changeset（可選）

一個檔案可以包含多個 changeset：

**範例 1：簡潔版（使用連續數字）**
```sql
-- liquibase formatted sql

-- changeset author:1
CREATE TABLE categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL
);

-- changeset author:2
ALTER TABLE posts ADD COLUMN category_id INTEGER REFERENCES categories(id);

-- changeset author:3
CREATE INDEX idx_posts_category ON posts(category_id);
```

**範例 2：描述性版本（推薦用於複雜專案）**
```sql
-- liquibase formatted sql

-- changeset alice:006-1-create-categories
CREATE TABLE categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL
);

-- changeset alice:006-2-add-post-category
ALTER TABLE posts ADD COLUMN category_id INTEGER REFERENCES categories(id);

-- changeset alice:006-3-create-index
CREATE INDEX idx_posts_category ON posts(category_id);
```

**兩種風格比較：**
| 風格 | 優點 | 缺點 | 適用場景 |
|------|------|------|----------|
| `author:1` | 簡潔、快速 | 難以從 ID 了解變更內容 | 小型專案、個人開發 |
| `author:006-1-create-categories` | 自我說明、易於追蹤 | 稍微冗長 | 團隊協作、大型專案 |

## SQL 內容限制

### ✅ 可以做的事情

1. **所有標準 PostgreSQL DDL**
   - CREATE/ALTER/DROP TABLE
   - CREATE/DROP INDEX
   - CREATE/DROP VIEW
   - CREATE/DROP FUNCTION/PROCEDURE
   - CREATE/DROP TRIGGER

2. **DML 語句**
   - INSERT/UPDATE/DELETE
   - 資料遷移

3. **複雜語法**
   - CTE (WITH 子句)
   - 子查詢
   - 多行語句
   - 使用分號分隔

4. **PostgreSQL 特有功能**
   - JSONB 操作
   - 陣列類型
   - 擴展功能（如 uuid-ossp）

### ❌ 限制與注意事項

1. **檔案編碼**
   - 必須使用 UTF-8 編碼
   - 避免 BOM (Byte Order Mark)

2. **特殊字元**
   - 預設使用 `;` 作為語句分隔符
   - 如果 SQL 內容包含 `;` 但不想分割，使用 `splitStatements:false`

3. **交易限制**
   - 某些 PostgreSQL DDL 不支援交易（如 CREATE INDEX CONCURRENTLY）
   - 需要加上 `runInTransaction:false`

```sql
-- liquibase formatted sql
-- changeset john:007-concurrent-index
-- runInTransaction:false

CREATE INDEX CONCURRENTLY idx_users_email ON users(email);
```

4. **執行順序**
   - Liquibase 按檔名字母順序執行
   - 務必使用數字前綴（001, 002, 003）

5. **不可重複執行**
   - 預設每個 changeset 只執行一次
   - 如需重複執行，加上 `runOnChange:true` 或 `runAlways:true`

## 常見範例

### 範例 1: 創建表格
```sql
-- liquibase formatted sql
-- changeset team:001-initial-schema

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- rollback DROP TABLE users;
```

### 範例 2: 修改表格
```sql
-- liquibase formatted sql
-- changeset team:002-add-user-fields

ALTER TABLE users ADD COLUMN phone VARCHAR(20);
ALTER TABLE users ADD COLUMN is_verified BOOLEAN DEFAULT FALSE;

-- rollback ALTER TABLE users DROP COLUMN phone, DROP COLUMN is_verified;
```

### 範例 3: 創建索引
```sql
-- liquibase formatted sql
-- changeset team:003-add-indexes

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_created_at ON users(created_at);

-- rollback DROP INDEX idx_users_email; DROP INDEX idx_users_created_at;
```

### 範例 4: 資料遷移
```sql
-- liquibase formatted sql
-- changeset team:004-seed-data
-- runOnChange:false

INSERT INTO users (username, email, password_hash) VALUES
('admin', 'admin@example.com', 'hashed_password_here'),
('system', 'system@example.com', 'hashed_password_here');

-- rollback DELETE FROM users WHERE username IN ('admin', 'system');
```

### 範例 5: 使用函數和觸發器（建議分成多個 changeset）

**注意：** PostgreSQL 函數使用 `$$` dollar quoting 時，在 Liquibase 中可能遇到解析問題。建議使用單引號語法或拆分成多個 changeset。

```sql
-- liquibase formatted sql

-- changeset team:005-1-create-function
-- 創建自動更新 updated_at 的函數（使用單引號語法避免 $$ 解析問題）
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER LANGUAGE plpgsql AS '
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
';
-- rollback DROP FUNCTION update_updated_at_column();

-- changeset team:005-2-trigger-users
CREATE TRIGGER update_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();
-- rollback DROP TRIGGER update_users_updated_at ON users;

-- changeset team:005-3-trigger-posts
CREATE TRIGGER update_posts_updated_at
    BEFORE UPDATE ON posts
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();
-- rollback DROP TRIGGER update_posts_updated_at ON posts;
```

## 最佳實踐建議

1. **每個檔案做一件事**
   - ✅ `001-create-users-table.sql`
   - ❌ `001-create-all-tables.sql` (太大)

2. **提供 Rollback**
   ```sql
   -- rollback DROP TABLE users;
   ```

3. **使用有意義的 changeset ID**
   - ✅ `-- changeset team:create-users-table`
   - ❌ `-- changeset team:change1`

4. **加入註解說明**
   ```sql
   -- liquibase formatted sql
   -- changeset alice:006-add-email-verification

   -- 新增郵件驗證功能相關欄位
   ALTER TABLE users ADD COLUMN email_verified_at TIMESTAMP;
   ALTER TABLE users ADD COLUMN verification_token VARCHAR(100);
   ```

5. **測試 SQL**
   - 在本機 PostgreSQL 先手動測試
   - 確保語法正確
   - 確認 rollback 也能正常運作

## 錯誤範例

### ❌ 缺少必要標頭
```sql
CREATE TABLE users (...);
```
**錯誤**: Liquibase 無法識別

### ❌ 標頭格式錯誤
```sql
-- Liquibase Formatted SQL  (大小寫錯誤)
-- ChangeSet author:id      (大小寫錯誤)
```

### ❌ 標頭不在第一行
```sql
-- This is a comment
-- liquibase formatted sql
```
**錯誤**: 標頭必須在第一行

## 總結

**必須：**
1. 第一行：`-- liquibase formatted sql`
2. 第二行：`-- changeset author:id`
3. UTF-8 編碼

**建議：**
1. 提供 rollback 語句
2. 使用有意義的 changeset ID
3. 一個檔案做一件事
4. 加入註解說明

**沒有限制：**
- SQL 內容可以是任何合法的 PostgreSQL 語法
- 可以多行、多語句
- 支援所有 PostgreSQL 功能
