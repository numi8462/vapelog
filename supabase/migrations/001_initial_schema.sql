-- ============================================================
-- VapeLog 초기 스키마
-- Supabase SQL Editor에서 실행하세요
-- ============================================================

-- profiles (auth.users 확장)
create table profiles (
  id               uuid references auth.users on delete cascade primary key,
  nickname         text not null default '',
  avatar_url       text,
  onboarding_done  boolean default false,
  created_at       timestamptz default now()
);

-- 신규 유저 가입 시 profiles row 자동 생성
create or replace function handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, nickname)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'name', new.raw_user_meta_data->>'full_name', '')
  );
  return new;
end;
$$ language plpgsql security definer;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function handle_new_user();


-- eliquids (공용 액상 DB)
create table eliquids (
  id           uuid primary key default gen_random_uuid(),
  name         text not null,
  brand        text not null,
  flavor_tags  text[] default '{}',
  nicotine_mg  numeric,
  image_url    text,
  created_by   uuid references profiles(id) on delete set null,
  created_at   timestamptz default now()
);


-- reviews
create table reviews (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid references profiles(id) on delete cascade not null,
  eliquid_id   uuid references eliquids(id) on delete cascade not null,
  rating       smallint not null check (rating between 1 and 5),
  content      text,
  image_urls   text[] default '{}',
  created_at   timestamptz default now(),
  updated_at   timestamptz default now(),
  unique (user_id, eliquid_id)
);

-- reviews.updated_at 자동 갱신
create or replace function set_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

create trigger reviews_updated_at
  before update on reviews
  for each row execute function set_updated_at();


-- devices
create table devices (
  id                 uuid primary key default gen_random_uuid(),
  user_id            uuid references profiles(id) on delete cascade not null,
  name               text not null,
  brand              text,
  model              text,
  image_url          text,
  coil_changed_at    date,
  coil_interval_days int default 14,
  notes              text,
  created_at         timestamptz default now()
);


-- review_likes
create table review_likes (
  user_id    uuid references profiles(id) on delete cascade,
  review_id  uuid references reviews(id) on delete cascade,
  primary key (user_id, review_id)
);


-- ============================================================
-- RLS (Row Level Security)
-- ============================================================

alter table profiles     enable row level security;
alter table eliquids     enable row level security;
alter table reviews      enable row level security;
alter table devices      enable row level security;
alter table review_likes enable row level security;

-- profiles
create policy "profiles: 누구나 읽기 가능"
  on profiles for select using (true);

create policy "profiles: 본인만 수정 가능"
  on profiles for update using (auth.uid() = id);

-- eliquids
create policy "eliquids: 누구나 읽기 가능"
  on eliquids for select using (true);

create policy "eliquids: 인증된 유저만 등록 가능"
  on eliquids for insert with check (auth.uid() is not null);

create policy "eliquids: 등록자만 수정 가능"
  on eliquids for update using (auth.uid() = created_by);

create policy "eliquids: 등록자만 삭제 가능"
  on eliquids for delete using (auth.uid() = created_by);

-- reviews
create policy "reviews: 누구나 읽기 가능"
  on reviews for select using (true);

create policy "reviews: 본인만 작성 가능"
  on reviews for insert with check (auth.uid() = user_id);

create policy "reviews: 본인만 수정 가능"
  on reviews for update using (auth.uid() = user_id);

create policy "reviews: 본인만 삭제 가능"
  on reviews for delete using (auth.uid() = user_id);

-- devices
create policy "devices: 본인 기기만 조회 가능"
  on devices for select using (auth.uid() = user_id);

create policy "devices: 본인만 등록 가능"
  on devices for insert with check (auth.uid() = user_id);

create policy "devices: 본인만 수정 가능"
  on devices for update using (auth.uid() = user_id);

create policy "devices: 본인만 삭제 가능"
  on devices for delete using (auth.uid() = user_id);

-- review_likes
create policy "review_likes: 누구나 읽기 가능"
  on review_likes for select using (true);

create policy "review_likes: 본인만 좋아요 가능"
  on review_likes for insert with check (auth.uid() = user_id);

create policy "review_likes: 본인만 좋아요 취소 가능"
  on review_likes for delete using (auth.uid() = user_id);
