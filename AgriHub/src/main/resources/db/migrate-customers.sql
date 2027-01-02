-- A new installation has no role column in farmer. Existing installations
-- move all consumer records in one transaction, preserving IDs and hashes.
DO $migration$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = current_schema() AND table_name = 'farmer' AND column_name = 'role'
    ) THEN
        RETURN;
    END IF;

    IF EXISTS (SELECT 1 FROM pg_constraint WHERE conrelid = 'farmer'::regclass
               AND conname = 'farmer_only_accounts') THEN
        RETURN;
    END IF;

    LOCK TABLE farmer, customer IN SHARE ROW EXCLUSIVE MODE;
    IF EXISTS (
        SELECT 1 FROM farmer WHERE role = 'CONSUMER'
        AND (submission IS NOT NULL OR card IS NOT NULL OR district IS NOT NULL OR farm IS NOT NULL
             OR submitted_at IS NOT NULL OR reason IS NOT NULL OR document_count > 0
             OR status <> 'Unsubmitted')
    ) THEN
        RAISE EXCEPTION 'Customer has farmer data. Review before migrating.';
    END IF;

    WITH moved AS (
        DELETE FROM farmer WHERE role = 'CONSUMER'
        RETURNING code, revision, display_name, email, phone, age, password_hash, registered_at
    )
    INSERT INTO customer (code, revision, display_name, email, phone, age, password_hash, registered_at)
    SELECT code, revision, display_name, email, phone, age, password_hash, registered_at FROM moved;

    -- Prevent an older server from putting new consumers back into farmer.
    ALTER TABLE farmer ADD CONSTRAINT farmer_only_accounts CHECK (role IS NULL OR role = 'FARMER');
END
$migration$;;
