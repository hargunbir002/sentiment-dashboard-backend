-- ============================================
-- Product Review Sentiment Dashboard - Schema (current)
-- ============================================

CREATE DATABASE IF NOT EXISTS sentiment_dashboard;
USE sentiment_dashboard;

-- ============================================
-- 1. USERS (registration / login)
-- ============================================
CREATE TABLE users (
    id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(255) NOT NULL UNIQUE,
    email VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,   -- BCrypt hash
    created_at DATETIME(6) NOT NULL
);

-- ============================================
-- 2. PRODUCTS (master data)
-- ============================================
CREATE TABLE products (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    category VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- 3. REVIEWS (raw review data)
-- ============================================
CREATE TABLE reviews (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    product_id BIGINT NOT NULL,
    review_text TEXT NOT NULL,
    rating INT CHECK (rating BETWEEN 1 AND 5),
    reviewer_name VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_review_product FOREIGN KEY (product_id) REFERENCES products(id)
        ON DELETE CASCADE
);

CREATE INDEX idx_reviews_product_date ON reviews(product_id, created_at);

-- ============================================
-- 4. SENTIMENT_RESULTS (processed output per review)
-- ============================================
CREATE TABLE sentiment_results (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    review_id BIGINT NOT NULL UNIQUE,
    sentiment_label VARCHAR(20) NOT NULL,   -- POSITIVE / NEGATIVE / NEUTRAL
    sentiment_score DECIMAL(5,4),           -- e.g. -1.0000 to 1.0000
    confidence DECIMAL(5,4) NULL,           -- 0.0000 to 1.0000
    keywords VARCHAR(500),                  -- comma-separated extracted keywords
    processed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_sentiment_review FOREIGN KEY (review_id) REFERENCES reviews(id)
        ON DELETE CASCADE
);

CREATE INDEX idx_sentiment_label ON sentiment_results(sentiment_label);

-- ============================================
-- Sample seed data (optional - for quick testing)
-- ============================================
INSERT INTO products (name, category) VALUES
('Wireless Earbuds X200', 'Electronics'),
('Running Shoes Pro', 'Footwear');

INSERT INTO reviews (product_id, review_text, rating, reviewer_name) VALUES
(1, 'Product quality is excellent, battery life is amazing', 5, 'Rahul'),
(1, 'Very poor quality, stopped working in 2 days', 1, 'Priya'),
(2, 'Product is okay, nothing special', 3, 'Aman');
