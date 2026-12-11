-- 1. Tell Postgres to expect Day-Month-Year dates like "22-MAR-2025"
SET datestyle = 'ISO, DMY';

-- 2. Single-row sticky-note table so the app always knows the extract date
CREATE TABLE IF NOT EXISTS dpd_metadata (
    id INTEGER PRIMARY KEY DEFAULT 1 CHECK (id = 1),
    extract_date DATE NOT NULL,
    loaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO dpd_metadata (id, extract_date, loaded_at)
VALUES (1, '2026-12-01', NOW())
ON CONFLICT (id) DO UPDATE
SET extract_date = EXCLUDED.extract_date,
    loaded_at = EXCLUDED.loaded_at;

-- 3. Create the dpd_drug table matching the 14 columns of drug.txt
DROP TABLE IF EXISTS dpd_drug CASCADE;

CREATE TABLE dpd_drug (
    drug_code INTEGER PRIMARY KEY,
    product_categorization TEXT,
    class TEXT,
    drug_identification_number TEXT,
    brand_name TEXT,
    descriptor TEXT,
    pediatric_flag TEXT,
    accession_number TEXT,
    number_of_ais INTEGER,
    last_update_date DATE,
    ai_group_no TEXT,
    class_f TEXT,
    brand_name_f TEXT,
    descriptor_f TEXT
);

-- 4. Bulk-load drug.txt (no header row, double-quoted CSV, empty "" -> NULL)
COPY dpd_drug (
    drug_code,
    product_categorization,
    class,
    drug_identification_number,
    brand_name,
    descriptor,
    pediatric_flag,
    accession_number,
    number_of_ais,
    last_update_date,
    ai_group_no,
    class_f,
    brand_name_f,
    descriptor_f
)
FROM '/data/raw/drug.txt'
WITH (
    FORMAT csv,
    HEADER false,
    DELIMITER ',',
    QUOTE '"',
    NULL ''
);

-- 5. Quick sanity check: total rows, extract date, and sample Tylenol rows
SELECT extract_date, loaded_at FROM dpd_metadata;

SELECT COUNT(*) AS total_marketed_drugs FROM dpd_drug;

SELECT drug_code, drug_identification_number AS din, brand_name, class, last_update_date
FROM dpd_drug
WHERE brand_name ILIKE '%TYLENOL%'
LIMIT 5;