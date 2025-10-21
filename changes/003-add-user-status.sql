-- liquibase formatted sql
-- changeset alice:003-add-user-status

-- 新增使用者狀態欄位
ALTER TABLE users ADD COLUMN status VARCHAR(20) DEFAULT 'active';
ALTER TABLE users ADD COLUMN last_login TIMESTAMP;

-- 創建索引
CREATE INDEX idx_users_status ON users(status);

-- rollback ALTER TABLE users DROP COLUMN status, DROP COLUMN last_login;
