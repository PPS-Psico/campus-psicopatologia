// Inicio: un desplegable con las notas publicadas de cada parcial (estudiante y
// nota final) y quién tiene que ir al recuperatorio. Lo ve quien figura en el
// padrón del curso. El equipo docente, que no figura, ve las listas completas
// antes de publicar, para revisarlas.
//
// Ningún nombre está escrito en esta página: el sitio es público. Las listas
// las arma el servidor y sólo llegan a quien entra desde el aula de Moodle.
import { requestMoodleContext } from "../parcial/api.js?v=4";
import { GraderApi } from "../docentes/api.js?v=5";
import { crear, devolucionPropia, pintarListaNotas } from "./devolucion-vista.js?v=5";

const config = window.EXAM_CONFIG ?? {};
const $ = (id) => document.getElementById(id);

// Los parciales del cuatrimestre, en orden. La vista docente pide cada uno.
const PARCIALES = (config.gradeExamIds ?? [config.feedbackExamId ?? config.examId]).filter(Boolean);

async function listaDocente() {
  try {
    const context = await requestMoodleContext(config);
    const grader = new GraderApi(config);
    await grader.login(context);
    const filas = [];
    let recuperatorio = [];
    let pendientes = false;
    for (const examId of PARCIALES) {
      const datos = await grader.overview(examId);
      for (const a of datos.attempts ?? []) {
        filas.push({ examTitle: datos.examTitle, studentName: a.studentName, finalScore: a.finalScore });
        if (a.gradingStatus !== "published") pendientes = true;
      }
      recuperatorio = datos.recuperatorio ?? recuperatorio;
    }
    return {
      filas,
      recuperatorio,
      nota: pendientes ? "Vista docente: el curso ve cada lista recién cuando se publica." : "",
    };
  } catch {
    return null;
  }
}

// Una tabla por parcial, en el orden en que llegan (del primero al último).
function pintarTablas(destino, filas, propio) {
  destino.replaceChildren();
  const porParcial = new Map();
  for (const f of filas) {
    const titulo = f.examTitle ?? "Parcial";
    if (!porParcial.has(titulo)) porParcial.set(titulo, []);
    porParcial.get(titulo).push(f);
  }
  for (const [titulo, grupo] of porParcial) {
    const bloque = crear("section", "notas-parcial__parcial");
    // Los parciales van con el nombre corto; el recuperatorio, completo, para
    // distinguir qué parcial recupera cada lista.
    bloque.append(crear("h3", "notas-parcial__subtitulo", titulo.startsWith("Recuperatorio") ? titulo : titulo.split(" · ")[0]));
    const envoltura = crear("div", "dev-tabla-wrap");
    const tabla = crear("table", "dev-tabla");
    const cabeza = crear("thead");
    const fila = crear("tr");
    const th1 = crear("th", null, "Estudiante");
    const th2 = crear("th", "num", "Nota final");
    th1.scope = "col";
    th2.scope = "col";
    fila.append(th1, th2);
    cabeza.append(fila);
    const cuerpo = crear("tbody");
    pintarListaNotas(cuerpo, grupo, propio);
    tabla.append(cabeza, cuerpo);
    envoltura.append(tabla);
    bloque.append(envoltura);
    destino.append(bloque);
  }
}

// Tres grupos: recuperan el primero, el segundo o los dos. Sólo nombres: el
// motivo (desaprobado o ausente) no se muestra al curso.
function pintarRecuperatorio(filas, propio) {
  const caja = $("recuperatorio");
  const destino = $("recuperatorio-grupos");
  if (!caja || !destino || !filas.length) return;
  const titulos = [...new Set(filas.flatMap((f) => (f.parciales ?? []).map((p) => p.examTitle)))];
  const corto = (t) => (t ?? "").split(" · ")[0].toLowerCase();
  const grupos = new Map();
  for (const f of filas) {
    const suyos = (f.parciales ?? []).map((p) => p.examTitle);
    const clave = suyos.length > 1 && suyos.length === titulos.length
      ? "Recuperan los dos parciales"
      : `Recuperan solo el ${corto(suyos[0])}`;
    if (!grupos.has(clave)) grupos.set(clave, []);
    grupos.get(clave).push(f.studentName);
  }
  const orden = [...grupos.keys()].sort((a, b) => (a.includes("los dos") ? 1 : 0) - (b.includes("los dos") ? 1 : 0) || a.localeCompare(b, "es"));
  destino.replaceChildren();
  for (const clave of orden) {
    const nombres = grupos.get(clave);
    const bloque = crear("div", "recuperatorio__grupo");
    bloque.append(crear("h4", "recuperatorio__grupo-titulo", `${clave} (${nombres.length})`));
    const lista = crear("ul", "recuperatorio__lista");
    for (const nombre of nombres) {
      const li = crear("li", null, nombre);
      if (propio && nombre === propio) li.dataset.propio = "true";
      lista.append(li);
    }
    bloque.append(lista);
    destino.append(bloque);
  }
  caja.hidden = false;
}

async function mostrar() {
  const caja = $("notas-parcial");
  if (!caja) return;
  const propia = await devolucionPropia(config);
  let filas = propia?.notas ?? [];
  let recuperatorio = propia?.recuperatorio ?? [];
  let nota = "";
  if (propia?.propia) $("notas-parcial-link").hidden = false;
  if (!propia) {
    const docente = await listaDocente();
    if (docente) ({ filas, recuperatorio, nota } = docente);
  }
  if (!filas.length && !recuperatorio.length) return;
  const propio = propia?.studentName ?? "";
  pintarTablas($("notas-parcial-tablas"), filas, propio);
  pintarRecuperatorio(recuperatorio, propio);
  $("notas-parcial-nota").textContent = nota;
  caja.hidden = false;
}

mostrar();
