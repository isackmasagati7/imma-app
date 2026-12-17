-- IMMA V15 foundational schema. Run in Supabase SQL Editor while logged in as project owner.
-- Safe to re-run. Existing public.profiles table from V13/V14 is preserved.
create extension if not exists pgcrypto;

create or replace function public.imma_touch_updated_at() returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end; $$;

create table if not exists public.imma_chats (
 id uuid primary key default gen_random_uuid(), title text, chat_type text not null default 'direct' check (chat_type in ('direct','group','community')),
 created_by uuid not null references auth.users(id) on delete cascade, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.imma_chat_members (
 chat_id uuid not null references public.imma_chats(id) on delete cascade, user_id uuid not null references auth.users(id) on delete cascade,
 member_role text not null default 'member' check (member_role in ('owner','admin','member')), joined_at timestamptz not null default now(), muted boolean not null default false,
 primary key(chat_id,user_id)
);
create table if not exists public.imma_messages (
 id uuid primary key default gen_random_uuid(), chat_id uuid not null references public.imma_chats(id) on delete cascade,
 sender_id uuid not null references auth.users(id) on delete cascade, body text, message_type text not null default 'text' check (message_type in ('text','image','video','audio','file','system')),
 media_path text, reply_to uuid references public.imma_messages(id) on delete set null, edited_at timestamptz, deleted_at timestamptz,
 created_at timestamptz not null default now(), constraint imma_message_content check (body is not null or media_path is not null)
);
create table if not exists public.imma_posts (
 id uuid primary key default gen_random_uuid(), author_id uuid not null references auth.users(id) on delete cascade,
 post_type text not null default 'update' check (post_type in ('update','story')), body text, media_path text,
 audience text not null default 'followers' check (audience in ('everyone','followers','contacts','only_me')),
 expires_at timestamptz, created_at timestamptz not null default now()
);
create table if not exists public.imma_post_reactions (
 post_id uuid not null references public.imma_posts(id) on delete cascade, user_id uuid not null references auth.users(id) on delete cascade,
 reaction text not null default 'like', created_at timestamptz not null default now(), primary key(post_id,user_id)
);
create table if not exists public.imma_post_comments (
 id uuid primary key default gen_random_uuid(), post_id uuid not null references public.imma_posts(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade, body text not null check(length(trim(body))>0), created_at timestamptz not null default now()
);
create table if not exists public.imma_follows (
 follower_id uuid not null references auth.users(id) on delete cascade, followed_id uuid not null references auth.users(id) on delete cascade,
 created_at timestamptz not null default now(), primary key(follower_id,followed_id), check(follower_id <> followed_id)
);
create table if not exists public.imma_notifications (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 actor_id uuid references auth.users(id) on delete set null, kind text not null, payload jsonb not null default '{}'::jsonb,
 read_at timestamptz, created_at timestamptz not null default now()
);
create table if not exists public.imma_user_settings (
 user_id uuid primary key references auth.users(id) on delete cascade, settings jsonb not null default '{}'::jsonb,
 updated_at timestamptz not null default now()
);
create table if not exists public.imma_products (
 id uuid primary key default gen_random_uuid(), seller_id uuid not null references auth.users(id) on delete cascade,
 title text not null, description text, price numeric(14,2) not null check(price>=0), currency text not null default 'TZS', image_path text,
 active boolean not null default true, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.imma_orders (
 id uuid primary key default gen_random_uuid(), buyer_id uuid not null references auth.users(id) on delete cascade,
 seller_id uuid not null references auth.users(id) on delete cascade, status text not null default 'pending' check(status in ('pending','accepted','fulfilled','cancelled')),
 total numeric(14,2) not null check(total>=0), currency text not null default 'TZS', created_at timestamptz not null default now()
);
create table if not exists public.imma_order_items (
 id uuid primary key default gen_random_uuid(), order_id uuid not null references public.imma_orders(id) on delete cascade,
 product_id uuid references public.imma_products(id) on delete set null, title_snapshot text not null, quantity integer not null check(quantity>0), unit_price numeric(14,2) not null check(unit_price>=0)
);
create table if not exists public.imma_calls (
 id uuid primary key default gen_random_uuid(), chat_id uuid references public.imma_chats(id) on delete set null,
 caller_id uuid not null references auth.users(id) on delete cascade, call_type text not null check(call_type in ('voice','video')),
 provider_room text, status text not null default 'created' check(status in ('created','ringing','active','ended','missed','failed')),
 started_at timestamptz not null default now(), ended_at timestamptz
);
create table if not exists public.imma_call_participants (
 call_id uuid not null references public.imma_calls(id) on delete cascade, user_id uuid not null references auth.users(id) on delete cascade,
 joined_at timestamptz, left_at timestamptz, primary key(call_id,user_id)
);

create index if not exists imma_messages_chat_created_idx on public.imma_messages(chat_id,created_at desc);
create index if not exists imma_posts_author_created_idx on public.imma_posts(author_id,created_at desc);
create index if not exists imma_posts_expiry_idx on public.imma_posts(expires_at);
create index if not exists imma_notifications_user_created_idx on public.imma_notifications(user_id,created_at desc);
create index if not exists imma_products_active_created_idx on public.imma_products(active,created_at desc);
create index if not exists imma_orders_buyer_created_idx on public.imma_orders(buyer_id,created_at desc);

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

-- Enable RLS and recreate only policies owned by this V15 script.
do $$ declare t text; begin
 foreach t in array array['imma_chats','imma_chat_members','imma_messages','imma_posts','imma_post_reactions','imma_post_comments','imma_follows','imma_notifications','imma_user_settings','imma_products','imma_orders','imma_order_items','imma_calls','imma_call_participants'] loop
 execute format('alter table public.%I enable row level security',t);
 end loop;
end $$;

-- Chats and membership
 drop policy if exists imma_chats_read_member on public.imma_chats;
 create policy imma_chats_read_member on public.imma_chats for select to authenticated using(public.imma_is_chat_member(id));
 drop policy if exists imma_chats_create_self on public.imma_chats;
 create policy imma_chats_create_self on public.imma_chats for insert to authenticated with check(created_by=auth.uid());
 drop policy if exists imma_chats_update_admin on public.imma_chats;
 create policy imma_chats_update_admin on public.imma_chats for update to authenticated using(public.imma_is_chat_admin(id)) with check(public.imma_is_chat_admin(id));
 drop policy if exists imma_members_read_chat on public.imma_chat_members;
 create policy imma_members_read_chat on public.imma_chat_members for select to authenticated using(public.imma_is_chat_member(chat_id));
 drop policy if exists imma_members_insert_owner on public.imma_chat_members;
 create policy imma_members_insert_owner on public.imma_chat_members for insert to authenticated with check((user_id=auth.uid() and exists(select 1 from public.imma_chats c where c.id=chat_id and c.created_by=auth.uid())) or public.imma_is_chat_admin(chat_id));
 drop policy if exists imma_members_delete_self_or_admin on public.imma_chat_members;
 create policy imma_members_delete_self_or_admin on public.imma_chat_members for delete to authenticated using(user_id=auth.uid() or public.imma_is_chat_admin(chat_id));
-- Messages
 drop policy if exists imma_messages_read_member on public.imma_messages;
 create policy imma_messages_read_member on public.imma_messages for select to authenticated using(public.imma_is_chat_member(chat_id));
 drop policy if exists imma_messages_send_member on public.imma_messages;
 create policy imma_messages_send_member on public.imma_messages for insert to authenticated with check(sender_id=auth.uid() and public.imma_is_chat_member(chat_id));
 drop policy if exists imma_messages_edit_own on public.imma_messages;
 create policy imma_messages_edit_own on public.imma_messages for update to authenticated using(sender_id=auth.uid()) with check(sender_id=auth.uid());
-- Posts and social data
 drop policy if exists imma_posts_read_visible on public.imma_posts;
 create policy imma_posts_read_visible on public.imma_posts for select to authenticated using(author_id=auth.uid() or audience='everyone' or (audience='followers' and exists(select 1 from public.imma_follows f where f.follower_id=auth.uid() and f.followed_id=author_id)));
 drop policy if exists imma_posts_insert_self on public.imma_posts;
 create policy imma_posts_insert_self on public.imma_posts for insert to authenticated with check(author_id=auth.uid());
 drop policy if exists imma_posts_update_self on public.imma_posts;
 create policy imma_posts_update_self on public.imma_posts for update to authenticated using(author_id=auth.uid()) with check(author_id=auth.uid());
 drop policy if exists imma_posts_delete_self on public.imma_posts;
 create policy imma_posts_delete_self on public.imma_posts for delete to authenticated using(author_id=auth.uid());
 drop policy if exists imma_reactions_read on public.imma_post_reactions;
 create policy imma_reactions_read on public.imma_post_reactions for select to authenticated using(true);
 drop policy if exists imma_reactions_write_self on public.imma_post_reactions;
 create policy imma_reactions_write_self on public.imma_post_reactions for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
 drop policy if exists imma_comments_read on public.imma_post_comments;
 create policy imma_comments_read on public.imma_post_comments for select to authenticated using(true);
 drop policy if exists imma_comments_write_self on public.imma_post_comments;
 create policy imma_comments_write_self on public.imma_post_comments for insert to authenticated with check(user_id=auth.uid());
 drop policy if exists imma_comments_delete_self on public.imma_post_comments;
 create policy imma_comments_delete_self on public.imma_post_comments for delete to authenticated using(user_id=auth.uid());
 drop policy if exists imma_follows_read on public.imma_follows;
 create policy imma_follows_read on public.imma_follows for select to authenticated using(true);
 drop policy if exists imma_follows_write_self on public.imma_follows;
 create policy imma_follows_write_self on public.imma_follows for all to authenticated using(follower_id=auth.uid()) with check(follower_id=auth.uid());
-- Private user data
 drop policy if exists imma_notifications_owner on public.imma_notifications;
 create policy imma_notifications_owner on public.imma_notifications for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
 drop policy if exists imma_settings_owner on public.imma_user_settings;
 create policy imma_settings_owner on public.imma_user_settings for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
-- Marketplace: public active catalogue, seller-owned writes; orders private to buyer/seller
 drop policy if exists imma_products_read_active on public.imma_products;
 create policy imma_products_read_active on public.imma_products for select to authenticated using(active or seller_id=auth.uid());
 drop policy if exists imma_products_write_seller on public.imma_products;
 create policy imma_products_write_seller on public.imma_products for all to authenticated using(seller_id=auth.uid()) with check(seller_id=auth.uid());
 drop policy if exists imma_orders_read_parties on public.imma_orders;
 create policy imma_orders_read_parties on public.imma_orders for select to authenticated using(buyer_id=auth.uid() or seller_id=auth.uid());
 drop policy if exists imma_orders_create_buyer on public.imma_orders;
 create policy imma_orders_create_buyer on public.imma_orders for insert to authenticated with check(buyer_id=auth.uid());
 -- No client-side UPDATE policy for orders: order status and totals must be changed by a trusted server workflow.
 drop policy if exists imma_order_items_read_party on public.imma_order_items;
 create policy imma_order_items_read_party on public.imma_order_items for select to authenticated using(exists(select 1 from public.imma_orders o where o.id=order_id and (o.buyer_id=auth.uid() or o.seller_id=auth.uid())));
 drop policy if exists imma_order_items_insert_buyer on public.imma_order_items;
 create policy imma_order_items_insert_buyer on public.imma_order_items for insert to authenticated with check(exists(select 1 from public.imma_orders o where o.id=order_id and o.buyer_id=auth.uid()));
-- Calls are visible only to their participants / members of their chat
 drop policy if exists imma_calls_read_participant on public.imma_calls;
 create policy imma_calls_read_participant on public.imma_calls for select to authenticated using(caller_id=auth.uid() or (chat_id is not null and public.imma_is_chat_member(chat_id)));
 drop policy if exists imma_calls_create_self on public.imma_calls;
 create policy imma_calls_create_self on public.imma_calls for insert to authenticated with check(caller_id=auth.uid());
 drop policy if exists imma_calls_update_caller on public.imma_calls;
 create policy imma_calls_update_caller on public.imma_calls for update to authenticated using(caller_id=auth.uid()) with check(caller_id=auth.uid());
 drop policy if exists imma_call_participants_read on public.imma_call_participants;
 create policy imma_call_participants_read on public.imma_call_participants for select to authenticated using(user_id=auth.uid() or exists(select 1 from public.imma_calls c where c.id=call_id and (c.caller_id=auth.uid() or (c.chat_id is not null and public.imma_is_chat_member(c.chat_id)))));
 drop policy if exists imma_call_participants_self_join on public.imma_call_participants;
 create policy imma_call_participants_self_join on public.imma_call_participants for insert to authenticated with check(user_id=auth.uid() and exists(select 1 from public.imma_calls c where c.id=call_id and (c.caller_id=auth.uid() or (c.chat_id is not null and public.imma_is_chat_member(c.chat_id)))));

-- Minimal authenticated user directory for starting chats (does not expose email).
create or replace function public.imma_search_users(search_term text)
returns table(id uuid, username text, display_name text)
language sql stable security definer set search_path=public as $$
  select p.id, p.username, p.display_name
  from public.profiles p
  where auth.uid() is not null
    and length(trim(coalesce(search_term,''))) >= 2
    and (lower(coalesce(p.username,'')) like '%' || lower(trim(search_term)) || '%'
      or lower(coalesce(p.display_name,'')) like '%' || lower(trim(search_term)) || '%')
  order by p.display_name nulls last limit 15;
$$;
revoke all on function public.imma_search_users(text) from public;
grant execute on function public.imma_search_users(text) to authenticated;


-- Realtime publication (ignore duplicate membership if already enabled).
do $$ begin
 

alter publication supabase_realtime add table public.imma_messages;
exception when duplicate_object then null; when undefined_object then null; end $$;
