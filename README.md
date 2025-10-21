# Porridge Liquibase 資料庫版控

使用 Liquibase 管理 PostgreSQL 資料庫變更的專案。

## 專案結構

```
.
├── changes/                              # SQL 變更檔案目錄
│   ├── 001-initial-schema.sql
│   ├── 002-create-posts-table.sql
│   ├── 003-add-user-status.sql
│   ├── 004-create-categories.sql
│   └── 005-create-update-trigger.sql
├── master.xml                            # Liquibase 主控檔（自動載入所有 SQL）
├── liquibase.properties                  # 本機開發設定
├── liquibase.docker.properties           # Docker/CI 環境設定
├── docker-compose.yml                    # 本機測試環境
├── .github/workflows/database-cicd.yml   # GitHub Actions
├── .gitlab/database-cicd.yml             # GitLab CI
├── .azure/database-cicd.yml              # Azure DevOps
├── .gitignore
├── README.md                             # 本檔案
├── SQL-FORMAT-GUIDE.md                   # SQL 格式詳細說明
└── CI-CD-SETUP.md                        # CI/CD 詳細配置說明
```

## 快速開始

### 1. 本機開發環境設定

#### 方法 A: 使用 Docker（推薦）

```bash
# 啟動 PostgreSQL
docker-compose up -d postgres

# 執行 Liquibase 更新
docker-compose run --rm liquibase --defaults-file=liquibase.properties update

# 或使用 profile 方式
docker-compose --profile tools up liquibase
```

#### 方法 B: 本機安裝 Liquibase CLI

1. 下載 [Liquibase](https://www.liquibase.org/download)
2. 確保已安裝 Java 11 或以上版本
3. 執行更新：
   ```bash
   liquibase update
   ```

### 2. 新增資料庫變更

#### 步驟 1: 創建 SQL 檔案

在 `changes/` 目錄下創建新的 SQL 檔案：

```bash
changes/006-add-user-avatar.sql
```

**檔名規範：**
- 格式：`{序號}-{描述}.sql`
- 序號必須補零（001, 002, 003...）確保按順序執行
- 描述使用英文小寫，單詞之間用連字號 `-`

#### 步驟 2: 編寫 SQL 內容

**最簡單的格式：**
```sql
-- liquibase formatted sql
-- changeset yourname:006-add-user-avatar

ALTER TABLE users ADD COLUMN avatar_url VARCHAR(255);

-- rollback ALTER TABLE users DROP COLUMN avatar_url;
```

**詳細格式說明請參考：[SQL-FORMAT-GUIDE.md](./SQL-FORMAT-GUIDE.md)**

#### 步驟 3: 本機測試

```bash
# 使用 Docker
docker-compose run --rm liquibase --defaults-file=liquibase.properties update

# 或使用本機 Liquibase
liquibase update
```

#### 步驟 4: 提交到 Git

```bash
git add changes/006-add-user-avatar.sql
git commit -m "Add user avatar column"
git push
```

就這樣！**不需要編輯 `master.xml`**，Liquibase 會自動掃描並執行新的 SQL 檔案。

## 常用指令

### Docker 方式

```bash
# 查看待執行的變更
docker-compose run --rm liquibase --defaults-file=liquibase.properties status

# 執行資料庫更新
docker-compose run --rm liquibase --defaults-file=liquibase.properties update

# 回滾最近的變更
docker-compose run --rm liquibase --defaults-file=liquibase.properties rollback-count 1

# 查看變更歷史
docker-compose run --rm liquibase --defaults-file=liquibase.properties history
```

### 本機 CLI 方式

```bash
# 查看待執行的變更
liquibase status

# 執行資料庫更新
liquibase update

# 回滾最近的變更
liquibase rollback-count 1

# 查看變更歷史
liquibase history
```

## 進階：使用環境變數

### 方法 1: 使用 .env 檔案（推薦）

創建 `.env` 檔案（已在 .gitignore，不會被提交）：

```bash
DB_URL=jdbc:postgresql://localhost:5432/porridge_dev
DB_USERNAME=postgres
DB_PASSWORD=postgres
```

### 方法 2: 使用 liquibase.properties（最簡單）

直接使用現有的配置檔案：

```bash
docker-compose run --rm liquibase --defaults-file=liquibase.properties update
```

**更多環境變數配置方式、不同平台命令範例請參考：[CI-CD-SETUP.md](./CI-CD-SETUP.md)**

## CI/CD 配置

本專案支援 **GitHub Actions**、**GitLab CI**、**Azure DevOps** 三個主流平台，實作了 CI/CD 分離的最佳實踐。

### CI/CD 流程

- **🔍 CI（驗證）** - Pull Request 時執行，驗證 SQL 但不實際執行變更
- **🚀 CD（部署）** - 合併到 main/develop 後執行資料庫 Migration

### 環境變數設定

所有平台都需要設定以下環境變數：

| 變數名稱 | 說明 |
|---------|------|
| `DB_URL` | PostgreSQL 連線 URL（如 `jdbc:postgresql://host:5432/db_name`）|
| `DB_USERNAME` | 資料庫使用者名稱 |
| `DB_PASSWORD` | 資料庫密碼（建議設為 Secret）|

### 配置檔案位置

- GitHub Actions: `.github/workflows/database-cicd.yml`
- GitLab CI: `.gitlab/database-cicd.yml`
- Azure DevOps: `.azure/database-cicd.yml`

**詳細設定步驟、工作流程說明請參考：[CI-CD-SETUP.md](./CI-CD-SETUP.md)**

## SQL 檔案格式

每個 SQL 檔案必須以這兩行開頭：

```sql
-- liquibase formatted sql
-- changeset author:changeset-id

-- 你的 SQL 語句
ALTER TABLE users ADD COLUMN avatar_url VARCHAR(255);

-- rollback ALTER TABLE users DROP COLUMN avatar_url;
```

**完整格式說明、進階功能、範例請參考：[SQL-FORMAT-GUIDE.md](./SQL-FORMAT-GUIDE.md)**

## 範例檔案說明

本專案提供了 5 個範例 SQL 檔案：

1. **001-initial-schema.sql** - 創建 users 表和索引
2. **002-create-posts-table.sql** - 創建 posts 表和索引
3. **003-add-user-status.sql** - 新增使用者狀態欄位
4. **004-create-categories.sql** - 多個 changeset 範例（創建分類表並關聯）
5. **005-create-update-trigger.sql** - 函數和觸發器範例（需要 splitStatements:false）

這些範例涵蓋了常見的使用場景，您可以參考這些範例來撰寫自己的 SQL 變更。

## 最佳實踐

1. **每個檔案做一件事**
   - ✅ `006-add-user-email-index.sql`
   - ❌ `006-update-all-tables.sql`

2. **提供 rollback 語句**
   ```sql
   -- rollback DROP TABLE users;
   ```

3. **使用有意義的 changeset ID**
   - ✅ `-- changeset team:create-users-table`
   - ❌ `-- changeset team:change1`

4. **本機先測試**
   - 確保 SQL 語法正確
   - 驗證 rollback 可以運作
   - 檢查資料庫狀態

5. **Code Review**
   - 所有 SQL 變更都應該經過 review
   - 確認是否會影響現有資料
   - 檢查效能影響

6. **安全性**
   - 不要將密碼提交到 Git
   - 使用環境變數或 Secrets 管理敏感資訊
   - .env 檔案已在 .gitignore 中

## 常見問題

### Q: 如何查看哪些變更已經執行？

```bash
liquibase history
```

### Q: 如何回滾變更？

```bash
# 回滾最近 1 個變更
liquibase rollback-count 1

# 回滾到特定標籤
liquibase rollback v1.0.0
```

### Q: 發現 SQL 有錯誤怎麼辦？

1. 不要修改已經執行過的 changeset
2. 創建新的 SQL 檔案來修正錯誤
3. 如果是在 dev 環境，可以：
   - 清空資料庫
   - 修正 SQL 檔案
   - 重新執行

### Q: 可以修改已經提交的 SQL 檔案嗎？

**不可以！** 已經執行過的 changeset 不應該被修改。如果需要變更：
1. 創建新的 SQL 檔案
2. 在新檔案中進行修正

### Q: 如何在不同環境（dev/staging/prod）使用？

**方法 1: 使用不同的環境變數**
```bash
# Dev
export DB_URL=jdbc:postgresql://localhost:5432/porridge_dev

# Staging
export DB_URL=jdbc:postgresql://staging-host:5432/porridge_staging

# Prod
export DB_URL=jdbc:postgresql://prod-host:5432/porridge_prod
```

**方法 2: 使用不同的 properties 檔案**
```bash
# Dev
liquibase --defaults-file=liquibase.properties update

# Prod
liquibase --defaults-file=liquibase.docker.properties update
```

### Q: 本機測試和 CI/CD 環境的差異？

| 環境 | 配置方式 | 資料庫 |
|------|---------|--------|
| 本機 | `liquibase.properties` 或 Docker Compose | `localhost:5432/porridge_dev` |
| CI/CD | 環境變數 (`DB_URL`, `DB_USERNAME`, `DB_PASSWORD`) | 遠端資料庫 |

兩種方式都可以用，選擇最適合您團隊的方式。

## 文件導覽

- **[README.md](./README.md)** - 本檔案，快速開始指南
- **[SQL-FORMAT-GUIDE.md](./SQL-FORMAT-GUIDE.md)** - SQL 檔案格式完整說明
- **[CI-CD-SETUP.md](./CI-CD-SETUP.md)** - CI/CD 詳細配置說明

## 需要幫助？

- 查看 [SQL-FORMAT-GUIDE.md](./SQL-FORMAT-GUIDE.md) 了解 SQL 檔案格式
- 查看 [CI-CD-SETUP.md](./CI-CD-SETUP.md) 了解 CI/CD 配置
- 查看 [Liquibase 官方文件](https://docs.liquibase.com/)

## License

MIT
