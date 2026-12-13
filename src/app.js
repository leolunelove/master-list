'use strict';
const $=id=>document.getElementById(id), key='masterlist.v1', names=['Low','Medium','High'];
const paths={search:'<circle cx="10.5" cy="10.5" r="7.5"/><path d="m16 16 5 5"/>',more:'<path stroke-width="3.5" d="M5 12h.01M12 12h.01M19 12h.01"/>',down:'<path d="m6 9 6 6 6-6"/>',right:'<path d="m9 6 6 6-6 6"/>',close:'<path d="m6 6 12 12M6 18 18 6"/>',submit:'<path d="M12 4v16M4 12h16"/>',sort:'<path d="M3 7l4-4 4 4M7 4v16m6-3 4 4 4-4M17 4v16"/>',check:'<path stroke-width="2.8" d="M4 12l5 5L20 6"/>',export:'<path d="M4 14v6h16v-6M12 3v12M7 10l5 5 5-5"/>',import:'<path d="M4 14v6h16v-6M12 3v12M7 8l5-5 5 5"/>'};
paths.credits='<circle cx="12" cy="12" r="9.3"/><path d="M12 11v5M12 7.7v.1"/>'
paths.log='<path d="M3 4v5h5M3.7 9a9 9 0 1 1 .5 7M12 7v5l3 2"/>'
const icon=(name,size=20)=>'<svg aria-hidden="true" width="'+size+'" height="'+size+'" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2">'+paths[name]+'</svg>';
for(const id of ['search','more','close','submit'])$(id).innerHTML=icon(id,id==='submit'?24:21);
$('archive').insertAdjacentHTML('afterbegin',icon('right',17));
$('find').insertAdjacentHTML('afterbegin',icon('search',18));
const data=()=>({version:1,items,sort});
let items=[],sort='Priority',level=1,expanded=false,noticeTimer,anchor,edited,editLevel,blocked=false;
const valid=d=>d?.version===1 && Array.isArray(d.items) && new Set(d.items.map(t=>t.id)).size===d.items.length && d.items.every(t=>typeof t.id==='string'&&t.id.length>0&&typeof t.text==='string'&&t.text.trim()&&[0,1,2].includes(t.priority)&&[t.created,t.updated,t.completed??0].every(Number.isSafeInteger));
function message(text,undo){
 clearTimeout(noticeTimer);$('notice').hidden=false;$('notice').firstChild.textContent=text;
 $('undo').hidden=!undo;$('undo').onclick=()=>{$('notice').hidden=true;undo?.()};
 noticeTimer=setTimeout(()=>$('notice').hidden=true,undo?6000:3800);
}
let last=null;
function load(){
 try{last=localStorage.getItem(key);const d=last===null?{version:1,items:[]}:JSON.parse(last);if(!valid(d))throw Error();
 items=d.items;sort=d.sort==='Newest first'?d.sort:'Priority';blocked=false}
 catch{blocked=true}
 $('warning').hidden=!blocked
}
function put(next,mode=sort,fresh){
 if(!blocked)try{
  if(last!==localStorage.getItem(key)){load();draw();message('List changed in another window. Please try again.');return false}
  const raw=JSON.stringify({version:1,items:next,sort:mode});localStorage.setItem(key,raw);last=raw;
 }catch{message('Couldn’t save. Export a backup and check storage.');return false}
 items=next;sort=mode;draw(fresh);return true
}
window.addEventListener('storage',e=>{if(e.key===key||!e.key){hide();load();draw();$('editor').close();$('notice').hidden=true}});
function update(id,patch){
 const now=Date.now();return put(items.map(t=>t.id===id?{...t,...patch,updated:now}:t),sort,id)
}
const label=p=>'<span class="bars" aria-hidden="true"><i></i><i></i><i></i></span><span class="name">'+names[p]+'</span>';
function badge(b,p,arrow=false){
 b.className='badge '+names[p].toLowerCase();b.innerHTML=label(p)+(arrow?icon('down',13):'');b.setAttribute('aria-label',names[p]+' priority');b.title='Change priority';
}
function hide(){ $('popup').hidden=true; anchor=null }
function show(b,options,caption){
 if(anchor===b){hide();return}
 const menu=$('popup');anchor=b;menu.replaceChildren();
 if(caption){const s=document.createElement('small');s.textContent=caption;menu.append(s)}
 for(const [html,run,selected] of options){
 const option=document.createElement('button');option.innerHTML=html+(selected?icon('check',15):'');option.classList.toggle('selected',!!selected);
 option.onclick=()=>{hide();b.focus({preventScroll:true});run()};menu.append(option)
 }
 menu.hidden=false;const r=b.getBoundingClientRect(),w=menu.offsetWidth,h=menu.offsetHeight;
 menu.style.left=Math.max(6,Math.min(r.right-w,innerWidth-w-8))+'px';menu.style.top=Math.max(5,r.bottom+h+10>innerHeight?r.top-h-5:r.bottom+5)+'px';
 menu.querySelector('.selected,button').focus({preventScroll:true})
}
document.addEventListener('pointerdown',e=>{if(anchor&&!$('popup').contains(e.target)&&!anchor.contains(e.target))hide()});
window.addEventListener('resize',hide);window.addEventListener('scroll',hide);
function pick(b,p,run){show(b,[2,1,0].map(i=>['<span class="bars '+names[i].toLowerCase()+'"><i></i><i></i><i></i></span>'+names[i],()=>run(i),p===i]),'Priority')}
$('draftLevel').onclick=()=>pick($('draftLevel'),level,p=>{level=p;badge($('draftLevel'),level,true);$('draft').focus()});
$('sort').onclick=()=>show($('sort'),['Priority','Newest first'].map(s=>[s,()=>put(items,s),sort===s]),'Sort by');
$('archive').onclick=()=>{expanded=!expanded;draw()};
function row(t){
 const r=document.createElement('div'),done=t.completed!=null;
 r.className='row'+(done?' done':'');
 const check=document.createElement('button'),task=document.createElement('button'),p=document.createElement('button');
 check.className='check'+(done?' checked':'');check.innerHTML='<span>'+icon('check',15)+'</span>';check.setAttribute('aria-label',(done?'Restore ':'Complete ')+t.text);check.title=done?'Restore':'Complete';
 check.onclick=()=>{
 if(r.classList.contains('leaving'))return;
 r.classList.add('leaving');check.classList.toggle('checked');
 setTimeout(()=>{
 const old=items.find(x=>x.id===t.id);if(!old||old.updated!==t.updated)return;
 const completed=done?null:Date.now();
 if(update(t.id,{completed}))message(done?'Task restored':'Task completed',()=>update(t.id,{completed:t.completed??null}))
 },matchMedia('(prefers-reduced-motion:reduce)').matches?0:190)
 };
 task.textContent=t.text;task.className='task';task.title='Edit task';task.onclick=()=>edit(t);
 badge(p,t.priority);p.setAttribute('aria-label',names[t.priority]+' priority for '+t.text);p.onclick=()=>pick(p,t.priority,priority=>update(t.id,{priority}));
 r.append(check,task,p);return r
}
function draw(fresh){
 const q=$('query').value.trim().toLocaleLowerCase(), matches=items.filter(t=>t.text.toLocaleLowerCase().includes(q));
 const active=matches.filter(t=>t.completed==null).sort((a,b)=>(sort==='Priority'?b.priority-a.priority:0)||b.created-a.created);
 const done=matches.filter(t=>t.completed!=null).sort((a,b)=>b.completed-a.completed);
 for(const [id,list] of [['active',active],['completed',expanded?done:[]]]){
  $(id).replaceChildren(...list.map(t=>{const r=row(t);if(t.id===fresh)r.classList.add('fresh');return r}))
 }
 $('remaining').textContent=active.length;$('total').textContent=done.length;
 $('completed').hidden=!expanded;$('archive').setAttribute('aria-expanded',expanded);
 $('archive').hidden=done.length===0;
 $('empty').hidden=!!active.length||!!(q&&done.length);
 $('empty').querySelector('h2').textContent=q?'No matches':done.length?'All caught up!':'Your list is clear';
 $('empty').querySelector('p').textContent=q?'Try a different search.':done.length?'Everything on your list is done.':'Type a task above and press Enter to add it.';
 $('sort').innerHTML=sort+icon('down',14);badge($('draftLevel'),level,true)
}
function search(open){
 hide();$('find').hidden=!open;
 if(open){$('query').focus();$('query').select()}else{$('query').value='';expanded=false;draw();$('draft').focus()}
}
$('query').oninput=()=>{expanded=!!$('query').value;draw()};
$('search').onclick=()=>search($('find').hidden);$('close').onclick=()=>search(false);
$('add').onsubmit=e=>{
 e.preventDefault();const text=$('draft').value.trim();$('draft').focus();if(!text)return;
 const now=Date.now(),id=crypto.randomUUID?.()||Array.from(crypto.getRandomValues(new Uint8Array(16))).join('-');
 if(!$('find').hidden)search(false);
 if(put([{id,text,priority:level,created:now,updated:now,completed:null},...items],sort,id)){
 $('draft').value='';level=1;badge($('draftLevel'),level,true);
 const newRow=document.querySelector('.fresh');if(newRow&&newRow.getBoundingClientRect().top>=innerHeight)message('Task added')
 }
};
function edit(t){
 edited=t;$('rename').value=t.text;
 function choose(i){
 editLevel=i;$('levels').replaceChildren(...[2,1,0].map(j=>{const b=document.createElement('button');badge(b,j);b.setAttribute('aria-pressed',i===j);b.onclick=()=>choose(j);return b}))
 }
 choose(t.priority);$('editor').showModal();$('rename').focus();$('rename').select()
}
$('cancel').onclick=()=>$('editor').close();
$('save').onclick=()=>{const text=$('rename').value.trim();if(!text){$('rename').focus();return}if(update(edited.id,{text,priority:editLevel}))$('editor').close()};
$('rename').onkeydown=e=>{if(e.key==='Enter'&&!e.isComposing)$('save').click()};
$('delete').onclick=()=>{const t=edited;if(put(items.filter(a=>a.id!==t.id))){$('editor').close();message('Task deleted',()=>{if(!items.some(x=>x.id===t.id))put([...items,t])})}};
function backup(){
 const a=document.createElement('a');a.href=URL.createObjectURL(new Blob([JSON.stringify(data(),null,2)],{type:'application/json'}));a.download='Master List.json';a.click();setTimeout(()=>URL.revokeObjectURL(a.href),3000)
}
$('more').onclick=()=>show($('more'),[[icon('export',17)+'Export list…',backup],[icon('import',17)+'Import list…',()=>$('file').click()],
 [icon('credits',17)+'Credits',()=>showInfo('Credits')],
 [icon('log',17)+'Changelog',()=>showInfo('Changelog')]/*HOME*/],blocked?'Temporary list':'Saved on this device');
$('file').onchange=async()=>{
 const f=$('file').files[0];if(!f)return;$('file').value='';
 try{
 const d=JSON.parse(await f.text());if(!valid(d))throw Error();
 const merged=new Map(items.map(t=>[t.id,t]));let n=0;
 for(const t of d.items){if(!merged.has(t.id)||t.updated>merged.get(t.id).updated){merged.set(t.id,t);n++}}
 if(!n){message('List already up to date');return}
 if(confirm('Add or update '+n+' task'+(n===1?'':'s')+'? The newest edit wins. Other tasks stay on your list.')&&put([...merged.values()],items.length?sort:d.sort==='Newest first'?d.sort:'Priority')){search(false);message('List imported')}
 }catch{message('Choose a valid Master List JSON file.')}
};
document.addEventListener('keydown',e=>{
 if(document.querySelector('dialog[open]'))return;
 if(anchor){
 const buttons=[...$('popup').querySelectorAll('button')];
 if(e.key==='Escape'){anchor.focus();hide();return}
 if(e.key==='Tab'){hide();return}
 if(e.key==='ArrowDown'||e.key==='ArrowUp'){e.preventDefault();buttons[(buttons.indexOf(document.activeElement)+(e.key==='ArrowDown'?1:-1)+buttons.length)%buttons.length].focus();return}
 }
 if(e.key==='Escape'&&!$('find').hidden)search(false);
 if((e.metaKey||e.ctrlKey)&&e.key.toLowerCase()==='f'){e.preventDefault();search(true)}
 if(e.key==='/'&&document.activeElement.tagName!=='INPUT'){e.preventDefault();$('draft').focus()}
});
load();draw()
