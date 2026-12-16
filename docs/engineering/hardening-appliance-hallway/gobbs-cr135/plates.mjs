// Orthographic inspection of the same finite arrays used by the numeric report.
import {readFileSync,writeFileSync} from "node:fs"
const file=name=>new URL(name,import.meta.url)
const {a,b,chart}=JSON.parse(readFileSync(file("witness.json")))
const A="#176977",B="#ad4333",ink="#172d44",amber="#966416"
const number=x=>Number(x.toFixed(3))
const point=p=>p.map(number).join("  ")
const escape=s=>String(s).replaceAll("&","&amp;").replaceAll("<","&lt;")
const text=(x,y,line,size=19,color=ink,weight=400)=>
  `<text x="${x}" y="${y}" font-size="${size}" fill="${color}" font-weight="${weight}">${escape(line)}</text>`
const plate=(name,index,title,subtitle,content,footer)=>{
  writeFileSync(file(name),`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1320 830" font-family="DejaVu Sans, sans-serif">
<title>${escape(title)}</title><desc>${escape(subtitle)}</desc>
<rect width="1320" height="830" fill="#faf9f4"/>
${text(50,54,"CR-135    /    "+index+"      •      PRETEND    /    REGARDING ONLY",17,A,700)}
${text(50,104,title,37,ink,700)}${text(50,142,subtitle,20)}
${content}
<path d="M50 740H1270" stroke="#bac5c9"/>
${text(50,777,footer,18,amber,700)}
${text(50,808,"Source    witness.json     /     3D source units     /     rounded labels     /     no occupied passage",15)}
</svg>\n`)
}
const project=([x,y,z])=>[x-0.48*z,-y+0.24*x+0.5*z]
const frame=(paths,X,Y,w,h,view=project)=>{
  const xy=paths.flat().map(view), limits=[0,1].map(i=>xy.map(p=>p[i]))
  const [u,v]=limits.map(c=>(Math.min(...c)+Math.max(...c))/2)
  const scale=Math.min(...limits.map((c,i)=>[w,h][i]/(Math.max(...c)-Math.min(...c))))
  return p=>{const [x,y]=view(p);return [number(X+w/2+(x-u)*scale),number(Y+h/2+(y-v)*scale)]}
}
const line=(view,path,color,title,width=2,fill="none")=>
  `<polyline points="${path.map(view).join(" ")}" fill="${fill}" fill-opacity=".12" stroke="${color}" stroke-width="${width}" stroke-linejoin="round"><title>${escape(title+" · "+path.map(point).join(" / "))}</title></polyline>\n`
const closed=p=>[...p,p[0]]
const sign=p=>chart.table.map((n,i)=>n+p.reduce((s,x,j)=>s+(x-chart.native[j])*chart.basis[j][i],0))
const caps=d=>d.cages.flatMap(c=>[c.entry,c.exit])
const draw=(d,x,color,map,label)=>{
  const triangles=Object.values(d.triangles)
  const paths=[d.reliable,d.screen,d.seventh,...triangles,...caps(d)].map(row=>row.map(map))
  const view=frame(paths,x+10,225,550,335)
  const poly=(p,name,width=2.5)=>line(view,closed(p.map(map)),color,name,width,color)
  return text(x,198,label,23,color,700)+
    poly(d.reliable,"Reliable HERE")+poly(d.screen,"TWO")+poly(d.seventh,"VII")+
    triangles.map((t,i)=>poly(t,["XT","YT"][i])).join("")+
    d.cages.map(c=>poly(c.entry,c.id+" FROM",1)+poly(c.exit,c.id+" TOWARD",1)).join("")+
    line(view,d.road.path.map(map),ink,"Road",3)+
    text(x,607,"Road FROM     "+point(map(d.road.path[0])),18)+
    text(x,638,"Groundward     "+point(map(d.ground)),18)+
    text(x,669,"TWO    XT edge     "+point(map(d.screen[0]))+"   →   "+point(map(d.screen[1])),16)+
    text(x,704,`TURN ${d.turn}    /    ${d.extent} authored units    /    ${number(d.road.bearing)}°`,18,color,700)
}
plate("plates.svg","01","Two independently prepared standings",
  "Reliable square, seated XT and YT triangles, ordered civic caps, TWO and VII. Each panel uses its own chart.",
  draw(a,55,A,p=>p,"A    /    Acquired in A")+draw(b,692,B,sign,"B    /    Prepared in B"),
  "YELLOW    The seated triangles have a source. The two directed Cage seam legs and common point are missing.")
