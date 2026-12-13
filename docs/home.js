const levels=['Low','Medium','High'];
for(const line of document.querySelectorAll('.line')){
  const task=line.querySelector('.task');
  const priority=line.querySelector('.priority');
  task.onclick=()=>task.setAttribute('aria-checked',String(task.getAttribute('aria-checked')!=='true'));
  function setPriority(index){
    const level=levels[index];
    priority.className='priority '+level.toLowerCase();
    priority.dataset.index=index;
    priority.lastElementChild.textContent=level;
    priority.setAttribute('aria-label',level+' priority for '+task.textContent+'. Click to change.');
    priority.title='Change priority';
  }
  setPriority(Number(priority.dataset.index));
  priority.onclick=()=>setPriority((Number(priority.dataset.index)+1)%3);
}
const info=document.getElementById('info');
function show(mac){
 document.getElementById('storage').hidden=mac;
 document.getElementById('install').hidden=!mac;
 info.setAttribute('aria-labelledby',mac?'macname':'name');
 info.showModal();
}
document.getElementById('mac').onclick=()=>show(true);
document.getElementById('about').onclick=()=>show(false);
info.querySelector('.close').onclick=()=>info.close();
info.onclick=e=>{if(e.target===info&&!info.matches(':hover'))info.close()};
window.addEventListener('pageshow',()=>{
 try{document.getElementById('start').textContent=JSON.parse(localStorage.getItem('masterlist.v1'))?.items?.length?'Open my list':'Open in browser'}catch{}
});
