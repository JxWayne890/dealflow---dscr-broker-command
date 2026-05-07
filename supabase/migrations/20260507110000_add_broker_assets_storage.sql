-- Store broker profile images in Supabase Storage.
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'broker-assets',
    'broker-assets',
    true,
    3145728,
    ARRAY['image/jpeg', 'image/png', 'image/gif', 'image/webp']
)
ON CONFLICT (id) DO UPDATE SET
    public = EXCLUDED.public,
    file_size_limit = EXCLUDED.file_size_limit,
    allowed_mime_types = EXCLUDED.allowed_mime_types;

DROP POLICY IF EXISTS "Public read broker assets" ON storage.objects;
CREATE POLICY "Public read broker assets"
ON storage.objects FOR SELECT
USING (bucket_id = 'broker-assets');

DROP POLICY IF EXISTS "Users can upload own broker assets" ON storage.objects;
CREATE POLICY "Users can upload own broker assets"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
    bucket_id = 'broker-assets'
    AND (storage.foldername(name))[1] = auth.uid()::text
);

DROP POLICY IF EXISTS "Users can update own broker assets" ON storage.objects;
CREATE POLICY "Users can update own broker assets"
ON storage.objects FOR UPDATE
TO authenticated
USING (
    bucket_id = 'broker-assets'
    AND (storage.foldername(name))[1] = auth.uid()::text
)
WITH CHECK (
    bucket_id = 'broker-assets'
    AND (storage.foldername(name))[1] = auth.uid()::text
);

DROP POLICY IF EXISTS "Users can delete own broker assets" ON storage.objects;
CREATE POLICY "Users can delete own broker assets"
ON storage.objects FOR DELETE
TO authenticated
USING (
    bucket_id = 'broker-assets'
    AND (storage.foldername(name))[1] = auth.uid()::text
);
