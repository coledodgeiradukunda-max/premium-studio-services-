-- À exécuter UNE FOIS dans Supabase > SQL Editor, après supabase.sql.
alter table services add column if not exists image_url text;
create table if not exists categories(id uuid primary key default gen_random_uuid(),name text not null,sort int default 100);
create table if not exists inquiries(id uuid primary key default gen_random_uuid(),created_at timestamptz default now(),name text,service text,event_date text,message text);
alter table categories enable row level security; alter table inquiries enable row level security;
drop policy if exists admin_all on categories; create policy admin_all on categories for all to authenticated using (is_admin()) with check (is_admin());
drop policy if exists pub_read on categories; create policy pub_read on categories for select to anon,authenticated using (true);
drop policy if exists admin_all on inquiries; create policy admin_all on inquiries for all to authenticated using (is_admin()) with check (is_admin());
drop policy if exists pub_ins on inquiries; create policy pub_ins on inquiries for insert to anon,authenticated with check (true);
insert into categories(name,sort) select * from (values ('Mariages',1),('Dot',2),('Deuil et hommages',3),('Événements d’entreprise',4),('Conférences',5),('Photographie',6),('Vidéographie',7),('Événements spéciaux',8)) v where not exists (select 1 from categories);
