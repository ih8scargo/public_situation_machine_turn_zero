// Orthographic inspection of the same finite arrays used by the numeric report.
import {readFileSync,writeFileSync} from "node:fs"
const file=name=>new URL(name,import.meta.url)
const {a,b,chart}=JSON.parse(readFileSync(file("witness.json")))
const A="#176977",B="#ad4333",ink="#172d44",amber="#966416"
const number=x=>Number(x.toFixed(3))
const point=p=>"("+p.map(number).join(", ")+")"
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

import {calculate,align,face,source} from "./witness.mjs"
import assert from "node:assert/strict"
// Optional fresh output may serialize maps in another order. Preserve array order.
if(process.argv[2]) assert.deepEqual(JSON.parse(readFileSync(process.argv[2])),source)
const d=calculate()
// Human election on #35. Derive both frames from the actual square's winding,
// then check each against its owner's signed Road origin and axes.
for(const ship of [a,b]) {
  const {center,basis}=face(ship.reliable)
  assert.deepEqual(center,ship.road.fromFrame.center)
  assert.ok(basis.every((v,i)=>v.every((n,j)=>n===ship.road.fromFrame.basis[i][j])))
}
const here=align(face(b.reliable),face(a.reliable))
const map=align(b.road.receivingFrame,a.road.receivingFrame)
const platePanel=(x,heading,left,right,readout)=>{
  const sets=[[a,left,A],[b,right,B]]
  const paths=sets.flatMap(([ship,convert])=>
    [ship.reliable,ship.screen,ship.seventh,ship.road.path,...caps(ship)].map(path=>path.map(convert)))
  const view=frame(paths,x,228,548,300)
  const painted=sets.map(([ship,convert,color])=>{
    const poly=(row,id,width)=>line(view,closed(row.map(convert)),color,id,width)
    return poly(ship.reliable,"Reliable HERE",2)+ship.cages.map(c=>poly(c.entry,c.id+" FROM",1)).join("")+
      line(view,ship.road.path.map(convert),color,"Ordered Road",3)+
      poly(ship.seventh,"VII",1.7)+poly(ship.screen,"TWO",3)+
      line(view,ship.screen.slice(0,2).map(convert),color,"Directed XT edge",7)
  }).join("")
  return text(x,205,heading,22,ink,700)+painted+
    readout.map((row,i)=>text(x,587+34*i,row,18,i===0?A:ink,i===0?700:400)).join("")
}
const t=d.two
plate("reciprocal.svg","02","The two reliable HERE frames",
 "Teal    A     /     Rust    B     •     25 entry rims and VII     •     Heavy edges show XT at TWO. Coincident lines overprint.",
 platePanel(53,"01     Looking from A    /    HERE aligned",p=>p,here.point,[
   "A in A    TWO corner 0     "+point(a.screen[0]),
   "B in A    TWO corner 0     "+point(here.point(b.screen[0])),
   "Common finite line     4 units     /     area 0",
   "The independent caps coincide in this comparison."])+
 platePanel(694,"02     Looking from B    /    HERE aligned",p=>sign(here.inverse(p)),sign,[
   "A in B    TWO corner 0     "+point(sign(here.inverse(a.screen[0]))),
   "B in B    TWO corner 0     "+point(sign(b.screen[0])),
   "Same source order     /     reciprocal chart",
   "The receiving edges still differ by 50.987°."]),
 "YELLOW    HERE is elected for comparison only. There is no physical registration between the ships.")

const segments=JSON.parse(readFileSync(file("../../../architecture/inspectioning/machine-atlas/third/rail-source.json"))).samples
const drawPlan=()=>{
  const rows=segments.map(s=>s.point)
  const paths=[source.gallery,rows,rows.map(map.point)]
  const view=frame(paths,60,265,545,314,p=>[p[0],p[2]])
  return paths.map((path,i)=>{
    const color=[ink,A,B][i]
    const [x,y]=view(path.at(-1))
    return line(view,path,color,["Gallery","Rail local","Rail under TWO"][i],3.2)+
      `<circle cx="${x}" cy="${y}" r="6" fill="${color}"/>`+
      text(x-10,y-15,["G","H","T"][i],18,color,700)
  }).join("")
}
const plot=(trial,y,color,title)=>{
  let result=text(700,y-18,title,19,color,700)
  const caps=Object.entries(trial.sections).filter(([id])=>id.startsWith("inscription"))
  for(let i=0;i<=12;i++) {
    const x=700+44*i
    result+=`<path d="M${x} ${y}v139" stroke="#ccd5d9"/>`
    if(i%2===0) result+=text(x-9,y+164,i*45+"°",14)
  }
  caps.forEach(([id,section],i)=>{
    for(const hit of section.crossings) {
      const x=700+528*hit.theta/d.end,cy=y+i*139/(caps.length-1)
      result+=`<circle cx="${number(x)}" cy="${number(cy)}" r="2.3" fill="${color}"><title>${id} · θ ${number(hit.theta)} · edge ${number(hit.margin)}</title></circle>`
    }
  })
  return result+text(655,y+8,"01",14)+text(655,y+138,"25",14)
}
plate("sections.svg","03","A plane crossing can miss its entire face",
  "Left    XZ plan of the retained courses.     Right    Gallery phase against ordered civic address, entry then exit.",
  text(53,197,"Endpoints in A    /    no connecting segment",21,ink,700)+drawPlan()+
  text(53,626,"G     Gallery terminal      "+point(d.originalRail.terminal),18,ink,700)+
  text(53,660,"H     HERE Rail       gap "+number(d.here.railEnd.distance)+"      Δ "+point(d.here.railEnd.displacement),18,A,700)+
  text(53,694,"T     TWO control       gap "+number(t.railEnd.distance)+"      Δ "+point(t.railEnd.displacement),18,B,700)+
  plot(d.here,233,A,"HERE     /     "+d.here.planesCrossed+" crossings     /     0 inside")+
  plot(t,494,B,"TWO     /     "+t.planesCrossed+" crossings     /     0 inside")+
  text(700,702,"Each dot marks one root on an extended cap plane.",17),
  "YELLOW    All projected edge margins at the roots are negative. No visiting Rail entry, support or exit is established.")
