-- Las sesiones docentes dejan de reemplazarse entre sí.
--
-- El 09/11 Guadalupe no pudo entrar a corregir: el servidor le abrió quince
-- sesiones en veinte minutos y cada una anuló la anterior. La estación de
-- corrección recibía su token y, antes de usarlo, otro iframe del Campus
-- (Inicio, Parcial o Devolución) iniciaba sesión de nuevo y lo invalidaba.

CREATE OR REPLACE FUNCTION public.grading_login_by_identity(p_course_id text, p_moodle_user_id bigint, p_dni bigint, p_first_name text, p_last_name text, p_token_hash text, p_ttl_seconds integer DEFAULT 28800)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_grader exam_private.grader_profiles%rowtype;
  v_now timestamptz := clock_timestamp();
  v_expires timestamptz;
begin
  if p_token_hash is null or length(p_token_hash) <> 64
     or p_ttl_seconds is null or p_ttl_seconds not between 300 and 43200 then
    raise exception using errcode = '22023', message = 'invalid_grader_session';
  end if;
  if p_moodle_user_id is null or p_moodle_user_id <= 0
     or p_dni is null or p_dni not between 100000 and 999999999 then
    raise exception using errcode = '22023', message = 'invalid_moodle_context';
  end if;

  select * into v_grader
  from exam_private.grader_profiles
  where course_id = p_course_id
    and dni = p_dni
    and active = true
  for update;

  if not found then
    raise exception using errcode = 'P0001', message = 'not_a_grader';
  end if;

  if v_grader.moodle_user_id is not null
     and v_grader.moodle_user_id <> p_moodle_user_id then
    raise exception using errcode = 'P0001', message = 'moodle_account_conflict';
  end if;

  if v_grader.moodle_user_id is null then
    update exam_private.grader_profiles
    set moodle_user_id = p_moodle_user_id, updated_at = v_now
    where user_id = v_grader.user_id
    returning * into v_grader;
  end if;

  -- Inicio, Parcial, Devolución y la estación de corrección abren cada una su
  -- propia sesión al cargarse, a veces en el mismo segundo dentro de la misma
  -- página de Moodle. Si cada ingreso anulara el anterior, la estación quedaba
  -- con un token muerto apenas otra pestaña o iframe del Campus se cargaba
  -- («Tu sesión venció»). Las sesiones conviven y vencen solas a las 8 horas;
  -- sólo se limpian las que ya vencieron.
  update exam_private.grader_sessions
  set revoked_at = v_now
  where grader_user_id = v_grader.user_id
    and revoked_at is null
    and expires_at <= v_now;

  v_expires := v_now + make_interval(secs => p_ttl_seconds);

  insert into exam_private.grader_sessions (grader_user_id, token_hash, expires_at)
  values (v_grader.user_id, p_token_hash, v_expires);

  return jsonb_build_object(
    'serverNow', v_now,
    'expiresAt', v_expires,
    'displayName', v_grader.display_name,
    'role', v_grader.role
  );
end;
$function$;
