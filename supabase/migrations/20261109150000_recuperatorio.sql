-- Recuperatorio del segundo cuatrimestre: quién recupera el primer parcial,
-- el segundo o los dos.
--
-- Lo arma el servidor, igual que la lista de notas, para que ningún nombre
-- quede escrito en el sitio (que es público). Recupera un parcial quien lo
-- desaprobó (según lo publicado) o no lo rindió. Una entrega todavía sin
-- publicar no cuenta ni como desaprobada ni como ausente. El equipo docente
-- figura en el padrón para poder probar el ingreso: se lo deja afuera.
--
-- Los parciales que se recuperan van por nombre: cuando exista el examen del
-- recuperatorio, no tiene que aparecer en esta lista como uno más.

create or replace function exam_private.recuperatorio_json(p_course_id text)
 returns jsonb
 language sql
 stable
 set search_path to ''
as $function$
  with parciales as (
    select e.id, e.title, e.opens_at
    from exam_private.exams e
    where e.course_id = p_course_id
      and e.slug in ('parcial-1-2026', 'parcial-2-2026')
  ), estudiantes as (
    select cr.*
    from exam_private.course_roster cr
    where cr.course_id = p_course_id
      and cr.active
      and not exists (
        select 1 from exam_private.grader_profiles gp
        where gp.course_id = cr.course_id and gp.dni = cr.dni
      )
  ), estado as (
    select st.id as roster_id, st.display_name, st.last_name_normalized, st.first_name_normalized,
      p.title, p.opens_at,
      (select fr.snapshot->>'result'
         from exam_private.attempts a
         join exam_private.feedback_releases fr on fr.attempt_id = a.id
        where a.exam_id = p.id and a.roster_id = st.id
        order by fr.version desc limit 1) as resultado,
      exists (select 1 from exam_private.attempts a
               where a.exam_id = p.id and a.roster_id = st.id
                 and a.status in ('submitted', 'timed_out')) as rindio
    from estudiantes st cross join parciales p
  ), debe as (
    select *, case when resultado = 'desaprobado' then 'desaprobado' else 'ausente' end as motivo
    from estado
    where resultado is distinct from 'aprobado'
      and (resultado = 'desaprobado' or not rindio)
  )
  select coalesce(jsonb_agg(fila order by apellido, nombre), '[]'::jsonb)
  from (
    select d.roster_id, min(d.last_name_normalized) as apellido, min(d.first_name_normalized) as nombre,
      jsonb_build_object(
        'studentName', min(d.display_name),
        'parciales', jsonb_agg(jsonb_build_object('examTitle', d.title, 'motivo', d.motivo) order by d.opens_at)
      ) as fila
    from debe d
    group by d.roster_id
  ) x;
$function$;

revoke all on function exam_private.recuperatorio_json(text) from public, anon, authenticated;
grant execute on function exam_private.recuperatorio_json(text) to service_role;

CREATE OR REPLACE FUNCTION public.feedback_get(p_session_token_hash text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
  v_session exam_private.student_feedback_sessions%rowtype;
  v_roster exam_private.course_roster%rowtype;
  v_now timestamptz := clock_timestamp();
  v_releases jsonb;
begin
  if p_session_token_hash is null
     or p_session_token_hash !~ '^[0-9a-f]{64}$' then
    raise exception using errcode = '22023', message = 'invalid_feedback_session';
  end if;

  select * into v_session
  from exam_private.student_feedback_sessions
  where token_hash = p_session_token_hash
    and revoked_at is null
    and expires_at > v_now
  for update;

  if not found then
    raise exception using errcode = 'P0001', message = 'invalid_feedback_session';
  end if;

  update exam_private.student_feedback_sessions
  set last_used_at = v_now
  where id = v_session.id;

  select * into v_roster
  from exam_private.course_roster
  where id = v_session.roster_id and active = true;

  if not found then
    raise exception using errcode = 'P0001', message = 'identity_not_registered';
  end if;

  -- La última versión publicada de cada entrega, aunque se la esté volviendo
  -- a corregir: hasta que se publique la nueva, el estudiante ve la anterior.
  select coalesce(
    jsonb_agg(recent.payload order by recent.published_at desc),
    '[]'::jsonb
  ) into v_releases
  from (
    select distinct on (a.id)
      a.id,
      fr.published_at,
      fr.snapshot || jsonb_build_object(
        'releaseId', fr.public_id,
        'releaseVersion', fr.version,
        'publishedAt', fr.published_at
      ) as payload
    from exam_private.attempts a
    join exam_private.exams e on e.id = a.exam_id
    join exam_private.feedback_releases fr on fr.attempt_id = a.id
    where a.roster_id = v_roster.id
      and e.course_id = v_roster.course_id
    order by a.id, fr.version desc
  ) recent;

  return jsonb_build_object(
    'studentName', v_roster.display_name,
    'courseId', v_roster.course_id,
    'releases', v_releases,
    'courseGrades', exam_private.course_grades_json(v_roster.course_id),
    'recuperatorio', exam_private.recuperatorio_json(v_roster.course_id)
  );
end;
$function$;

CREATE OR REPLACE FUNCTION public.grading_overview(p_actor_user_id uuid, p_exam_public_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
declare
  v_exam exam_private.exams%rowtype;
begin
  perform exam_private.assert_active_grader(p_actor_user_id);

  select * into v_exam
  from exam_private.exams
  where public_id = p_exam_public_id and grading_enabled = true;
  if not found then
    raise exception using errcode = 'P0001', message = 'exam_not_available';
  end if;

  return jsonb_build_object(
    'examId', v_exam.public_id,
    'examTitle', v_exam.title,
    'attempts', coalesce((
      select jsonb_agg(
        jsonb_build_object(
          'attemptId', a.public_id,
          'studentName', a.display_name,
          'objectiveScore', a.objective_score,
          'manualScore', a.manual_score,
          'totalScore', a.total_score,
          'finalScore', coalesce(a.final_score, a.total_score),
          'result', a.result,
          'gradingStatus', a.grading_status,
          'grader', (
            select gp.display_name
            from exam_private.grading_assignments ga
            join exam_private.grader_profiles gp on gp.user_id = ga.grader_user_id
            where ga.attempt_id = a.id and ga.released_at is null
            order by ga.claimed_at desc
            limit 1
          )
        ) order by cr.last_name_normalized, cr.first_name_normalized
      )
      from exam_private.attempts a
      left join exam_private.course_roster cr on cr.id = a.roster_id
      where a.exam_id = v_exam.id
        and a.submitted_at is not null
    ), '[]'::jsonb),
    'recuperatorio', exam_private.recuperatorio_json(v_exam.course_id)
  );
end;
$function$;

