-- Add Algeria to the African Countries Challenge answer bank.
-- This keeps answer validation and point values server-side.
insert into public.accepted_answers (question_id, answer, aliases, points)
select
  '22222222-2222-4222-8222-222222222222'::uuid,
  'Algeria',
  array['People''s Democratic Republic of Algeria', 'Algerian Republic']::text[],
  10
where exists (
  select 1
  from public.questions
  where id = '22222222-2222-4222-8222-222222222222'::uuid
)
and not exists (
  select 1
  from public.accepted_answers
  where question_id = '22222222-2222-4222-8222-222222222222'::uuid
    and lower(regexp_replace(answer, '[^[:alnum:]]+', '', 'g')) = 'algeria'
);
