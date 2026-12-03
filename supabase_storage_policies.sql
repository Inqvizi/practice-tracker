-- Supabase Storage RLS Policies for Practice Tracker avatars bucket
-- Execute in Supabase Dashboard -> SQL Editor

-- 1. Allow public read access to avatar files in the 'avatars' bucket
create policy "Public read avatars"
on storage.objects for select
to public
using (bucket_id = 'avatars');

-- 2. Allow client uploads into the 'avatars' bucket (educational Firebase Auth + Supabase Storage mode)
create policy "Allow upload avatars"
on storage.objects for insert
to anon, authenticated
with check (bucket_id = 'avatars');

-- 3. Allow overwriting existing avatar files when uploading with x-upsert: true
create policy "Allow update avatars"
on storage.objects for update
to anon, authenticated
using (bucket_id = 'avatars');

-- 4. Allow removing old avatar files if needed
create policy "Allow delete avatars"
on storage.objects for delete
to anon, authenticated
using (bucket_id = 'avatars');
