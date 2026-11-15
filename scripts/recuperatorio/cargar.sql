-- Generado por scripts/recuperatorio/generar_sql.py. No editar a mano.
begin;

-- Recuperatorio · Primer parcial
insert into exam_private.exams (
  public_id, slug, course_id, title, instructions, opens_at, closes_at,
  duration_minutes, max_attempts, published, grading_enabled, essays_to_answer, recovers
) values (
  'a38a3540-bbda-4fd9-8d70-2c8f0c3814bb', 'recup-1-2026', '12209', 'Recuperatorio · Primer parcial', 'Recuperatorio del primer parcial de Psicopatología I: clases 1 a 5. Primero hay cinco preguntas de opción múltiple, con una sola respuesta correcta cada una (0,5 puntos cada una). Al final hay tres consignas para desarrollar: elegí dos y dejá la otra en blanco (3,75 puntos cada una). Para aprobar no alcanza con la opción múltiple: se aprueba con una consigna muy bien desarrollada o con las dos desarrolladas de manera aceptable. Tenés un solo intento y tiempo hasta las 10:30, contado por el servidor. Todo se guarda solo mientras escribís: si se corta internet o recargás, volvés a encontrar tus respuestas. Cuando termines, presioná «Entregar» y confirmá.',
  '2026-11-16 08:35:00-03', '2026-11-16 10:30:00-03', 120, 1, false, true, 2, array['parcial-1-2026']
);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-1-2026'), 'single_choice', '¿Por qué Bleuler reemplaza el nombre «demencia precoz» por «el grupo de las esquizofrenias»?', 0.5, 1);
insert into exam_private.question_options (question_id, label, is_correct, position)
select currval(pg_get_serial_sequence('exam_private.questions', 'id')), label, is_correct, pos
from (values
  ('Porque encuentra la lesión cerebral que Kraepelin suponía, y con ella puede clasificar por la causa', false, 1),
  ('Porque ni el comienzo es siempre precoz ni el desenlace siempre demencial: define el grupo por la escisión de las funciones psíquicas y no por cómo termina', true, 2),
  ('Porque la considera una reacción comprensible a las vivencias del paciente, y no una enfermedad', false, 3),
  ('Porque vuelve a la idea de una sola locura con variedades, como en el paradigma de la alienación mental', false, 4)
) as o(label, is_correct, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-1-2026'), 'single_choice', '¿Qué distingue Jaspers con el par comprender / explicar?', 0.5, 2);
insert into exam_private.question_options (question_id, label, is_correct, position)
select currval(pg_get_serial_sequence('exam_private.questions', 'id')), label, is_correct, pos
from (values
  ('Comprender es captar desde dentro cómo lo psíquico surge de lo psíquico; explicar es establecer conexiones causales objetivas, desde fuera', true, 1),
  ('Comprender es interpretar el sentido inconsciente del síntoma; explicar es describirlo tal como aparece', false, 2),
  ('Comprender corresponde al diagnóstico y explicar al tratamiento', false, 3),
  ('Comprender es lo propio de la psicología normal; explicar, lo propio de la psicopatología', false, 4)
) as o(label, is_correct, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-1-2026'), 'single_choice', 'En el caso de la señora con delirio de celos de la 16.ª conferencia, ¿qué hace el psicoanálisis que la psiquiatría no hace?', 0.5, 3);
insert into exam_private.question_options (question_id, label, is_correct, position)
select currval(pg_get_serial_sequence('exam_private.questions', 'id')), label, is_correct, pos
from (values
  ('Descarta la herencia como factor y la reemplaza por una causa traumática', false, 1),
  ('Consigue un diagnóstico más preciso, que distingue el delirio de celos de la paranoia', false, 2),
  ('Relaciona el contenido del delirio con la historia de la paciente: un enamoramiento inconsciente del yerno, aliviado al atribuirle la infidelidad al marido', true, 3),
  ('Hace desaparecer el delirio en dos entrevistas, mostrando que el síntoma no tenía importancia', false, 4)
) as o(label, is_correct, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-1-2026'), 'single_choice', '¿Qué rectifica Freud en «Mis tesis sobre el papel de la sexualidad en la etiología de las neurosis» (1906)?', 0.5, 4);
insert into exam_private.question_options (question_id, label, is_correct, position)
select currval(pg_get_serial_sequence('exam_private.questions', 'id')), label, is_correct, pos
from (values
  ('Abandona la sexualidad infantil como factor y ubica la causa en la vida sexual del adulto', false, 1),
  ('Reconoce que muchas escenas de seducción eran fantasías defensivas, y el acento pasa a la constitución sexual y a la represión', true, 2),
  ('Acepta la degeneración hereditaria como causa principal, y deja la sexualidad como factor desencadenante', false, 3),
  ('Sostiene que la seducción es la causa de todas las neurosis, y no sólo de la histeria', false, 4)
) as o(label, is_correct, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-1-2026'), 'single_choice', 'En la primera inversión dialéctica que Lacan lee en el caso Dora, ¿qué le señala Freud a Dora?', 0.5, 5);
insert into exam_private.question_options (question_id, label, is_correct, position)
select currval(pg_get_serial_sequence('exam_private.questions', 'id')), label, is_correct, pos
from (values
  ('Que está enamorada del señor K., aunque lo niegue', false, 1),
  ('Que su tos expresa una fantasía de satisfacción sexual por la boca', false, 2),
  ('Que lo que siente por su padre lo repite en la transferencia con Freud', false, 3),
  ('Qué parte tiene ella misma en el desorden del que se queja', true, 4)
) as o(label, is_correct, pos);

insert into exam_private.rubrics (exam_id, title, version, is_active)
values ((select id from exam_private.exams where slug = 'recup-1-2026'), 'Rúbrica · Recuperatorio · Primer parcial', 1, true);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-1-2026'), 'essay', 'Consigna A1 · De la demencia precoz a las esquizofrenias. Explicá con qué criterio Kraepelin define la demencia precoz y qué cambia cuando Bleuler la convierte en el grupo de las esquizofrenias. Desarrollá los dos pares de síntomas de Bleuler y explicá para qué recurre a Freud.', 3.75, 6);
insert into exam_private.rubric_criteria (rubric_id, question_id, title, description, max_points, position)
select (select id from exam_private.rubrics where exam_id = (select id from exam_private.exams where slug = 'recup-1-2026') and is_active), currval(pg_get_serial_sequence('exam_private.questions', 'id')), title, description, pts, pos
from (values
  ('Kraepelin', 'Clasifica por el curso y el desenlace; la causa orgánica se supone y no se encuentra.', 0.75, 1),
  ('Bleuler', 'El plural, la escisión como rasgo central; el desenlace demencial ya no define.', 0.75, 2),
  ('Fundamentales / accesorios', 'Responde a la especificidad clínica.', 0.75, 3),
  ('Primarios / secundarios', 'Responde al mecanismo; lo secundario como elaboración psicológica, donde entra Freud.', 1, 4),
  ('Precisión', 'Precisión de conceptos y autores.', 0.5, 5)
) as c(title, description, pts, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-1-2026'), 'essay', 'Consigna A2 · El sentido del síntoma y sus límites. Jaspers distingue comprender y explicar, y pone un límite a la comprensión. Freud, en la 16.ª conferencia, sostiene que el síntoma tiene sentido. Compará las dos posiciones: qué entiende cada uno por sentido y hasta dónde llega. Ilustrá con el caso de la señora celosa.', 3.75, 7);
insert into exam_private.rubric_criteria (rubric_id, question_id, title, description, max_points, position)
select (select id from exam_private.rubrics where exam_id = (select id from exam_private.exams where slug = 'recup-1-2026') and is_active), currval(pg_get_serial_sequence('exam_private.questions', 'id')), title, description, pts, pos
from (values
  ('Jaspers', 'Comprender y explicar, y el límite de lo comprensible, donde se pasa a explicar.', 1, 1),
  ('Freud', 'El síntoma tiene sentido y se vincula con la historia del paciente; ese sentido es inconsciente.', 1, 2),
  ('Contraste', 'Para Freud el sentido sigue donde para Jaspers la comprensión se detiene.', 0.75, 3),
  ('El caso', 'Forma (delirio de celos) y contenido (el yerno), y por qué la psiquiatría se queda en la forma.', 0.75, 4),
  ('Precisión', 'Precisión de conceptos y autores.', 0.25, 5)
) as c(title, description, pts, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-1-2026'), 'essay', 'Consigna A3 · El síntoma histérico en Dora. Tomá un síntoma de Dora (la tos o la afonía) y explicalo con la fórmula de «Las fantasías histéricas y su relación con la bisexualidad» (1908): qué mociones se enfrentan y qué fantasía expresa. Después explicá qué agrega la lectura de Lacan sobre el lugar de la señora K.', 3.75, 8);
insert into exam_private.rubric_criteria (rubric_id, question_id, title, description, max_points, position)
select (select id from exam_private.rubrics where exam_id = (select id from exam_private.exams where slug = 'recup-1-2026') and is_active), currval(pg_get_serial_sequence('exam_private.questions', 'id')), title, description, pts, pos
from (values
  ('La fórmula de 1908', 'El síntoma como compromiso entre una moción que busca expresarse y otra que la sofoca.', 0.75, 1),
  ('Aplicación', 'Aplica la fórmula a un síntoma con la fantasía que expresa (afonía y ausencias del señor K., o tos y satisfacción por la boca).', 1, 2),
  ('Lacan', 'Las inversiones dialécticas y el prejuicio de Freud.', 0.75, 3),
  ('La señora K.', 'La señora K. como pregunta por la feminidad, y no como rival.', 0.75, 4),
  ('Precisión', 'Precisión de conceptos y autores.', 0.5, 5)
) as c(title, description, pts, pos);

-- Recuperatorio · Segundo parcial
insert into exam_private.exams (
  public_id, slug, course_id, title, instructions, opens_at, closes_at,
  duration_minutes, max_attempts, published, grading_enabled, essays_to_answer, recovers
) values (
  '0f83331d-8e9e-46a5-b8a9-75b1137d371f', 'recup-2-2026', '12209', 'Recuperatorio · Segundo parcial', 'Recuperatorio del segundo parcial de Psicopatología I: clases 6 a 8. Primero hay cinco preguntas de opción múltiple, con una sola respuesta correcta cada una (0,5 puntos cada una). Al final hay tres consignas para desarrollar: elegí dos y dejá la otra en blanco (3,75 puntos cada una). Para aprobar no alcanza con la opción múltiple: se aprueba con una consigna muy bien desarrollada o con las dos desarrolladas de manera aceptable. Tenés un solo intento y tiempo hasta las 10:30, contado por el servidor. Todo se guarda solo mientras escribís: si se corta internet o recargás, volvés a encontrar tus respuestas. Cuando termines, presioná «Entregar» y confirmá.',
  '2026-11-16 08:35:00-03', '2026-11-16 10:30:00-03', 120, 1, false, true, 2, array['parcial-2-2026']
);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-2-2026'), 'single_choice', 'Según «Inhibición, síntoma y angustia», ¿qué hace el aislamiento en la neurosis obsesiva?', 0.5, 1);
insert into exam_private.question_options (question_id, label, is_correct, position)
select currval(pg_get_serial_sequence('exam_private.questions', 'id')), label, is_correct, pos
from (values
  ('Hace como si lo ocurrido no hubiera sucedido, mediante un segundo acto que cancela al primero', false, 1),
  ('Después de una vivencia o un pensamiento penoso, intercala una pausa en la que nada debe ocurrir y corta sus nexos asociativos', true, 2),
  ('Reemplaza la moción hostil por la actitud opuesta, como la escrupulosidad o la compasión', false, 3),
  ('Traslada la intensidad afectiva a una representación en apariencia insignificante', false, 4)
) as o(label, is_correct, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-2-2026'), 'single_choice', '¿Sobre quiénes teme el Hombre de las Ratas que se aplique el castigo de las ratas?', 0.5, 2);
insert into exam_private.question_options (question_id, label, is_correct, position)
select currval(pg_get_serial_sequence('exam_private.questions', 'id')), label, is_correct, pos
from (values
  ('Sobre él mismo y sobre el capitán que le contó el castigo', false, 1),
  ('Sobre su madre y su hermana, a quienes cree haber dañado de niño', false, 2),
  ('Sobre la dama que ama y sobre su padre, que había muerto años antes', true, 3),
  ('Sobre el teniente al que le debe el dinero de los anteojos', false, 4)
) as o(label, is_correct, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-2-2026'), 'single_choice', '¿Qué moción reprime Juanito, según «Inhibición, síntoma y angustia»?', 0.5, 3);
insert into exam_private.question_options (question_id, label, is_correct, position)
select currval(pg_get_serial_sequence('exam_private.questions', 'id')), label, is_correct, pos
from (values
  ('Una moción hostil hacia el padre, su rival frente a la madre', true, 1),
  ('Una moción tierna y pasiva hacia el padre, que lo pondría en posición femenina', false, 2),
  ('Una moción hostil hacia la madre, que lo deja solo con el nacimiento de Hanna', false, 3),
  ('El deseo sexual hacia su hermana Hanna, que el caballo representa', false, 4)
) as o(label, is_correct, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-2-2026'), 'single_choice', '¿Qué distingue Freud entre inhibición y síntoma?', 0.5, 4);
insert into exam_private.question_options (question_id, label, is_correct, position)
select currval(pg_get_serial_sequence('exam_private.questions', 'id')), label, is_correct, pos
from (values
  ('La inhibición es consciente y el síntoma inconsciente', false, 1),
  ('La inhibición es una limitación de una función del yo; el síntoma, el indicio y el sustituto de una satisfacción pulsional que no se produjo', true, 2),
  ('La inhibición es propia de la fobia y el síntoma, de la neurosis obsesiva', false, 3),
  ('La inhibición produce angustia y el síntoma la descarga', false, 4)
) as o(label, is_correct, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-2-2026'), 'single_choice', '¿Qué lugar le da Freud a la formación delirante en la paranoia de Schreber?', 0.5, 5);
insert into exam_private.question_options (question_id, label, is_correct, position)
select currval(pg_get_serial_sequence('exam_private.questions', 'id')), label, is_correct, pos
from (values
  ('Es el producto patológico primario, la expresión directa de la enfermedad', false, 1),
  ('Es una defensa puesta en marcha por la angustia señal, como en la fobia', false, 2),
  ('Es el resultado de una regresión a la fase anal-sádica, como el síntoma obsesivo', false, 3),
  ('Es un intento de restablecimiento, una reconstrucción del mundo después del retiro de la libido', true, 4)
) as o(label, is_correct, pos);

insert into exam_private.rubrics (exam_id, title, version, is_active)
values ((select id from exam_private.exams where slug = 'recup-2-2026'), 'Rúbrica · Recuperatorio · Segundo parcial', 1, true);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-2-2026'), 'essay', 'Consigna B1 · Las técnicas del yo en la neurosis obsesiva. En 1926 Freud describe dos técnicas que el yo obsesivo usa como sustitutos de la represión: la anulación y el aislamiento. Explicá cada una, qué tienen que ver con la prohibición de tocar y por qué Freud las llama sustitutos de la represión. Ilustrá con un episodio del Hombre de las Ratas.', 3.75, 6);
insert into exam_private.rubric_criteria (rubric_id, question_id, title, description, max_points, position)
select (select id from exam_private.rubrics where exam_id = (select id from exam_private.exams where slug = 'recup-2-2026') and is_active), currval(pg_get_serial_sequence('exam_private.questions', 'id')), title, description, pts, pos
from (values
  ('Anulación', 'Un segundo acto cancela al primero: «hacer que no haya ocurrido».', 0.75, 1),
  ('Aislamiento', 'La pausa, el corte de los nexos, el afecto separado de la representación.', 0.75, 2),
  ('Tabú de contacto', 'Aislar es impedir que los pensamientos «se toquen».', 0.75, 3),
  ('Sustitutos de la represión', 'El contenido no se olvida: se desconecta o se cancela.', 0.75, 4),
  ('El caso', 'Un episodio del caso bien articulado con la técnica (por ejemplo, la piedra en el camino de la dama).', 0.75, 5)
) as c(title, description, pts, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-2-2026'), 'essay', 'Consigna B2 · Cómo se construye la fobia de Juanito. Explicá cómo se forma el síntoma fóbico de Juanito: qué se reprime, qué se sustituye por qué y por qué Freud dice que la fobia cambia un peligro pulsional interno por un peligro externo. ¿Qué gana el yo con ese cambio y qué le cuesta?', 3.75, 7);
insert into exam_private.rubric_criteria (rubric_id, question_id, title, description, max_points, position)
select (select id from exam_private.rubrics where exam_id = (select id from exam_private.exams where slug = 'recup-2-2026') and is_active), currval(pg_get_serial_sequence('exam_private.questions', 'id')), title, description, pts, pos
from (values
  ('Lo reprimido', 'La moción hostil hacia el padre, ante la angustia de castración.', 0.75, 1),
  ('La sustitución', 'El padre por el caballo; el castigo temido, desfigurado como ser mordido.', 1, 2),
  ('Interno y externo', 'El peligro pulsional convertido en un peligro externo que se percibe.', 0.75, 3),
  ('Ganancia y costo', 'Se puede evitar; el costo es la inhibición (no salir a la calle).', 0.75, 4),
  ('Precisión', 'Precisión de conceptos.', 0.5, 5)
) as c(title, description, pts, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-2-2026'), 'essay', 'Consigna B3 · Las situaciones de peligro. En «Inhibición, síntoma y angustia» Freud ordena las situaciones de peligro que provocan angustia a lo largo del desarrollo. Explicá la serie y ubicá en ella la histeria, la fobia y la neurosis obsesiva. ¿Por qué dice que cada situación no desaparece del todo cuando aparece la siguiente?', 3.75, 8);
insert into exam_private.rubric_criteria (rubric_id, question_id, title, description, max_points, position)
select (select id from exam_private.rubrics where exam_id = (select id from exam_private.exams where slug = 'recup-2-2026') and is_active), currval(pg_get_serial_sequence('exam_private.questions', 'id')), title, description, pts, pos
from (values
  ('Angustia señal', 'El yo la produce ante una situación de peligro.', 0.5, 1),
  ('La serie', 'En orden: desvalimiento, pérdida del objeto, pérdida del amor, castración, superyó.', 1, 2),
  ('Las tres neurosis', 'Histeria (pérdida del amor), fobia (castración) y neurosis obsesiva (superyó).', 1, 3),
  ('Persistencia', 'Las situaciones anteriores persisten junto a las nuevas y pueden volver a activarse.', 0.75, 4),
  ('Precisión', 'Precisión de conceptos.', 0.5, 5)
) as c(title, description, pts, pos);

-- Recuperatorio de los dos · Parte A, primer parcial
insert into exam_private.exams (
  public_id, slug, course_id, title, instructions, opens_at, closes_at,
  duration_minutes, max_attempts, published, grading_enabled, essays_to_answer, recovers
) values (
  'cef64775-d476-48d3-8c34-f53227e0370a', 'recup-ambos-a-2026', '12209', 'Recuperatorio de los dos · Parte A, primer parcial', 'Recuperatorio de los dos parciales · Parte A: recupera el primer parcial (clases 1 a 5). Esta parte tiene su propia nota; la parte B se rinde aparte, en otra entrada desde el Campus. Tenés hasta las 10:30 para las dos partes: calculá una hora para cada una. Hay cinco preguntas de opción múltiple (0,5 puntos cada una) y tres consignas: elegí una sola y dejá las otras en blanco (7,5 puntos). Para aprobar esta parte, la consigna tiene que estar bien desarrollada. Cuando entregues, salí del navegador seguro y volvé al Campus para abrir la parte B. Tenés un solo intento y tiempo hasta las 10:30, contado por el servidor. Todo se guarda solo mientras escribís: si se corta internet o recargás, volvés a encontrar tus respuestas. Cuando termines, presioná «Entregar» y confirmá.',
  '2026-11-16 08:35:00-03', '2026-11-16 10:30:00-03', 120, 1, false, true, 1, array['parcial-1-2026', 'parcial-2-2026']
);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-ambos-a-2026'), 'single_choice', '¿Por qué Bleuler reemplaza el nombre «demencia precoz» por «el grupo de las esquizofrenias»?', 0.5, 1);
insert into exam_private.question_options (question_id, label, is_correct, position)
select currval(pg_get_serial_sequence('exam_private.questions', 'id')), label, is_correct, pos
from (values
  ('Porque encuentra la lesión cerebral que Kraepelin suponía, y con ella puede clasificar por la causa', false, 1),
  ('Porque ni el comienzo es siempre precoz ni el desenlace siempre demencial: define el grupo por la escisión de las funciones psíquicas y no por cómo termina', true, 2),
  ('Porque la considera una reacción comprensible a las vivencias del paciente, y no una enfermedad', false, 3),
  ('Porque vuelve a la idea de una sola locura con variedades, como en el paradigma de la alienación mental', false, 4)
) as o(label, is_correct, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-ambos-a-2026'), 'single_choice', '¿Qué distingue Jaspers con el par comprender / explicar?', 0.5, 2);
insert into exam_private.question_options (question_id, label, is_correct, position)
select currval(pg_get_serial_sequence('exam_private.questions', 'id')), label, is_correct, pos
from (values
  ('Comprender es captar desde dentro cómo lo psíquico surge de lo psíquico; explicar es establecer conexiones causales objetivas, desde fuera', true, 1),
  ('Comprender es interpretar el sentido inconsciente del síntoma; explicar es describirlo tal como aparece', false, 2),
  ('Comprender corresponde al diagnóstico y explicar al tratamiento', false, 3),
  ('Comprender es lo propio de la psicología normal; explicar, lo propio de la psicopatología', false, 4)
) as o(label, is_correct, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-ambos-a-2026'), 'single_choice', 'En el caso de la señora con delirio de celos de la 16.ª conferencia, ¿qué hace el psicoanálisis que la psiquiatría no hace?', 0.5, 3);
insert into exam_private.question_options (question_id, label, is_correct, position)
select currval(pg_get_serial_sequence('exam_private.questions', 'id')), label, is_correct, pos
from (values
  ('Descarta la herencia como factor y la reemplaza por una causa traumática', false, 1),
  ('Consigue un diagnóstico más preciso, que distingue el delirio de celos de la paranoia', false, 2),
  ('Relaciona el contenido del delirio con la historia de la paciente: un enamoramiento inconsciente del yerno, aliviado al atribuirle la infidelidad al marido', true, 3),
  ('Hace desaparecer el delirio en dos entrevistas, mostrando que el síntoma no tenía importancia', false, 4)
) as o(label, is_correct, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-ambos-a-2026'), 'single_choice', '¿Qué rectifica Freud en «Mis tesis sobre el papel de la sexualidad en la etiología de las neurosis» (1906)?', 0.5, 4);
insert into exam_private.question_options (question_id, label, is_correct, position)
select currval(pg_get_serial_sequence('exam_private.questions', 'id')), label, is_correct, pos
from (values
  ('Abandona la sexualidad infantil como factor y ubica la causa en la vida sexual del adulto', false, 1),
  ('Reconoce que muchas escenas de seducción eran fantasías defensivas, y el acento pasa a la constitución sexual y a la represión', true, 2),
  ('Acepta la degeneración hereditaria como causa principal, y deja la sexualidad como factor desencadenante', false, 3),
  ('Sostiene que la seducción es la causa de todas las neurosis, y no sólo de la histeria', false, 4)
) as o(label, is_correct, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-ambos-a-2026'), 'single_choice', 'En la primera inversión dialéctica que Lacan lee en el caso Dora, ¿qué le señala Freud a Dora?', 0.5, 5);
insert into exam_private.question_options (question_id, label, is_correct, position)
select currval(pg_get_serial_sequence('exam_private.questions', 'id')), label, is_correct, pos
from (values
  ('Que está enamorada del señor K., aunque lo niegue', false, 1),
  ('Que su tos expresa una fantasía de satisfacción sexual por la boca', false, 2),
  ('Que lo que siente por su padre lo repite en la transferencia con Freud', false, 3),
  ('Qué parte tiene ella misma en el desorden del que se queja', true, 4)
) as o(label, is_correct, pos);

insert into exam_private.rubrics (exam_id, title, version, is_active)
values ((select id from exam_private.exams where slug = 'recup-ambos-a-2026'), 'Rúbrica · Recuperatorio de los dos · Parte A, primer parcial', 1, true);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-ambos-a-2026'), 'essay', 'Consigna A1 · De la demencia precoz a las esquizofrenias. Explicá con qué criterio Kraepelin define la demencia precoz y qué cambia cuando Bleuler la convierte en el grupo de las esquizofrenias. Desarrollá los dos pares de síntomas de Bleuler y explicá para qué recurre a Freud.', 7.5, 6);
insert into exam_private.rubric_criteria (rubric_id, question_id, title, description, max_points, position)
select (select id from exam_private.rubrics where exam_id = (select id from exam_private.exams where slug = 'recup-ambos-a-2026') and is_active), currval(pg_get_serial_sequence('exam_private.questions', 'id')), title, description, pts, pos
from (values
  ('Kraepelin', 'Clasifica por el curso y el desenlace; la causa orgánica se supone y no se encuentra.', 1.5, 1),
  ('Bleuler', 'El plural, la escisión como rasgo central; el desenlace demencial ya no define.', 1.5, 2),
  ('Fundamentales / accesorios', 'Responde a la especificidad clínica.', 1.5, 3),
  ('Primarios / secundarios', 'Responde al mecanismo; lo secundario como elaboración psicológica, donde entra Freud.', 2, 4),
  ('Precisión', 'Precisión de conceptos y autores.', 1, 5)
) as c(title, description, pts, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-ambos-a-2026'), 'essay', 'Consigna A2 · El sentido del síntoma y sus límites. Jaspers distingue comprender y explicar, y pone un límite a la comprensión. Freud, en la 16.ª conferencia, sostiene que el síntoma tiene sentido. Compará las dos posiciones: qué entiende cada uno por sentido y hasta dónde llega. Ilustrá con el caso de la señora celosa.', 7.5, 7);
insert into exam_private.rubric_criteria (rubric_id, question_id, title, description, max_points, position)
select (select id from exam_private.rubrics where exam_id = (select id from exam_private.exams where slug = 'recup-ambos-a-2026') and is_active), currval(pg_get_serial_sequence('exam_private.questions', 'id')), title, description, pts, pos
from (values
  ('Jaspers', 'Comprender y explicar, y el límite de lo comprensible, donde se pasa a explicar.', 2, 1),
  ('Freud', 'El síntoma tiene sentido y se vincula con la historia del paciente; ese sentido es inconsciente.', 2, 2),
  ('Contraste', 'Para Freud el sentido sigue donde para Jaspers la comprensión se detiene.', 1.5, 3),
  ('El caso', 'Forma (delirio de celos) y contenido (el yerno), y por qué la psiquiatría se queda en la forma.', 1.5, 4),
  ('Precisión', 'Precisión de conceptos y autores.', 0.5, 5)
) as c(title, description, pts, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-ambos-a-2026'), 'essay', 'Consigna A3 · El síntoma histérico en Dora. Tomá un síntoma de Dora (la tos o la afonía) y explicalo con la fórmula de «Las fantasías histéricas y su relación con la bisexualidad» (1908): qué mociones se enfrentan y qué fantasía expresa. Después explicá qué agrega la lectura de Lacan sobre el lugar de la señora K.', 7.5, 8);
insert into exam_private.rubric_criteria (rubric_id, question_id, title, description, max_points, position)
select (select id from exam_private.rubrics where exam_id = (select id from exam_private.exams where slug = 'recup-ambos-a-2026') and is_active), currval(pg_get_serial_sequence('exam_private.questions', 'id')), title, description, pts, pos
from (values
  ('La fórmula de 1908', 'El síntoma como compromiso entre una moción que busca expresarse y otra que la sofoca.', 1.5, 1),
  ('Aplicación', 'Aplica la fórmula a un síntoma con la fantasía que expresa (afonía y ausencias del señor K., o tos y satisfacción por la boca).', 2, 2),
  ('Lacan', 'Las inversiones dialécticas y el prejuicio de Freud.', 1.5, 3),
  ('La señora K.', 'La señora K. como pregunta por la feminidad, y no como rival.', 1.5, 4),
  ('Precisión', 'Precisión de conceptos y autores.', 1, 5)
) as c(title, description, pts, pos);

-- Recuperatorio de los dos · Parte B, segundo parcial
insert into exam_private.exams (
  public_id, slug, course_id, title, instructions, opens_at, closes_at,
  duration_minutes, max_attempts, published, grading_enabled, essays_to_answer, recovers
) values (
  '9479a5ee-550b-4689-8a68-c219fd9347af', 'recup-ambos-b-2026', '12209', 'Recuperatorio de los dos · Parte B, segundo parcial', 'Recuperatorio de los dos parciales · Parte B: recupera el segundo parcial (clases 6 a 8). Esta parte tiene su propia nota; la parte A se rinde aparte, en otra entrada desde el Campus. Tenés hasta las 10:30 para las dos partes: calculá una hora para cada una. Hay cinco preguntas de opción múltiple (0,5 puntos cada una) y tres consignas: elegí una sola y dejá las otras en blanco (7,5 puntos). Para aprobar esta parte, la consigna tiene que estar bien desarrollada. Cuando entregues, salí del navegador seguro y volvé al Campus para abrir la parte A. Tenés un solo intento y tiempo hasta las 10:30, contado por el servidor. Todo se guarda solo mientras escribís: si se corta internet o recargás, volvés a encontrar tus respuestas. Cuando termines, presioná «Entregar» y confirmá.',
  '2026-11-16 08:35:00-03', '2026-11-16 10:30:00-03', 120, 1, false, true, 1, array['parcial-1-2026', 'parcial-2-2026']
);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-ambos-b-2026'), 'single_choice', 'Según «Inhibición, síntoma y angustia», ¿qué hace el aislamiento en la neurosis obsesiva?', 0.5, 1);
insert into exam_private.question_options (question_id, label, is_correct, position)
select currval(pg_get_serial_sequence('exam_private.questions', 'id')), label, is_correct, pos
from (values
  ('Hace como si lo ocurrido no hubiera sucedido, mediante un segundo acto que cancela al primero', false, 1),
  ('Después de una vivencia o un pensamiento penoso, intercala una pausa en la que nada debe ocurrir y corta sus nexos asociativos', true, 2),
  ('Reemplaza la moción hostil por la actitud opuesta, como la escrupulosidad o la compasión', false, 3),
  ('Traslada la intensidad afectiva a una representación en apariencia insignificante', false, 4)
) as o(label, is_correct, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-ambos-b-2026'), 'single_choice', '¿Sobre quiénes teme el Hombre de las Ratas que se aplique el castigo de las ratas?', 0.5, 2);
insert into exam_private.question_options (question_id, label, is_correct, position)
select currval(pg_get_serial_sequence('exam_private.questions', 'id')), label, is_correct, pos
from (values
  ('Sobre él mismo y sobre el capitán que le contó el castigo', false, 1),
  ('Sobre su madre y su hermana, a quienes cree haber dañado de niño', false, 2),
  ('Sobre la dama que ama y sobre su padre, que había muerto años antes', true, 3),
  ('Sobre el teniente al que le debe el dinero de los anteojos', false, 4)
) as o(label, is_correct, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-ambos-b-2026'), 'single_choice', '¿Qué moción reprime Juanito, según «Inhibición, síntoma y angustia»?', 0.5, 3);
insert into exam_private.question_options (question_id, label, is_correct, position)
select currval(pg_get_serial_sequence('exam_private.questions', 'id')), label, is_correct, pos
from (values
  ('Una moción hostil hacia el padre, su rival frente a la madre', true, 1),
  ('Una moción tierna y pasiva hacia el padre, que lo pondría en posición femenina', false, 2),
  ('Una moción hostil hacia la madre, que lo deja solo con el nacimiento de Hanna', false, 3),
  ('El deseo sexual hacia su hermana Hanna, que el caballo representa', false, 4)
) as o(label, is_correct, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-ambos-b-2026'), 'single_choice', '¿Qué distingue Freud entre inhibición y síntoma?', 0.5, 4);
insert into exam_private.question_options (question_id, label, is_correct, position)
select currval(pg_get_serial_sequence('exam_private.questions', 'id')), label, is_correct, pos
from (values
  ('La inhibición es consciente y el síntoma inconsciente', false, 1),
  ('La inhibición es una limitación de una función del yo; el síntoma, el indicio y el sustituto de una satisfacción pulsional que no se produjo', true, 2),
  ('La inhibición es propia de la fobia y el síntoma, de la neurosis obsesiva', false, 3),
  ('La inhibición produce angustia y el síntoma la descarga', false, 4)
) as o(label, is_correct, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-ambos-b-2026'), 'single_choice', '¿Qué lugar le da Freud a la formación delirante en la paranoia de Schreber?', 0.5, 5);
insert into exam_private.question_options (question_id, label, is_correct, position)
select currval(pg_get_serial_sequence('exam_private.questions', 'id')), label, is_correct, pos
from (values
  ('Es el producto patológico primario, la expresión directa de la enfermedad', false, 1),
  ('Es una defensa puesta en marcha por la angustia señal, como en la fobia', false, 2),
  ('Es el resultado de una regresión a la fase anal-sádica, como el síntoma obsesivo', false, 3),
  ('Es un intento de restablecimiento, una reconstrucción del mundo después del retiro de la libido', true, 4)
) as o(label, is_correct, pos);

insert into exam_private.rubrics (exam_id, title, version, is_active)
values ((select id from exam_private.exams where slug = 'recup-ambos-b-2026'), 'Rúbrica · Recuperatorio de los dos · Parte B, segundo parcial', 1, true);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-ambos-b-2026'), 'essay', 'Consigna B1 · Las técnicas del yo en la neurosis obsesiva. En 1926 Freud describe dos técnicas que el yo obsesivo usa como sustitutos de la represión: la anulación y el aislamiento. Explicá cada una, qué tienen que ver con la prohibición de tocar y por qué Freud las llama sustitutos de la represión. Ilustrá con un episodio del Hombre de las Ratas.', 7.5, 6);
insert into exam_private.rubric_criteria (rubric_id, question_id, title, description, max_points, position)
select (select id from exam_private.rubrics where exam_id = (select id from exam_private.exams where slug = 'recup-ambos-b-2026') and is_active), currval(pg_get_serial_sequence('exam_private.questions', 'id')), title, description, pts, pos
from (values
  ('Anulación', 'Un segundo acto cancela al primero: «hacer que no haya ocurrido».', 1.5, 1),
  ('Aislamiento', 'La pausa, el corte de los nexos, el afecto separado de la representación.', 1.5, 2),
  ('Tabú de contacto', 'Aislar es impedir que los pensamientos «se toquen».', 1.5, 3),
  ('Sustitutos de la represión', 'El contenido no se olvida: se desconecta o se cancela.', 1.5, 4),
  ('El caso', 'Un episodio del caso bien articulado con la técnica (por ejemplo, la piedra en el camino de la dama).', 1.5, 5)
) as c(title, description, pts, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-ambos-b-2026'), 'essay', 'Consigna B2 · Cómo se construye la fobia de Juanito. Explicá cómo se forma el síntoma fóbico de Juanito: qué se reprime, qué se sustituye por qué y por qué Freud dice que la fobia cambia un peligro pulsional interno por un peligro externo. ¿Qué gana el yo con ese cambio y qué le cuesta?', 7.5, 7);
insert into exam_private.rubric_criteria (rubric_id, question_id, title, description, max_points, position)
select (select id from exam_private.rubrics where exam_id = (select id from exam_private.exams where slug = 'recup-ambos-b-2026') and is_active), currval(pg_get_serial_sequence('exam_private.questions', 'id')), title, description, pts, pos
from (values
  ('Lo reprimido', 'La moción hostil hacia el padre, ante la angustia de castración.', 1.5, 1),
  ('La sustitución', 'El padre por el caballo; el castigo temido, desfigurado como ser mordido.', 2, 2),
  ('Interno y externo', 'El peligro pulsional convertido en un peligro externo que se percibe.', 1.5, 3),
  ('Ganancia y costo', 'Se puede evitar; el costo es la inhibición (no salir a la calle).', 1.5, 4),
  ('Precisión', 'Precisión de conceptos.', 1, 5)
) as c(title, description, pts, pos);

insert into exam_private.questions (exam_id, kind, prompt, points, position)
values ((select id from exam_private.exams where slug = 'recup-ambos-b-2026'), 'essay', 'Consigna B3 · Las situaciones de peligro. En «Inhibición, síntoma y angustia» Freud ordena las situaciones de peligro que provocan angustia a lo largo del desarrollo. Explicá la serie y ubicá en ella la histeria, la fobia y la neurosis obsesiva. ¿Por qué dice que cada situación no desaparece del todo cuando aparece la siguiente?', 7.5, 8);
insert into exam_private.rubric_criteria (rubric_id, question_id, title, description, max_points, position)
select (select id from exam_private.rubrics where exam_id = (select id from exam_private.exams where slug = 'recup-ambos-b-2026') and is_active), currval(pg_get_serial_sequence('exam_private.questions', 'id')), title, description, pts, pos
from (values
  ('Angustia señal', 'El yo la produce ante una situación de peligro.', 1, 1),
  ('La serie', 'En orden: desvalimiento, pérdida del objeto, pérdida del amor, castración, superyó.', 2, 2),
  ('Las tres neurosis', 'Histeria (pérdida del amor), fobia (castración) y neurosis obsesiva (superyó).', 2, 3),
  ('Persistencia', 'Las situaciones anteriores persisten junto a las nuevas y pueden volver a activarse.', 1.5, 4),
  ('Precisión', 'Precisión de conceptos.', 1, 5)
) as c(title, description, pts, pos);

select slug, public_id from exam_private.exams where slug in ('recup-1-2026', 'recup-2-2026', 'recup-ambos-a-2026', 'recup-ambos-b-2026') order by slug;

commit;
