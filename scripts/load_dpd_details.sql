SET datestyle = 'ISO, DMY';

-- 1. Active ingredients & strengths (15 columns in ingred.txt)
DROP TABLE IF EXISTS dpd_ingred CASCADE;
CREATE TABLE dpd_ingred (
    id SERIAL PRIMARY KEY,
    drug_code INTEGER NOT NULL,
    active_ingredient_code INTEGER,
    ingredient TEXT,
    ingredient_supplied_ind TEXT,
    strength TEXT,
    strength_unit TEXT,
    strength_type TEXT,
    dosage_value TEXT,
    base TEXT,
    dosage_unit TEXT,
    notes TEXT,
    ingredient_f TEXT,
    strength_unit_f TEXT,
    strength_type_f TEXT,
    dosage_unit_f TEXT
);

COPY dpd_ingred (
    drug_code, active_ingredient_code, ingredient, ingredient_supplied_ind,
    strength, strength_unit, strength_type, dosage_value, base, dosage_unit,
    notes, ingredient_f, strength_unit_f, strength_type_f, dosage_unit_f
)
FROM '/data/raw/ingred.txt'
WITH (FORMAT csv, HEADER false, DELIMITER ',', QUOTE '"', NULL '');

CREATE INDEX idx_dpd_ingred_drug_code ON dpd_ingred (drug_code);

-- 2. Dosage forms like TABLET or CAPSULE (4 columns in form.txt)
DROP TABLE IF EXISTS dpd_form CASCADE;
CREATE TABLE dpd_form (
    id SERIAL PRIMARY KEY,
    drug_code INTEGER NOT NULL,
    pharm_form_code INTEGER,
    pharmaceutical_form TEXT,
    pharmaceutical_form_f TEXT
);

COPY dpd_form (drug_code, pharm_form_code, pharmaceutical_form, pharmaceutical_form_f)
FROM '/data/raw/form.txt'
WITH (FORMAT csv, HEADER false, DELIMITER ',', QUOTE '"', NULL '');

CREATE INDEX idx_dpd_form_drug_code ON dpd_form (drug_code);

-- 3. Prescription vs. OTC schedules (3 columns in schedule.txt)
DROP TABLE IF EXISTS dpd_schedule CASCADE;
CREATE TABLE dpd_schedule (
    id SERIAL PRIMARY KEY,
    drug_code INTEGER NOT NULL,
    schedule TEXT,
    schedule_f TEXT
);

COPY dpd_schedule (drug_code, schedule, schedule_f)
FROM '/data/raw/schedule.txt'
WITH (FORMAT csv, HEADER false, DELIMITER ',', QUOTE '"', NULL '');

CREATE INDEX idx_dpd_schedule_drug_code ON dpd_schedule (drug_code);

-- 4. Marketing status history (7 columns in status.txt; current_status_flag = 'Y' is active)
DROP TABLE IF EXISTS dpd_status CASCADE;
CREATE TABLE dpd_status (
    id SERIAL PRIMARY KEY,
    drug_code INTEGER NOT NULL,
    current_status_flag TEXT,
    status TEXT,
    history_date DATE,
    status_f TEXT,
    lot_number TEXT,
    expiration_date DATE
);

COPY dpd_status (
    drug_code, current_status_flag, status, history_date,
    status_f, lot_number, expiration_date
)
FROM '/data/raw/status.txt'
WITH (
    FORMAT csv,
    HEADER false,
    DELIMITER ',',
    QUOTE '"',
    NULL '',
    FORCE_NULL (history_date, expiration_date)
);

CREATE INDEX idx_dpd_status_drug_code ON dpd_status (drug_code);

-- 5. Verify row counts across all 5 DPD tables
SELECT 'dpd_drug' AS table_name, COUNT(*) AS rows FROM dpd_drug
UNION ALL SELECT 'dpd_ingred', COUNT(*) FROM dpd_ingred
UNION ALL SELECT 'dpd_form', COUNT(*) FROM dpd_form
UNION ALL SELECT 'dpd_schedule', COUNT(*) FROM dpd_schedule
UNION ALL SELECT 'dpd_status', COUNT(*) FROM dpd_status;