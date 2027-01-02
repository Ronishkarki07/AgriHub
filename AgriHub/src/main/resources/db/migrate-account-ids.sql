-- Leave IDs that already have the role prefix and a full UUID unchanged.
DO $migration$
DECLARE
    uuid_pattern CONSTANT text := '[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$';
BEGIN
    -- Change each farmer and its listings in the same statement so the
    -- foreign key remains valid without disabling or dropping it.
    WITH mapping AS MATERIALIZED (
        SELECT code AS old_code, 'AH-F' || gen_random_uuid() AS new_code
        FROM farmer
        WHERE code !~ ('^AH-F' || uuid_pattern)
    ), renamed AS (
        UPDATE farmer f SET code = m.new_code
        FROM mapping m WHERE f.code = m.old_code
        RETURNING m.old_code, f.code
    )
    UPDATE products p SET farmer_code = r.code
    FROM renamed r WHERE p.farmer_code = r.old_code;

    UPDATE customer SET code = 'AH-C' || gen_random_uuid()
    WHERE code !~ ('^AH-C' || uuid_pattern);
END
$migration$;;
