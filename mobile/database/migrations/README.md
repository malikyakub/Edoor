# Database Migrations

This directory contains SQL migration scripts to fix database schema issues.

## Fix Batch/Year Column Mismatch

### Problem

The code uses `batch` column but the database might have `year` column instead.

### Solution

**Option 1: Run the migration script (Recommended)**

1. Go to your Supabase Dashboard
2. Navigate to SQL Editor
3. Copy and paste the contents of `fix_batch_column.sql`
4. Run the script

This will:

- Rename `year` column to `batch` if it exists
- Create `batch` column if neither exists
- Verify the changes

**Option 2: Let the code handle it automatically**

The code now automatically detects which column exists (`batch` or `year`) and maps accordingly. However, it's still recommended to run the migration script to standardize on `batch`.

## Create/Recreate Profiles Table

If the profiles table doesn't exist or needs to be recreated, run `create_profiles_table.sql` in the Supabase SQL Editor.

This will:

- Create the profiles table with all required columns
- Set up Row Level Security (RLS) policies
- Create necessary indexes

## Column Schema

The profiles table should have these columns:

- `id` (UUID, PRIMARY KEY, references auth.users)
- `full_name` (TEXT)
- `student_id` (TEXT)
- `phone` (TEXT)
- `email` (TEXT)
- `faculty` (TEXT)
- `department` (TEXT)
- `batch` (TEXT) - **NOT 'year'**
- `gender` (TEXT)
- `date_of_birth` (TIMESTAMP WITH TIME ZONE)
- `created_at` (TIMESTAMP WITH TIME ZONE)
- `updated_at` (TIMESTAMP WITH TIME ZONE)
