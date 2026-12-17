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
