-- Mesa de final de diciembre 2026 · parte escrita para estudiantes pendientes.
--
-- Rinden estudiantes de otras comisiones que no están en el aula 12209, así que
-- no hay contexto de Moodle ni pase. Entran desde Safe Exam Browser con DNI y
-- legajo, que se cruzan contra un padrón propio de la mesa. Cada llamado es un
-- curso aparte en course_roster ('mesa-2026-12-14', 'mesa-2026-12-21') con su
-- examen del mismo course_id. La identidad se completa con el control visual
-- del equipo docente en el Meet.
--
-- La prueba técnica (exam_mesa_check) no abre ningún examen: confirma que el
-- estudiante está en el padrón y deja registro de que probó el navegador.

alter table exam_private.course_roster add column if not exists legajo bigint;

create index if not exists course_roster_mesa_idx
  on exam_private.course_roster (dni, legajo)
  where course_id like 'mesa-%';

create table if not exists exam_private.mesa_checks (
  id bigint generated always as identity primary key,
  roster_id bigint not null references exam_private.course_roster (id),
  checked_at timestamptz not null default clock_timestamp(),
  details jsonb not null default '{}'::jsonb
);

-- Intentos fallidos de DNI y legajo, para frenar a quien pruebe legajos al azar.
create table if not exists exam_private.mesa_login_failures (
  id bigint generated always as identity primary key,
  dni bigint not null,
  failed_at timestamptz not null default clock_timestamp()
);
create index if not exists mesa_login_failures_dni_idx
  on exam_private.mesa_login_failures (dni, failed_at);

revoke all on exam_private.mesa_checks from public, anon, authenticated;
revoke all on exam_private.mesa_login_failures from public, anon, authenticated;

-- Devuelve las filas del padrón de mesa que coinciden, sin lanzar error si no
-- hay ninguna: quien llama registra el fallo y devuelve el error como dato,
-- porque un raise revertiría también el registro del fallo. Diez fallos en
-- quince minutos para un mismo DNI bloquean ese DNI hasta que pase la ventana.
create or replace function exam_private.mesa_identify(p_dni bigint, p_legajo bigint)
returns setof exam_private.course_roster
language plpgsql
security definer
set search_path to ''
as $function$
begin
  if p_dni is null or p_dni < 100000 or p_dni > 999999999
     or p_legajo is null or p_legajo < 1 or p_legajo > 9999999 then
    raise exception using errcode = '22023', message = 'invalid_mesa_identity';
  end if;

  if (
    select count(*) from exam_private.mesa_login_failures
    where dni = p_dni and failed_at > clock_timestamp() - interval '15 minutes'
  ) >= 10 then
    raise exception using errcode = 'P0001', message = 'mesa_too_many_attempts';
  end if;

  return query
    select * from exam_private.course_roster
    where course_id like 'mesa-%' and active and dni = p_dni and legajo = p_legajo
    order by course_id;
end;
$function$;

create or replace function public.exam_mesa_check(
  p_dni bigint, p_legajo bigint, p_details jsonb default '{}'::jsonb
)
returns jsonb
language plpgsql
security definer
set search_path to ''
as $function$
declare
  v_rows exam_private.course_roster[];
  v_row exam_private.course_roster%rowtype;
begin
  select array_agg(r) into v_rows from exam_private.mesa_identify(p_dni, p_legajo) r;
  if v_rows is null then
    insert into exam_private.mesa_login_failures (dni) values (p_dni);
    return jsonb_build_object('error', 'mesa_not_registered');
  end if;

  foreach v_row in array v_rows loop
    insert into exam_private.mesa_checks (roster_id, details)
    values (v_row.id, coalesce(p_details, '{}'::jsonb));
  end loop;

  return jsonb_build_object(
    'ok', true,
    'displayName', v_rows[1].display_name,
    'llamados', (
      select coalesce(jsonb_agg(e.title order by e.opens_at), '[]'::jsonb)
      from exam_private.exams e
      where e.course_id in (select (x).course_id from unnest(v_rows) x)
    )
  );
end;
$function$;

-- Abre o retoma el intento del examen de mesa que esté habilitado ahora. El
-- examen se habilita publicándolo (published = true) dentro de su horario: esa
-- es la puerta que maneja el equipo docente el día de la mesa.
create or replace function public.exam_mesa_launch(
  p_dni bigint, p_legajo bigint, p_attempt_token_hash text
)
returns jsonb
language plpgsql
security definer
set search_path to ''
as $function$
declare
  v_now timestamptz := clock_timestamp();
  v_roster_ids bigint[];
  v_courses text[];
  v_exam exam_private.exams%rowtype;
  v_roster_id bigint;
begin
  if p_attempt_token_hash is null or length(p_attempt_token_hash) <> 64 then
    raise exception using errcode = '22023', message = 'invalid_attempt_session';
  end if;

  select array_agg(r.id), array_agg(r.course_id)
  into v_roster_ids, v_courses
  from exam_private.mesa_identify(p_dni, p_legajo) r;
  if v_roster_ids is null then
    insert into exam_private.mesa_login_failures (dni) values (p_dni);
    return jsonb_build_object('error', 'mesa_not_registered');
  end if;

  -- Un intento ya empezado se retoma aunque el docente haya vuelto a cerrar la
  -- puerta: así una recarga o un corte no deja a nadie afuera.
  select e.* into v_exam
  from exam_private.exams e
  join exam_private.attempts a on a.exam_id = e.id and a.roster_id = any (v_roster_ids)
  where e.course_id = any (v_courses) and a.status = 'in_progress'
  order by a.started_at desc
  limit 1;

  if not found then
    select e.* into v_exam
    from exam_private.exams e
    where e.course_id = any (v_courses)
      and e.published
      and v_now >= e.opens_at and v_now < e.closes_at
    order by e.opens_at desc
    limit 1;
  end if;

  if not found then
    if exists (
      select 1 from exam_private.exams e
      where e.course_id = any (v_courses) and v_now < e.closes_at
    ) then
      raise exception using errcode = 'P0001', message = 'exam_not_open';
    end if;
    raise exception using errcode = 'P0001', message = 'exam_closed';
  end if;

  select r.id into v_roster_id
  from exam_private.course_roster r
  where r.id = any (v_roster_ids) and r.course_id = v_exam.course_id
  limit 1;

  return exam_private.open_attempt(v_exam.id, v_roster_id, p_dni, p_attempt_token_hash);
end;
$function$;

revoke all on function exam_private.mesa_identify(bigint, bigint) from public, anon, authenticated;
revoke all on function public.exam_mesa_check(bigint, bigint, jsonb) from public, anon, authenticated;
revoke all on function public.exam_mesa_launch(bigint, bigint, text) from public, anon, authenticated;
grant execute on function public.exam_mesa_check(bigint, bigint, jsonb) to service_role;
grant execute on function public.exam_mesa_launch(bigint, bigint, text) to service_role;
