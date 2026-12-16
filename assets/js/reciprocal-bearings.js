// Only signed points from the Card. The two lower panels use independent source frames.
const dot = (a,b) => a.reduce((sum,x,i) => sum+x*b[i],0)
const delta = (p,q) => p.map((x,i) => x-q[i])
const close = ps => [...ps,ps[0]]
const number = n => Number(n.toFixed(3))
const point = p => "[" + p.map(number).join(", ") + "]"
const ink = "#17364a", jade = "#087868", coral = "#b44522", gold = "#965915", blue = "#245ba1"
const label = (x,y,s,color=ink) => `<text x="${x}" y="${y}" fill="${color}">${s}</text>`
const path = (project,ps,color,width=2,dash="") =>
  `<polyline points="${ps.map(p=>project(p).map(number).join(",")).join(" ")}" fill="none" stroke="${color}" stroke-width="${width}" stroke-dasharray="${dash}"/>`
function mark(project,p,color,r=4) {
  const [x,y] = project(p)
  return `<circle cx="${number(x)}" cy="${number(y)}" r="${r}" fill="${color}" stroke="white"/>`
}

export function plate(d,index,screen,held) {
  const actual = d.line === "actual"
  const line = d[d.line], color = actual ? coral : blue
  const world = p => d.axes.map(axis=>dot(delta(p,d.pretend.from),axis))
  // World oblique is for locating Things. Only the run/rise section preserves elevation.
  const view = p => {
    const [x,y,z] = world(p)
    return [55+32*(x+.47*z),304-32*(y+.15*z-.08*x)]
  }
  const section = ([x,y]) => [91+18*x,604-18*y]
  const gauge = ([,y,z]) => section([z,y])
  const snail = ([x,y,z]) => [418+70*(x+.38*z),427-70*(y+.12*z)]
  const aim = [line.run,line.rise]
  const shape = (ps,c,w,dash) => path(view,ps,c,w,dash)
  const [width,height] = d.four.size
  const wall = ([u,v]) => [141+42*width*(u-.5),833-42*height*(v-.5)]
  const hits = d.four[d.line]
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 560 922" width="100%" role="img" aria-label="World oblique, signed elevation comparison and separate Snail Footings" font-family="system-ui,sans-serif" font-size="15">
    <rect width="560" height="922" fill="#f8f6ef"/>
    ${label(18,25,actual?"ACTUAL   /   Gallery 144 → Rail 168":"PRETEND   /   EIGHT · signed OUT",color)}
    ${label(18,48,"World oblique · EIGHT lower XT",ink)}
    ${shape(d.ground,"#99a3a3")}${shape(close(d.here),"#77929a")}
    ${shape(close(d.four.crossing),gold,1.5)}
    ${shape(close(d.four.wall),gold,2.5)}
    ${shape(d.four.sight,gold,1.5,"4 4")}
    ${mark(view,d.four.center,gold)}
    ${d.table.map(ps=>shape(ps,ink,1)).join("")}
    ${d.cob.map(ps=>shape(ps,ink,3)).join("")}
    ${shape(d.rail,"#768996")}${shape(d.gallery,jade,3)}
    ${d.mouth.map(ps=>shape(ps,coral,2)).join("")}
    ${screen ? shape(close(screen),blue,1.5,"3 3") : ""}
    ${held?.seventh ? shape(close(held.seventh),"#884b98") + shape(close(held.cap),gold,3) : ""}
    ${mark(view,d.sacral,ink)}${mark(view,d.pretend.from,blue)}
    ${shape([line.from,line.toward],color,3,"8 4")}
    ${mark(view,line.from,color)}${mark(view,line.toward,color,6)}
    ${mark(view,d.gallery[index],jade,6)}
    ${label(24,332,"XT",blue)}${label(18,373,"Gallery "+index,jade)}${label(159,373,"COB + Table")}${label(300,373,"Cage",coral)}${label(383,373,"FOUR",gold)}
    <path d="M16 388H544 M294 401V662" stroke="#c0caca"/>
    ${label(18,416,"Run / rise  ·  A04 +Z / +Y")}
    ${path(section,[[-2,0],[10.5,0]],"#abb6ba",1)}
    ${path(section,[[0,0],[0,9]],"#abb6ba",1)}
    ${path(section,[[0,0],aim],color,2,"6 4")}${mark(section,aim,color)}
    ${path(gauge,d.workshop.six.points,jade,3)}
    ${path(gauge,d.workshop.four.points,gold,3)}
    ${path(gauge,d.workshop.two.points,ink,2)}
    ${label(20,635,"SIX",jade)}${label(80,635,"FOUR",gold)}${label(160,635,"TWO line")}
    ${label(20,658,"Origin comparison only")}
    ${label(312,416,"Snail  ·  native descent")}
    ${path(snail,d.arc,jade)}
    ${d.footings.map(f=>{
      const [x,y]=snail(f.native.point)
      return mark(snail,f.native.point,ink)+label(x+5,y-9,f.station)
    }).join("")}
    ${label(312,635,"Footings · prepared")}
    ${label(312,658,"YELLOW · no mount",gold)}
    <path d="M16 678H544" stroke="#c0caca"/>
    ${label(18,705,"FOUR  /  Crossing → RE-STEPPING Wall",gold)}
    ${path(wall,[[0,0],[1,0],[1,1],[0,1],[0,0]],gold,2.5)}
    ${d.four.rims.map(ps=>path(wall,ps.map(h=>h.uv),ink,1.5)).join("")}
    ${mark(wall,d.four.finished.uv,jade,4)}
    ${label(268,752,"Table rims · extended plane")}
    ${label(268,779,"Finished center",jade)}
    ${label(268,806,"Finite Wall",gold)}
    ${label(268,844,"Selected line · signed UV",color)}
    ${label(268,869,"FOUR   "+point(hits.crossing.uv))}
    ${label(268,894,"Wall     "+point(hits.wall.uv))}
  </svg>`
}

export function regard(item,reading,index) {
  const {bearings:d,receiver,purchase} = reading
  const line = d[d.line]
  const actual = d.line === "actual"
  const sample = item("station")
  sample.max = d.gallery.length-1
  sample.value = index
  item("plate").innerHTML = plate(d,index,receiver?.corners,purchase)
  item("bearing").textContent = [
    actual ? "Gallery /144 → "+d.destination : "Computatorium paths/0 · 0 → 2",
    "Chart "+d.chart+" "+point(line.from)+" → "+point(line.toward),
    "Vector "+point(line.vector), "World "+point(line.world),
    "run "+number(line.run), "rise "+number(line.rise), "length "+line.extent.toFixed(9),
    "elevation "+line.elevation.toFixed(9)+"°", "azimuth +X toward +Z "+number(line.azimuth)+"°"
  ].join(" · ")
  item("sample").textContent = "Gallery /"+index+" "+point(d.gallery[index])+
    " · native arc address "+number(d.developed[index])+" · no civic material assignment"
  const limits = [
    "Same Standing in chart "+d.chart+". "+(receiver ? receiver.phase+" Screen in dashed blue." : "No signed Screen.")+
      (purchase?.seventh ? " TURN "+purchase.turn+" · retained VII in violet, first civic cap in ochre." : " No carried section shown."),
    "EIGHT EIGHT lower XT "+point(d.pretend.from)+" · Seat upper XT "+point(d.seat_xt)+" · pan "+point(d.pan)+" · sacral "+point(d.sacral),
    "Structural THREE "+point(d.structural)+" · finished "+point(d.finished)+" · "+d.table_source+". FOUR Projectioning Crossing "+point(d.four.center)+" toward "+d.four.source+".",
    "Rim samples inside Wall (including repeats) "+d.four.rims.map(ps=>ps.filter(h=>h.inside).length+"/"+ps.length).join(", ")+". Dashed ochre joins the two views. XT and the Wall lie on the same side of FOUR. No straight passage.",
    "A04 "+d.workshop.frame+" · SIX and FOUR quarter gauges, camera-two line. Common numeric units in elevation only. Source-to-CUBICAL scale and phase unassigned.",
    d.footings.map(f=>f.id+" "+point(f.native.point)).join(" → ")+" · separate from placed Gallery.",
    d.gallery_source+" → "+d.rail_source+" · YELLOW. No receiving Rail, physical hinge or transfer."
  ]
  item("limits").replaceChildren(...limits.map(s=>{
    const row = document.createElement("li")
    row.textContent = s
    return row
  }))
  item("stations").hidden = false
}
