-- C9 UZAIR schema. Run in Supabase SQL Editor.
-- Replace ADMIN_EMAIL below with qaiserali.ameer@gmail.com if you change admin.
create extension if not exists pgcrypto;

create table if not exists public.site_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text not null unique
);

create or replace function public.is_c9_admin()
returns boolean language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.site_admins a
    where a.user_id = auth.uid()
  );
$$;

create table if not exists public.courses (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null,
  price_pkr numeric(12,2) not null default 0 check (price_pkr >= 0),
  category text,
  image_url text,
  files_url text,
  published boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.course_requests (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references auth.users(id) on delete cascade,
  course_id uuid not null references public.courses(id) on delete cascade,
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  created_at timestamptz not null default now(),
  unique(student_id, course_id)
);

create table if not exists public.conversations (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null unique references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  sender_id uuid not null references auth.users(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 5000),
  created_at timestamptz not null default now()
);

alter table public.site_admins enable row level security;
alter table public.courses enable row level security;
alter table public.course_requests enable row level security;
alter table public.conversations enable row level security;
alter table public.messages enable row level security;

drop policy if exists "public can read published courses" on public.courses;
create policy "public can read published courses" on public.courses for select using (published or public.is_c9_admin());
drop policy if exists "admin manages courses" on public.courses;
create policy "admin manages courses" on public.courses for all using (public.is_c9_admin()) with check (public.is_c9_admin());

drop policy if exists "student creates own requests" on public.course_requests;
create policy "student creates own requests" on public.course_requests for insert to authenticated with check (student_id = auth.uid());
drop policy if exists "student reads own requests or admin all" on public.course_requests;
create policy "student reads own requests or admin all" on public.course_requests for select to authenticated using (student_id = auth.uid() or public.is_c9_admin());
drop policy if exists "admin updates requests" on public.course_requests;
create policy "admin updates requests" on public.course_requests for update to authenticated using (public.is_c9_admin()) with check (public.is_c9_admin());

drop policy if exists "student or admin reads conversations" on public.conversations;
create policy "student or admin reads conversations" on public.conversations for select to authenticated using (student_id = auth.uid() or public.is_c9_admin());
drop policy if exists "student creates own conversation" on public.conversations;
create policy "student creates own conversation" on public.conversations for insert to authenticated with check (student_id = auth.uid());
drop policy if exists "admin reads messages and student own conversation messages" on public.messages;
create policy "admin reads messages and student own conversation messages" on public.messages for select to authenticated using (
  public.is_c9_admin() or exists(select 1 from public.conversations c where c.id=conversation_id and c.student_id=auth.uid())
);
drop policy if exists "participants send messages" on public.messages;
create policy "participants send messages" on public.messages for insert to authenticated with check (
  sender_id = auth.uid() and (
    public.is_c9_admin() or exists(select 1 from public.conversations c where c.id=conversation_id and c.student_id=auth.uid())
  )
);

-- Add authenticated users to Realtime publication for live messages.
do $$ begin
  alter publication supabase_realtime add table public.messages;
exception when duplicate_object then null;
end $$;

-- After creating the admin account in Authentication > Users, run this
-- statement with the exact Auth user UUID from that user:
-- insert into public.site_admins(user_id,email)
-- values ('PASTE_ADMIN_AUTH_USER_UUID','qaiserali.ameer@gmail.com');
