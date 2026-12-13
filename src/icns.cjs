const fs=require("fs");
const chunk=(type,b)=>{let h=Buffer.alloc(8);h.write(type);h.writeUInt32BE(b.length+8,4);return Buffer.concat([h,b])}
const entries=['icp4','ic11','icp5','ic12','ic07','ic13','ic08','ic14','ic09','ic10']
let list=[]
for(let n of [16,32,128,256,512]) for(let x of ['','@2x']) list.push(chunk(entries.shift(),fs.readFileSync('AppIcon.iconset/icon_'+n+'x'+n+x+'.png')))
fs.writeFileSync('AppIcon.icns',chunk('icns',Buffer.concat(list)))
