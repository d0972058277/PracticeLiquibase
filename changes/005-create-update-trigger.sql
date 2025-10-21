-- liquibase formatted sql

-- changeset team:005-1-create-function
-- 創建自動更新 updated_at 的函數（使用單引號語法）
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
