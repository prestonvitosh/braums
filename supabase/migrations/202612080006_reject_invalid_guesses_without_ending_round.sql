-- Invalid guesses should not consume the one-answer round.
-- Only a match in the accepted answer bank locks in the answer.
create or replace function public.submit_krillion_answer(p_session_id uuid, p_answer text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_session public.krillion_sessions%rowtype;
  v_round public.krillion_rounds%rowtype;
  v_match public.accepted_answers%rowtype;
  v_normalized text;
  v_answer_text text;
begin
  if p_answer is null or length(trim(p_answer)) = 0 then
    return jsonb_build_object('status', 'invalid', 'message', 'Enter an answer first.');
  end if;

  select * into v_session
  from public.krillion_sessions
  where id = p_session_id
  for update;

  if not found or v_session.completed_at is not null then
    return jsonb_build_object('status', 'closed', 'message', 'This game is already complete.');
  end if;

  select * into v_round
  from public.krillion_rounds
  where session_id = p_session_id
    and question_index = v_session.current_question_index
  for update;

  if not found then
    return jsonb_build_object('status', 'closed');
  end if;

  if v_round.answered_at is not null or now() >= v_round.ends_at then
    if v_round.answered_at is null then
      update public.krillion_rounds
      set answered_at = now()
      where id = v_round.id
      returning * into v_round;
    end if;
    return jsonb_build_object(
      'status', 'timeout',
      'total_points', v_session.total_points,
      'points_awarded', 0
    );
  end if;

  v_normalized := regexp_replace(lower(trim(p_answer)), '[^[:alnum:]]+', '', 'g');

  select * into v_match
  from public.accepted_answers aa
  where aa.question_id = v_round.question_id
    and (
      regexp_replace(lower(trim(aa.answer)), '[^[:alnum:]]+', '', 'g') = v_normalized
      or exists (
        select 1
        from unnest(coalesce(aa.aliases, '{}'::text[])) alias
        where regexp_replace(lower(trim(alias)), '[^[:alnum:]]+', '', 'g') = v_normalized
      )
    )
  limit 1;

  -- A miss is only a rejected guess. Leave the round open and timer running.
  if not found then
    return jsonb_build_object(
      'status', 'invalid',
      'message', 'Answer not found.',
      'submitted_answer', trim(p_answer)
    );
  end if;

  update public.krillion_rounds
  set submitted_answer = trim(p_answer),
      accepted_answer_id = v_match.id,
      points_awarded = v_match.points,
      answered_at = now()
  where id = v_round.id
  returning * into v_round;

  if v_round.points_awarded > 0 then
    update public.krillion_sessions
    set total_points = total_points + v_round.points_awarded
    where id = p_session_id
    returning * into v_session;
  end if;

  select answer into v_answer_text
  from public.accepted_answers
  where id = v_round.accepted_answer_id;

  return jsonb_build_object(
    'status', 'correct',
    'submitted_answer', v_round.submitted_answer,
    'answer_text', v_answer_text,
    'points_awarded', v_round.points_awarded,
    'total_points', v_session.total_points
  );
end;
$$;

revoke all on function public.submit_krillion_answer(uuid, text) from public;
grant execute on function public.submit_krillion_answer(uuid, text) to anon, authenticated;
