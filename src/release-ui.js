const showInfo = (() => {
  const data = /*RELEASES*/null
  const dialog = document.createElement('dialog')
  dialog.id='releaseInfo'
  dialog.setAttribute('aria-labelledby','releaseHeading')
  dialog.innerHTML = `<button class="dismissInfo" aria-label="Close" type="button"><svg viewBox="0 0 20 20" width="20" height="20" stroke="currentColor" stroke-linecap="round" stroke-width="2"><path d="M5 5l10 10M5 15l10-10"/></svg></button>
    <h2 id="releaseHeading"></h2>
    <section class="authors"><img src="/*ICON*/" width="72" height="72" alt=""><h3>Master List</h3><p>Made by <a class="creator" target="_blank" rel="noopener noreferrer"></a></p>
      <a class="coffee" target="_blank" rel="noopener noreferrer"><svg aria-hidden="true" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M3 8h14v5a6 6 0 0 1-6 6H9a6 6 0 0 1-6-6zM17 9h2a3 3 0 0 1 0 6h-2M2 21h17M7 3v2m4-3v3m4-2v2"/></svg>Buy me a coffee</a>
      <small></small></section>
    <section class="changes"></section>`
  document.body.append(dialog)
  const credits=dialog.querySelector('.authors'),log=dialog.querySelector('.changes')
  const creator=credits.querySelector('.creator')
  creator.textContent=data.credit.replace(/^Made by /,'')
  creator.href=data.portfolio
  credits.querySelector('.coffee').href=data.coffee
  credits.querySelector('small').textContent='Version '+data.releases[0].version
  for(const entry of data.releases){
    const article=document.createElement('article')
    article.innerHTML='<h3></h3><span></span><p></p>'
    article.querySelector('h3').textContent=entry.version
    article.querySelector('span').textContent=entry.date
    article.querySelector('p').textContent=entry.text
    log.append(article)
  }
  dialog.querySelector('button').onclick=()=>dialog.close()
  dialog.addEventListener('click',e=>{
    if(e.target!==dialog)return
    const r=dialog.getBoundingClientRect()
    if(e.clientX<r.left||e.clientX>r.right||e.clientY<r.top||e.clientY>r.bottom)dialog.close()
  })
  function open(panel) {
    credits.hidden=panel!=='Credits'
    log.hidden=panel!=='Changelog'
    dialog.querySelector('h2').textContent=panel
    dialog.showModal()
    dialog.scrollTop=0
  }
  for(const b of document.querySelectorAll('[data-panel]'))b.addEventListener('click',()=>open(b.dataset.panel))
  return open
})()
