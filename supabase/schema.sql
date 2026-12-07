-- DEOFF 출고·CS 대시보드 — Supabase 설정
-- Supabase 대시보드 > SQL Editor 에 전체를 붙여넣고 Run 한 번만 누르면 됩니다.
-- 로그인: 아이디/비밀번호. 계정은 Authentication > Users 에서 사장님이 직접 만듭니다.
--   admin@deoff.local  → 아이디 "admin"  : 엑셀 업로드 담당 (1명)
--   그 밖의 계정        → 예) staff@deoff.local (아이디 "staff") : 보기만

-- 1) 업로드 기록: 올릴 때마다 일자·시간, 파일명, 줄 수, 올린 아이디가 남습니다.
create table if not exists public.uploads (
  id uuid primary key default gen_random_uuid(),
  file text not null,
  rows integer not null default 0,
  chunks integer not null default 0,
  sheets jsonb,
  catalog integer default 0,
  complete boolean not null default false,
  purged boolean not null default false,
  uploaded_at timestamptz not null default now(),
  uploaded_by text not null default lower(coalesce(auth.jwt() ->> 'email',''))
);

-- 2) 업로드된 데이터 본문 (800줄씩 나눠 저장)
create table if not exists public.upload_chunks (
  upload_id uuid not null references public.uploads(id) on delete cascade,
  idx integer not null,
  rows jsonb not null,
  primary key (upload_id, idx)
);

-- 3) 지금 모두가 보고 있는 데이터가 어느 업로드인지 (한 줄만 존재)
create table if not exists public.app_state (
  id integer primary key default 1 check (id = 1),
  current_upload uuid references public.uploads(id) on delete set null,
  updated_at timestamptz not null default now()
);

-- 권한: admin 아이디만 업로드, 로그인한 다른 아이디는 보기
create or replace function public.my_role() returns text
language sql stable security definer set search_path = public as $$
  select case
    when auth.uid() is null then null
    when lower(coalesce(auth.jwt() ->> 'email','')) = 'admin@deoff.local' then 'uploader'
    else 'viewer' end
$$;
create or replace function public.is_member() returns boolean
language sql stable as $$ select public.my_role() is not null $$;
create or replace function public.is_uploader() returns boolean
language sql stable as $$ select coalesce(public.my_role() = 'uploader', false) $$;

alter table public.uploads enable row level security;
alter table public.upload_chunks enable row level security;
alter table public.app_state enable row level security;

drop policy if exists uploads_read on public.uploads;
create policy uploads_read on public.uploads for select to authenticated using (public.is_member());
drop policy if exists uploads_write on public.uploads;
create policy uploads_write on public.uploads for all to authenticated using (public.is_uploader()) with check (public.is_uploader());

drop policy if exists chunks_read on public.upload_chunks;
create policy chunks_read on public.upload_chunks for select to authenticated using (public.is_member());
drop policy if exists chunks_write on public.upload_chunks;
create policy chunks_write on public.upload_chunks for all to authenticated using (public.is_uploader()) with check (public.is_uploader());

drop policy if exists state_read on public.app_state;
create policy state_read on public.app_state for select to authenticated using (public.is_member());
drop policy if exists state_write on public.app_state;
create policy state_write on public.app_state for all to authenticated using (public.is_uploader()) with check (public.is_uploader());

-- API 접근 권한 (프로젝트 생성 때 "Grant API access to new tables automatically"를 꺼 두었어도 동작하도록)
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.uploads, public.upload_chunks, public.app_state to authenticated;
grant execute on function public.my_role(), public.is_member(), public.is_uploader() to authenticated;
revoke execute on function public.my_role() from anon;

-- 실시간 반영: 담당자가 올리면 열려 있는 모든 화면이 자동으로 바뀝니다.
do $$ begin
  alter publication supabase_realtime add table public.app_state;
exception when duplicate_object then null; end $$;
do $$ begin
  alter publication supabase_realtime add table public.uploads;
exception when duplicate_object then null; end $$;
