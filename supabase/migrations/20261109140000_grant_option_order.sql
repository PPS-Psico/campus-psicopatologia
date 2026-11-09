-- Publicar desde la estación fallaba con «permission denied for function
-- option_order».
--
-- grading_publish arma la devolución con exam_private.feedback_snapshot_json,
-- que corre con el rol del servidor (service_role) y ordena las opciones de la
-- opción múltiple con exam_private.option_order. Esa función perdió el permiso
-- para todos el 27/09 y nunca se le dio a service_role. El primer parcial se
-- publicó desde la consola, como postgres, y por eso no se vio.
grant execute on function exam_private.option_order(bigint, bigint) to service_role;
