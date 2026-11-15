-- Recuperatorio en versiones: cada estudiante entra sólo a la suya.
--
-- El recuperatorio se arma con cuatro exámenes: recupera el primero, recupera
-- el segundo, y quien recupera los dos rinde dos partes (A y B), cada una con
-- su nota. exams.recovers dice qué parciales recupera cada versión; null es un
-- examen común, abierto a todo el padrón.
--
-- Quién recupera qué sale de la misma regla que recuperatorio_json: desaprobó
-- (según lo publicado) o no rindió. Una versión que no le corresponde responde
-- exam_not_available, igual que un examen inexistente, y la página del Campus
-- prueba la siguiente. Así no hace falta tocar la función exam-api.

alter table exam_private.exams
  add column recovers text[];

-- Resultados cargados a mano: un parcial aprobado o desaprobado fuera de la
-- plataforma (por ejemplo, un examen oral). Tiene prioridad sobre lo
-- publicado, tanto para la lista del recuperatorio como para el acceso.
create table exam_private.resultados_manuales (
  roster_id bigint not null references exam_private.course_roster (id),
  exam_slug text not null,
  result text not null check (result in ('aprobado', 'desaprobado')),
  nota text,
  created_at timestamptz not null default now(),
  primary key (roster_id, exam_slug)
);
alter table exam_private.resultados_manuales enable row level security;
alter table exam_private.resultados_manuales force row level security;
revoke all on exam_private.resultados_manuales from public, anon, authenticated;
grant select, insert, update, delete on exam_private.resultados_manuales to service_role;

insert into exam_private.resultados_manuales (roster_id, exam_slug, result, nota)
select cr.id, 'parcial-1-2026', 'aprobado', 'Aprobó el primer parcial en un examen oral con Guadalupe (aviso de la cátedra, 15/11).'
from exam_private.course_roster cr
where cr.course_id = '12209' and cr.id = 37 and cr.display_name = 'Gianella Guadalupe Matus Lopez';

-- La lista de Inicio, con la misma regla.
create or replace function exam_private.recuperatorio_json(p_course_id text)
 returns jsonb
 language sql
 stable
 set search_path to ''
as $function$
  with parciales as (
    select e.id, e.slug, e.title, e.opens_at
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
      coalesce(
        (select rm.result from exam_private.resultados_manuales rm
          where rm.roster_id = st.id and rm.exam_slug = p.slug),
        (select fr.snapshot->>'result'
           from exam_private.attempts a
           join exam_private.feedback_releases fr on fr.attempt_id = a.id
          where a.exam_id = p.id and a.roster_id = st.id
          order by fr.version desc limit 1)) as resultado,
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

create or replace function exam_private.parciales_a_recuperar(p_course_id text, p_roster_id bigint)
 returns text[]
 language sql
 stable
 set search_path to ''
as $function$
  select coalesce(array_agg(p.slug order by p.slug), '{}'::text[])
  from exam_private.exams p
  cross join lateral (
    select
      coalesce(
        (select rm.result from exam_private.resultados_manuales rm
          where rm.roster_id = p_roster_id and rm.exam_slug = p.slug),
        (select fr.snapshot->>'result'
           from exam_private.attempts a
           join exam_private.feedback_releases fr on fr.attempt_id = a.id
          where a.exam_id = p.id and a.roster_id = p_roster_id
          order by fr.version desc limit 1)) as resultado,
      exists (select 1 from exam_private.attempts a
               where a.exam_id = p.id and a.roster_id = p_roster_id
                 and a.status in ('submitted', 'timed_out')) as rindio
  ) s
  where p.course_id = p_course_id
    and p.slug in ('parcial-1-2026', 'parcial-2-2026')
    and s.resultado is distinct from 'aprobado'
    and (s.resultado = 'desaprobado' or not s.rindio);
$function$;

revoke all on function exam_private.parciales_a_recuperar(text, bigint) from public, anon, authenticated;
grant execute on function exam_private.parciales_a_recuperar(text, bigint) to service_role;

CREATE OR REPLACE FUNCTION exam_private.resolve_identity(p_exam_public_id uuid, p_course_id text, p_moodle_user_id bigint, p_dni bigint, p_first_name text, p_last_name text, OUT o_exam_id bigint, OUT o_roster_id bigint)
 RETURNS record
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_now timestamptz := clock_timestamp();
  o_exam exam_private.exams%rowtype;
  o_roster exam_private.course_roster%rowtype;
begin
  if p_moodle_user_id is null or p_moodle_user_id <= 0
     or p_dni is null or p_dni not between 100000 and 999999999
     or p_first_name is null or length(btrim(p_first_name)) = 0
     or p_last_name is null or length(btrim(p_last_name)) = 0 then
    raise exception using errcode = '22023', message = 'invalid_moodle_context';
  end if;

  select * into o_exam
  from exam_private.exams
  where public_id = p_exam_public_id
    and course_id = p_course_id
    and published = true
  for share;

  if not found then
    raise exception using errcode = 'P0001', message = 'exam_not_available';
  end if;
  if v_now < o_exam.opens_at then
    raise exception using errcode = 'P0001', message = 'exam_not_open';
  end if;
  if v_now >= o_exam.closes_at then
    raise exception using errcode = 'P0001', message = 'exam_closed';
  end if;

  perform pg_advisory_xact_lock(
    hashtextextended(p_course_id || ':moodle:' || p_moodle_user_id::text, 0)
  );
  perform pg_advisory_xact_lock(
    hashtextextended(p_course_id || ':dni:' || p_dni::text, 0)
  );

  select * into o_roster
  from exam_private.course_roster
  where course_id = p_course_id
    and dni = p_dni
    and active = true
  for update;

  if not found then
    raise exception using errcode = 'P0001', message = 'identity_not_registered';
  end if;

  if o_roster.first_name_normalized <> exam_private.normalize_identity_name(p_first_name)
     or o_roster.last_name_normalized <> exam_private.normalize_identity_name(p_last_name) then
    raise exception using errcode = 'P0001', message = 'identity_mismatch';
  end if;

  if o_roster.moodle_user_id is not null
     and o_roster.moodle_user_id <> p_moodle_user_id then
    raise exception using errcode = 'P0001', message = 'moodle_account_conflict';
  end if;

  if o_roster.moodle_user_id is null then
    if not o_exam.identity_linking_enabled then
      raise exception using errcode = 'P0001', message = 'identity_not_verified';
    end if;

    if exists (
      select 1
      from exam_private.course_roster other
      where other.course_id = p_course_id
        and other.moodle_user_id = p_moodle_user_id
        and other.id <> o_roster.id
    ) then
      raise exception using errcode = 'P0001', message = 'moodle_account_conflict';
    end if;

    update exam_private.course_roster
    set moodle_user_id = p_moodle_user_id,
        linked_at = v_now,
        updated_at = v_now
    where id = o_roster.id
    returning * into o_roster;
  end if;

  -- Recuperatorio: cada versión abre sólo para quien recupera exactamente
  -- esos parciales. Quien ya tiene un intento lo sigue viendo aunque su
  -- situación cambie, y el equipo docente entra a todas para probarlas.
  if o_exam.recovers is not null
     and not exists (
       select 1 from exam_private.grader_profiles gp
       where gp.course_id = o_exam.course_id and gp.dni = o_roster.dni
     )
     and not exists (
       select 1 from exam_private.attempts a
       where a.exam_id = o_exam.id and a.roster_id = o_roster.id
     )
     and exam_private.parciales_a_recuperar(o_exam.course_id, o_roster.id)
         is distinct from (select array_agg(s order by s) from unnest(o_exam.recovers) s) then
    raise exception using errcode = 'P0001', message = 'exam_not_available';
  end if;

  o_exam_id := o_exam.id;
  o_roster_id := o_roster.id;
end;
$function$;
