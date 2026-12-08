-- Secure timed quiz sessions and server-side answer validation.
create table if not exists public.game_sessions (
  id uuid primary key default gen_random_uuid(),
  quiz_id uuid not null references public.quizzes(id) on delete cascade,
  question_id uuid not null references public.questions(id) on delete cascade,
  started_at timestamptz not null default now(),
  ends_at timestamptz not null,
  finished_at timestamptz,
  total_points integer not null default 0
);

alter table public.submissions
  add column if not exists accepted_answer_id uuid references public.accepted_answers(id);

create unique index if not exists submissions_one_answer_per_session
  on public.submissions(session_id, question_id, accepted_answer_id)
  where accepted_answer_id is not null;

alter table public.game_sessions enable row level security;
alter table public.submissions enable row level security;

revoke all on public.accepted_answers from anon, authenticated;
revoke all on public.game_sessions from anon, authenticated;
revoke all on public.submissions from anon, authenticated;

create or replace function public.start_quiz(p_quiz_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_question public.questions%rowtype;
  v_session public.game_sessions%rowtype;
begin
  select * into v_question
  from public.questions
  where quiz_id = p_quiz_id
  order by id
  limit 1;

  if not found then
    raise exception 'This quiz does not have a question yet.';
  end if;

  insert into public.game_sessions (quiz_id, question_id, ends_at)
  values (p_quiz_id, v_question.id, now() + make_interval(secs => v_question.time_limit))
  returning * into v_session;

  return jsonb_build_object(
    'session_id', v_session.id,
    'question_text', v_question.question_text,
    'time_limit', v_question.time_limit,
    'ends_at', v_session.ends_at
  );
end;
$$;

create or replace function public.submit_quiz_answer(p_session_id uuid, p_answer text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_session public.game_sessions%rowtype;
  v_match public.accepted_answers%rowtype;
  v_normalized text;
begin
  if p_answer is null or length(trim(p_answer)) = 0 then
    return jsonb_build_object('status', 'invalid', 'message', 'Enter an answer first.');
  end if;

  select * into v_session
  from public.game_sessions
  where id = p_session_id
  for update;

  if not found then
    return jsonb_build_object('status', 'invalid', 'message', 'Game session not found.');
  end if;

  if v_session.finished_at is not null or now() >= v_session.ends_at then
    update public.game_sessions set finished_at = coalesce(finished_at, now()) where id = p_session_id;
    return jsonb_build_object('status', 'expired', 'total_points', v_session.total_points);
  end if;

  v_normalized := regexp_replace(lower(trim(p_answer)), '[^[:alnum:]]+', '', 'g');

  select aa.* into v_match
  from public.accepted_answers aa
  where aa.question_id = v_session.question_id
    and (
      regexp_replace(lower(trim(aa.answer)), '[^[:alnum:]]+', '', 'g') = v_normalized
      or exists (
        select 1 from unnest(coalesce(aa.aliases, '{}'::text[])) alias
        where regexp_replace(lower(trim(alias)), '[^[:alnum:]]+', '', 'g') = v_normalized
      )
    )
  limit 1;

  if not found then
    return jsonb_build_object('status', 'incorrect', 'message', 'That answer is not on the list.', 'total_points', v_session.total_points);
  end if;

  if exists (
    select 1 from public.submissions
    where session_id = p_session_id
      and question_id = v_session.question_id
      and accepted_answer_id = v_match.id
  ) then
    return jsonb_build_object('status', 'duplicate', 'message', 'You already submitted that answer.', 'total_points', v_session.total_points);
  end if;

  insert into public.submissions (
    session_id, question_id, accepted_answer_id, submitted_answer, points_awarded
  ) values (
    p_session_id, v_session.question_id, v_match.id, p_answer, v_match.points
  );

  update public.game_sessions
  set total_points = total_points + v_match.points
  where id = p_session_id
  returning * into v_session;

  return jsonb_build_object(
    'status', 'correct',
    'points_awarded', v_match.points,
    'total_points', v_session.total_points
  );
end;
$$;

revoke all on function public.start_quiz(uuid) from public;
revoke all on function public.submit_quiz_answer(uuid, text) from public;
grant execute on function public.start_quiz(uuid) to anon, authenticated;
grant execute on function public.submit_quiz_answer(uuid, text) to anon, authenticated;
