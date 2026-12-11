-- À coller dans Supabase > SQL Editor > Run. 1) Remplacez l'email admin ci-dessous.
create table if not exists admins(email text primary key);
insert into admins values ('VOTRE-EMAIL@exemple.com') on conflict do nothing;
create or replace function is_admin() returns boolean language sql stable security definer as $$ select exists(select 1 from admins where email=auth.jwt()->>'email') $$;
create table if not exists events(id uuid primary key default gen_random_uuid(),created_at timestamptz default now(),title text not null,date_text text,starts_at timestamptz,description text,image_url text,youtube_url text,published boolean default true);
create table if not exists items(id uuid primary key default gen_random_uuid(),created_at timestamptz default now(),category text,title text,image_url text,video_url text,published boolean default true);
create table if not exists services(id uuid primary key default gen_random_uuid(),created_at timestamptz default now(),title text not null,description text,sort int default 100,published boolean default true);
create table if not exists testimonials(id uuid primary key default gen_random_uuid(),created_at timestamptz default now(),name text,text text,published boolean default true);
create table if not exists settings(key text primary key,value text);
do $$ declare t text; begin foreach t in array array['events','items','services','testimonials','settings','admins'] loop
 execute format('alter table %I enable row level security',t);
 execute format('drop policy if exists admin_all on %I',t);
 execute format('create policy admin_all on %I for all to authenticated using (is_admin()) with check (is_admin())',t);
 if t<>'admins' then execute format('drop policy if exists pub_read on %I',t); execute format('create policy pub_read on %I for select to anon,authenticated using (%s)',t,case when t='settings' then 'true' else 'published' end); end if;
end loop; end $$;
insert into settings values ('whatsapp','25762896787'),('phone_display','+257 62 89 67 87') on conflict do nothing;
insert into events(title,date_text,starts_at,description,image_url,youtube_url) values ('Levée de deuil de M. Simbare Cassien','Dimanche 20 décembre 2026','2026-12-20T12:00:00+02:00','Messe à 12h00, Chapelle des pères Dominicains, Kinanira IV. Réception à 13h00, La Détente.','assets/faire-part.jpg','https://www.youtube.com/live/e6wCK96zO6Y');
insert into storage.buckets(id,name,public) values ('media','media',true) on conflict do nothing;
drop policy if exists media_admin on storage.objects;
create policy media_admin on storage.objects for all to authenticated using (bucket_id='media' and is_admin()) with check (bucket_id='media' and is_admin());
