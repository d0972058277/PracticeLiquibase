# CI/CD 配置說明

本專案提供三個主流 CI/CD 平台的配置檔案，已整理到各自的目錄中，並實作了 **CI/CD 分離** 的最佳實踐。

## CI/CD 流程說明

### 🔍 CI - 持續整合（Continuous Integration）

**觸發時機**：Pull Request / Merge Request 時執行
**目的**：驗證變更的正確性，不實際執行資料庫變更

**執行步驟**：
1. **Validate** - 驗證 Changelog 格式是否正確
2. **Status** - 檢查有哪些 Migrations 待執行
3. **Update-SQL** - 預覽將執行的 SQL（不實際執行）

**優點**：
- 提早發現 SQL 語法錯誤
- 在 Code Review 時可以看到實際的 SQL
- 不會影響資料庫，安全可靠

### 🚀 CD - 持續部署（Continuous Deployment）

**觸發時機**：Push 到 `main` 或 `develop` 分支時執行
**目的**：實際執行資料庫變更

**執行步驟**：
1. **Update** - 執行資料庫 Migration
2. **Status** - 顯示執行後的狀態
3. **History** - 顯示 Migration 歷史記錄

**優點**：
- 自動化部署，減少人為錯誤
- 只在合併後才執行，確保經過 Review
- 完整的執行記錄

---

## 目錄結構

```
.
├── .github/workflows/database-cicd.yml    # GitHub Actions
├── .gitlab/database-cicd.yml              # GitLab CI
└── .azure/database-cicd.yml               # Azure DevOps
```

## 通用環境變數

所有 CI/CD 平台都需要設定以下環境變數（或 Secrets）：

| 變數名稱 | 說明 | 範例 |
|---------|------|------|
| `DB_URL` | PostgreSQL 資料庫連線 URL | `jdbc:postgresql://hostname:5432/porridge_prod` |
| `DB_USERNAME` | 資料庫使用者名稱 | `postgres` |
| `DB_PASSWORD` | 資料庫密碼 | `your_password` (建議設為 Secret) |

---

## 1. GitHub Actions

### 配置檔案位置
`.github/workflows/database-cicd.yml`

### 設定步驟

1. **設定 Secrets**
   - 前往 GitHub Repository > Settings > Secrets and variables > Actions
   - 點擊 "New repository secret"
   - 新增以下三個 secrets：
     - `DB_URL`: `jdbc:postgresql://your-host:5432/porridge_prod`
     - `DB_USERNAME`: `postgres`
     - `DB_PASSWORD`: `your_password`

2. **觸發條件**
   - **CI（驗證）**：當有 Pull Request 時自動執行
   - **CD（部署）**：Push 到 `main` 或 `develop` 分支時執行
   - **手動觸發**：在 Actions 頁面點擊 "Run workflow"

3. **測試 CI 流程**
   ```bash
   # 創建新分支
   git checkout -b feature/add-new-column

   # 新增 SQL 檔案
   git add changes/006-new-feature.sql
   git commit -m "Add new column"
   git push origin feature/add-new-column

   # 在 GitHub 上創建 Pull Request
   # CI 會自動執行驗證
   ```

4. **測試 CD 流程**
   ```bash
   # PR 合併後，自動執行 CD 部署
   # 或直接 push 到 main
   git checkout main
   git add changes/006-new-feature.sql
   git commit -m "Add new feature"
   git push origin main
   ```

### 查看執行結果
- 前往 GitHub Repository > Actions
- **CI**：查看 "CI - Validate Migrations" job
- **CD**：查看 "CD - Deploy to Database" job

---

## 2. GitLab CI

### 配置檔案位置
`.gitlab/database-cicd.yml`

### 設定步驟

1. **指定 CI/CD 配置檔路徑**
   - 前往 GitLab Project > Settings > CI/CD > General pipelines
   - 在 "CI/CD configuration file" 欄位輸入：`.gitlab/database-cicd.yml`
   - 點擊 "Save changes"

2. **設定 CI/CD Variables**
   - 在同一頁面，前往 Settings > CI/CD > Variables
   - 點擊 "Add variable"
   - 新增以下三個 variables：
     - Key: `DB_URL`, Value: `jdbc:postgresql://your-host:5432/porridge_prod`
     - Key: `DB_USERNAME`, Value: `postgres`
     - Key: `DB_PASSWORD`, Value: `your_password` (勾選 "Masked" 和 "Protected")

3. **觸發條件**
   - **CI（驗證）**：當有 Merge Request 時自動執行 `ci-validate` stage
   - **CD（部署）**：Push 到 `main` 或 `develop` 分支時執行 `cd-deploy` stage

4. **測試 CI 流程**
   ```bash
   # 創建新分支
   git checkout -b feature/add-new-column

   # 新增 SQL 檔案
   git add changes/006-new-feature.sql
   git commit -m "Add new column"
   git push origin feature/add-new-column

   # 在 GitLab 上創建 Merge Request
   # CI 會自動執行驗證（validate, status, update-sql）
   ```

5. **測試 CD 流程**
   ```bash
   # MR 合併後，自動執行 CD 部署
   # 或直接 push 到 main
   git checkout main
   git add changes/006-new-feature.sql
   git commit -m "Add new feature"
   git push origin main
   ```

### 查看執行結果
- 前往 GitLab Project > CI/CD > Pipelines
- **CI**：查看 `ci-validate` stage 的 jobs (validate, status, preview)
- **CD**：查看 `cd-deploy` stage 的 job (deploy)

---

## 3. Azure DevOps

### 配置檔案位置
`.azure/database-cicd.yml`

### 設定步驟

1. **建立 Pipeline**
   - 前往 Azure DevOps > Pipelines > Create Pipeline
   - 選擇您的 repository
   - 選擇 "Existing Azure Pipelines YAML file"
   - 在路徑選擇中輸入或選擇：`.azure/database-cicd.yml`
   - 點擊 "Continue"

2. **設定 Pipeline Variables**
   - 點擊 Pipeline > Edit > Variables
   - 新增以下三個 variables：
     - `DB_URL`: `jdbc:postgresql://your-host:5432/porridge_prod`
     - `DB_USERNAME`: `postgres`
     - `DB_PASSWORD`: `your_password` (勾選 "Keep this value secret")

3. **觸發條件**
   - **CI（驗證）**：當有 Pull Request 時自動執行 `CI_Validate` stage
   - **CD（部署）**：Push 到 `main` 或 `develop` 分支時執行 `CD_Deploy` stage

4. **測試 CI 流程**
   ```bash
   # 創建新分支
   git checkout -b feature/add-new-column

   # 新增 SQL 檔案
   git add changes/006-new-feature.sql
   git commit -m "Add new column"
   git push origin feature/add-new-column

   # 在 Azure DevOps 上創建 Pull Request
   # CI 會自動執行驗證（validate, status, update-sql）
   ```

5. **測試 CD 流程**
   ```bash
   # PR 合併後，自動執行 CD 部署
   # 或直接 push 到 main
   git checkout main
   git add changes/006-new-feature.sql
   git commit -m "Add new feature"
   git push origin main
   ```

### 查看執行結果
- 前往 Azure DevOps > Pipelines
- **CI**：查看 "CI - Validate Migrations" stage
- **CD**：查看 "CD - Deploy to Database" stage

---

## 本機測試（使用相同的環境變數）

### 方法 1: 使用 .env 檔案（推薦）

1. **創建 .env 檔案**（不要提交到 git）
   ```bash
   # .env
   DB_URL=jdbc:postgresql://localhost:5432/porridge_dev
   DB_USERNAME=postgres
   DB_PASSWORD=postgres
   ```

2. **使用 docker-compose 載入環境變數**
   ```bash
   # 修改 docker-compose.yml 使用 .env 檔案
   docker-compose --env-file .env run --rm liquibase update
   ```

### 方法 2: 直接在命令列設定環境變數

**Linux/macOS:**
```bash
export DB_URL=jdbc:postgresql://localhost:5432/porridge_dev
export DB_USERNAME=postgres
export DB_PASSWORD=postgres

# 使用 Docker
docker run --rm \
  -v $(pwd):/liquibase/changelog \
  -e DB_URL=$DB_URL \
  -e DB_USERNAME=$DB_USERNAME \
  -e DB_PASSWORD=$DB_PASSWORD \
  liquibase/liquibase:4.29 \
  --changeLogFile=master.xml \
  --url=$DB_URL \
  --username=$DB_USERNAME \
  --password=$DB_PASSWORD \
  update
```

**Windows (PowerShell):**
```powershell
$env:DB_URL="jdbc:postgresql://localhost:5432/porridge_dev"
$env:DB_USERNAME="postgres"
$env:DB_PASSWORD="postgres"

# 使用 Docker
docker run --rm `
  -v ${PWD}:/liquibase/changelog `
  -e DB_URL=$env:DB_URL `
  -e DB_USERNAME=$env:DB_USERNAME `
  -e DB_PASSWORD=$env:DB_PASSWORD `
  liquibase/liquibase:4.29 `
  --changeLogFile=master.xml `
  --url=$env:DB_URL `
  --username=$env:DB_USERNAME `
  --password=$env:DB_PASSWORD `
  update
```

**Windows (CMD):**
```cmd
set DB_URL=jdbc:postgresql://localhost:5432/porridge_dev
set DB_USERNAME=postgres
set DB_PASSWORD=postgres

docker run --rm -v %cd%:/liquibase/changelog -e DB_URL=%DB_URL% -e DB_USERNAME=%DB_USERNAME% -e DB_PASSWORD=%DB_PASSWORD% liquibase/liquibase:4.29 --changeLogFile=master.xml --url=%DB_URL% --username=%DB_USERNAME% --password=%DB_PASSWORD% update
```

### 方法 3: 使用 liquibase.properties（目前的方式）

直接使用現有的 `liquibase.properties` 或 `liquibase.docker.properties`：

```bash
# 本機測試（使用 liquibase.properties）
docker-compose run --rm liquibase --defaults-file=/liquibase/liquibase.properties update

# 或使用環境變數（使用 liquibase.docker.properties）
docker-compose run --rm liquibase --defaults-file=/liquibase/liquibase.properties update
```

---

## 安全最佳實踐

1. **永遠不要將密碼提交到 Git**
   - `.env` 已加入 `.gitignore`
   - 使用 CI/CD Secrets/Variables 管理敏感資訊

2. **不同環境使用不同的資料庫**
   - Dev: `porridge_dev`
   - Staging: `porridge_staging`
   - Production: `porridge_prod`

3. **限制 CI/CD 變數的存取範圍**
   - GitHub: 使用 Environment secrets
   - GitLab: 使用 Protected + Masked variables
   - Azure: 使用 Secret variables

4. **定期輪換資料庫密碼**

---

## 常見問題

### Q: 如何測試 CI/CD 配置是否正確？

建立一個測試 SQL 檔案並 push：
```bash
echo "-- liquibase formatted sql
-- changeset test:999-test
-- rollback
" > changes/999-test.sql

git add changes/999-test.sql
git commit -m "Test CI/CD"
git push
```

### Q: CI/CD 執行失敗怎麼辦？

1. 檢查環境變數是否正確設定
2. 檢查資料庫連線是否可達
3. 查看 CI/CD logs 中的錯誤訊息
4. 確認 SQL 語法是否正確

### Q: 如何回滾？

在 CI/CD 中新增 rollback job 或手動執行：
```bash
liquibase --changeLogFile=master.xml rollback-count 1
```

---

## 多環境部署範例

### 使用不同的分支部署到不同環境

**GitHub Actions:**
```yaml
- name: Deploy to Production
  if: github.ref == 'refs/heads/main'
  env:
    DB_URL: ${{ secrets.PROD_DB_URL }}

- name: Deploy to Staging
  if: github.ref == 'refs/heads/develop'
  env:
    DB_URL: ${{ secrets.STAGING_DB_URL }}
```

**GitLab CI:**
```yaml
deploy_production:
  only:
    - main
  variables:
    DB_URL: $PROD_DB_URL

deploy_staging:
  only:
    - develop
  variables:
    DB_URL: $STAGING_DB_URL
```

**Azure DevOps:**
使用 Environments 和不同的 Variable Groups。

---

## CI/CD 完整工作流程

### 情境 1：創建新功能（推薦流程）

```
1. RD 創建 feature 分支
   ↓
2. 新增 SQL 檔案到 changes/
   ↓
3. Push 到 feature 分支
   ↓
4. 創建 Pull Request / Merge Request
   ↓
5. 🔍 CI 自動執行（驗證階段）
   ├── Validate: 驗證 Changelog 格式 ✅
   ├── Status: 檢查待執行的 Migrations ✅
   └── Update-SQL: 預覽將執行的 SQL ✅
   ↓
6. Code Review（可以看到 SQL 預覽）
   ↓
7. PR 合併到 main/develop
   ↓
8. 🚀 CD 自動執行（部署階段）
   ├── Update: 執行資料庫 Migration ✅
   ├── Status: 顯示執行後狀態 ✅
   └── History: 顯示 Migration 歷史 ✅
   ↓
9. 資料庫更新完成 ✅
```

### 情境 2：直接 Push 到 main（不推薦）

```
1. 直接在 main 分支新增 SQL
   ↓
2. Push 到 main
   ↓
3. 🚀 CD 自動執行（跳過 CI）
   └── 直接執行 Migration
   ↓
4. 資料庫更新完成
```

**注意**：此方式跳過了 CI 驗證，可能會有風險！

### 情境 3：緊急修復（Hotfix）

```
1. 創建 hotfix 分支
   ↓
2. 修正 SQL 並 Push
   ↓
3. 創建 PR（CI 驗證）
   ↓
4. 快速 Review 後合併
   ↓
5. CD 自動部署
```

---

## 需要幫助？

- [GitHub Actions 文件](https://docs.github.com/en/actions)
- [GitLab CI 文件](https://docs.gitlab.com/ee/ci/)
- [Azure Pipelines 文件](https://docs.microsoft.com/en-us/azure/devops/pipelines/)
- [Liquibase 文件](https://docs.liquibase.com/)
