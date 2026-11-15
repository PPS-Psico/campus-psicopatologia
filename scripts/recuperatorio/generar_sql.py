"""Arma cargar.sql con las cuatro versiones del recuperatorio del 16/11.

Bloque A (clases 1 a 5) y bloque B (clases 6 a 8), combinados así:

- recup-1-2026: recupera el primer parcial. Bloque A, elige 2 de 3 consignas.
- recup-2-2026: recupera el segundo. Bloque B, elige 2 de 3 consignas.
- recup-ambos-a-2026 y recup-ambos-b-2026: recupera los dos. Dos exámenes, uno
  por parcial, cada uno con su nota: 5 de opción múltiple y 1 consigna a
  elegir entre 3, que vale 7,5 (la rúbrica de 3,75 con los puntos por dos).

exams.recovers (migración 20261115120000) hace que cada estudiante entre sólo
a su versión. Se carga sin publicar; el SQL falla si un slug ya existe, así que
no duplica nada.
"""
from pathlib import Path

OPENS_AT = "2026-11-16 08:35:00-03"
CLOSES_AT = "2026-11-16 10:30:00-03"
P1, P2 = "parcial-1-2026", "parcial-2-2026"

# (consigna, opciones, índice de la correcta)
CHOICES_A = [
    (
        "¿Por qué Bleuler reemplaza el nombre «demencia precoz» por «el grupo de las esquizofrenias»?",
        [
            "Porque encuentra la lesión cerebral que Kraepelin suponía, y con ella puede clasificar por la causa",
            "Porque ni el comienzo es siempre precoz ni el desenlace siempre demencial: define el grupo por la escisión de las funciones psíquicas y no por cómo termina",
            "Porque la considera una reacción comprensible a las vivencias del paciente, y no una enfermedad",
            "Porque vuelve a la idea de una sola locura con variedades, como en el paradigma de la alienación mental",
        ],
        1,
    ),
    (
        "¿Qué distingue Jaspers con el par comprender / explicar?",
        [
            "Comprender es captar desde dentro cómo lo psíquico surge de lo psíquico; explicar es establecer conexiones causales objetivas, desde fuera",
            "Comprender es interpretar el sentido inconsciente del síntoma; explicar es describirlo tal como aparece",
            "Comprender corresponde al diagnóstico y explicar al tratamiento",
            "Comprender es lo propio de la psicología normal; explicar, lo propio de la psicopatología",
        ],
        0,
    ),
    (
        "En el caso de la señora con delirio de celos de la 16.ª conferencia, ¿qué hace el psicoanálisis que la psiquiatría no hace?",
        [
            "Descarta la herencia como factor y la reemplaza por una causa traumática",
            "Consigue un diagnóstico más preciso, que distingue el delirio de celos de la paranoia",
            "Relaciona el contenido del delirio con la historia de la paciente: un enamoramiento inconsciente del yerno, aliviado al atribuirle la infidelidad al marido",
            "Hace desaparecer el delirio en dos entrevistas, mostrando que el síntoma no tenía importancia",
        ],
        2,
    ),
    (
        "¿Qué rectifica Freud en «Mis tesis sobre el papel de la sexualidad en la etiología de las neurosis» (1906)?",
        [
            "Abandona la sexualidad infantil como factor y ubica la causa en la vida sexual del adulto",
            "Reconoce que muchas escenas de seducción eran fantasías defensivas, y el acento pasa a la constitución sexual y a la represión",
            "Acepta la degeneración hereditaria como causa principal, y deja la sexualidad como factor desencadenante",
            "Sostiene que la seducción es la causa de todas las neurosis, y no sólo de la histeria",
        ],
        1,
    ),
    (
        "En la primera inversión dialéctica que Lacan lee en el caso Dora, ¿qué le señala Freud a Dora?",
        [
            "Que está enamorada del señor K., aunque lo niegue",
            "Que su tos expresa una fantasía de satisfacción sexual por la boca",
            "Que lo que siente por su padre lo repite en la transferencia con Freud",
            "Qué parte tiene ella misma en el desorden del que se queja",
        ],
        3,
    ),
]

CHOICES_B = [
    (
        "Según «Inhibición, síntoma y angustia», ¿qué hace el aislamiento en la neurosis obsesiva?",
        [
            "Hace como si lo ocurrido no hubiera sucedido, mediante un segundo acto que cancela al primero",
            "Después de una vivencia o un pensamiento penoso, intercala una pausa en la que nada debe ocurrir y corta sus nexos asociativos",
            "Reemplaza la moción hostil por la actitud opuesta, como la escrupulosidad o la compasión",
            "Traslada la intensidad afectiva a una representación en apariencia insignificante",
        ],
        1,
    ),
    (
        "¿Sobre quiénes teme el Hombre de las Ratas que se aplique el castigo de las ratas?",
        [
            "Sobre él mismo y sobre el capitán que le contó el castigo",
            "Sobre su madre y su hermana, a quienes cree haber dañado de niño",
            "Sobre la dama que ama y sobre su padre, que había muerto años antes",
            "Sobre el teniente al que le debe el dinero de los anteojos",
        ],
        2,
    ),
    (
        "¿Qué moción reprime Juanito, según «Inhibición, síntoma y angustia»?",
        [
            "Una moción hostil hacia el padre, su rival frente a la madre",
            "Una moción tierna y pasiva hacia el padre, que lo pondría en posición femenina",
            "Una moción hostil hacia la madre, que lo deja solo con el nacimiento de Hanna",
            "El deseo sexual hacia su hermana Hanna, que el caballo representa",
        ],
        0,
    ),
    (
        "¿Qué distingue Freud entre inhibición y síntoma?",
        [
            "La inhibición es consciente y el síntoma inconsciente",
            "La inhibición es una limitación de una función del yo; el síntoma, el indicio y el sustituto de una satisfacción pulsional que no se produjo",
            "La inhibición es propia de la fobia y el síntoma, de la neurosis obsesiva",
            "La inhibición produce angustia y el síntoma la descarga",
        ],
        1,
    ),
    (
        "¿Qué lugar le da Freud a la formación delirante en la paranoia de Schreber?",
        [
            "Es el producto patológico primario, la expresión directa de la enfermedad",
            "Es una defensa puesta en marcha por la angustia señal, como en la fobia",
            "Es el resultado de una regresión a la fase anal-sádica, como el síntoma obsesivo",
            "Es un intento de restablecimiento, una reconstrucción del mundo después del retiro de la libido",
        ],
        3,
    ),
]

# (consigna, [(criterio, descripción, puntos sobre 3,75)])
ESSAYS_A = [
    (
        "Consigna A1 · De la demencia precoz a las esquizofrenias. Explicá con qué criterio Kraepelin define "
        "la demencia precoz y qué cambia cuando Bleuler la convierte en el grupo de las esquizofrenias. "
        "Desarrollá los dos pares de síntomas de Bleuler y explicá para qué recurre a Freud.",
        [
            ("Kraepelin", "Clasifica por el curso y el desenlace; la causa orgánica se supone y no se encuentra.", 0.75),
            ("Bleuler", "El plural, la escisión como rasgo central; el desenlace demencial ya no define.", 0.75),
            ("Fundamentales / accesorios", "Responde a la especificidad clínica.", 0.75),
            ("Primarios / secundarios", "Responde al mecanismo; lo secundario como elaboración psicológica, donde entra Freud.", 1),
            ("Precisión", "Precisión de conceptos y autores.", 0.5),
        ],
    ),
    (
        "Consigna A2 · El sentido del síntoma y sus límites. Jaspers distingue comprender y explicar, y pone "
        "un límite a la comprensión. Freud, en la 16.ª conferencia, sostiene que el síntoma tiene sentido. "
        "Compará las dos posiciones: qué entiende cada uno por sentido y hasta dónde llega. Ilustrá con el "
        "caso de la señora celosa.",
        [
            ("Jaspers", "Comprender y explicar, y el límite de lo comprensible, donde se pasa a explicar.", 1),
            ("Freud", "El síntoma tiene sentido y se vincula con la historia del paciente; ese sentido es inconsciente.", 1),
            ("Contraste", "Para Freud el sentido sigue donde para Jaspers la comprensión se detiene.", 0.75),
            ("El caso", "Forma (delirio de celos) y contenido (el yerno), y por qué la psiquiatría se queda en la forma.", 0.75),
            ("Precisión", "Precisión de conceptos y autores.", 0.25),
        ],
    ),
    (
        "Consigna A3 · El síntoma histérico en Dora. Tomá un síntoma de Dora (la tos o la afonía) y explicalo "
        "con la fórmula de «Las fantasías histéricas y su relación con la bisexualidad» (1908): qué mociones "
        "se enfrentan y qué fantasía expresa. Después explicá qué agrega la lectura de Lacan sobre el lugar "
        "de la señora K.",
        [
            ("La fórmula de 1908", "El síntoma como compromiso entre una moción que busca expresarse y otra que la sofoca.", 0.75),
            ("Aplicación", "Aplica la fórmula a un síntoma con la fantasía que expresa (afonía y ausencias del señor K., o tos y satisfacción por la boca).", 1),
            ("Lacan", "Las inversiones dialécticas y el prejuicio de Freud.", 0.75),
            ("La señora K.", "La señora K. como pregunta por la feminidad, y no como rival.", 0.75),
            ("Precisión", "Precisión de conceptos y autores.", 0.5),
        ],
    ),
]

ESSAYS_B = [
    (
        "Consigna B1 · Las técnicas del yo en la neurosis obsesiva. En 1926 Freud describe dos técnicas que "
        "el yo obsesivo usa como sustitutos de la represión: la anulación y el aislamiento. Explicá cada una, "
        "qué tienen que ver con la prohibición de tocar y por qué Freud las llama sustitutos de la represión. "
        "Ilustrá con un episodio del Hombre de las Ratas.",
        [
            ("Anulación", "Un segundo acto cancela al primero: «hacer que no haya ocurrido».", 0.75),
            ("Aislamiento", "La pausa, el corte de los nexos, el afecto separado de la representación.", 0.75),
            ("Tabú de contacto", "Aislar es impedir que los pensamientos «se toquen».", 0.75),
            ("Sustitutos de la represión", "El contenido no se olvida: se desconecta o se cancela.", 0.75),
            ("El caso", "Un episodio del caso bien articulado con la técnica (por ejemplo, la piedra en el camino de la dama).", 0.75),
        ],
    ),
    (
        "Consigna B2 · Cómo se construye la fobia de Juanito. Explicá cómo se forma el síntoma fóbico de "
        "Juanito: qué se reprime, qué se sustituye por qué y por qué Freud dice que la fobia cambia un "
        "peligro pulsional interno por un peligro externo. ¿Qué gana el yo con ese cambio y qué le cuesta?",
        [
            ("Lo reprimido", "La moción hostil hacia el padre, ante la angustia de castración.", 0.75),
            ("La sustitución", "El padre por el caballo; el castigo temido, desfigurado como ser mordido.", 1),
            ("Interno y externo", "El peligro pulsional convertido en un peligro externo que se percibe.", 0.75),
            ("Ganancia y costo", "Se puede evitar; el costo es la inhibición (no salir a la calle).", 0.75),
            ("Precisión", "Precisión de conceptos.", 0.5),
        ],
    ),
    (
        "Consigna B3 · Las situaciones de peligro. En «Inhibición, síntoma y angustia» Freud ordena las "
        "situaciones de peligro que provocan angustia a lo largo del desarrollo. Explicá la serie y ubicá en "
        "ella la histeria, la fobia y la neurosis obsesiva. ¿Por qué dice que cada situación no desaparece "
        "del todo cuando aparece la siguiente?",
        [
            ("Angustia señal", "El yo la produce ante una situación de peligro.", 0.5),
            ("La serie", "En orden: desvalimiento, pérdida del objeto, pérdida del amor, castración, superyó.", 1),
            ("Las tres neurosis", "Histeria (pérdida del amor), fobia (castración) y neurosis obsesiva (superyó).", 1),
            ("Persistencia", "Las situaciones anteriores persisten junto a las nuevas y pueden volver a activarse.", 0.75),
            ("Precisión", "Precisión de conceptos.", 0.5),
        ],
    ),
]

COMUN = (
    "Tenés un solo intento y tiempo hasta las 10:30, contado por el servidor. Todo se guarda solo "
    "mientras escribís: si se corta internet o recargás, volvés a encontrar tus respuestas. Cuando "
    "termines, presioná «Entregar» y confirmá."
)


def solo(n: str, clases: str) -> str:
    return (
        f"Recuperatorio del {n} parcial de Psicopatología I: clases {clases}. Primero hay cinco preguntas "
        "de opción múltiple, con una sola respuesta correcta cada una (0,5 puntos cada una). Al final hay "
        "tres consignas para desarrollar: elegí dos y dejá la otra en blanco (3,75 puntos cada una). Para "
        "aprobar no alcanza con la opción múltiple: se aprueba con una consigna muy bien desarrollada o con "
        "las dos desarrolladas de manera aceptable. " + COMUN
    )


def parte(letra: str, n: str, clases: str, otra: str) -> str:
    return (
        f"Recuperatorio de los dos parciales · Parte {letra}: recupera el {n} parcial (clases {clases}). "
        f"Esta parte tiene su propia nota; la parte {otra} se rinde aparte, en otra entrada desde el Campus. "
        "Tenés hasta las 10:30 para las dos partes: calculá una hora para cada una. Hay cinco preguntas de "
        "opción múltiple (0,5 puntos cada una) y tres consignas: elegí una sola y dejá las otras en blanco "
        "(7,5 puntos). Para aprobar esta parte, la consigna tiene que estar bien desarrollada. Cuando "
        f"entregues, salí del navegador seguro y volvé al Campus para abrir la parte {otra}. " + COMUN
    )


EXAMS = [
    dict(slug="recup-1-2026", public_id="a38a3540-bbda-4fd9-8d70-2c8f0c3814bb", title="Recuperatorio · Primer parcial", recovers=[P1],
         instructions=solo("primer", "1 a 5"), choices=CHOICES_A, essays=ESSAYS_A, factor=1, answer=2),
    dict(slug="recup-2-2026", public_id="0f83331d-8e9e-46a5-b8a9-75b1137d371f", title="Recuperatorio · Segundo parcial", recovers=[P2],
         instructions=solo("segundo", "6 a 8"), choices=CHOICES_B, essays=ESSAYS_B, factor=1, answer=2),
    dict(slug="recup-ambos-a-2026", public_id="cef64775-d476-48d3-8c34-f53227e0370a", title="Recuperatorio de los dos · Parte A, primer parcial", recovers=[P1, P2],
         instructions=parte("A", "primer", "1 a 5", "B"), choices=CHOICES_A, essays=ESSAYS_A, factor=2, answer=1),
    dict(slug="recup-ambos-b-2026", public_id="9479a5ee-550b-4689-8a68-c219fd9347af", title="Recuperatorio de los dos · Parte B, segundo parcial", recovers=[P1, P2],
         instructions=parte("B", "segundo", "6 a 8", "A"), choices=CHOICES_B, essays=ESSAYS_B, factor=2, answer=1),
]


def q(text: str) -> str:
    return "'" + text.replace("'", "''") + "'"


def num(x: float) -> str:
    return f"{x:g}"


def exam_sql(e: dict) -> list[str]:
    for _, criteria in e["essays"]:
        assert abs(sum(p for *_, p in criteria) - 3.75) < 1e-9
    for _, options, correct in e["choices"]:
        assert len(options) == 4 and 0 <= correct < 4
    # Ninguna letra concentra las correctas (el orden se mezcla igual por estudiante).
    assert len({c for *_, c in e["choices"]}) >= 3

    slug = e["slug"]
    exam = f"(select id from exam_private.exams where slug = {q(slug)})"
    recovers = "array[" + ", ".join(q(s) for s in e["recovers"]) + "]"
    lines = [
        f"-- {e['title']}",
        "insert into exam_private.exams (",
        "  public_id, slug, course_id, title, instructions, opens_at, closes_at,",
        "  duration_minutes, max_attempts, published, grading_enabled, essays_to_answer, recovers",
        ") values (",
        f"  {q(e['public_id'])}, {q(slug)}, '12209', {q(e['title'])}, {q(e['instructions'])},",
        f"  {q(OPENS_AT)}, {q(CLOSES_AT)}, 120, 1, false, true, {e['answer']}, {recovers}",
        ");",
        "",
    ]
    position = 0
    for prompt, options, correct in e["choices"]:
        position += 1
        lines += [
            "insert into exam_private.questions (exam_id, kind, prompt, points, position)",
            f"values ({exam}, 'single_choice', {q(prompt)}, 0.5, {position});",
            "insert into exam_private.question_options (question_id, label, is_correct, position)",
            "select currval(pg_get_serial_sequence('exam_private.questions', 'id')), label, is_correct, pos",
            "from (values",
            ",\n".join(
                f"  ({q(label)}, {'true' if i == correct else 'false'}, {i + 1})"
                for i, label in enumerate(options)
            ),
            ") as o(label, is_correct, pos);",
            "",
        ]
    lines += [
        "insert into exam_private.rubrics (exam_id, title, version, is_active)",
        f"values ({exam}, {q('Rúbrica · ' + e['title'])}, 1, true);",
        "",
    ]
    rubric = f"(select id from exam_private.rubrics where exam_id = {exam} and is_active)"
    for prompt, criteria in e["essays"]:
        position += 1
        lines += [
            "insert into exam_private.questions (exam_id, kind, prompt, points, position)",
            f"values ({exam}, 'essay', {q(prompt)}, {num(3.75 * e['factor'])}, {position});",
            "insert into exam_private.rubric_criteria (rubric_id, question_id, title, description, max_points, position)",
            f"select {rubric}, currval(pg_get_serial_sequence('exam_private.questions', 'id')), title, description, pts, pos",
            "from (values",
            ",\n".join(
                f"  ({q(title)}, {q(desc)}, {num(pts * e['factor'])}, {i + 1})"
                for i, (title, desc, pts) in enumerate(criteria)
            ),
            ") as c(title, description, pts, pos);",
            "",
        ]
    return lines


def build() -> str:
    lines = ["-- Generado por scripts/recuperatorio/generar_sql.py. No editar a mano.", "begin;", ""]
    for e in EXAMS:
        lines += exam_sql(e)
    slugs = ", ".join(q(e["slug"]) for e in EXAMS)
    lines += [
        f"select slug, public_id from exam_private.exams where slug in ({slugs}) order by slug;",
        "",
        "commit;",
        "",
    ]
    return "\n".join(lines)


if __name__ == "__main__":
    out = Path(__file__).with_name("cargar.sql")
    out.write_text(build(), encoding="utf-8", newline="\n")
    print(out)
