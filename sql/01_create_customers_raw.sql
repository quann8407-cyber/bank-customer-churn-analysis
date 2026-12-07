-- Run this after connecting to the bank_churn database in pgAdmin.
-- The table keeps the original source columns so we can compare them
-- with later cleaned or analysis tables without changing the raw data.

CREATE SCHEMA IF NOT EXISTS bank;

CREATE TABLE IF NOT EXISTS bank.customers_raw (
    row_number          INTEGER PRIMARY KEY,
    customer_id         BIGINT NOT NULL UNIQUE,
    surname             TEXT,
    credit_score        INTEGER,
    geography           VARCHAR(50),
    gender              VARCHAR(20),
    age                 INTEGER,
    tenure              INTEGER,
    balance             NUMERIC(14, 2),
    num_of_products     INTEGER,
    has_cr_card         SMALLINT,
    is_active_member    SMALLINT,
    estimated_salary    NUMERIC(14, 2),
    exited              SMALLINT
);
