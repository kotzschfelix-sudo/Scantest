insert into storage.buckets (id, name, public, file_size_limit)
values ('inventory-gdtf', 'inventory-gdtf', false, 104857600)
on conflict (id) do update set public = false, file_size_limit = 104857600;

create table if not exists public.inventory_item_gdtf_files (
  id uuid primary key default gen_random_uuid(),
  item_id uuid not null references public.inventory_items(id) on delete cascade,
  file_path text not null unique,
  file_name text not null,
  gdtf_share_url text,
  created_by uuid not null default auth.uid(),
  created_at timestamptz not null default now()
);
alter table public.inventory_item_gdtf_files enable row level security;

drop policy if exists inventory_item_gdtf_select on public.inventory_item_gdtf_files;
create policy inventory_item_gdtf_select on public.inventory_item_gdtf_files for select to authenticated
using (private.inventory_user_has_role(array['admin','manager','helper','viewer']));
drop policy if exists inventory_item_gdtf_insert on public.inventory_item_gdtf_files;
create policy inventory_item_gdtf_insert on public.inventory_item_gdtf_files for insert to authenticated
with check (private.inventory_user_has_role(array['admin','manager','helper']) and created_by = (select auth.uid())
and exists (select 1 from public.inventory_items i where i.id = item_id and i.archived_at is null));
drop policy if exists inventory_item_gdtf_delete on public.inventory_item_gdtf_files;
create policy inventory_item_gdtf_delete on public.inventory_item_gdtf_files for delete to authenticated
using (private.inventory_user_has_role(array['admin','manager']));

drop policy if exists inventory_gdtf_storage_select on storage.objects;
create policy inventory_gdtf_storage_select on storage.objects for select to authenticated
using (bucket_id = 'inventory-gdtf' and private.inventory_user_has_role(array['admin','manager','helper','viewer']));
drop policy if exists inventory_gdtf_storage_insert on storage.objects;
create policy inventory_gdtf_storage_insert on storage.objects for insert to authenticated
with check (bucket_id = 'inventory-gdtf' and private.inventory_user_has_role(array['admin','manager','helper']));
drop policy if exists inventory_gdtf_storage_delete on storage.objects;
create policy inventory_gdtf_storage_delete on storage.objects for delete to authenticated
using (bucket_id = 'inventory-gdtf' and private.inventory_user_has_role(array['admin','manager']));