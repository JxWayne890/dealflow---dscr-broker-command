-- Allow larger broker headshot and logo uploads.
UPDATE storage.buckets
SET file_size_limit = 3145728
WHERE id = 'broker-assets';
