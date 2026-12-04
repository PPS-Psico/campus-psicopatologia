const examParams = new URLSearchParams(location.search);
const isLocalExam = location.hostname === "localhost" || location.hostname === "127.0.0.1";
// Las prácticas por clase: la misma lista que PRACTICES en mock-api.js.
const practiceClass = ["3", "4", "6", "7", "8"].includes(examParams.get("clase"))
  ? examParams.get("clase")
  : null;

window.EXAM_CONFIG = Object.freeze({
  // El segundo parcial (02/11). El simulacro de la clase 5 ya cerró: antes de
  // las 8:35 el acceso sólo muestra cuándo se abre el parcial.
  examId: "d5a9106c-9a43-4f54-a662-211f2d2f07bd",
  // La devolución que se abre en Parcial: la del segundo parcial, ya publicado.
  feedbackExamId: "d5a9106c-9a43-4f54-a662-211f2d2f07bd",
  // Los parciales y el recuperatorio, en orden: las notas de Inicio (vista docente).
  gradeExamIds: [
    "0b2f7900-acd5-4f9c-bb47-455127829e48", "d5a9106c-9a43-4f54-a662-211f2d2f07bd",
    "a38a3540-bbda-4fd9-8d70-2c8f0c3814bb", "0f83331d-8e9e-46a5-b8a9-75b1137d371f",
    "cef64775-d476-48d3-8c34-f53227e0370a", "9479a5ee-550b-4689-8a68-c219fd9347af",
  ],
  // El recuperatorio del 16/11: cuatro versiones, en este orden. El servidor
  // deja entrar a cada estudiante sólo a la suya (exams.recovers) y la página
  // del Campus prueba en orden; quien recupera los dos rinde la parte A y
  // después la B. El equipo docente entra a todas.
  recuperatorioExamIds: [
    "a38a3540-bbda-4fd9-8d70-2c8f0c3814bb", // recupera el primero
    "0f83331d-8e9e-46a5-b8a9-75b1137d371f", // recupera el segundo
    "cef64775-d476-48d3-8c34-f53227e0370a", // los dos · parte A
    "9479a5ee-550b-4689-8a68-c219fd9347af", // los dos · parte B
  ],
  rehearsalExamId: "22222222-2222-4222-8222-222222222222",
  apiUrl: "https://zprvefdhcxnivdgsbpkw.supabase.co/functions/v1/exam-api",
  graderApiUrl: "https://zprvefdhcxnivdgsbpkw.supabase.co/functions/v1/grader-api",
  feedbackApiUrl: "https://zprvefdhcxnivdgsbpkw.supabase.co/functions/v1/feedback-api",
  publishableKey: "sb_publishable_RH2Gj2j_K83BPWH_LX5I_w_9BsUT8ax",
  moodleOrigin: "https://campus.uflo.edu.ar",
  requestTimeoutMs: 15000,
  contextTimeoutMs: 12000,
  requireSafeExamBrowser: true,
  allowUnsafeBrowser: isLocalExam && examParams.get("dev") === "1",
  practiceClass,
  // Si la dirección pide una práctica que esta versión no conoce, la página no
  // tiene que caer en el examen real: muestra un aviso y nada más.
  practiceRequested: examParams.has("clase"),
  // Safe Exam Browser agrega este parámetro a la URL de inicio, tomándolo del
  // enlace sebs:// que arma el Campus con la identidad ya resuelta.
  launchPass: (examParams.get("pase") || "").slice(0, 256),
  // Mesa de final: mesa-final.seb abre index.html?mesa=1. El enlace de prueba le
  // agrega prueba=1; según la plataforma SEB lo suma con & o con un segundo ?,
  // así que se busca en la dirección completa.
  mesa: examParams.has("mesa") || location.search.includes("mesa=1"),
  mesaPrueba: /[?&]prueba=1(?![0-9])/.test(location.search),
  demo: Boolean(practiceClass) || examParams.get("demo") === "1"
    || (isLocalExam && !location.search.includes("production=1")),
});
