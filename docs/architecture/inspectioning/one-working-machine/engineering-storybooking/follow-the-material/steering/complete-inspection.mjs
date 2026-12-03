import {projectAddress} from "./projectioning.mjs"
import {sectionProfile,termProjection} from "./reservations.mjs"
import {add,near,scale} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {
  bodyPlacement,foldedNinth,registeredCamera,verifyConsumer,
} from "../../../../../constitutional-invariants/pretend-registration.mjs"
import {bodyFrame} from "./embodied-geometry.mjs"
import {currentTerm} from "./model.mjs"
import {bodyPaths} from "./embodied-drawing.mjs"
import {recoveredCob} from "./registration.mjs"

const $=id=>document.getElementById(id)
const position=point=>point.map(coordinate=>Number(coordinate.toFixed(6))).join(", ")
const renderedRecords=[
  ["complete-cob","THIS STEWARDLY CO-CAPTAIN COB","body"],
  ["complete-janusite","Native JANUSITE Segmentationing","derived"],
  ["complete-pointing","Pointing-able Thing","body"],
  ["complete-incoming","String INTO COB","comparison"],
  ["complete-held","String WITHIN COB","body"],
  ["complete-outgoing","String FROM COB INTO JANUSITE","material"],
  ["complete-active-extent","Exact Head and interim Tail address","material"],
]
const methods={
  authoritative:"Source geometry",derived:"Derived",provisional:"Provisional PRETEND",
  body:"Inherited bodily office",comparison:"Provisional PRETEND",material:"Registered material course",
}

export function connectComplete({geometry,origin,registeredPretend,read,draw,orbit,initial}) {
  const panel=$("complete-inspection")
  const selector=$("complete-thing")
  const disclosure=$("complete-detail")
  let model
  let active=initial, selected=origin.standing.id, role="free", placement="table", fold=0
  function prepare() {
    if (model) return
    model=registeredPretend()
    for (const item of [...model.records.map(r=>[r.id,r.name]),...renderedRecords]) {
      selector.add(new Option(item[1],item[0]))
    }
    selector.value=selected
  }
  $("complete-open").hidden=false
  if (initial) prepare()
  function paint(on) { panel.hidden=!on || !active }
  function pick(id) {
    if (!id || !Array.from(selector.options).some(option=>option.value===id)) return
    selected=id
    selector.value=id
    disclosure.open=true
    draw()
  }
  function setActive(value) {
    if (value) prepare()
    active=value
    $("complete-open").textContent=active ? "Return to inherited Inspectioning" : "Complete registered PRETEND"
    $("complete-open").setAttribute("aria-pressed",String(active))
    paint(true)
    orbit.reset()
  }
  $("complete-open").textContent=active ? "Return to inherited Inspectioning" : "Complete registered PRETEND"
  $("complete-open").setAttribute("aria-pressed",String(active))
  selector.onchange=()=>pick(selector.value)
  $("complete-camera").onchange=event=>{role=event.target.value;draw()}
  $("complete-placement").onchange=event=>{placement=event.target.value;draw()}
  $("complete-fold").oninput=event=>{fold=event.target.valueAsNumber;draw()}
  $("complete-withdraw").onclick=()=>{
    if (role==="free") orbit.scaleBy(1/.83)
  }
  $("complete-approach").onclick=()=>{
    if (role==="free") orbit.scaleBy(.83)
  }
  $("complete-return").onclick=()=>{
    orbit.reset()
    draw()
  }
  $("complete-dismiss").onclick=()=>{disclosure.open=false;draw();selector.focus()}
  disclosure.ontoggle=()=>{if (active) draw()}

  function interaction(intent,data) {
    if (intent==="pick") pick(data.target.registration)
    if (intent==="orbit" && role==="free") orbit.orbit(data.dx,data.dy,data.pan)
    if (intent==="zoom" && role==="free") orbit.scaleBy(data.factor)
    if (intent!=="key") return
    if (data.key==="Escape") {disclosure.open=false;draw();return}
    if (data.key==="Home") {orbit.reset();return}
    if (role!=="free") return
    const directions={ArrowLeft:[-20,0],ArrowRight:[20,0],ArrowUp:[0,20],ArrowDown:[0,-20]}
    if (directions[data.key]) orbit.orbit(...directions[data.key],data.shift)
    if (["=","+","-"].includes(data.key)) orbit.scaleBy(data.key==="-" ? 1/1.18 : 1.18,true)
  }

  function render({drawing,svg,course,text,project}) {
    const term=currentTerm(read())
    const particular=bodyPlacement(model,geometry,placement,term)
    const camera=registeredCamera(model,role,orbit)
    const witness=verifyConsumer(model,particular,camera,role,"actual Inspectioning renderer")
    const {body,through,pointing,material}=particular
    const frame=bodyFrame(geometry,body.origin,body.forward)
    const onBody=([x,y])=>add(body.origin,add(scale(frame.right,x*frame.scale),scale(frame.up,-y*frame.scale)))
    const articulated=body.form==="Square" ? recoveredCob.square : recoveredCob.globular
    const support=model.stage.ribbon.find(item=>item.id===through.section)
    const bodyRows=[
      {...renderedRecords[0], paths:bodyPaths().map(path=>path.map(onBody)),anchor:body.origin,
        purchase:body.origin, basis:[body.right,body.up,body.forward], points:articulated.map(onBody),
        source:recoveredCob.revision,depends:["complete-janusite",model.table.id],fitment:material.fitment},
      {...renderedRecords[1], paths:[[...through.vertices,through.vertices[0]],[support.point,add(support.point,support.axis)]],
        anchor:through.center,purchase:through.center,basis:through.frame,source:through.section,depends:["ribbon-course"]},
      {...renderedRecords[2],paths:[[pointing.from,pointing.toward]],anchor:pointing.from,purchase:pointing.from,source:pointing.id,depends:["complete-cob"]},
      {...renderedRecords[3],paths:[material.incoming.course],anchor:material.incoming.from,purchase:body.origin,
        source:material.incoming.id,depends:[model.nozzle.id,"complete-cob"],fitment:material.fitment},
      {...renderedRecords[4],paths:[[body.origin]],anchor:body.origin,purchase:body.origin,source:material.held.id,depends:["complete-cob"]},
      {...renderedRecords[5],paths:[material.outgoing.course],anchor:body.origin,purchase:body.origin,
        source:material.outgoing.id,depends:["complete-cob","complete-janusite"],fitment:material.fitment},
      {...renderedRecords[6],paths:[material.activeExtent],anchor:material.activeExtent[0],purchase:body.origin,
        source:material.held.id,depends:["complete-held"]},
    ].map((item,i)=>({...item,id:renderedRecords[i][0],name:renderedRecords[i][1],mode:renderedRecords[i][2]}))
    const records=model.records.map(record=>record.id===model.fold.id ? {...record,paths:[foldedNinth(model,fold)]} : record)
    records.push(...bodyRows)
    const targets=[]
    svg("rect",{x:8,y:8,width:584,height:584,rx:17,class:"embodied-field"})
    const actual=termProjection(term,read().grounding[read().held?.pocket],sectionProfile(geometry))
    if (actual?.chart) {
      course(Array.from({length:33},(_,i)=>projectAddress(actual.chart,i/32).curved),camera,"ordinary-projectioning",false,
        {"data-corresponding-projection":actual.term,"data-material-revision":actual.revision,"data-projection-law":actual.chart.law})
    }
    for (const record of records) {
      for (const [index,points] of record.paths.entries()) {
        const style=["complete-path",record.mode,record.id===selected?"focused":""].join(" ")
        if (points.length>=2) course(points,camera,style,false,
          {"data-complete-geometry":record.id,"data-complete-path":index})
        targets.push({id:record.id,registration:record.id,points})
      }
      const at=project(record.anchor,camera,600)
      if (at.depth>near && at.x>8 && at.x<592 && at.y>8 && at.y<592) {
        svg("circle",{cx:at.x,cy:at.y,r:record.id===selected?4:2.3,class:"complete-anchor",
          "data-complete-anchor":record.id})
      }
      for (const point of record.points ?? []) {
        const articulatedPoint=project(point,camera,600)
        if (articulatedPoint.depth>near) svg("circle",{cx:articulatedPoint.x,cy:articulatedPoint.y,r:2.8,
          class:"complete-anchor","data-complete-articulation":record.id})
      }
    }
    const item=records.find(record=>record.id===selected)
    const screen=project(item.anchor,camera,600)
    if (disclosure.open && screen.depth>near && screen.x>=10 && screen.x<=590 && screen.y>=10 && screen.y<=590) {
      svg("line",{x1:screen.x,y1:screen.y,x2:18,y2:574,class:"complete-tether","data-purchase":item.id})
    }
    text(20,575,"Native Pan · REFUSED",{class:"complete-refusal"})
    $("complete-caption").textContent=role==="free" ? "Independent ROUNDABOUT" :
      role==="table" ? "FROM fixed Table Camera" : "FROM the SEAM-centered Snail House Camera"
    $("complete-name").textContent=item.name
    const details=[methods[item.mode], "Position "+position(item.anchor), "Purchase "+position(item.purchase),
      "Basis "+(item.basis ?? [[1,0,0],[0,1,0],[0,0,1]]).map(position).join(" / "),
      "Through "+(item.depends.join(", ") || "retained source chart"),typeof item.source==="string" ? item.source : JSON.stringify(item.source),item.fitment ?? material.fitment]
    $("complete-provenance").textContent=details.join("\n")
    if (item.id==="cage" || item.id==="cage-bore" || item.id==="return-interval") {
      $("complete-provenance").textContent+="\n"+model.letters.map(letter=>letter.letter).join("")+" · N18→M19 RETURN"
    }
    if (item.id==="complete-cob" || item.id===model.table.id || item.id===model.snail.id) {
      $("complete-provenance").textContent+="\nTable eye → COB "+position(particular.regarding.table.body)+
        "\nSnail eye → same COB "+position(particular.regarding.snail.body)
    }
    $("complete-measures").textContent="SIXTH developed "+model.rest.developed.toFixed(6)+
      " · SEVENTH developed "+model.variance.developed.toFixed(6)+" · projected "+model.variance.projected.toFixed(6)+
      " · signed Fold "+fold+"°"
    $("complete-data").textContent=JSON.stringify({witness, camera, fixedTable:model.table.eye, snail:model.snail,
      placement:particular, selected, disclosed:disclosure.open, fold, seam:model.seam, guards:{held:read().held,
      occasions:read().embodied.occasions,standing:read().view}})
    return {camera,targets,tolerance:600*6/drawing.getBoundingClientRect().width,
      complete:{model,particular,role}}
  }
  return {active:()=>active,setActive,paint,interaction,render}
}
