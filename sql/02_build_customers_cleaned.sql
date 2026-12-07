-- Rebuild a persisted clean table from the unchanged raw table.
-- Cleaning rules: trim text, convert empty text to NULL, and normalize
-- the known Geography and Gender labels. No rows are discarded.

BEGIN;

CREATE TABLE IF NOT EXISTS bank.customers_cleaned (
    row_number          INTEGER,
    customer_id         BIGINT PRIMARY KEY,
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

-- This is a full refresh: the clean output is rebuilt from raw each time.
-- The raw table remains unchanged. If an error occurs, the transaction
-- rolls back so the previous clean table is retained.
TRUNCATE TABLE bank.customers_cleaned;

INSERT INTO bank.customers_cleaned (
    row_number,
    customer_id,
    surname,
    credit_score,
    geography,
    gender,
    age,
    tenure,
    balance,
    num_of_products,
    has_cr_card,
    is_active_member,
    estimated_salary,
    exited
)
SELECT
    row_number,
    customer_id,
    NULLIF(BTRIM(surname), ''),
    credit_score,
    CASE
        WHEN NULLIF(BTRIM(geography), '') IS NULL THEN NULL
        WHEN UPPER(BTRIM(geography)) = 'FRANCE' THEN 'France'
        WHEN UPPER(BTRIM(geography)) = 'GERMANY' THEN 'Germany'
        WHEN UPPER(BTRIM(geography)) = 'SPAIN' THEN 'Spain'
        ELSE INITCAP(BTRIM(geography))
    END,
    CASE
        WHEN NULLIF(BTRIM(gender), '') IS NULL THEN NULL
        WHEN UPPER(BTRIM(gender)) = 'FEMALE' THEN 'Female'
        WHEN UPPER(BTRIM(gender)) = 'MALE' THEN 'Male'
        ELSE INITCAP(BTRIM(gender))
    END,
    age,
    tenure,
    balance,
    num_of_products,
    has_cr_card,
    is_active_member,
    estimated_salary,
    exited
FROM bank.customers_raw;

COMMIT;

-- Check the refreshed output.
SELECT COUNT(*) AS cleaned_rows
FROM bank.customers_cleaned;
