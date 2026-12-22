'use strict';
document.addEventListener('DOMContentLoaded',()=>{
 const $=(s,p=document)=>p.querySelector(s), all=(s,p=document)=>[...p.querySelectorAll(s)];
 const el=(tag,cls='',text='')=>{const e=document.createElement(tag);e.className=cls;e.textContent=text;return e};
 const base=new URL('../../',document.querySelector('script[src*="assets/aula/aula.js"]').src);
 const link=(name,url,cls='')=>{const e=el('a',cls,name);e.href=url.startsWith('/')?new URL(url.slice(1),base):url;return e};
 const btn=(name,fn,cls='pill')=>{const e=el('button',cls,name);e.type='button';e.onclick=fn;return e};
 const key='psicopato1-estudio-v1:';
 const get=(k,d='')=>{try{return localStorage.getItem(key+k)??d}catch{return d}};
 const set=(k,v)=>{try{localStorage.setItem(key+k,v);return true}catch{return false}};
 const pad=n=>String(n).padStart(2,'0');
 const data=window.CAMPUS_DATA;
 const brand=$('.nav__brand');
 if(brand){brand.replaceChildren(el('b','','UFLO'),el('span','','Psicopatología I'))}
 const main=$('main');
 if(window.parent!==window){
   document.body.classList.add('enMoodle');
   window.CampusUI.Embed.height=()=>Math.min(3990,Math.ceil(document.body.getBoundingClientRect().height));
   // Tras la redirección de inicio.html el referrer puede ser GitHub Pages.
   const embed=window.CampusUI.Embed;
   const originalPost=embed.post.bind(embed);
   embed.post=payload=>{
     if(payload.type!=='campusHeight')return originalPost(payload);
     const message={...payload,psiCampus:true};
     originalPost(message);
     if(!document.referrer.startsWith('https://campus.uflo.edu.ar/')){
       window.parent.postMessage(message,'https://campus.uflo.edu.ar');
     }
   };
   embed.send('aula',true);
 }
 if(!data||!main)return;
 const {PROGRAMA,CONFIG,UNIDADES}=data;
 const classes=PROGRAMA.filter(c=>c.tipo==='clase'&&c.href);
 const cls=classes.find(c=>location.pathname.endsWith('/'+c.href));
 const unit=UNIDADES.find(c=>location.pathname.endsWith('/'+c.href));
 const forum=(name='Ateneo ↗',axis='',compose=false)=>{
   const url=new URL(CONFIG.forumUrl);
   if(axis)url.searchParams.set('eje',axis);
   if(compose){url.searchParams.set('nuevo','1');url.hash='collapseAddForm'}
   const a=link(name,url.href);a.target='_blank';a.rel='noopener';return a};
 const done=c=>get('done'+c.numero)==='1';
 const learn=(c)=>link((done(c)?'✓  ':'')+'Clase '+pad(c.numero)+' · '+c.titulo,'/'+c.href,'lessonLink');
 const tabbar=(items,parent,before)=>{
   const nav=el('nav','switcher');nav.setAttribute('aria-label','Secciones de estudio');
   parent.insertBefore(nav,before);
   items.forEach(([id,name])=>nav.append(link(name,'#'+id)));
   function show(scroll){
     const id=location.hash.slice(1),target=document.getElementById(id);
     const selected=items.find(([key])=>id===key)||items.find(([,,blocks])=>target&&blocks.some(b=>b.contains(target)))||items[0];
     items.forEach((entry,i)=>{
       entry[2].forEach(block=>block.hidden=entry!==selected);
       if(entry===selected)nav.children[i].setAttribute('aria-current','page');else nav.children[i].removeAttribute('aria-current');
     });
     if(target?.matches('details'))target.open=true;
     if(scroll)requestAnimationFrame(()=>{(target&&id!==selected[0]?target:nav).scrollIntoView({block:'start'})});
   }
   addEventListener('hashchange',()=>show(true));show(!!location.hash);
 };
 function tools(id){
   const bar=el('div','studyTools'),prefs=el('dialog','sheet'),notes=el('dialog','sheet');
   function box(dialog,title){
     const row=el('div','split');row.append(el('h2','',title),btn('Listo',()=>dialog.close()));dialog.append(row);document.body.append(dialog);
   }
   box(prefs,'Lectura');box(notes,'Mis apuntes');
   for(const [varName,title,options] of [
     ['type','Tamaño del texto',[['1.09rem','Normal'],['1.28rem','Grande'],['1.48rem','Muy grande']]],
     ['space','Interlineado',[['1.65','Normal'],['1.5','Compacto'],['1.9','Amplio']]],
     ['width','Ancho de lectura',[['100%','Disponible'],['65ch','Medio'],['52ch','Estrecho']]]]){
      const label=el('label','split',title),select=el('select');
      options.forEach(([val,text])=>select.add(new Option(text,val)));
      select.value=get(varName,options[0][0]);
      const apply=()=>document.body.style.setProperty('--read-'+varName,select.value);
      select.onchange=()=>{set(varName,select.value);apply()};apply();label.append(select);prefs.append(label);
   }
   const focus=el('input');focus.type='checkbox';focus.checked=get('focus')==='1';
   focus.onchange=()=>{document.body.classList.toggle('quiet',focus.checked);set('focus',focus.checked?'1':'0')};focus.onchange();
   const lab=el('label','split','Sin distracciones');lab.append(focus);prefs.append(lab);
   const memo=el('textarea');memo.placeholder='Ideas, citas y preguntas…';memo.value=get(id);
   const msg=el('small','','Solo en este navegador. La cátedra no recibe tus apuntes.');
   memo.oninput=()=>msg.textContent=set(id,memo.value)?'Guardado en este navegador.':'No se pudo guardar. Descargá una copia.';
   notes.append(el('p','', $('h1').textContent),memo,msg,btn('Descargar',()=>{
     const text=[memo.value,...all('.answer').filter(t=>t.value).map(t=>t.getAttribute('aria-label')+'\n'+t.value)].join('\n\n');
     const a=link('',URL.createObjectURL(new Blob([text],{type:'text/plain;charset=utf-8'})));a.download='Psicopatologia-'+id+'.txt';a.click();setTimeout(()=>URL.revokeObjectURL(a.href),1500)
   }));
   bar.append(btn('Aa  Lectura',()=>prefs.showModal()),btn('Mis apuntes',()=>{notes.showModal();memo.focus()}),forum());
   return bar;
 }
 if($('#unidades-grid')){
   document.body.classList.add('cover');
   const hero=$('.hero'),recent=classes.find(c=>c.numero===Number(get('recent')))||classes.find(c=>!done(c))||classes[0];
   const panel=el('div','resume'),a=el('div'),b=el('div','resumeAside');
   a.append(el('div','eyebrow','Unidad '+pad(recent.unidad)+'   /   Clase '+pad(recent.numero)),el('h1','',recent.titulo));
   const actions=el('div','rowLinks');actions.append(link(get('recent')?'Continuar clase →':'Empezar clase →','/'+recent.href,'pill'),link('Bibliografía','/'+recent.href+'#bibliografia'));a.append(actions);
   b.append(el('div','eyebrow','Psicopatología I'),el('h2','',CONFIG.comision),el('p','',CONFIG.docentes.join(' · ')),el('p','','Lunes · 8:30 · En línea'));
   panel.append(a,b);hero.before(panel);
   const links=el('section','resources'),program=el('details','program');
   program.append(el('summary','','Información de cursada y programa'),hero);
   links.append(el('h2','','Herramientas'),link('Leer el programa ↗',$('.hero__actions a',hero).href),link('Guía para responder','/guia-respuestas.html'),link('Parciales y prácticas','/parcial.html'),link('Mesa de final','/final.html'),forum(),program);
   if(CONFIG.meetUrl){
     const meet=link('Entrar a la clase por Meet ↗',CONFIG.meetUrl);
     meet.target='_blank';meet.rel='noopener';program.before(meet);
   }
   const units=$('#unidades'),grid=$('#unidades-grid');
   $('.section-head',units).replaceChildren(el('h2','','Unidades'),el('span','counter',classes.filter(done).length+' de '+classes.length+' clases leídas'));
   grid.replaceChildren();
   UNIDADES.forEach(u=>{
     const card=link('','/'+u.href,'chapter'),items=classes.filter(c=>c.unidad===u.numero);
     card.dataset.unit=u.numero;
     card.append(el('div','eyebrow','Unidad '+pad(u.numero)+'   ↗'),el('h3','',u.titulo),el('small','',items.length===1?'1 clase':items.length+' clases'));
     card.prepend(el('div','unitArt'));grid.append(card)
   });
   const lower=el('div','lower'),calendar=$('#cronograma');calendar.before(lower);lower.append(calendar,links);
   $('.section-head',calendar).replaceChildren(el('h2','','Cronograma'));
   const stops=all('.stop',calendar);
   let expanded=location.hash==='#cronograma';
   const toggle=btn('',()=>{expanded=!expanded;paint()});
   function paint(){stops.forEach((e,i)=>e.hidden=!expanded&&i>=4);toggle.textContent=expanded?'Ver menos':'Ver todo'}
   $('.section-head',calendar).append(toggle);paint();
   addEventListener('hashchange',()=>{if(location.hash==='#cronograma'){expanded=true;paint()}});
   return;
 }
 if(unit){
   document.body.classList.add('course');
   const hero=$('.hero'),sections=all('main > .section'),route=$('#ruta'),intro=el('section','unitIntro');
   const h=$('h1');hero.before($('.back-link',hero),el('div','eyebrow','Unidad '+pad(unit.numero)),h,intro);
   const opening=window.aperturasPsicopato[unit.numero];
   const lead=$('.hero__lead',hero);
   h.previousElementSibling.textContent=lead.textContent.trim().replace(/\s+/g,' ');
   lead.remove();
   const start=el('section','unitOpening'),picture=el('div','unitArt'),reading=el('div','unitReading');
   start.dataset.unit=unit.numero;
   picture.setAttribute('role','img');picture.setAttribute('aria-label',opening.alt);
   const steps=el('div','unitSteps'),content=el('div','unitStep');
   steps.setAttribute('role','group');steps.setAttribute('aria-label','Claves de lectura');
   content.id='clave';content.setAttribute('aria-live','polite');content.setAttribute('aria-atomic','true');
   const select=index=>{
     const [,question,paragraph,num]=opening.pasos[index];
     all('button',steps).forEach((b,i)=>b.setAttribute('aria-pressed',String(i===index)));
     const lesson=classes.find(c=>c.numero===num);
     content.replaceChildren(el('h2','',question),el('p','',paragraph),link('Ir a la clase '+pad(num)+' →','/'+lesson.href));
   };
   opening.pasos.forEach(([label],i)=>{
     const option=btn(label,()=>select(i),'');
     option.setAttribute('aria-controls','clave');steps.append(option);
   });
   select(0);
   reading.append(steps,content);start.append(picture,reading);
   intro.append(start,hero,sections[0]);
   $('.hero__grid .prose',hero).prepend(el('h2','','Recorrido de la unidad'));
   const bib=sections[2];if(sections[3]&&classes.some(c=>c.numero===5))sections[3].hidden=true;
   const row=tools('unidad-'+unit.numero);main.insertBefore(row,intro);
   tabbar([['programa','Presentación',[intro]],['ruta','Clases',[route]],['bibliografia','Bibliografía',[bib]]],main,row);
   const strip=el('div','unitStrip'),switcher=$('.switcher');
   switcher.before(strip);strip.append(switcher,row);
   return;
 }
 if(!cls)return;
 document.body.classList.add('lesson');
 set('recent',cls.numero);
 const doc=$('.class-document'),head=$('.class-head'),rail=$('.class-rail'),meta=$('.class-head__meta');
 const status=btn('',()=>{set('done'+cls.numero,done(cls)?'0':'1');paint()});
 function paint(){status.textContent=done(cls)?'✓ Leída':'Marcar como leída';status.setAttribute('aria-pressed',done(cls))}
 paint();meta.append(status);
 const guide=el('section','intro'),body=el('div','classBody'),flow=el('div','flow');
 head.after(body);body.append(flow,rail);rail.replaceChildren(tools('clase-'+cls.numero));
 const contents=el('div','contents');contents.append(el('div','eyebrow','En esta clase'));rail.append(contents);
 const pages=all('.reading'),bib=el('section','biblios'),quiz=el('section','quiz');
 bib.append(el('h2','','Bibliografía'));quiz.append(el('h2','','Repaso de los textos'),el('p','','Escribí con tus palabras y volvé a la lectura para revisar. Las respuestas se guardan en este navegador.'));
 const opening=$('.prose',head);guide.append(opening);
 all('aside.pull',head).forEach(a=>guide.append(a));
 guide.append($('#objetivos'));
 const plan=$('#lecturas');
 pages.forEach((article,i)=>{
   const title=$('.reading__title',article).textContent.trim(),label='Eje '+pad(i+1);
   const d=el('details','axis');d.id='eje-'+(i+1);d.name='lectura';d.open=i===0;
   const s=el('summary');s.append(el('small','',pad(i+1)),el('span','',title));d.append(s);article.before(d);d.append(article);
   const copy=el('div','citation');
   copy.append($('.reading__head',article).cloneNode(true));
   const a=$('.reading__actions',article);
   if(a)copy.append(a.cloneNode(true));else copy.append(link('Ver fragmento en la guía →','#'+d.id));
   bib.append(copy);contents.append(link(label+' · '+title,'#'+d.id));
   const questions=all('.ask__list>li',article);
   if(questions.length){
     quiz.append(el('h3','',label+' · '+title));
     questions.forEach((q,j)=>{
       const k='respuesta-'+cls.numero+'-'+i+'-'+j,det=el('details','axis'),summary=el('summary','',q.textContent.trim()),answer=el('textarea','answer');
       answer.value=get(k);answer.setAttribute('aria-label',summary.textContent);answer.placeholder='Desarrollá tu respuesta…';
       const warning=el('small','','No se pudo guardar. Descargá una copia desde Mis apuntes.');
       warning.hidden=true;warning.setAttribute('role','alert');
       answer.oninput=()=>{summary.classList.toggle('written',!!answer.value.trim());warning.hidden=set(k,answer.value)};
       summary.classList.toggle('written',!!answer.value.trim());det.append(summary,answer,warning,link('Volver al texto →','#'+d.id));quiz.append(det);
     });
   }
   const box=el('section','conversation'),actions=el('div','rowLinks');
   const tag='[P1C'+pad(cls.numero)+'E'+pad(i+1)+']';
   actions.append(btn('Copiar referencia',async ev=>{
     try{await navigator.clipboard.writeText(tag+' '+title);ev.currentTarget?.blur();actions.firstChild.textContent='Referencia copiada'}catch{window.prompt('Copiá la referencia',tag+' '+title)}
   }),forum('Ver debates ↗',tag.slice(1,-1)),forum('Nueva consulta ↗',tag.slice(1,-1),true));
   box.append(el('div','eyebrow','Ateneo · '+label),el('p','','Usá '+tag+' en el asunto y citá el pasaje que querés discutir.'),actions);
   article.append(box);
 });
 const extra=[$('#mapa-visual'),$('#glosario'),$('#practica')].filter(Boolean);
 const close=$('#cierre');
 const items=[['guia','Guía',[guide,plan]],['bibliografia','Bibliografía',[bib]]];
 if(extra.length)items.push(['taller','Taller',extra]);
 items.push(['repaso','Repaso',[quiz]],['cierre','Cierre',[close]]);
 flow.append(...items.flatMap(a=>a[2]));
 tabbar(items,doc,body);
 const siblings=classes.filter(c=>c.unidad===cls.unidad&&c!==cls);
 if(siblings.length){rail.append(el('div','eyebrow','También en la unidad'));siblings.forEach(c=>rail.append(learn(c)))}
});



