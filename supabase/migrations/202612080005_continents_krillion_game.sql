-- Convert the existing African Countries Challenge into a six-question
-- Continents Challenge. Each question is a separate 30-second, one-answer round.
alter table public.questions add column if not exists sort_order integer;
update public.questions
set sort_order = 1
where id = '22222222-2222-4222-8222-222222222222'::uuid;

update public.quizzes
set title = 'Continents Challenge',
    description = 'Name one country from each of six continents. You get 30 seconds per question; rarer answers earn more points.'
where id = '11111111-1111-4111-8111-111111111111'::uuid;

insert into public.questions (id, quiz_id, question_text, time_limit, sort_order)
values
('33333333-3333-4333-8333-333333333333', '11111111-1111-4111-8111-111111111111', 'Name a country in Asia.', 30, 2),
('44444444-4444-4444-8444-444444444444', '11111111-1111-4111-8111-111111111111', 'Name a country in Europe.', 30, 3),
('55555555-5555-4555-8555-555555555555', '11111111-1111-4111-8111-111111111111', 'Name a country in North America.', 30, 4),
('66666666-6666-4666-8666-666666666666', '11111111-1111-4111-8111-111111111111', 'Name a country in South America.', 30, 5),
('77777777-7777-4777-8777-777777777777', '11111111-1111-4111-8111-111111111111', 'Name a country in Oceania.', 30, 6)
on conflict (id) do update
set question_text = excluded.question_text,
    time_limit = excluded.time_limit,
    sort_order = excluded.sort_order;

-- Existing African answer bank is retained. Add complete country lists for
-- the five new continent rounds. Points are initial rarity tiers.
with country_answers(question_id, answer, aliases, points) as (
  values
  -- Asia
  ('33333333-3333-4333-8333-333333333333'::uuid,'Afghanistan',array['Islamic Republic of Afghanistan']::text[],25),
  ('33333333-3333-4333-8333-333333333333','Armenia',array['Republic of Armenia']::text[],50),
  ('33333333-3333-4333-8333-333333333333','Azerbaijan',array['Republic of Azerbaijan']::text[],50),
  ('33333333-3333-4333-8333-333333333333','Bahrain',array['Kingdom of Bahrain']::text[],75),
  ('33333333-3333-4333-8333-333333333333','Bangladesh',array['People''s Republic of Bangladesh']::text[],15),
  ('33333333-3333-4333-8333-333333333333','Bhutan',array['Kingdom of Bhutan']::text[],75),
  ('33333333-3333-4333-8333-333333333333','Brunei',array['Brunei Darussalam']::text[],75),
  ('33333333-3333-4333-8333-333333333333','Cambodia',array['Kingdom of Cambodia']::text[],25),
  ('33333333-3333-4333-8333-333333333333','China',array['People''s Republic of China','PRC']::text[],10),
  ('33333333-3333-4333-8333-333333333333','Cyprus',array['Republic of Cyprus']::text[],50),
  ('33333333-3333-4333-8333-333333333333','Georgia',array['Country of Georgia']::text[],25),
  ('33333333-3333-4333-8333-333333333333','India',array['Republic of India']::text[],10),
  ('33333333-3333-4333-8333-333333333333','Indonesia',array['Republic of Indonesia']::text[],10),
  ('33333333-3333-4333-8333-333333333333','Iran',array['Islamic Republic of Iran','Persia']::text[],10),
  ('33333333-3333-4333-8333-333333333333','Iraq',array['Republic of Iraq']::text[],15),
  ('33333333-3333-4333-8333-333333333333','Israel',array['State of Israel']::text[],10),
  ('33333333-3333-4333-8333-333333333333','Japan',array['State of Japan']::text[],10),
  ('33333333-3333-4333-8333-333333333333','Jordan',array['Hashemite Kingdom of Jordan']::text[],25),
  ('33333333-3333-4333-8333-333333333333','Kazakhstan',array['Republic of Kazakhstan']::text[],15),
  ('33333333-3333-4333-8333-333333333333','Kuwait',array['State of Kuwait']::text[],25),
  ('33333333-3333-4333-8333-333333333333','Kyrgyzstan',array['Kyrgyz Republic']::text[],50),
  ('33333333-3333-4333-8333-333333333333','Laos',array['Lao People''s Democratic Republic','Lao PDR']::text[],50),
  ('33333333-3333-4333-8333-333333333333','Lebanon',array['Lebanese Republic']::text[],25),
  ('33333333-3333-4333-8333-333333333333','Malaysia',array['Federation of Malaysia']::text[],10),
  ('33333333-3333-4333-8333-333333333333','Maldives',array['Republic of Maldives']::text[],50),
  ('33333333-3333-4333-8333-333333333333','Mongolia',array['Mongolian People''s Republic']::text[],25),
  ('33333333-3333-4333-8333-333333333333','Myanmar',array['Burma','Republic of the Union of Myanmar']::text[],25),
  ('33333333-3333-4333-8333-333333333333','Nepal',array['Federal Democratic Republic of Nepal']::text[],15),
  ('33333333-3333-4333-8333-333333333333','North Korea',array['Democratic People''s Republic of Korea','DPRK']::text[],25),
  ('33333333-3333-4333-8333-333333333333','Oman',array['Sultanate of Oman']::text[],25),
  ('33333333-3333-4333-8333-333333333333','Pakistan',array['Islamic Republic of Pakistan']::text[],10),
  ('33333333-3333-4333-8333-333333333333','Palestine',array['State of Palestine']::text[],25),
  ('33333333-3333-4333-8333-333333333333','Philippines',array['Republic of the Philippines']::text[],10),
  ('33333333-3333-4333-8333-333333333333','Qatar',array['State of Qatar']::text[],25),
  ('33333333-3333-4333-8333-333333333333','Saudi Arabia',array['Kingdom of Saudi Arabia']::text[],10),
  ('33333333-3333-4333-8333-333333333333','Singapore',array['Republic of Singapore']::text[],10),
  ('33333333-3333-4333-8333-333333333333','South Korea',array['Republic of Korea','Korea']::text[],10),
  ('33333333-3333-4333-8333-333333333333','Sri Lanka',array['Democratic Socialist Republic of Sri Lanka','Ceylon']::text[],15),
  ('33333333-3333-4333-8333-333333333333','Syria',array['Syrian Arab Republic']::text[],15),
  ('33333333-3333-4333-8333-333333333333','Tajikistan',array['Republic of Tajikistan']::text[],50),
  ('33333333-3333-4333-8333-333333333333','Thailand',array['Kingdom of Thailand','Siam']::text[],10),
  ('33333333-3333-4333-8333-333333333333','Timor-Leste',array['East Timor','Democratic Republic of Timor-Leste']::text[],75),
  ('33333333-3333-4333-8333-333333333333','Turkey',array['Türkiye','Republic of Türkiye','Republic of Turkey']::text[],10),
  ('33333333-3333-4333-8333-333333333333','Turkmenistan',array['Republic of Turkmenistan']::text[],50),
  ('33333333-3333-4333-8333-333333333333','United Arab Emirates',array['UAE','Emirates']::text[],10),
  ('33333333-3333-4333-8333-333333333333','Uzbekistan',array['Republic of Uzbekistan']::text[],25),
  ('33333333-3333-4333-8333-333333333333','Vietnam',array['Viet Nam','Socialist Republic of Vietnam']::text[],10),
  ('33333333-3333-4333-8333-333333333333','Yemen',array['Republic of Yemen']::text[],15),
  -- Europe
  ('44444444-4444-4444-8444-444444444444','Albania',array['Republic of Albania']::text[],25),
  ('44444444-4444-4444-8444-444444444444','Andorra',array['Principality of Andorra']::text[],75),
  ('44444444-4444-4444-8444-444444444444','Austria',array['Republic of Austria']::text[],10),
  ('44444444-4444-4444-8444-444444444444','Belarus',array['Republic of Belarus']::text[],25),
  ('44444444-4444-4444-8444-444444444444','Belgium',array['Kingdom of Belgium']::text[],10),
  ('44444444-4444-4444-8444-444444444444','Bosnia and Herzegovina',array['Bosnia','BiH']::text[],25),
  ('44444444-4444-4444-8444-444444444444','Bulgaria',array['Republic of Bulgaria']::text[],15),
  ('44444444-4444-4444-8444-444444444444','Croatia',array['Republic of Croatia']::text[],15),
  ('44444444-4444-4444-8444-444444444444','Czechia',array['Czech Republic']::text[],10),
  ('44444444-4444-4444-8444-444444444444','Denmark',array['Kingdom of Denmark']::text[],10),
  ('44444444-4444-4444-8444-444444444444','Estonia',array['Republic of Estonia']::text[],25),
  ('44444444-4444-4444-8444-444444444444','Finland',array['Republic of Finland']::text[],10),
  ('44444444-4444-4444-8444-444444444444','France',array['French Republic']::text[],10),
  ('44444444-4444-4444-8444-444444444444','Germany',array['Federal Republic of Germany']::text[],10),
  ('44444444-4444-4444-8444-444444444444','Greece',array['Hellenic Republic']::text[],10),
  ('44444444-4444-4444-8444-444444444444','Hungary',array['Republic of Hungary']::text[],10),
  ('44444444-4444-4444-8444-444444444444','Iceland',array['Republic of Iceland']::text[],25),
  ('44444444-4444-4444-8444-444444444444','Ireland',array['Republic of Ireland','Éire']::text[],10),
  ('44444444-4444-4444-8444-444444444444','Italy',array['Italian Republic']::text[],10),
  ('44444444-4444-4444-8444-444444444444','Latvia',array['Republic of Latvia']::text[],25),
  ('44444444-4444-4444-8444-444444444444','Liechtenstein',array['Principality of Liechtenstein']::text[],100),
  ('44444444-4444-4444-8444-444444444444','Lithuania',array['Republic of Lithuania']::text[],25),
  ('44444444-4444-4444-8444-444444444444','Luxembourg',array['Grand Duchy of Luxembourg']::text[],50),
  ('44444444-4444-4444-8444-444444444444','Malta',array['Republic of Malta']::text[],25),
  ('44444444-4444-4444-8444-444444444444','Moldova',array['Republic of Moldova']::text[],25),
  ('44444444-4444-4444-8444-444444444444','Monaco',array['Principality of Monaco']::text[],75),
  ('44444444-4444-4444-8444-444444444444','Montenegro',array['Crna Gora']::text[],50),
  ('44444444-4444-4444-8444-444444444444','Netherlands',array['The Netherlands','Holland','Kingdom of the Netherlands']::text[],10),
  ('44444444-4444-4444-8444-444444444444','North Macedonia',array['Macedonia','Republic of North Macedonia']::text[],25),
  ('44444444-4444-4444-8444-444444444444','Norway',array['Kingdom of Norway']::text[],10),
  ('44444444-4444-4444-8444-444444444444','Poland',array['Republic of Poland']::text[],10),
  ('44444444-4444-4444-8444-444444444444','Portugal',array['Portuguese Republic']::text[],10),
  ('44444444-4444-4444-8444-444444444444','Romania',array['Kingdom of Romania']::text[],10),
  ('44444444-4444-4444-8444-444444444444','Russia',array['Russian Federation']::text[],10),
  ('44444444-4444-4444-8444-444444444444','San Marino',array['Republic of San Marino']::text[],100),
  ('44444444-4444-4444-8444-444444444444','Serbia',array['Republic of Serbia']::text[],15),
  ('44444444-4444-4444-8444-444444444444','Slovakia',array['Slovak Republic']::text[],15),
  ('44444444-4444-4444-8444-444444444444','Slovenia',array['Republic of Slovenia']::text[],25),
  ('44444444-4444-4444-8444-444444444444','Spain',array['Kingdom of Spain']::text[],10),
  ('44444444-4444-4444-8444-444444444444','Sweden',array['Kingdom of Sweden']::text[],10),
  ('44444444-4444-4444-8444-444444444444','Switzerland',array['Swiss Confederation']::text[],10),
  ('44444444-4444-4444-8444-444444444444','Ukraine',array['Ukraine']::text[],10),
  ('44444444-4444-4444-8444-444444444444','United Kingdom',array['UK','Britain','Great Britain']::text[],10),
  ('44444444-4444-4444-8444-444444444444','Vatican City',array['Vatican','Holy See']::text[],100),
  -- North America (including Central America and the Caribbean)
  ('55555555-5555-4555-8555-555555555555','Antigua and Barbuda',array['Antigua']::text[],75),
  ('55555555-5555-4555-8555-555555555555','Bahamas',array['The Bahamas','Commonwealth of The Bahamas']::text[],25),
  ('55555555-5555-4555-8555-555555555555','Barbados',array['Barbados']::text[],25),
  ('55555555-5555-4555-8555-555555555555','Belize',array['Belize']::text[],25),
  ('55555555-5555-4555-8555-555555555555','Canada',array['Canada']::text[],10),
  ('55555555-5555-4555-8555-555555555555','Costa Rica',array['Republic of Costa Rica']::text[],15),
  ('55555555-5555-4555-8555-555555555555','Cuba',array['Republic of Cuba']::text[],10),
  ('55555555-5555-4555-8555-555555555555','Dominica',array['Commonwealth of Dominica']::text[],50),
  ('55555555-5555-4555-8555-555555555555','Dominican Republic',array['DR']::text[],10),
  ('55555555-5555-4555-8555-555555555555','El Salvador',array['Republic of El Salvador']::text[],15),
  ('55555555-5555-4555-8555-555555555555','Grenada',array['Grenada']::text[],50),
  ('55555555-5555-4555-8555-555555555555','Guatemala',array['Republic of Guatemala']::text[],10),
  ('55555555-5555-4555-8555-555555555555','Haiti',array['Republic of Haiti']::text[],15),
  ('55555555-5555-4555-8555-555555555555','Honduras',array['Republic of Honduras']::text[],10),
  ('55555555-5555-4555-8555-555555555555','Jamaica',array['Jamaica']::text[],10),
  ('55555555-5555-4555-8555-555555555555','Mexico',array['United Mexican States']::text[],10),
  ('55555555-5555-4555-8555-555555555555','Nicaragua',array['Republic of Nicaragua']::text[],15),
  ('55555555-5555-4555-8555-555555555555','Panama',array['Republic of Panama']::text[],10),
  ('55555555-5555-4555-8555-555555555555','Saint Kitts and Nevis',array['St Kitts and Nevis','St. Kitts']::text[],75),
  ('55555555-5555-4555-8555-555555555555','Saint Lucia',array['St Lucia','St. Lucia']::text[],50),
  ('55555555-5555-4555-8555-555555555555','Saint Vincent and the Grenadines',array['St Vincent','St. Vincent and the Grenadines']::text[],75),
  ('55555555-5555-4555-8555-555555555555','Trinidad and Tobago',array['Trinidad']::text[],25),
  ('55555555-5555-4555-8555-555555555555','United States',array['United States of America','USA','US','America']::text[],10),
  -- South America
  ('66666666-6666-4666-8666-666666666666','Argentina',array['Argentine Republic']::text[],10),
  ('66666666-6666-4666-8666-666666666666','Bolivia',array['Plurinational State of Bolivia']::text[],15),
  ('66666666-6666-4666-8666-666666666666','Brazil',array['Federative Republic of Brazil']::text[],10),
  ('66666666-6666-4666-8666-666666666666','Chile',array['Republic of Chile']::text[],10),
  ('66666666-6666-4666-8666-666666666666','Colombia',array['Republic of Colombia']::text[],10),
  ('66666666-6666-4666-8666-666666666666','Ecuador',array['Republic of Ecuador']::text[],10),
  ('66666666-6666-4666-8666-666666666666','Guyana',array['Co-operative Republic of Guyana']::text[],25),
  ('66666666-6666-4666-8666-666666666666','Paraguay',array['Republic of Paraguay']::text[],15),
  ('66666666-6666-4666-8666-666666666666','Peru',array['Republic of Peru']::text[],10),
  ('66666666-6666-4666-8666-666666666666','Suriname',array['Republic of Suriname']::text[],50),
  ('66666666-6666-4666-8666-666666666666','Uruguay',array['Oriental Republic of Uruguay']::text[],15),
  ('66666666-6666-4666-8666-666666666666','Venezuela',array['Bolivarian Republic of Venezuela']::text[],10),
  -- Oceania
  ('77777777-7777-4777-8777-777777777777','Australia',array['Commonwealth of Australia']::text[],10),
  ('77777777-7777-4777-8777-777777777777','Fiji',array['Republic of Fiji']::text[],25),
  ('77777777-7777-4777-8777-777777777777','Kiribati',array['Republic of Kiribati']::text[],75),
  ('77777777-7777-4777-8777-777777777777','Marshall Islands',array['Republic of the Marshall Islands']::text[],75),
  ('77777777-7777-4777-8777-777777777777','Micronesia',array['Federated States of Micronesia','FSM']::text[],75),
  ('77777777-7777-4777-8777-777777777777','Nauru',array['Republic of Nauru']::text[],100),
  ('77777777-7777-4777-8777-777777777777','New Zealand',array['Aotearoa']::text[],10),
  ('77777777-7777-4777-8777-777777777777','Palau',array['Republic of Palau']::text[],75),
  ('77777777-7777-4777-8777-777777777777','Papua New Guinea',array['Independent State of Papua New Guinea','PNG']::text[],25),
  ('77777777-7777-4777-8777-777777777777','Samoa',array['Independent State of Samoa','Western Samoa']::text[],50),
  ('77777777-7777-4777-8777-777777777777','Solomon Islands',array['Solomons']::text[],50),
  ('77777777-7777-4777-8777-777777777777','Tonga',array['Kingdom of Tonga']::text[],50),
  ('77777777-7777-4777-8777-777777777777','Tuvalu',array['Ellice Islands']::text[],100),
  ('77777777-7777-4777-8777-777777777777','Vanuatu',array['Republic of Vanuatu']::text[],50)
)
insert into public.accepted_answers(question_id, answer, aliases, points)
select c.question_id, c.answer, c.aliases, c.points
from country_answers c
where not exists (
  select 1 from public.accepted_answers aa
  where aa.question_id = c.question_id
    and regexp_replace(lower(trim(aa.answer)), '[^[:alnum:]]+', '', 'g')
      = regexp_replace(lower(trim(c.answer)), '[^[:alnum:]]+', '', 'g')
);

-- Server-owned sessions and rounds. The browser only holds a session UUID;
-- it cannot extend a deadline, change a score, or submit twice for one round.
create table if not exists public.krillion_sessions (
  id uuid primary key default gen_random_uuid(),
  quiz_id uuid not null references public.quizzes(id) on delete cascade,
  current_question_index integer not null default 1,
  total_points integer not null default 0,
  created_at timestamptz not null default now(),
  completed_at timestamptz
);

create table if not exists public.krillion_rounds (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references public.krillion_sessions(id) on delete cascade,
  question_id uuid not null references public.questions(id) on delete cascade,
  question_index integer not null,
  started_at timestamptz not null default now(),
  ends_at timestamptz not null,
  submitted_answer text,
  accepted_answer_id uuid references public.accepted_answers(id),
  points_awarded integer not null default 0,
  answered_at timestamptz,
  unique(session_id, question_index)
);

alter table public.krillion_sessions enable row level security;
alter table public.krillion_rounds enable row level security;
revoke all on public.krillion_sessions from anon, authenticated;
revoke all on public.krillion_rounds from anon, authenticated;

create or replace function public.start_krillion_game(p_quiz_id uuid)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_session public.krillion_sessions%rowtype;
  v_question public.questions%rowtype;
  v_round public.krillion_rounds%rowtype;
  v_total integer;
begin
  select * into v_question from public.questions
  where quiz_id = p_quiz_id order by sort_order nulls last, id limit 1;
  if not found then raise exception 'This game has no questions yet.'; end if;

  select count(*) into v_total from public.questions where quiz_id = p_quiz_id;
  insert into public.krillion_sessions(quiz_id) values(p_quiz_id) returning * into v_session;
  insert into public.krillion_rounds(session_id, question_id, question_index, ends_at)
  values(v_session.id, v_question.id, 1, now() + make_interval(secs => v_question.time_limit))
  returning * into v_round;

  return jsonb_build_object(
    'session_id', v_session.id, 'round_id', v_round.id,
    'question_text', v_question.question_text, 'time_limit', v_question.time_limit,
    'ends_at', v_round.ends_at, 'question_number', 1, 'total_questions', v_total,
    'total_points', 0, 'round_status', 'playing'
  );
end; $$;

create or replace function public.get_krillion_game(p_session_id uuid)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_session public.krillion_sessions%rowtype;
  v_round public.krillion_rounds%rowtype;
  v_question public.questions%rowtype;
  v_answer text;
  v_total integer;
  v_status text;
begin
  select * into v_session from public.krillion_sessions where id = p_session_id for update;
  if not found then return null; end if;
  select * into v_round from public.krillion_rounds
  where session_id = p_session_id and question_index = v_session.current_question_index for update;
  if not found then return jsonb_build_object('session_id',v_session.id,'is_complete',true,'total_points',v_session.total_points); end if;

  if v_round.answered_at is null and now() >= v_round.ends_at then
    update public.krillion_rounds set answered_at = now() where id = v_round.id returning * into v_round;
  end if;

  select * into v_question from public.questions where id = v_round.question_id;
  select count(*) into v_total from public.questions where quiz_id = v_session.quiz_id;
  select answer into v_answer from public.accepted_answers where id = v_round.accepted_answer_id;
  v_status := case
    when v_round.answered_at is null then 'playing'
    when v_round.submitted_answer is null then 'timeout'
    when v_round.accepted_answer_id is not null then 'correct'
    else 'incorrect'
  end;

  return jsonb_build_object(
    'session_id',v_session.id,'round_id',v_round.id,'quiz_id',v_session.quiz_id,
    'question_text',v_question.question_text,'time_limit',v_question.time_limit,
    'ends_at',v_round.ends_at,'question_number',v_round.question_index,
    'total_questions',v_total,'total_points',v_session.total_points,
    'round_status',v_status,'submitted_answer',v_round.submitted_answer,
    'answer_text',v_answer,'points_awarded',v_round.points_awarded
  );
end; $$;

create or replace function public.submit_krillion_answer(p_session_id uuid, p_answer text)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_session public.krillion_sessions%rowtype;
  v_round public.krillion_rounds%rowtype;
  v_match public.accepted_answers%rowtype;
  v_normalized text;
begin
  if p_answer is null or length(trim(p_answer)) = 0 then
    return jsonb_build_object('status','invalid','message','Enter an answer first.');
  end if;
  select * into v_session from public.krillion_sessions where id=p_session_id for update;
  if not found or v_session.completed_at is not null then
    return jsonb_build_object('status','closed','message','This game is already complete.');
  end if;
  select * into v_round from public.krillion_rounds
  where session_id=p_session_id and question_index=v_session.current_question_index for update;
  if not found then return jsonb_build_object('status','closed'); end if;
  if v_round.answered_at is not null or now() >= v_round.ends_at then
    if v_round.answered_at is null then
      update public.krillion_rounds set answered_at=now() where id=v_round.id returning * into v_round;
    end if;
    return jsonb_build_object('status','timeout','total_points',v_session.total_points,'points_awarded',0);
  end if;

  v_normalized := regexp_replace(lower(trim(p_answer)), '[^[:alnum:]]+', '', 'g');
  select * into v_match from public.accepted_answers aa
  where aa.question_id=v_round.question_id
    and (
      regexp_replace(lower(trim(aa.answer)), '[^[:alnum:]]+', '', 'g')=v_normalized
      or exists (
        select 1 from unnest(coalesce(aa.aliases,'{}'::text[])) alias
        where regexp_replace(lower(trim(alias)), '[^[:alnum:]]+', '', 'g')=v_normalized
      )
    )
  limit 1;

  update public.krillion_rounds
  set submitted_answer=trim(p_answer), accepted_answer_id=case when found then v_match.id else null end,
      points_awarded=case when found then v_match.points else 0 end, answered_at=now()
  where id=v_round.id
  returning * into v_round;

  if v_round.points_awarded > 0 then
    update public.krillion_sessions set total_points=total_points+v_round.points_awarded
    where id=p_session_id returning * into v_session;
  end if;

  select answer into v_normalized from public.accepted_answers where id=v_round.accepted_answer_id;
  return jsonb_build_object(
    'status',case when v_round.accepted_answer_id is not null then 'correct' else 'incorrect' end,
    'submitted_answer',v_round.submitted_answer,'answer_text',v_normalized,
    'points_awarded',v_round.points_awarded,'total_points',v_session.total_points
  );
end; $$;

create or replace function public.next_krillion_question(p_session_id uuid)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_session public.krillion_sessions%rowtype;
  v_question public.questions%rowtype;
  v_round public.krillion_rounds%rowtype;
  v_next integer;
  v_total integer;
begin
  select * into v_session from public.krillion_sessions where id=p_session_id for update;
  if not found or v_session.completed_at is not null then
    return jsonb_build_object('is_complete',true,'total_points',coalesce(v_session.total_points,0));
  end if;
  select * into v_round from public.krillion_rounds
  where session_id=p_session_id and question_index=v_session.current_question_index for update;
  if not found then raise exception 'Current question was not found.'; end if;
  if v_round.answered_at is null and now() < v_round.ends_at then
    raise exception 'This question is still active.';
  end if;
  if v_round.answered_at is null then
    update public.krillion_rounds set answered_at=now() where id=v_round.id;
  end if;

  v_next := v_session.current_question_index + 1;
  select count(*) into v_total from public.questions where quiz_id=v_session.quiz_id;
  select * into v_question from public.questions
  where quiz_id=v_session.quiz_id
  order by sort_order nulls last, id
  offset v_next - 1 limit 1;

  if not found then
    update public.krillion_sessions set completed_at=now() where id=p_session_id returning * into v_session;
    return jsonb_build_object('is_complete',true,'total_points',v_session.total_points);
  end if;

  update public.krillion_sessions set current_question_index=v_next where id=p_session_id returning * into v_session;
  insert into public.krillion_rounds(session_id,question_id,question_index,ends_at)
  values(p_session_id,v_question.id,v_next,now()+make_interval(secs=>v_question.time_limit))
  returning * into v_round;

  return jsonb_build_object(
    'is_complete',false,'session_id',v_session.id,'round_id',v_round.id,
    'question_text',v_question.question_text,'time_limit',v_question.time_limit,
    'ends_at',v_round.ends_at,'question_number',v_next,'total_questions',v_total,
    'total_points',v_session.total_points,'round_status','playing'
  );
end; $$;

revoke all on function public.start_krillion_game(uuid) from public;
revoke all on function public.get_krillion_game(uuid) from public;
revoke all on function public.submit_krillion_answer(uuid,text) from public;
revoke all on function public.next_krillion_question(uuid) from public;
grant execute on function public.start_krillion_game(uuid) to anon, authenticated;
grant execute on function public.get_krillion_game(uuid) to anon, authenticated;
grant execute on function public.submit_krillion_answer(uuid,text) to anon, authenticated;
grant execute on function public.next_krillion_question(uuid) to anon, authenticated;
