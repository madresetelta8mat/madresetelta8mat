-- ============================================================
-- Step 19: جدول التسميع الصوتي (Tasmee3)
-- شغّل الملف ده مرة واحدة في Supabase Dashboard > SQL Editor
-- الصوت نفسه بيترفع في باكت student-files الموجود أصلًا (فولدر tasmee3/)
-- ============================================================

create table if not exists public.tasmee3_submissions (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null,
  student_name text,
  class_id uuid,
  title text not null,
  audio_url text not null,
  status text not null default 'pending',
  points_awarded integer default 0,
  reviewed_by text,
  reviewed_at timestamptz,
  created_at timestamptz not null default now()
);

alter table public.tasmee3_submissions enable row level security;

-- الطالب يشوف تسميعاته بس، والخدام يشوفوا الكل
create policy "tasmee3 read own or staff" on public.tasmee3_submissions
  for select to authenticated
  using (auth.uid() = student_id or public.is_staff() or public.is_admin_or_priest());

-- الطالب يضيف تسميع لنفسه بس
create policy "tasmee3 insert own" on public.tasmee3_submissions
  for insert to authenticated
  with check (auth.uid() = student_id);

-- الخدام بس يعدّلوا (اعتماد / إعادة / نقاط)
create policy "tasmee3 staff update" on public.tasmee3_submissions
  for update to authenticated
  using (public.is_staff() or public.is_admin_or_priest());

create index if not exists tasmee3_status_idx on public.tasmee3_submissions (status, created_at desc);
create index if not exists tasmee3_student_idx on public.tasmee3_submissions (student_id, created_at desc);

-- ============================================================
-- لو رفع صوت الطالب اترفض من Storage (نادرًا)، شغّل السطرين دول كمان:
-- create policy "tasmee3 audio upload" on storage.objects
--   for insert to authenticated
--   with check (bucket_id = 'student-files' and (storage.foldername(name))[1] = 'tasmee3');
-- ============================================================
