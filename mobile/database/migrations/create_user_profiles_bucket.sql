-- Create storage bucket for user profile images
-- Run this in Supabase SQL Editor

-- Note: Storage buckets are created via the Supabase Dashboard or Storage API
-- This SQL file provides instructions and policies

-- 1. Create the bucket via Supabase Dashboard:
--    - Go to Storage in your Supabase Dashboard
--    - Click "New bucket"
--    - Name: "user_profiles"
--    - Public: true (so images can be accessed via public URLs)
--    - File size limit: 5MB (recommended)
--    - Allowed MIME types: image/jpeg, image/png, image/webp

-- 2. Storage Policies (RLS for Storage)
--    Users can upload files to their own folder
CREATE POLICY "Users can upload their own profile images"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
  bucket_id = 'user_profiles' AND
  (storage.foldername(name))[1] = auth.uid()::text
);

-- Users can read their own profile images
CREATE POLICY "Users can read their own profile images"
ON storage.objects FOR SELECT
TO authenticated
USING (
  bucket_id = 'user_profiles' AND
  (storage.foldername(name))[1] = auth.uid()::text
);

-- Users can update their own profile images
CREATE POLICY "Users can update their own profile images"
ON storage.objects FOR UPDATE
TO authenticated
USING (
  bucket_id = 'user_profiles' AND
  (storage.foldername(name))[1] = auth.uid()::text
);

-- Users can delete their own profile images
CREATE POLICY "Users can delete their own profile images"
ON storage.objects FOR DELETE
TO authenticated
USING (
  bucket_id = 'user_profiles' AND
  (storage.foldername(name))[1] = auth.uid()::text
);

-- Public read access (so profile images can be displayed)
CREATE POLICY "Public can read profile images"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'user_profiles');

