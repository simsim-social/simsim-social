-- SIMSIM database foundation. Run in Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique not null,
  display_name text,
  avatar_url text,
  bio text default '',
  created_at timestamptz default now()
);

create table if not exists public.videos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  video_url text not null,
  caption text default '',
  status text not null default 'published' check (status in ('draft','published','removed')),
  like_count integer not null default 0,
  comment_count integer not null default 0,
  created_at timestamptz default now()
);

create table if not exists public.likes (
  video_id uuid references public.videos(id) on delete cascade,
  user_id uuid references public.profiles(id) on delete cascade,
  created_at timestamptz default now(),
  primary key(video_id, user_id)
);

create table if not exists public.comments (
  id uuid primary key default gen_random_uuid(),
  video_id uuid references public.videos(id) on delete cascade,
  user_id uuid references public.profiles(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 1000),
  created_at timestamptz default now()
);

create table if not exists public.follows (
  follower_id uuid references public.profiles(id) on delete cascade,
  following_id uuid references public.profiles(id) on delete cascade,
  created_at timestamptz default now(),
  primary key(follower_id, following_id),
  check (follower_id <> following_id)
);

create table if not exists public.video_views (
  id uuid primary key default gen_random_uuid(),
  video_id uuid references public.videos(id) on delete cascade,
  user_id uuid references public.profiles(id) on delete cascade,
  watched_seconds numeric default 0,
  completed boolean default false,
  rewatched boolean default false,
  created_at timestamptz default now()
);

alter table public.profiles enable row level security;
alter table public.videos enable row level security;
alter table public.likes enable row level security;
alter table public.comments enable row level security;
alter table public.follows enable row level security;
alter table public.video_views enable row level security;

create policy "profiles readable" on public.profiles for select using (true);
create policy "profile owner inserts" on public.profiles for insert with check (auth.uid() = id);
create policy "profile owner updates" on public.profiles for update using (auth.uid() = id);

create policy "published videos readable" on public.videos for select using (status = 'published' or auth.uid() = user_id);
create policy "owners create videos" on public.videos for insert with check (auth.uid() = user_id);
create policy "owners update videos" on public.videos for update using (auth.uid() = user_id);

create policy "likes readable" on public.likes for select using (true);
create policy "users manage own likes" on public.likes for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "comments readable" on public.comments for select using (true);
create policy "users write own comments" on public.comments for insert with check (auth.uid() = user_id);
create policy "follows readable" on public.follows for select using (true);
create policy "users manage own follows" on public.follows for all using (auth.uid() = follower_id) with check (auth.uid() = follower_id);
create policy "users insert own views" on public.video_views for insert with check (auth.uid() = user_id);
create policy "users read own views" on public.video_views for select using (auth.uid() = user_id);

-- Create a private bucket named simsim-videos in Storage.
-- Add Storage policies separately before enabling uploads in production.
