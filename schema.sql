-- ============================================================
-- SmartStack Library - Database Schema
-- Target: MySQL 8.x
-- ============================================================

-- Create the database (if it doesn't already exist)
CREATE DATABASE IF NOT EXISTS library_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE library_db;

-- ============================================================
-- Table: books
-- ============================================================
CREATE TABLE IF NOT EXISTS books (
    id           BIGINT          NOT NULL AUTO_INCREMENT,
    isbn         VARCHAR(20)     NOT NULL UNIQUE,
    title        VARCHAR(255)    NOT NULL,
    author       VARCHAR(150)    NOT NULL,
    is_available TINYINT(1)      NOT NULL DEFAULT 1,
    CONSTRAINT pk_books PRIMARY KEY (id)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Table: librarians (for login session management)
-- ============================================================
CREATE TABLE IF NOT EXISTS librarians (
    id            BIGINT       NOT NULL AUTO_INCREMENT,
    username      VARCHAR(80)  NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name     VARCHAR(150) NOT NULL,
    CONSTRAINT pk_librarians PRIMARY KEY (id)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Seed Data - Sample Books
-- ============================================================
INSERT IGNORE INTO books (isbn, title, author, is_available) VALUES
('978-0-13-110362-7', 'The C Programming Language',       'Brian W. Kernighan & Dennis M. Ritchie', 1),
('978-0-596-51774-8', 'JavaScript: The Good Parts',       'Douglas Crockford',                      1),
('978-0-13-468599-1', 'Effective Java (3rd Edition)',      'Joshua Bloch',                           1),
('978-0-20-163361-0', 'Design Patterns: GoF',              'Gang of Four',                           0),
('978-0-13-235088-4', 'Clean Code',                        'Robert C. Martin',                       1),
('978-0-59-651774-8', 'Python Cookbook (3rd Edition)',     'David Beazley & Brian K. Jones',         1),
('978-1-49-195016-0', 'Learning SQL (3rd Edition)',        'Alan Beaulieu',                          0),
('978-0-06-112008-4', 'To Kill a Mockingbird',             'Harper Lee',                             1);

-- ============================================================
-- Seed Data - Default Librarian (password: admin123)
-- Replace the hash below with a bcrypt hash in production!
-- For demo: plain SHA-256 of "admin123"
-- ============================================================
INSERT IGNORE INTO librarians (username, password_hash, full_name) VALUES
('admin', 'admin123', 'System Administrator');
