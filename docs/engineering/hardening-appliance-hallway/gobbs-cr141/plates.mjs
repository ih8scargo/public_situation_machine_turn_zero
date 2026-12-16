import {readFileSync,writeFileSync} from "node:fs"
import {drawing} from "../../../../assets/js/conjoint-regard.js"
const here=file=>new URL(file,import.meta.url)
const [a,b]=JSON.parse(readFileSync(here("readback.json")))
const ink="#133950", teal="#006956", rust="#a13211", paper="#faf9f4"
const num=x=>x.toFixed(6)
const label=(x,y,str,size=17,fill=ink,weight=400)=>
  `<text x="${x}" y="${y}" fill="${fill}" font-size="${size}" font-weight="${weight}">${str}</text>`
function page(file,title,content){
  writeFileSync(here(file),`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 610" width="1000" height="610" font-family="DejaVu Sans,sans-serif"><title>${title}</title><rect width="1000" height="610" fill="${paper}"/>
  ${label(38,42,"GOBBS    /    CR-141      ·      PRIVATE SYNTHETIC TURN 2      /      CONDITIONAL READ",15,teal,700)}
  ${label(38,88,title,33,ink,700)}
  ${content}</svg>\n`)
}
const plan=drawing(a.display,a.screen).replace('width="100%"','x="22" y="118" width="656" height="425"')
page("camera.svg","Eight bearings and the finite Screen",plan+
  label(694,163,"ROOMING / 01",20,teal,700)+
  label(694,202,"Opening at "+num(a.display.camera.opening.parameter))+
  label(694,232,"Cloth behind the Eye",17,rust)+
  label(694,279,"NINTH through VII",20,teal,700)+
  label(694,317,"Area       "+a.through.area.toFixed(9))+
  label(694,347,"Transit     "+a.through.transit.parameter.toFixed(9))+
  label(694,377,"Straight rail misses VII",17,rust)+
  label(694,425,"The dot is a test point.")+
  label(694,454,"No elected seated ray.")+
  label(38,576,"The plan and the Screen use separate scales. The green section belongs to this receiver alone.",17,ink))
const margins=[]
for(const [i,c] of a.display.corners.entries()){
  const y=219+i*70
  const r=b.display.corners[i]
  margins.push(label(38,y,c.id,19,ink,700),label(180,y,num(c.receiver.parameter)),
    label(362,y,num(c.margin),17,rust),label(565,y,num(r.receiver.parameter)),
    label(741,y,num(r.margin),17,teal),
    `<rect x="180" y="${y+10}" width="${-28*c.margin}" height="7" fill="${rust}"/><rect x="565" y="${y+10}" width="${28*r.margin}" height="7" fill="${teal}"/>`)
}
page("ninth.svg","Where the registered views meet the receiver",
 label(180,140,"A   /   Registered ray",20,rust,700)+label(565,140,"B   /   Addressed corner to center",20,teal,700)+
 label(38,174,"Aperture")+label(180,174,"Parameter")+label(362,174,"Margin")+label(565,174,"Parameter")+label(741,174,"Margin")+
 margins.join("")+label(38,508,"Bars show absolute margin in native units. A negative parameter is behind the origin.")+
 label(38,543,"The addressed upper corner is on the boundary. B looks from that corner to the center.")+
 label(38,578,"Neither chart supplies the independent visiting frame or a material passage.",17,ink,700))
const {buttoning:wall,paired}=a.display.current
const dot=(a,b)=>a.reduce((s,x,i)=>s+x*b[i],0)
const project=p=>{
  const offset=p.map((x,i)=>x-wall.center[i])
  return [300+226*dot(offset,wall.axes[0]),490-226*dot(offset,wall.axes[1])]
}
const outline=(ps,color)=>`<polygon points="${ps.map(project).join(" ")}" stroke="${color}" stroke-width="2.8" fill="${color}" fill-opacity=".08"/>`
const cap=paired.cage.from.vertices
page("cloth.svg","The Buttoning fixes the finite locality",
  label(38,132,"Looking normal to the Pocketing",18,ink,700)+
  outline(wall.vertices,teal)+outline(cap,rust)+
  cap.map((p,i)=>{const [x,y]=project(p);return label(x+6,y-6,i+1,18,rust,700)}).join("")+
  label(570,154,"Elected aperture   /   TURN "+wall.opened,20,teal,700)+
  label(570,188,wall.extent.join(" × ")+" native units")+
  label(570,238,"Leading cap   /   projected outline",19,rust,700)+
  label(570,276,"Vertex")+label(700,276,"Depth")+label(837,276,"Margin")+
  wall.cap.map((x,i)=>label(580,312+i*36,i+1)+label(700,312+i*36,num(x.depth))+label(837,312+i*36,num(x.margin),17,rust)).join("")+
  label(570,486,"All four vertices are off the plane.")+
  label(570,515,"All four lateral margins are negative.")+
  label(38,577,"This comparison preserves the cap in World coordinates. It does not test a new material transfer.",16))
const levels=a.display.stations
const grade=a.display.coiling
const points=levels.map(t=>[70+53*t.index,403-115*(t.point.a[1]-levels[0].point.a[1])])
page("stations.svg","Helical stations and the retained Gallery",
  label(38,131,"Rise by preparation order    /    45° per station    /    +0.125 native units",18)+
  levels.map((t,i)=>{
    const [x,y]=points[i],color=t.gallery===null?rust:teal
    return `<line x1="${x}" y1="${y}" x2="${x}" y2="425" stroke="#cad2cf"/><circle cx="${x}" cy="${y}" r="6" fill="${color}"/>`+
      label(x-9,y-18,t.gallery??"–",16,color,700)+label(x-7,452,t.index,16)
  }).join("")+
  label(38,500,"0–8    Gallery sample above each station",18,teal,700)+
  label(530,500,"9–16    Outside the retained range",18,rust,700)+
  label(38,544,"Radius "+grade.radius+"     Pitch +"+grade.pitch+"     Curvature "+num(grade.curvature)+"     Historical endpoint gap "+num(grade.gap))+
  label(38,578,"A station does not set a Letter, WEDGING extent, TURN or elapsed time.",17))
