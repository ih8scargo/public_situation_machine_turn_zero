import {writeFileSync,readFileSync} from "node:fs"
import {source as pair, align} from "../gobbs-cr135/witness.mjs"
import {stock as d} from "./witness.mjs"
import {plate} from "../../../../assets/js/reciprocal-bearings.js"
const url=name=>new URL(name,import.meta.url)
const w=JSON.parse(readFileSync(url("witness.json")))
const save=(name,svg)=>{
  if (/NaN|Infinity|undefined/.test(svg)) throw Error("Invalid plate "+name)
  writeFileSync(url(name+".svg"),svg+"\n")
}
const {a,b}=pair
for (const line of ["actual","pretend"]) {
  const image=plate({...d,line},144,a.screen,{cap:a.cages[0].entry,seventh:a.seventh})
  save(line,image.replace('width="100%"','width="840" height="1383"'))
}

const ink="#153848", muted="#526975", white="#fffef9", paper="#f1f3ef", teal="#087668",
  orange="#b84722", blue="#2261a5", gold="#986121", purple="#85498d"
const fmt=x=>Number(x.toFixed(3))
const label=(x,y,t,size=18,c=ink,weight=400)=>`<text x="${x}" y="${y}" font-size="${size}" fill="${c}" font-weight="${weight}">${t}</text>`
const group=(x,y,s)=>`<g transform="translate(${x} ${y})">${s}</g>`
const rect=(x,y,width,height,fill)=>`<rect x="${x}" y="${y}" width="${width}" height="${height}" fill="${fill}"/>`
function sheet(name,height,title,subtitle,content) {
  save(name,`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1280 ${height}" width="1280" height="${height}" font-family="DejaVu Sans, sans-serif">
  <title>${title}</title>${rect(0,0,1280,height,paper)}
  ${label(36,41,"GOBBS    /    CR–137     •     AT REST",16,teal,700)}
  ${label(36,88,title,35,ink,700)}${label(36,122,subtitle,19,muted)}
  ${content}
  </svg>`)
}
const line=(p,points,color,width=2,dash="")=>`<polyline points="${points.map(q=>p(q).map(fmt).join(",")).join(" ")}" stroke="${color}" fill="none" stroke-width="${width}" stroke-dasharray="${dash}" stroke-linejoin="round"/>`
const outline=(p,points,...style)=>line(p,[...points,points[0]],...style)
const dot=(p,q,color,r=5)=>`<circle cx="${fmt(p(q)[0])}" cy="${fmt(p(q)[1])}" r="${r}" fill="${color}" stroke="white"/>`
const oblique=(x0,y0,k)=>([x,y,z])=>[x0+k*(x+.44*z),y0-k*(y+.19*z-.08*x)]
const rim=(p,paths,color)=>paths.map(q=>line(p,q,color,1.6)).join("")
const cages=(p,s)=>s.cages.map((c,i)=>outline(p,c.entry,i===0?orange:teal,i===0?3:1)+
  line(p,[c.entry[0],c.exit[0]],teal,1.8)).join("")+outline(p,s.cages.at(-1).exit,orange,3)
const meter=(p,s)=>outline(p,s.screen,blue,2.8)+outline(p,s.seventh,purple,3)+
  line(p,s.road.path,ink,3)+s.road.path.map(q=>dot(p,q,ink,4)).join("")
const axes=d.rays.map(ray=>[ray.origin,ray.origin.map((x,i)=>x+ray.direction[i])])
const drawBody=(p,s)=>outline(p,d.ground,muted)+outline(p,d.here,teal)+
  rim(p,d.cob,ink)+rim(p,d.table,ink)+line(p,d.hips,muted,1.5,"5 5")+
  Object.values(s.triangles).map(t=>outline(p,t,gold)).join("")+
  axes.map(q=>line(p,q,orange,3)+dot(p,q[0],orange)).join("")+
  dot(p,d.pan,gold)+dot(p,d.seat_xt,teal)+dot(p,d.sacral,ink)
const panel=(x,y,title,body,foot)=>group(x,y,rect(0,0,594,409,white)+label(20,37,title,21,ink,700)+
  body+label(20,385,foot,16,muted))
const body=oblique(124,275,48), civic=oblique(158,239,34), gallery=oblique(70,224,44)
const gauge=([,y,z])=>[278+84*z,325-84*y]
sheet("plates",1036,"Four source readings before comparison",
  "World coordinates in the first three views. A04 stays in its own Y–Z plane. Points mark sampled stock.",[
  panel(36,153,"01   /   One bodily Standing",drawBody(body,a),
    "Eye and Light in rust · Seat triangles in ochre · COB in ink"),
  panel(650,153,"02   /   Letter Cage and Road   •   A",
    a.squares.map(s=>outline(civic,s,"#a8b7ba",1.5)).join("")+
    cages(civic,a)+outline(civic,a.mouth,orange,3)+meter(civic,a),
    "25 ordered cages · Screen in blue · retained VII in violet"),
  panel(36,583,"03   /   Placed Gallery and original Rail",
    line(gallery,d.gallery,teal,3)+line(gallery,d.rail,ink,2)+dot(gallery,d.gallery.at(-1),orange)+
    dot(gallery,d.rail.at(-1),orange)+d.gallery.map((p,i)=>i%12?"":dot(gallery,p,teal,3)).join("")+
    label(26,94,"145 samples   /   3π",17,teal)+label(325,94,"169 samples   /   Rail",17),
    "Terminal /144 and historical /168 · receiving address nil"),
  panel(650,583,"04   /   A04   •   steeling-xy-v1",
    line(gauge,[[15,0,-2],[15,0,2]],muted,1)+line(gauge,[[15,0,0],[15,3,0]],muted,1)+
    ["two","four","six"].map((k,i)=>{
      const c=[ink,gold,teal][i], ps=d.workshop[k].points
      return line(gauge,ps,c,2)+ps.map(q=>dot(gauge,q,c,2.5)).join("")
    }).join("")+label(104,205,"TWO",17)+label(410,235,"SIX",17,teal)+label(425,294,"FOUR",17,gold),
    "X = 15 · +Z right · +Y up · source lengths only")
].join(""))

const chart=align({center:pair.chart.native,basis:[[1,0,0],[0,1,0],[0,0,1]]},
  {center:pair.chart.table,basis:pair.chart.basis})
const local=oblique(94,290,49)
const asB=q=>oblique(5,306,41)(chart.point(q))
function standing(p,s) {
  return outline(p,s.reliable,"#83989d",2,"4 4")+outline(p,d.four.crossing,gold,1.5)+
    outline(p,s.mouth,orange,2)+cages(p,s)+meter(p,s)+dot(p,s.road.fromFrame.center,orange,6)
}
sheet("paired",1040,"Two HERE frames   /   one comparison",
  "Each Road starts at its own reliable HERE. The lower left changes chart only. The lower right compares both local frames.",[
  panel(36,153,"A   /   Issuing   •   TURN 1",standing(local,a),"Extent 24 · carried phase 0 · receiving edge 50.986760°"),
  panel(650,153,"B   /   Receiving   •   TURN 0",standing(local,b),"Extent 17 · prepared phase 0 · receiving edge 0°"),
  panel(36,583,"A expressed in B   /   TURN 1",standing(asB,a),"Same issued material · transformed axes · inverse checked"),
  panel(650,583,"HERE to HERE   /   no visiting mount",
    outline(local,d.here,muted,1.5,"4 4")+line(local,a.road.path,ink,3)+
    [a,b].map((s,i)=>outline(local,s.screen,blue,2.6,i?"6 4":"")+
      outline(local,s.seventh,purple,2.6,i?"6 4":"")+line(local,s.screen.slice(0,2),orange,4,i?"6 4":"")).join(""),
    "A solid · B dashed · Screen blue · edge rust · VII violet")
].join(""))

const origin=d.pretend.from
const yz=([,y,z])=>[160+61*(z-origin[2]),688-61*(y-origin[1])]
const a04=([,y,z])=>[160+61*z,688-61*y]
const horizontal=([x,y])=>[770+40*x,542-40*y]
const bearing=(l,color)=>line(horizontal,[[0,0],[l.run,l.vector[1]]],color,3)+dot(horizontal,[l.run,l.vector[1]],color,5)
sheet("gauge",942,"Groundward lower XT   /   OVER ACROSS",
  "Elevation at left drops X. The right section preserves horizontal run. Only the right section measures both elevations.",[
  rect(36,152,675,744,white),rect(727,152,517,744,white),
  label(54,184,"+Z   /   +Y      •      World and A04 comparison",19,ink,700),
  line(yz,[origin,d.pretend.toward],blue,3,"7 4"),dot(yz,d.pretend.toward,blue),
  line(yz,[d.actual.from,d.actual.toward],orange,3),dot(yz,d.actual.toward,orange),
  outline(yz,d.ground,muted,1),outline(yz,d.here,muted,1.5),
  outline(yz,d.four.crossing,gold,2),outline(yz,d.four.wall,gold,2),
  line(yz,d.four.sight,gold,2,"5 5"),dot(yz,d.four.center,gold),
  rim(yz,d.table,ink),rim(yz,d.cob,ink),line(yz,d.gallery,teal,2.5),
  outline(yz,a.mouth,orange,2),cages(yz,a),
  line(a04,d.workshop.two.points,ink,2.5),line(a04,d.workshop.six.points,teal,3),
  line(a04,d.workshop.four.points,gold,3),dot(yz,origin,blue),
  label(55,487,"TWO",17),label(203,577,"SIX",17,teal),label(229,723,"FOUR",16,gold),
  label(109,720,"XT",18,blue,700),label(390,267,"OUT   /   +45°",19,blue),
  label(525,454,"Wall",17,gold),label(115,824,"A04 (15, 0, 0) placed at XT on paper only.",17),
  label(115,853,"Same plotting unit · no fitted scale or phase",17,muted),
  label(750,184,"Horizontal run   /   signed rise",19,ink,700),
  ...[0,2,4,6,8].map(n=>line(horizontal,[[0,n],[10.5,n]],"#d4dedc",1)+label(746,548-40*n,n,16,muted)),
  ...[0,2,4,6,8,10].map(n=>label(765+40*n,570,n,16,muted)),
  bearing(w.lines.actual,orange),bearing(w.lines.pretend,blue),
  label(826,280,"EIGHT OUT",18,blue,700),label(1002,428,"Gallery → Rail",18,orange,700),
  label(756,625,"Actual     10.295435882   /   +10.974706°",18,orange,700),
  label(756,662,"PRETEND   11.313708499   /   +45°",18,blue,700),
  label(756,731,"Elevation difference      "+w.angles.elevation.toFixed(6)+"°"),
  label(756,767,"Azimuth difference        "+w.angles.azimuth.toFixed(6)+"°"),
  label(756,803,"Spatial separation         "+w.angles.spatial.toFixed(6)+"°"),
  label(756,854,"Independent origins · no appointed hinge",17,muted)
].join(""))

function capRow(s,key,y) {
  const entries=Object.entries(s.sections).filter(([id])=>id.startsWith("inscription-"))
  const active=entries.map(([,v])=>v[key]).filter(v=>v.t>=0 && v.t<=1)
  const cell=(i,k)=>[246+37*i, y+k*24]
  const cells=entries.map(([id,row])=>{
    const i=Number(id.split("/")[0].split("-").at(-1))-1
    const [x,top]=cell(i,id.endsWith("entry")?0:1)
    const h=row[key]
    const color=h.t<0 || h.t>1 ? "#e1e5e1" : h.hit ? teal : key==="actual"?orange:blue
    return rect(x,top,30,18,color)
  }).join("")
  return label(54,y+18,(s.turn?"A":"B")+"   /   "+key.toUpperCase(),17,ink,700)+
    label(54,y+42,active.length+" plane crossings",15,muted)+cells+
    label(248,y+68,"Best signed edge margin   "+Math.max(...active.map(v=>v.margin)).toFixed(6)+"    •    "+active.filter(v=>v.hit).length+" finite hits",16)
}
sheet("sections",872,"Finite civic caps   /   each ordered segment",
  "Entry above exit. Colored cells cross the plane outside the cap. Grey cells miss the segment interval.",[
  rect(36,155,1208,462,white),
  ...a.cages.map((c,i)=>label(248+37*i,195,(i+1).toString().padStart(2,"0"),15,muted)),
  capRow(w.signed.A,"actual",221),capRow(w.signed.B,"actual",311),
  capRow(w.signed.A,"pretend",423),capRow(w.signed.B,"pretend",513),
  label(40,670,"Curved Gallery   /   CR–135",21,ink,700),
  label(40,713,"HERE     "+w.caps.here.crossings+" plane crossings   •   0 finite hits",18),
  label(40,750,"TWO       "+w.caps.two.crossings+" plane crossings   •   0 finite hits",18),
  label(40,803,"Analytic curve and straight segments counted separately.",16,muted),
  label(684,670,"J06   /   Bill CR–136",21,ink,700),
  label(684,713,w.j06.intervalMisses+" generators beyond the material interval",18),
  label(684,750,w.j06.uvMisses+" optical comparisons outside finite UV",18),
  label(684,803,"No visiting Rail address or physical fit.",16,muted)
].join(""))

const {ninthTrial:[trial]}=JSON.parse(readFileSync(url("verification.json")))
const section=([x,y,z])=>[37+68*(x+.28*z),297-52*y+9*z]
const {through:t,rail_incidence:miss}=trial
function frame(points) {
  const [a,b,,d]=points
  const coord=(q,end)=>end.reduce((v,x,i)=>v+(x-a[i])*(q[i]-a[i]),0)/
    end.reduce((v,x,i)=>v+(x-a[i])**2,0)
  return q=>[coord(q,b),coord(q,d)]
}
const wallUV=([u,v])=>[66+240*u,345-240*v]
const screenUV=([u,v])=>[336+240*u,345-240*v]
const polygon=t.polygon.map(frame(trial.screen))
const unit=[[0,0],[1,0],[1,1],[0,1]]
sheet("reciprocal",753,"After RE-STEP   /   a conditional NINTH section",
  "Isolated TURN 2 · current Screen and retained VII · one occurrence in two charts. No viewing axis assigned by this trial.",[
  panel(36,154,"01   /   From the perch reference",
    outline(section,trial.screen,blue,2.5)+outline(section,trial.seventh,purple,2.5)+
    outline(section,t.polygon,teal,3)+line(section,[trial.from,t.endpoint.point],ink,3)+
    dot(section,trial.from,ink)+dot(section,t.transit.point,purple)+dot(section,t.endpoint.point,teal)+
    line(section,[trial.from,miss.point],orange,3)+dot(section,miss.point,orange,4)+
    label(62,119,"NINTH",16)+label(196,195,"VII",18,purple)+label(469,96,"Screen",16,blue),
    "Oblique reference · the short rust segment is the −Y trial"),
  panel(650,154,"02   /   Each ordered face in local UV",
    outline(wallUV,unit,purple,2)+outline(screenUV,unit,blue,2)+
    outline(screenUV,polygon,teal,3)+dot(wallUV,t.transit.uv,purple)+dot(screenUV,t.endpoint.uv,teal)+
    label(68,87,"SEVENTH",17,purple)+label(336,87,"Acquired Screen",17,blue),
    "Finite transit in violet · target polygon and endpoint in teal"),
  label(42,617,"Transit   "+t.transit.parameter.toFixed(9)+"     /     Screen   1     /     finite area   "+t.area.toFixed(9),22,teal,700),
  label(42,659,"The separate Groundward rail ray reaches the VII plane at UV ("+miss.uv.map(x=>x.toFixed(6)).join(", ")+"). It misses the face.",19),
  label(42,706,"FOUR supplies neither this acquisition nor the direction. Physical Camera attachment and supported transfer remain open.",18,muted)
].join(""))
