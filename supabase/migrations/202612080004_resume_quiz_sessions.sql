-- Allow a browser to resume its existing timed session after refresh/reopen.
-- The deadline and score remain authoritative in the database.
create or replace function public.get_quiz_session(p_session_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_session public.game_sessions%rowtype;
  v_quiz public.quizzes%rowtype;
  v_question public.questions%rowtype;
begin
  select * into v_session
  from public.game_sessions
  where id = p_session_id
  for update;

  if not found then
    return null;
  end if;

  select * into v_quiz from public.quizzes where id = v_session.quiz_id;
  select * into v_question from public.questions where id = v_session.question_id;

  if now() >= v_session.ends_at and v_session.finished_at is null then
    update public.game_sessions
    set finished_at = now()
    where id = p_session_id
    returning * into v_session;
  end if;

  return jsonb_build_object(
    'session_id', v_session.id,
    'quiz_id', v_session.quiz_id,
    'question_text', v_question.question_text,
    'time_limit', v_question.time_limit,
    'ends_at', v_session.ends_at,
    'total_points', v_session.total_points
  );
end;
$$;

revoke all on function public.get_quiz_session(uuid) from public;
grant execute on function public.get_quiz_session(uuid) to anon, authenticated;
