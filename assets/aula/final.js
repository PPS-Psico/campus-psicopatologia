'use strict';
document.addEventListener('DOMContentLoaded',()=>{
  const sections=[...document.querySelectorAll('[data-mesa]')];
  const links=document.querySelectorAll('.switcher a');
  function render(scroll){
    const target=document.getElementById(location.hash.slice(1));
    const current=target?.closest('[data-mesa]')||sections[0];
    sections.forEach(section=>section.hidden=section!==current);
    for(const link of links){
      if(link.hash==='#'+current.id)link.setAttribute('aria-current','page');
      else link.removeAttribute('aria-current');
    }
    if(scroll&&target&&target.closest('[data-mesa]')){
      const top=target===current?document.querySelector('.nav')||document.querySelector('.examHead'):target;
      requestAnimationFrame(()=>top.scrollIntoView({block:'start'}));
    }
  }
  window.addEventListener('hashchange',()=>render(true));
  render(!!location.hash);
});
