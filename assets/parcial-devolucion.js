// La pestaña Parcial arranca con las evaluaciones corregidas de quien entra, si
// ya se publicaron: la más reciente arriba (el recuperatorio, si lo rindió) y
// después los parciales. Si no hay nada publicado, o quien entra no rindió (el
// equipo docente, por ejemplo), la sección no aparece y la página sigue igual.
import { devolucionPropia, pintarDevolucion, crear, esFinal } from "./devolucion-vista.js?v=6";

const config = window.EXAM_CONFIG ?? {};
const destino = document.getElementById("mi-devolucion");

const rotulo = (snap) => {
  if (esFinal(snap)) return "Tu final";
  return (snap.examTitle ?? "").startsWith("Recuperatorio") ? "Tu recuperatorio corregido" : "Tu parcial corregido";
};

async function mostrar() {
  if (!destino) return;
  const datos = await devolucionPropia(config);
  const todas = datos?.todas?.length ? datos.todas : (datos?.propia ? [datos.propia] : []);
  if (!todas.length) return;
  destino.replaceChildren();
  todas.forEach((snap) => {
    const bloque = crear("div", "dev-entrega");
    pintarDevolucion(bloque, snap);
    const cabeza = bloque.querySelector(".section-head");
    if (cabeza) cabeza.prepend(crear("p", "dev-eyebrow", rotulo(snap)));
    destino.append(bloque);
  });
  destino.hidden = false;
}

mostrar();
