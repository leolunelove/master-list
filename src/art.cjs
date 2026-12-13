const fs = require('node:fs')
const sharp = require('sharp')
const read = name => fs.readFileSync('art/' + name + '.svg', 'utf8').trim()

async function render() {
  // Use the exact folded sheet from the running character at every icon size.
  const face = read('dash').match(/<g transform="(rotate[^"]+)">([\s\S]+?)<\/g>/)
  if (!face) throw new Error('No folded page group in dash.svg')
  const tile = '<g fill="none" stroke="#20201e" stroke-width="4.3" stroke-linecap="round" stroke-linejoin="round" transform="translate(-19 1) ' + face[1] + '">' + face[2] + '</g>'
  const icon = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024">
  <defs><filter id="shadow" x="-15%" y="-15%" width="130%" height="135%"><feGaussianBlur stdDeviation="12"/></filter></defs>
  <rect x="100" y="115" width="824" height="824" rx="187" fill="#131b36" opacity=".21" filter="url(#shadow)"/>
  <rect x="100" y="100" width="824" height="824" rx="187" fill="#3964fa"/>
  <g transform="translate(100 100) scale(${824/84})">${tile}</g>
</svg>`
  fs.writeFileSync('art/icon.svg',icon)
  fs.mkdirSync('AppIcon.iconset',{recursive:true})
  const full = await sharp(Buffer.from(icon),{density:144}).png().toBuffer()
  for(const size of [16,32,128,256,512]) for(const scale of [1,2]){
    await sharp(full).resize(size*scale).png().toFile('AppIcon.iconset/icon_'+size+'x'+size+(scale==2?'@2x':'')+'.png')
  }
  const web = '<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 84 84"><rect fill="#3964fa" width="84" height="84" rx="20"/>'+tile+'</svg>'
  await sharp(Buffer.from(web),{density:288}).resize(128).png().toFile('art/favicon.png')
  for(const name of ['dash','plane','swoop']) await sharp(Buffer.from(read(name)),{density:288}).png().toFile('art/'+name+'.png')
}
render().catch(error=>{console.error(error);process.exitCode=1})
