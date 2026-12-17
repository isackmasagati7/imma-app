-- Upgrade script for an existing IMMA V15 Supabase project. Applies V16 migration then V17 migration.
-- IMMA V16 migration: align existing V15/manual Chat schema + persistent Status.
-- Safe migration: preserves existing rows and does not drop user tables.
create extension if not exists pgcrypto;

-- 1) Align Chat columns with the current IMMA client while preserving older names.
alter table public.imma_chats add column if not exists title text;
alter table public.imma_chats add column if not exists chat_type text not null default 'direct';
alter table public.imma_chats add column if not exists created_by uuid references auth.users(id) on delete set null;
alter table public.imma_chats add column if not exists updated_at timestamptz not null default now();

alter table public.imma_chat_members add column if not exists member_role text not null default 'member';
do $$ begin
  if exists (select 1 from information_schema.columns where table_schema='public' and table_name='imma_chat_members' and column_name='role') then
    execute 'update public.imma_chat_members set member_role = case when role in (''admin'',''owner'') then role else ''member'' end where member_role is null or member_role = ''member''';
  end if;
end $$;

alter table public.imma_messages add column if not exists body text;
alter table public.imma_messages add column if not exists message_type text not null default 'text';
alter table public.imma_messages add column if not exists media_path text;
alter table public.imma_messages add column if not exists reply_to uuid;
alter table public.imma_messages add column if not exists edited_at timestamptz;
alter table public.imma_messages add column if not exists deleted_at timestamptz;
alter table public.imma_messages add column if not exists created_at timestamptz not null default now();
do $$ begin
  if exists (select 1 from information_schema.columns where table_schema='public' and table_name='imma_messages' and column_name='content') then
    execute 'update public.imma_messages set body = content where body is null';
  end if;
end $$;

-- Ensure the client-facing message fields are indexed and usable.
create index if not exists imma_chat_members_user_idx on public.imma_chat_members(user_id);
create index if not exists imma_messages_chat_created_idx on public.imma_messages(chat_id, created_at);

-- 2) Persistent Status records. Create the social table if the earlier full V15 schema was not run.
create table if not exists public.imma_posts (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references auth.users(id) on delete cascade,
  post_type text not null default 'update',
  body text,
  media_path text,
  audience text not null default 'followers',
  expires_at timestamptz,
  created_at timestamptz not null default now()
);
alter table public.imma_posts add column if not exists status_type text not null default 'text';
alter table public.imma_posts add column if not exists audio_path text;
alter table public.imma_posts add column if not exists updated_at timestamptz not null default now();

alter table public.imma_posts drop constraint if exists imma_posts_post_type_check;
alter table public.imma_posts add constraint imma_posts_post_type_check check (post_type in ('update','story','status'));
alter table public.imma_posts drop constraint if exists imma_posts_audience_check;
alter table public.imma_posts add constraint imma_posts_audience_check check (audience in ('everyone','followers','contacts','only_me'));
alter table public.imma_posts drop constraint if exists imma_posts_status_type_check;
alter table public.imma_posts add constraint imma_posts_status_type_check check (status_type in ('text','audio','media-audio','record'));
create table if not exists public.imma_follows (
  follower_id uuid not null references auth.users(id) on delete cascade,
  followed_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key(follower_id,followed_id),
  check(follower_id <> followed_id)
);
alter table public.imma_follows enable row level security;
drop policy if exists imma_follows_read_v16 on public.imma_follows;
create policy imma_follows_read_v16 on public.imma_follows for select to authenticated using(true);
drop policy if exists imma_follows_insert_self_v16 on public.imma_follows;
create policy imma_follows_insert_self_v16 on public.imma_follows for insert to authenticated with check(follower_id=(select auth.uid()));

create index if not exists imma_posts_author_created_idx on public.imma_posts(author_id,created_at desc);
create index if not exists imma_posts_expiry_idx on public.imma_posts(expires_at);

alter table public.imma_posts enable row level security;
drop policy if exists imma_posts_read_visible on public.imma_posts;
create policy imma_posts_read_visible on public.imma_posts for select to authenticated
using (
  author_id = (select auth.uid())
  or (audience = 'everyone' and (expires_at is null or expires_at > now()))
  or (audience = 'followers' and (expires_at is null or expires_at > now()) and exists (
    select 1 from public.imma_follows f where f.follower_id=(select auth.uid()) and f.followed_id=author_id
  ))
);
drop policy if exists imma_posts_insert_self on public.imma_posts;
create policy imma_posts_insert_self on public.imma_posts for insert to authenticated with check(author_id=(select auth.uid()));
drop policy if exists imma_posts_update_self on public.imma_posts;
create policy imma_posts_update_self on public.imma_posts for update to authenticated using(author_id=(select auth.uid())) with check(author_id=(select auth.uid()));
drop policy if exists imma_posts_delete_self on public.imma_posts;
create policy imma_posts_delete_self on public.imma_posts for delete to authenticated using(author_id=(select auth.uid()));

-- 3) Private storage bucket. Each account may upload only into its own UUID folder.
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values ('imma-status-media','imma-status-media',false,1073741824,
  array['image/jpeg','image/png','image/webp','image/gif','video/mp4','video/webm','audio/mpeg','audio/mp4','audio/webm','audio/ogg','audio/wav'])
on conflict (id) do update set public=false, file_size_limit=1073741824;

drop policy if exists imma_status_media_upload_own on storage.objects;
create policy imma_status_media_upload_own on storage.objects for insert to authenticated
with check (bucket_id='imma-status-media' and (storage.foldername(name))[1]=(select auth.uid())::text);
drop policy if exists imma_status_media_read_visible on storage.objects;
create policy imma_status_media_read_visible on storage.objects for select to authenticated
using (
  bucket_id='imma-status-media' and exists (
    select 1 from public.imma_posts p
    where p.post_type='status'
      and (p.media_path=storage.objects.name or p.audio_path=storage.objects.name)
  )
);
drop policy if exists imma_status_media_delete_own on storage.objects;
create policy imma_status_media_delete_own on storage.objects for delete to authenticated
using (bucket_id='imma-status-media' and (storage.foldername(name))[1]=(select auth.uid())::text);

-- 4) Keep the app's existing chat RLS helpers/policies, adding compatible policies for the manual schema.
-- The helper functions are SECURITY DEFINER to avoid recursive RLS membership checks.
create or replace function public.imma_is_chat_member(target_chat uuid) returns boolean
language sql stable security definer set search_path=public as $$
  select exists(select 1 from public.imma_chat_members m where m.chat_id=target_chat and m.user_id=auth.uid());
$$;
create or replace function public.imma_is_chat_admin(target_chat uuid) returns boolean
language sql stable security definer set search_path=public as $$
  select exists(select 1 from public.imma_chat_members m where m.chat_id=target_chat and m.user_id=auth.uid() and m.member_role in ('owner','admin'));
$$;
revoke all on function public.imma_is_chat_member(uuid) from public;
revoke all on function public.imma_is_chat_admin(uuid) from public;
grant execute on function public.imma_is_chat_member(uuid) to authenticated;
grant execute on function public.imma_is_chat_admin(uuid) to authenticated;

alter table public.imma_chats enable row level security;
alter table public.imma_chat_members enable row level security;
alter table public.imma_messages enable row level security;
drop policy if exists imma_chats_select_members on public.imma_chats;
drop policy if exists imma_chats_select_member_v16 on public.imma_chats;
create policy imma_chats_select_member_v16 on public.imma_chats for select to authenticated using(public.imma_is_chat_member(id));
drop policy if exists imma_chats_insert_authenticated on public.imma_chats;
drop policy if exists imma_chats_insert_self_v16 on public.imma_chats;
create policy imma_chats_insert_self_v16 on public.imma_chats for insert to authenticated with check(created_by=(select auth.uid()));
drop policy if exists imma_members_select_chat_members on public.imma_chat_members;
drop policy if exists imma_members_select_member_v16 on public.imma_chat_members;
create policy imma_members_select_member_v16 on public.imma_chat_members for select to authenticated using(public.imma_is_chat_member(chat_id));
drop policy if exists imma_members_insert_chat_members on public.imma_chat_members;
drop policy if exists imma_members_insert_admin_v16 on public.imma_chat_members;
create policy imma_members_insert_admin_v16 on public.imma_chat_members for insert to authenticated
with check ((user_id=(select auth.uid()) and exists(select 1 from public.imma_chats c where c.id=chat_id and c.created_by=(select auth.uid()))) or public.imma_is_chat_admin(chat_id));
drop policy if exists imma_messages_select_chat_members on public.imma_messages;
drop policy if exists imma_messages_select_member_v16 on public.imma_messages;
create policy imma_messages_select_member_v16 on public.imma_messages for select to authenticated using(public.imma_is_chat_member(chat_id));
drop policy if exists imma_messages_insert_chat_members on public.imma_messages;
drop policy if exists imma_messages_insert_member_v16 on public.imma_messages;
create policy imma_messages_insert_member_v16 on public.imma_messages for insert to authenticated
with check(sender_id=(select auth.uid()) and public.imma_is_chat_member(chat_id));
drop policy if exists imma_messages_update_own on public.imma_messages;
drop policy if exists imma_messages_update_own_v16 on public.imma_messages;
create policy imma_messages_update_own_v16 on public.imma_messages for update to authenticated using(sender_id=(select auth.uid())) with check(sender_id=(select auth.uid()));

grant select, insert on public.imma_chats to authenticated;
grant select, insert on public.imma_chat_members to authenticated;
grant select, insert, update on public.imma_messages to authenticated;
grant select, insert, update, delete on public.imma_posts to authenticated;

-- Realtime updates for chat messages and Status feed (safe if already published).
do $$ begin
  alter publication supabase_realtime add table public.imma_messages;
exception when duplicate_object then null; when undefined_object then null; end $$;
do $$ begin
  alter publication supabase_realtime add table public.imma_posts;
exception when duplicate_object then null; when undefined_object then null; end $$;


-- IMMA V17 migration. Apply AFTER IMMA_V16_SCHEMA.sql. Safe to re-run; no destructive drops.
create extension if not exists pgcrypto;

-- User contacts and blocks (private to the account owner).
create table if not exists public.imma_contacts (
 user_id uuid not null references auth.users(id) on delete cascade,
 contact_id uuid not null references auth.users(id) on delete cascade,
 alias text, created_at timestamptz not null default now(),
 primary key(user_id,contact_id), check(user_id <> contact_id)
);
create table if not exists public.imma_user_blocks (
 user_id uuid not null references auth.users(id) on delete cascade,
 blocked_id uuid not null references auth.users(id) on delete cascade,
 reason text, created_at timestamptz not null default now(),
 primary key(user_id,blocked_id), check(user_id <> blocked_id)
);
alter table public.imma_contacts enable row level security;
alter table public.imma_user_blocks enable row level security;
drop policy if exists imma_contacts_owner_v17 on public.imma_contacts;
create policy imma_contacts_owner_v17 on public.imma_contacts for all to authenticated using(user_id=(select auth.uid())) with check(user_id=(select auth.uid()));
drop policy if exists imma_blocks_owner_v17 on public.imma_user_blocks;
create policy imma_blocks_owner_v17 on public.imma_user_blocks for all to authenticated using(user_id=(select auth.uid())) with check(user_id=(select auth.uid()));
grant select,insert,update,delete on public.imma_contacts,public.imma_user_blocks to authenticated;
create index if not exists imma_contacts_contact_idx on public.imma_contacts(contact_id);

-- WebRTC signalling envelopes. SDP/ICE is transient connection metadata, not chat content.
alter table public.imma_calls add column if not exists callee_id uuid references auth.users(id) on delete set null;
drop policy if exists imma_calls_read_participant on public.imma_calls;
drop policy if exists imma_calls_read_v17 on public.imma_calls;
create policy imma_calls_read_v17 on public.imma_calls for select to authenticated using(caller_id=(select auth.uid()) or callee_id=(select auth.uid()) or (chat_id is not null and public.imma_is_chat_member(chat_id)));
drop policy if exists imma_call_participants_self_join on public.imma_call_participants;
drop policy if exists imma_call_participants_self_join_v17 on public.imma_call_participants;
create policy imma_call_participants_self_join_v17 on public.imma_call_participants for insert to authenticated with check(user_id=(select auth.uid()) and exists(select 1 from public.imma_calls c where c.id=call_id and (c.caller_id=(select auth.uid()) or c.callee_id=(select auth.uid()) or (c.chat_id is not null and public.imma_is_chat_member(c.chat_id)))));
create table if not exists public.imma_call_signals (
 id uuid primary key default gen_random_uuid(),
 call_id uuid not null references public.imma_calls(id) on delete cascade,
 from_user_id uuid not null references auth.users(id) on delete cascade,
 to_user_id uuid not null references auth.users(id) on delete cascade,
 signal_type text not null check(signal_type in ('offer','answer','ice','hangup','reject')),
 payload jsonb not null default '{}'::jsonb,
 created_at timestamptz not null default now(),
 check(from_user_id <> to_user_id)
);
alter table public.imma_call_signals enable row level security;
drop policy if exists imma_call_signals_read_v17 on public.imma_call_signals;
create policy imma_call_signals_read_v17 on public.imma_call_signals for select to authenticated using((select auth.uid()) in (from_user_id,to_user_id) and exists(select 1 from public.imma_calls c where c.id=call_id and ((c.caller_id=(select auth.uid()) and (c.callee_id=from_user_id or c.callee_id=to_user_id)) or (c.callee_id=(select auth.uid()) and (c.caller_id=from_user_id or c.caller_id=to_user_id)) or (c.chat_id is not null and public.imma_is_chat_member(c.chat_id)))));
drop policy if exists imma_call_signals_insert_v17 on public.imma_call_signals;
create policy imma_call_signals_insert_v17 on public.imma_call_signals for insert to authenticated with check(from_user_id=(select auth.uid()) and to_user_id <> (select auth.uid()) and exists(select 1 from public.imma_calls c where c.id=call_id and (c.caller_id=(select auth.uid()) or c.callee_id=(select auth.uid()) or exists(select 1 from public.imma_call_participants p where p.call_id=c.id and p.user_id=(select auth.uid())) or (c.chat_id is not null and public.imma_is_chat_member(c.chat_id)))));
grant select,insert on public.imma_call_signals to authenticated;
create index if not exists imma_call_signals_call_created_idx on public.imma_call_signals(call_id,created_at);

-- Notifications remain private. Inserts for another user must be done by a trusted server/Edge Function.
alter table public.imma_notifications add column if not exists category text not null default 'general';
alter table public.imma_notifications add column if not exists expires_at timestamptz;
create index if not exists imma_notifications_unread_idx on public.imma_notifications(user_id,created_at desc) where read_at is null;

-- User settings stay owner-only. Ensure updated_at is maintained.
create or replace function public.imma_v17_touch_settings() returns trigger language plpgsql as $$
begin new.updated_at=now(); return new; end; $$;
drop trigger if exists imma_user_settings_touch_v17 on public.imma_user_settings;
create trigger imma_user_settings_touch_v17 before update on public.imma_user_settings for each row execute function public.imma_v17_touch_settings();

-- Realtime for call signalling and notifications (safe when publication/table already added).
do $$ begin alter publication supabase_realtime add table public.imma_call_signals; exception when duplicate_object then null; when undefined_object then null; end $$;
do $$ begin alter publication supabase_realtime add table public.imma_notifications; exception when duplicate_object then null; when undefined_object then null; end $$;

-- Explicitly keep product/order/payment objects untouched; this release does not expose those modules.
