-- Run with psql -X -f AgriHub/src/test/sql/account-ids.sql against PostgreSQL.
\set ON_ERROR_STOP on
BEGIN;
CREATE TEMP TABLE farmer (code text PRIMARY KEY, name text UNIQUE);
CREATE TEMP TABLE customer (code text PRIMARY KEY, name text UNIQUE);
CREATE TEMP TABLE products (farmer_code text REFERENCES farmer(code), owner_name text);

INSERT INTO farmer VALUES ('AH-OLD', 'Farmer One'), ('AH-F1234567-890', 'Farmer Two'),
    ('AH-F49ed67db-0c1b-41c5-8e33-6f465abc5184', 'Already migrated');
INSERT INTO customer VALUES ('CU-old', 'Buyer One'), ('AH-legacy', 'Buyer Two'),
    ('AH-Cb8068181-0591-4123-b799-af1638b03fff', 'Already migrated');
INSERT INTO products SELECT code, name FROM farmer;
INSERT INTO products VALUES ('AH-OLD', 'Farmer One');

\ir ../../main/resources/db/migrate-account-ids.sql
CREATE TEMP TABLE first_run AS SELECT code FROM farmer UNION ALL SELECT code FROM customer;
\ir ../../main/resources/db/migrate-account-ids.sql

DO $test$
BEGIN
    IF (SELECT count(*) FROM farmer WHERE code LIKE 'AH-F%' AND length(code) = 40) <> 3
        OR (SELECT count(*) FROM customer WHERE code LIKE 'AH-C%' AND length(code) = 40) <> 3
        OR (SELECT count(*) FROM products p JOIN farmer f ON f.code = p.farmer_code
            WHERE f.name = p.owner_name) <> 4
        OR NOT EXISTS (SELECT FROM farmer WHERE code = 'AH-F49ed67db-0c1b-41c5-8e33-6f465abc5184')
        OR NOT EXISTS (SELECT FROM customer WHERE code = 'AH-Cb8068181-0591-4123-b799-af1638b03fff')
        OR EXISTS (SELECT code FROM first_run EXCEPT (SELECT code FROM farmer UNION ALL SELECT code FROM customer))
    THEN
        RAISE EXCEPTION 'Unexpected account IDs or product ownership';
    END IF;
END
$test$;
ROLLBACK;
