-- La estación de corrección no podía guardar: «internal_error».
--
-- grading_save_draft, grading_mark_reviewed y grading_set_outcome corren con el
-- rol del servidor (service_role) y validan el resultado con
-- exam_private.assert_outcome. Esa función se creó el 15/10 quitándole el
-- permiso a todos y sin dárselo a service_role, así que cada guardado desde el
-- panel fallaba con «permission denied for function assert_outcome». Nadie lo
-- notó porque el primer parcial ya estaba corregido.
grant execute on function exam_private.assert_outcome(text, numeric, boolean) to service_role;
