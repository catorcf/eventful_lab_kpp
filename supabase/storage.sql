begin;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('eventful-media', 'eventful-media', false, 5242880, array['image/jpeg', 'image/png'])
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Eventful media owner only" on storage.objects;
create policy "Eventful media owner only" on storage.objects
as restrictive for all to public
using (
  bucket_id <> 'eventful-media' or (
    (select auth.jwt()->>'iss') = 'https://securetoken.google.com/eventful-app-labkpp'
    and (select auth.jwt()->>'aud') = 'eventful-app-labkpp'
    and (select auth.jwt()->>'role') = 'authenticated'
    and array_length(storage.foldername(name), 1) = 3
    and (storage.foldername(name))[1] = 'users'
    and (storage.foldername(name))[2] = (select auth.jwt()->>'sub')
    and (storage.foldername(name))[3] in ('avatars', 'covers')
    and storage.filename(name) ~ '^[a-f0-9]{32}[.](jpg|png)$'
  )
);

drop policy if exists "Eventful select media" on storage.objects;
create policy "Eventful select media" on storage.objects
for select to authenticated using (bucket_id = 'eventful-media');

drop policy if exists "Eventful insert media" on storage.objects;
create policy "Eventful insert media" on storage.objects
for insert to authenticated with check (bucket_id = 'eventful-media');

drop policy if exists "Eventful delete media" on storage.objects;
create policy "Eventful delete media" on storage.objects
for delete to authenticated using (bucket_id = 'eventful-media');

commit;
