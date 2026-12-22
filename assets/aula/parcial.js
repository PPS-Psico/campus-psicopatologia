'use strict';
document.addEventListener('DOMContentLoaded',()=>{
  const $=id=>document.getElementById(id);
  const {CONFIG,PROGRAMA}=window.CAMPUS_DATA;
  $('exam-contact').href=CONFIG.forumUrl;
  $('campus-link').hidden=window.parent!==window;
  const make=(tag,text,cls)=>{
    const node=document.createElement(tag);
    node.textContent=text;
    if(cls)node.className=cls;
    return node;
  };
  for(const event of PROGRAMA.filter(e=>['parcial','recuperatorio'].includes(e.tipo))){
    const card=document.createElement('article');
    const date=CampusUI.Dates.toDate(event.fecha);
    const time=make('time',date.toLocaleDateString('es-AR',{day:'numeric',month:'long'}));
    time.dateTime=CampusUI.Dates.iso(event.fecha);
    card.append(time,make('h3',event.titulo),make('p',event.alcance||'El parcial que te corresponda'));
    const more=document.createElement('details');
    more.append(make('summary','Ver contenidos'),make('p',event.desc));
    if(event.tipo==='recuperatorio'){
      more.append(make('p','De 8:35 a 10:30. Si recuperás ambos parciales, rendís dos partes con notas independientes.'));
    }
    card.append(more);
    $('evaluacion-grid').append(card);
  }
  const tabs=[...document.querySelectorAll('.examPage .switcher a')];
  const panels=[...document.querySelectorAll('[data-panel]')];
  function show(scroll){
    const target=location.hash==='#simulacro'?$('acceso'):$(location.hash.slice(1));
    let active=target?.closest('[data-panel]')||panels[0];
    if(active.dataset.panel==='mi-devolucion' && $('mi-devolucion').hidden)active=panels[0];
    for(const pane of panels)pane.hidden=pane!==active;
    for(const tab of tabs){
      if(tab.hash==='#'+active.dataset.panel)tab.setAttribute('aria-current','page');
      else tab.removeAttribute('aria-current');
    }
    if(target?.closest('details'))target.closest('details').open=true;
    if(scroll){
      const anchor=target&&active.contains(target)&&target.id!==active.dataset.panel?target:document.querySelector('.nav')||document.querySelector('.examHead');
      requestAnimationFrame(()=>anchor.scrollIntoView({block:'start'}));
    }
  }
  function results(){
    $('results-link').hidden=$('mi-devolucion').hidden;
    show(false);
  }
  new MutationObserver(results).observe($('mi-devolucion'),{attributes:true,attributeFilter:['hidden']});
  results();
  window.addEventListener('hashchange',()=>show(true));
  if(location.hash)show(true);
});
