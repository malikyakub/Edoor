-- Migration script to fix batch/year column mismatch
-- Run this in your Supabase SQL Editor if the database has 'year' column but code uses 'batch'

-- Step 1: Check if 'year' column exists and 'batch' doesn't
-- If 'year' exists, rename it to 'batch'
DO $$
BEGIN
    -- Check if 'year' column exists
    IF EXISTS (
        SELECT 1 
        FROM information_schema.columns 
        WHERE table_schema = 'public' 
        AND table_name = 'profiles' 
        AND column_name = 'year'
    ) THEN
        -- Check if 'batch' column doesn't exist
        IF NOT EXISTS (
            SELECT 1 
            FROM information_schema.columns 
            WHERE table_schema = 'public' 
            AND table_name = 'profiles' 
            AND column_name = 'batch'
        ) THEN
            -- Rename 'year' to 'batch'
            ALTER TABLE public.profiles RENAME COLUMN year TO batch;
            RAISE NOTICE 'Column "year" renamed to "batch"';
        ELSE
            RAISE NOTICE 'Both "year" and "batch" columns exist. Please handle manually.';
        END IF;
    ELSE
        RAISE NOTICE 'Column "year" does not exist. No action needed.';
    END IF;
END $$;

-- Step 2: Ensure 'batch' column exists (create if it doesn't)
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 
        FROM information_schema.columns 
        WHERE table_schema = 'public' 
        AND table_name = 'profiles' 
        AND column_name = 'batch'
    ) THEN
        ALTER TABLE public.profiles ADD COLUMN batch TEXT;
        RAISE NOTICE 'Column "batch" created';
    ELSE
        RAISE NOTICE 'Column "batch" already exists';
    END IF;
END $$;

-- Step 3: Verify the change
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_schema = 'public' 
AND table_name = 'profiles' 
AND column_name IN ('batch', 'year')
ORDER BY column_name;

