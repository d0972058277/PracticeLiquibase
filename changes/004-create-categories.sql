-- liquibase formatted sql

-- changeset bob:004-1-create-categories-table
-- 創建分類表
CREATE TABLE categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- rollback DROP TABLE categories;

-- changeset bob:004-2-add-post-category
-- 在文章表中新增分類關聯
ALTER TABLE posts ADD COLUMN category_id INTEGER;
ALTER TABLE posts ADD CONSTRAINT fk_posts_category
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL;

-- rollback ALTER TABLE posts DROP CONSTRAINT fk_posts_category; ALTER TABLE posts DROP COLUMN category_id;

-- changeset bob:004-3-create-category-index
-- 創建分類索引
CREATE INDEX idx_posts_category_id ON posts(category_id);

-- rollback DROP INDEX idx_posts_category_id;
