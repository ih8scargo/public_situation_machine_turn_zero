import {projectAddress,finiteSection} from "./projectioning.mjs"
import {add,cross,dot,look,near,scale,subtract,unit} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {targetRegistration,targetVertices} from "./model.mjs"
import {bodyFrame,openingTab,workingTable} from "./embodied-geometry.mjs"
import {currentMaterial,eligibleCobEdit} from "./embodied-use.mjs"
import {retainedOrdinaryTerms,stagingSource} from "./sixth-ordinary.mjs"
import {tunnelingReadings} from "./sixth-geometry.mjs"
import {eighthEncounter,eighthOffice,embodimentViewing,footingSubjects,glassComparison,letterContinuity,letterSubject,tableSubject} from "./seventh-regarding.mjs"
import {nettingView} from "./eighth-netting.mjs"
import {recoveredCob} from "./registration.mjs"
import {approachPoint} from "./theatre.mjs"

import {originChart, revision, squareUse, verifyCameraUse, verifyCircle} from "../../../../../constitutional-invariants/origin-registration.mjs"

const X=[1,0,0], Y=[0,1,0], Z=[0,0,1]
const fixtureCamera=(eye,aim,lens)=>({...look(eye,aim,lens),aspect:1})
const pad=(point,a,b)=>add(point,add(a,b))
const pointsOf=face=>[[-1,-1],[1,-1],[1,1],[-1,1]].map(([a,b])=>
  pad(face.center,scale(face.right,face.halfSpans[0]*a),scale(face.up,face.halfSpans[1]*b)))

export function embodiedRegisters(origin) {
  const row=(id,name,at,paths,office,toward=[])=>({id,key:id,name,origin:at,geometry:paths,
    revision:origin.revision,predecessor:"1ad1c989d389a443665e66667090b2eebb22a3da",
    source:origin.source,group:"Originating Projectioning",form:"signed PRETEND reference",
    chart:"Composed World",dimensions:null,status:["Source-backed"],disposition:"REGISTERED within source scope",
    office,inspection:"Bug-Eyed Regarding Ball",according:"Preserve conjoint source and signed basis",toward,through:[]})
  return [
    row(origin.standing.id,origin.standing.office,origin.standing.center,origin.standing.paths,
      "Appointed diameter EIGHT · bounding Groundward axle comparison, installed center YELLOW",["AI:groundward-zero"]),
    row(origin.here.id,"THIS HERE APPROACHING LANDINGING FROM HERE · FOUR × FOUR",origin.here.center,
      [[...origin.here.corners,origin.here.corners[0]]],"Descending from the monitor toward the sacral reference",[origin.zeroeth.id]),
    row(origin.next.id,"THIS NEXT APPROACHING LANDINGING FROM HERE · FOUR × FOUR",origin.next.center,
      [[...origin.next.corners,origin.next.corners[0]]],"Perpendicular Stage Apron comparison",[origin.zeroeth.id]),
    row(origin.zeroeth.id,"ZEROETH BEARINGING · XT TOWARD YT",origin.zeroeth.from,
      [[origin.zeroeth.from,origin.zeroeth.toward]],"Both centers and continuing Line PINNING",[origin.here.id,origin.next.id]),
    row("originating:section","Conjoint monitor, SEAM, Seat, sacral PITTONING and Sounding Cup",origin.monitor.origin,
      [[origin.monitor.origin,origin.lock.point,origin.axleFoot],origin.seam.projected,origin.cupRay],
      "Native and derived references, mounted hinge and optical correspondence remain separate",
      [origin.here.id,origin.next.id,"landinging","table","monitor","cup","stage-apron"]),
  ]
}

let tracedBody
export function bodyPaths() {
  return tracedBody ??= recoveredCob.paths.map((d,index)=>{
    const path=document.createElementNS("http://www.w3.org/2000/svg","path")
    path.setAttribute("d",d)
    const end=path.getTotalLength()
    const count=index ? 24 : 56
    return Array.from({length:count+1},(_,i)=>{
      const p=path.getPointAtLength(end*i/count)
      return [p.x,p.y]
    })
  })
}

function ring(center,right,up,radius) {
  return Array.from({length:64},(_,i)=>{
    const angle=i*Math.PI/32
    return pad(center,scale(right,radius*Math.cos(angle)),scale(up,radius*Math.sin(angle)))
  })
}

export function drawEmbodied({state,geometry,theatre,origin,targets,controls,orbit,registers,selection,drawing,svg,course,text,project,plotRegistered,tablePlacement,registeredAssembly}) {
  const registration = squareUse(origin,"ordinary renderer")
  const {phase,viewing}=state.embodied
  const {full,held,displacement,labelMotion,approach:progress,disclosureOpen,selectedThing,regarded,showMouths,assembly,sample,canAuthor,seventh}=controls
  const door=theatre.gallery[viewing]
  const table=workingTable(geometry,theatre.gallery[0])
  const material=currentMaterial(state,geometry,origin)
  const localForward=door.direction
  const localEye=theatre.eye
  const body=state.appliance.exchange
  const candidates=[]
  let camera,consoling=null, fixedTable=null, encounter=null, glass=null, letter=null
  let office = {revision, chart:originChart, cameraRole:"section-comparison", id:"section-regarding",
    ceiling:origin.references.ceiling, appointsCeiling:false}
  const useTable=phase==="table"
  const netting=useTable && !full ? controls.netting : null
  const doorFrame={center:door.origin, right:unit(cross(localForward,Y)),up:Y,normal:localForward,
    halfSpans:geometry.joints.exchange.door.half_spans}
  if (phase==="closed") {
    camera=fixtureCamera([0,0,5.8],[0,0,0],3.7)
    office={revision, chart:"Original opening XY", cameraRole:"opening-specimen", id:"opening-regarding"}
  }
  else if (full) {
    const base=geometry.composition.center
    const focused=selection?.focusAnchor?.origin ? selection.approach*.55 : 0
    const center=focused ? add(scale(base,1-focused),scale(selection.focusAnchor.origin,focused)) : base
    camera=orbit.camera(add(center,[8-focused,6-focused,11-2*focused]),center,1.6)
    office={revision,chart:originChart,cameraRole:"transient-regarding",id:"inspection-orbit"}
  } else if (useTable) {
    // Orientation and lens are a working comparison. The registered eye is fixed.
    const aim=add(table.center,scale(localForward,.34))
    const fixedCamera=fixtureCamera(table.camera,aim,1.75)
    const fixedOffice={revision,chart:"Door ONE · rigid Table comparison",cameraRole:"native-table",id:table.cameraOffice,
      nativeEye:table.nativeCamera,adapter:table.cameraAdapter}
    verifyCameraUse(fixedCamera,fixedOffice,"ordinary renderer · invariant Table readback","native-table")
    fixedTable={camera:fixedCamera,office:fixedOffice}
    if (orbit.atRest()) {
      camera=fixedCamera
      office=fixedOffice
    } else {
      camera=orbit.camera(table.camera,aim,1.75)
      office={revision,chart:"Door ONE · transient Table Regarding",cameraRole:"transient-regarding",id:"working-table-orbit"}
    }
  } else if (["interior","door-puffed","grounded","pocket-poofed"].includes(phase)) {
    const extent=Math.hypot(...subtract(door.origin,localEye))
    camera=orbit.atRest() ? fixtureCamera(localEye,door.origin,extent*.56) :
      orbit.camera(localEye,door.origin,extent*.56)
    office={...office,cameraRole:"addressed-door",id:door.id}
  } else {
    const aim=origin.monitor.origin
    camera=orbit.camera(add(aim,[5,4,6]),aim,1.8)
  }
  if (seventh.embodiment && !full && useTable) {
    camera=embodimentViewing(seventh.embodiment.paths,orbit)
    office={revision,chart:"Seventh signed native source fit",cameraRole:"transient-regarding",id:"seventh-embodied-regarding"}
  }
  if (netting) {
    const {thing,frames,commonOnward}=netting.registered
    const evidence=netting.ninth ? [netting.ninth.platform.path,netting.ninth.handoff.path] : []
    camera=nettingView(orbit,[...thing.paths,frames.outer.corners,frames.inner.corners,...evidence],netting.commonOnward ? commonOnward.direction : null)
    office={revision,chart:"Source-addressed Fieldside comparison",cameraRole:"transient-regarding",id:"eighth-fieldside-regarding"}
  }
  const expectedRole=netting || seventh.embodiment && !full && useTable ? "transient-regarding" : phase==="closed" ? "opening-specimen" : full ? "transient-regarding" :
    useTable ? (orbit.atRest() ? "native-table" : "transient-regarding") :
      ["exterior","theatre-puffed"].includes(phase) ? "section-comparison" : "addressed-door"
  verifyCameraUse(camera,office,"ordinary renderer",expectedRole)
  function faceHit(id,face,extra={},paint=null) {
    candidates.push({id,face,...extra,...(extra.neighbor ? {silhouette:pointsOf(face)} : {})})
    if (paint) course(pointsOf(face),camera,paint,true,{"data-embodied-target":id})
  }
  function line(id,points,style,extra={},close=false) {
    course(points,camera,style,close,{"data-embodied-target":id})
    candidates.push({id,points:close ? [...points,points[0]] : points,...extra})
  }
  function mark(id,point,caption,style="embodied-caption",key=null) {
    const at=project(point,camera,600)
    if (at.depth>near && at.x>0 && at.x<600 && at.y>0 && at.y<600) {
      svg("circle",{cx:at.x,cy:at.y,r:3.5,class:"embodied-anchor","data-embodied-anchor":id})
      text(at.x+8,at.y-7,caption,{class:style,...(key?{"data-embodied-key":key,tabindex:0,role:"button"}:{})})
    }
  }
  function purchaseAt(id,point,label,attributes={},intent={}) {
    const at=project(point,camera,600)
    if (at.depth<=near || at.x<=12 || at.x>=588 || at.y<=12 || at.y>=588) return null
    svg("circle",{cx:at.x,cy:at.y,r:14,class:"embodied-consoling-purchase","data-embodied-key":id,
      tabindex:0,role:"button","aria-label":label,...attributes})
    candidates.push({id,points:[point],screenPurchase:Number(attributes.r ?? 14)+3,...intent})
    return at
  }
  function cobSkin(cob,particular=null,ordinaryOpening=false) {
    const pointOnBody=([x,y])=>pad(cob.origin,scale(cob.right,x*cob.scale),scale(cob.up,-y*cob.scale))
    const [outline,highlight]=bodyPaths()
    const square=Boolean(state.held)
    const corporeal=svg("g",{"data-body-form":square?"Square":"Globular",
      class:square || state.computing.operation ? "" : "embodied-bobbining"})
    const skin=course(outline.map(pointOnBody),camera,"embodied-cob-face",true,{"data-cob":"AI:cob",
      "data-source":cob.source,"data-material":particular?.material ?? "","data-revision":particular?.revision ?? "",
      "data-cob-course":particular ? "WITHIN" : "", "data-held-term":particular?.id ?? "",
      ...(ordinaryOpening ? {"data-inaugural-cob":"registered"} : {})})
    const glint=course(highlight.map(pointOnBody),camera,"embodied-cob-highlight")
    if (skin) corporeal.append(skin)
    if (glint) corporeal.append(glint)
    const articulated=square ? recoveredCob.square : recoveredCob.globular
    for (const [index,point] of articulated.entries()) {
      const foot=course(ring(pointOnBody(point),cob.right,Y,recoveredCob.pointRadius*cob.scale),camera,"embodied-foot",true,
        {"data-point-index":index})
      if (foot) corporeal.append(foot)
    }
  }
  function inspectStage() {
    const stage=theatre.stage
    for (const [panel,vertices] of stage.panels.entries()) course(vertices,camera,"embodied-stage",true,
      {"data-integral-stage":stage.id,"data-stage-panel":panel,"data-stage-support":stage.support})
    const opened=phase!=="exterior"
    course(stage.aperture.vertices,camera,opened?"embodied-stage-opening":"embodied-stage-closed",true,
      {"data-stage-aperture":stage.aperture.id,"data-open":opened})
    if (full) return
    const point=pad(stage.center,scale(stage.along,-stage.span/4),scale(stage.down,stage.depth/2))
    const at=purchaseAt("stage-apron-purchase",point,"Inspect the Stage Apron",
      {"data-stage-purchase":stage.id,"aria-expanded":String(selectedThing?.id==="stage-apron-purchase")},
      {readback:"Stage Apron · common FOUR SEAM and Ribbon aperture. The aperture and fixed Apron are registered PRETEND. Mounted hinge and occupied clearance remain open."})
    if (at) text(at.x+19,at.y+5,"Stage Apron",{class:"embodied-cob-label"})
  }
  function ordinaryOpeningCob(place,bearing) {
    const cob=bodyFrame(geometry,place,bearing)
    cobSkin(cob,null,true)
    if (full) return
    const at=purchaseAt("opening-cob",cob.origin,"Inspect the COB",
      {"data-opening-cob-purchase":cob.id,"aria-expanded":String(selectedThing?.id==="opening-cob")},
      {readback:"COB · registered articulated Body. Fashioning opens when the particular Pocketing qualifies."})
    if (at) text(at.x+19,at.y+5,"COB",{class:"embodied-cob-label"})
  }
  svg("rect",{x:10,y:10,width:580,height:580,rx:17,class:"embodied-field"})
  if (phase!=="closed" && (!useTable || full)) inspectStage()
  if (phase==="closed") {
    const tab=openingTab(displacement)
    const purchase=tab.purchase, origin=tab.origin
    const sourceFace={center:tab.circle.center,right:X,up:Y,normal:Z,halfSpans:[tab.sheet.half_width,tab.sheet.half_height]}
    course(pointsOf(sourceFace),camera,"embodied-opening-sheet",true)
    course(ring(tab.circle.center,X,Y,tab.circle.radius),camera,"embodied-historic-ring",true,{"data-opening-circle":tab.circle.radius})
    course(ring(purchase.anchor,X,Y,purchase.anchor_radius),camera,"embodied-historic-anchor",true)
    course([purchase.anchor,add(origin,[0,purchase.tab_half,0])],camera,"embodied-string",false,{"data-string-length":purchase.length})
    const tabFace={center:origin,right:X,up:Y,normal:Z,halfSpans:[purchase.tab_half,purchase.tab_half]}
    const outer=pointsOf(tabFace), inner=pointsOf({...tabFace,halfSpans:[purchase.hollow_half,purchase.hollow_half]})
    const path=points=>points.map((p,i)=>{
      const at=project(p,camera,600)
      return (i?"L":"M")+at.x+" "+at.y
    }).join(" ")+" Z"
    svg("path",{d:path(outer)+" "+path(inner),"fill-rule":"evenodd",class:"embodied-tab","data-embodied-key":"pull",
      "data-hollow-square":purchase.tab_half*2,"data-hollow-span":purchase.hollow_half*2,tabindex:0,role:"button",
      "aria-label":"Pull the tab to stand open the Toy Box FROM HERE."})
    faceHit("pull",tabFace,{pull:true})
  } else if (full || ["exterior","theatre-puffed"].includes(phase)) {
    if (full) {
      plotRegistered(targets,camera)
      for (const row of registers) {
        if (!row.origin || String(row.chart??"").startsWith("Detached ")) continue
        for (const path of row.geometry) if (path.length) candidates.push({id:row.key,points:path,registration:row.key})
      }
    }
    line(origin.here.id,origin.here.corners,"embodied-here",{registration:origin.here.id},true)
    line(origin.next.id,origin.next.corners,"embodied-next-square",{registration:origin.next.id},true)
    line(origin.zeroeth.id,[origin.zeroeth.from,origin.zeroeth.toward],"embodied-pin",{registration:origin.zeroeth.id})
    line("seat-lock",[origin.monitor.origin,origin.lock.point,origin.axleFoot],"embodied-course",{registration:"originating:section"})
    line("cup",origin.cupRay,"embodied-cup",{registration:"cup"})
    line("seam",origin.seam.projected,phase==="exterior"?"embodied-seam-closed":"embodied-seam-open",{registration:"seam"})
    const standingForView = origin.standing
    verifyCircle(standingForView,"ordinary renderer")
    for (const [sector,path] of standingForView.paths.entries())
      course(path,camera,"embodied-floor",false,{"data-appointed-landinging":sector})
    for (const path of geometry.composition.things.find(thing=>thing.id==="table").paths)
      course(path,camera,"embodied-native-table",false)
    if (full) {
      const floorFace={center:origin.floor.origin,right:origin.floor.basis[0],up:origin.floor.basis[1],
        normal:origin.floor.basis[2],halfSpans:geometry.joints.exchange.floor.half_spans}
      faceHit("floor",floorFace,{registration:"gallery-floor",press:true,floor:true},"embodied-floor")
      const p=project(origin.floor.origin,camera,600)
      if (p.depth>near) {
        const labelX=Math.max(68,Math.min(505,p.x+18+labelMotion))
        svg("line",{x1:p.x,y1:p.y,x2:labelX,y2:p.y-29,class:"embodied-tether","data-floor-source":origin.floor.id})
        text(labelX,p.y-33,"FLOORING ZERO · Gallery Floor witness",{class:"embodied-caption","data-floor-readable":origin.floor.id,
        "data-embodied-key":"floor",tabindex:0,role:"button"})
      }
    }
    mark(origin.here.id,origin.here.center,"HERE")
    mark(origin.next.id,origin.next.center,"NEXT")
    mark("cup",origin.cup,"Sounding Cup")
    mark("sacral",origin.sacral,"Sacral PITTONING")
    if (!full) {
      const face={center:origin.here.center,normal:origin.here.basis[2],right:origin.here.basis[0],
        up:origin.here.basis[1],halfSpans:[2,2]}
      faceHit("exterior",face,{action:"step"})
      const {body}=tablePlacement(null)
      ordinaryOpeningCob(body.origin,body.forward)
    }
  } else if (!useTable) {
    const edge=[door.path[0],door.origin,door.path.at(-1)]
    const plane=state.theatre.approval?.plane
    const approach=phase!=="interior" && plane ? {
      center:plane.center,normal:plane.normal,right:plane.right,up:plane.up,halfSpans:plane.halfSpans,
    } : null
    const extension=scale(Y,-doorFrame.halfSpans[1])
    course(edge.map(point=>add(point,extension)),camera,"embodied-door-threshold",false)
    faceHit(door.id,doorFrame,{action:"step",press:phase==="interior"}, "embodied-door")
    if (approach) course(pointsOf(approach),camera,"embodied-approach-sample",true)
    if (phase!=="interior") {
      const coursePoints=state.theatre.approval && [0,.25,.5,.75,1].map(f=>approachPoint(state.theatre.approval,theatre,f))
      if (coursePoints) course(coursePoints,camera,"embodied-course",false,{"data-bellows":"presentation-samples"})
      const place=state.theatre.approval ? approachPoint(state.theatre.approval,theatre,progress) : door.from
      ordinaryOpeningCob(place,localForward)
      course([place,door.origin],camera,"embodied-pointer",false)
    }
    mark(door.id,add(door.origin,[0,.28,0]),"Gallery Door "+door.ordinal)
  } else if (netting) {
    const {thing,frames,floors,commonOnward,origins}=netting.registered
    const particular=netting.configuration
    const frame=particular?.frames?.inner ?? frames.inner
    const source={id:thing.id,source:thing.source,revision:thing.revision}
    for (const [index,path] of thing.paths.entries())
      course(path,camera,"eighth-source",false,{"data-eighth-thing":thing.id,"data-eighth-source":thing.source,
        "data-eighth-revision":thing.revision,"data-eighth-path":index})
    const anchor=project(thing.center,camera,600)
    if (!netting.selected && !netting.settled && anchor.depth>near) {
      purchaseAt("eighth:thing",thing.center,"Appoint the marked Thing",{"data-eighth-purchase":thing.id},{netting:source})
      text(anchor.x+17,anchor.y-13,thing.name,{class:"embodied-caption"})
    }
    if (netting.selected || netting.settled) {
      course(frame.corners,camera,"eighth-cross",true,{"data-eighth-frame":"inner","data-eighth-frame-id":frame.id})
      if (!netting.settled) {
        const [right,up,normal]=frame.basis
        const face={center:frame.center,right,up,normal,halfSpans:[frame.width/2,frame.width/2]}
        faceHit("eighth:region",face,{addressAt:point=>{
          const displacement=subtract(point,face.center)
          return {...source,selection:[dot(displacement,right),dot(displacement,up)].map(value=>Math.max(-1,Math.min(1,value)))}
        }})
      }
    }
    if (netting.disposition && anchor.depth>near)
      text(anchor.x,anchor.y+24,netting.disposition.words,{class:"eighth-words","text-anchor":"middle","data-eighth-word":thing.id})
    if (netting.inspect) {
      const working=particular?.frames ?? frames
      course(working.outer.corners,camera,"eighth-reference",true,{"data-eighth-frame":"outer","data-eighth-frame-id":working.outer.id})
      for (const [index,rail] of (particular?.wedging?.railPairs ?? []).entries())
        course(rail,camera,"eighth-wedging",false,{"data-eighth-wedging":index})
      for (const floor of Object.values(floors))
        course(floor.path,camera,"eighth-floor",true,{"data-eighth-floor":floor.id})
      for (const [index,path] of origins.tableRings.entries())
        course(path,camera,"eighth-floor",true,{"data-eighth-table-ring":index})
      course(origins.bridge,camera,"eighth-floor",false,{"data-eighth-bridge":"AI:bridge"})
      for (const [index,panel] of origins.apron.panels.entries())
        course(panel,camera,"eighth-floor",true,{"data-eighth-apron":origins.apron.id,"data-eighth-apron-panel":index})
      const {reach,ray,light}=particular ?? {}
      for (const [office,record] of [["reach",reach],["ray",ray],["light",light],["onward",commonOnward]]) {
        if (record?.from && record?.toward)
          course([record.from,record.toward],camera,"eighth-"+office,false,{"data-eighth-line":office})
      }
      const slices=particular?.slices ?? []
      const slice=slices[netting.settled ? slices.length-1-netting.sliceIndex : netting.sliceIndex]
      if (slice) for (const [index,path] of slice.world.entries())
        course(path,camera,"eighth-slice",false,{"data-eighth-slice":slice.id,"data-eighth-slice-path":index,
          "data-eighth-slice-source":slice.source})
    }
    if (netting.ninth) {
      const {handoff,road,platform,gauge,optics}=netting.ninth
      course(platform.path,camera,"ninth-platform",false,{"data-ninth-part":"platform"})
      course(handoff.path,camera,"ninth-tube",false,{"data-ninth-part":"table-to-tube","data-ninth-fit":"unqualified"})
      course(handoff.comparativeBend.path,camera,"ninth-bend",false,{"data-ninth-part":"refused-bend"})
      course([road.from,road.toward],camera,"ninth-road",false,{"data-ninth-part":"diagonal-B"})
      course([optics.seam.from,optics.seam.toward],camera,"ninth-platform",false,{"data-ninth-part":"seam"})
      for (const sample of gauge.references)
        course(sample.overlay,camera,"ninth-gauge",false,{"data-ninth-gauge":sample.bearing})
      const stringing=netting.material?.accounts.stringing.course
      if (stringing) course(stringing.points,camera,"ninth-stringing",false,{"data-ninth-stringing-source":stringing.source})
      for (const slot of netting.material?.accounts.chaining.reservations ?? [])
        course([slot.leadingToe.road,slot.trailingToe.road],camera,"ninth-reservation",false,
          {"data-ninth-reservation":slot.id,"data-ninth-material":netting.material.material})
    }
    if (particular?.region?.world) {
      const selected=project(particular.region.world,camera,600)
      const cross=project(particular.region.cross,camera,600)
      if (selected.depth>near) svg("circle",{cx:selected.x,cy:selected.y,r:6,class:"eighth-region","data-eighth-region":thing.id})
      if (cross.depth>near) svg("circle",{cx:cross.x,cy:cross.y,r:5,class:"eighth-region","data-eighth-cross-region":frame.id})
    }
  } else {
    const tableFace=table.face
    course(table.rings.at(-1).points,camera,"embodied-table-surface",true,{"data-working-table":table.id})
    for (const ring of table.rings) course(ring.points,camera,"embodied-table-ring",true,{"data-table-division":ring.diameter})
    course(ring(table.center,table.face.right,table.face.up,table.bore),camera,"embodied-bore",true)
    faceHit("working-table",tableFace,{action:"step",accept:({point})=>{
      const radius=Math.hypot(...subtract(point,table.center))
      return radius>=table.bore && radius<=table.radius
    }})
    const target=state.grounding[state.view.pocket]
    const source=stagingSource(geometry,door)
    line("gallery-staging-source",pointsOf(doorFrame),"ordinary-gallery-door",{
      readback:source.office+" · Gallery Door "+door.ordinal+" · inherited "+source.sample.letter+" available for tracing."},true)
    course([doorFrame.center,door.path[0],door.path.at(-1)],camera,"ordinary-gallery-door",false,
      {"data-staging-source":source.galleryDoor})
    const localSuccessions=(state.embodied.localSuccessions ?? []).filter(item=>item.rooming.id===target?.room)
    const adjoining=new Map(targets.map(item=>[item.key,item]))
    for (const footing of localSuccessions) {
      const roomPocket=state.grounding[footing.nextPocketing.key]
      if (roomPocket) adjoining.set(roomPocket.key,roomPocket)
      course(footing.source.platform,camera,"ordinary-footing",true,{"data-local-footing":footing.id})
      course(geometry.operating.assembly.ribbon.slice(footing.coil.from,footing.coil.toward+1).map(item=>item.point),
        camera,"ordinary-footing",false,{"data-local-coil":footing.id})
    }
    for (const neighbor of adjoining.values()) {
      if (!target || neighbor.key===target.key ||
        !(neighbor.adjacentTo===target.key || target.adjacentTo===neighbor.key || neighbor.parent===target.key || target.parent===neighbor.key)) continue
      const face=targetRegistration(neighbor)
      faceHit(neighbor.key,face,{neighbor:neighbor.key,press:true},held?.id===neighbor.key?"embodied-held":"embodied-relation")
      mark(neighbor.key,neighbor.center,"WEDGING","embodied-caption",neighbor.key)
    }
    if (material.nozzle) line("xt-toward-yt",[material.nozzle.from,material.nozzle.toward],"embodied-pin",
      {registration:origin.zeroeth.id})
    if (material.newMaterial) {
      course([material.newMaterial.from,material.newMaterial.toward],camera,"embodied-thread",false,
        {"data-yt-toward-yt":material.newMaterial.id,"data-revision":material.newMaterial.revision})
    }
    if (body?.course.path) course(body.course.path,camera,"embodied-course",false,{"data-exchange":"through-way"})
    if (body?.course.sections) body.course.sections.forEach((path,i)=>course(path,camera,"embodied-course",false,
      {"data-exchange":i===0?"over-bridge":"receiving-reference"}))
    const registered=material.projection
    const placements=retainedOrdinaryTerms(state,target?.room).filter(term=>term.id!==material.term?.id)
      .map(term=>({term,projection:term.secured.placement}))
    if (registered?.chart) placements.push({term:material.term,projection:registered})
    for (const {term,projection:item} of placements) {
      const reading=tunnelingReadings(item,term,state.grounding[item.pocketing],material.nozzle)
      const office=term.secured ? reading.FIVE : reading.TWO
      const reciprocal=office.office==="FIVE"
      const highlighted=term.id===regarded
      const projected=Array.from({length:33},(_,i)=>projectAddress(item.chart,reciprocal ? 1-i/32 : i/32).curved)
      const style=!reciprocal || highlighted ? "ordinary-projectioning" : "ordinary-retained-material"
      course(showMouths ? projected : projected.slice(2,-2),camera,style,false,
        {"data-material-projection":item.term,"data-material-revision":item.revision,"data-projection-law":item.chart.law,
          "data-reading-office":office.office,"data-tunnel-from":office.start.q,"data-tunnel-toward":office.end.q})
      const ahead=projected[17],previous=projected[15]
      const back=scale(unit(subtract(previous,ahead)),.032)
      const across=scale(item.chart.binormal,.023)
      course([pad(ahead,back,across),ahead,pad(ahead,back,scale(across,-1))],camera,
        "ordinary-tunnel-direction",false,{"data-tunnel-direction":office.office})
      if (showMouths) for (const sample of [office.samples[0],office.samples.at(-1)])
        course(ring(sample.curved,sample.tangent,sample.radial,.032),camera,"ordinary-tunnel-mouths",true,
          {"data-tunnel-mouth":sample.sourceQ,"data-tunnel-term":term.id})
    }
    if (registered?.chart) {
      const midpoint=projectAddress(registered.chart,.5)
      const finite=[[-1,-1],[1,-1],[1,1],[-1,1]].map(([u,v])=>
        finiteSection(registered.chart,registered.profile,.5,u*registered.profile[0],v*registered.profile[1]))
      if (finite.every(Boolean)) course(finite,camera,"ordinary-projectioning-section",true,{"data-finite-section":registered.term})
      if (!seventh.enabled) purchaseAt("projection-address",midpoint.curved,"Inspect the material address HALF",
        {"data-reservation-address":registered.term,"data-source-q":.5},
        {readback:"HALF · "+registered.term+" · revision "+registered.revision+" · registered quarter-circle, PRETEND occupied joins."})
    }
    const placement=tablePlacement(material.term)
    const bodilyCenter=table.place(placement.body.origin)
    const bodilyBearing=subtract(table.place(add(placement.body.origin,placement.body.forward)),bodilyCenter)
    const cob=bodyFrame(geometry,bodilyCenter,bodilyBearing)
    const {incoming,held:within,outgoing,fitment}=placement.material
    if (material.term) {
      const data=part=>({"data-cob-course":part,"data-material":within.id,"data-revision":within.revision,
        "data-held-term":within.time})
      course(incoming.course.map(table.place),camera,"embodied-body-comparison",false,data("INTO"))
      course(outgoing.course.slice(0,3).map(table.place),camera,"embodied-body-comparison",false,
        {...data("FROM"),"data-janusite-section":placement.through.section})
      const section=placement.through.vertices.map(table.place)
      course(section,camera,"embodied-body-comparison",true,{"data-ordinary-janusite":placement.through.section,
        "data-scope":fitment})
    }
    if (seventh.letter || seventh.enabled) {
      const current=letterContinuity(geometry,origin,material.term,target)
      const selected=placements.find(item=>item.term.id===regarded)?.term
      const earlier=selected && selected.id!==material.term?.id ?
        letterContinuity(geometry,origin,selected,state.grounding[selected.secured.placement.pocketing]).authored : null
      letter={...current,earlier}
      if (seventh.letter) for (const traced of [letter.authored,letter.earlier]) {
        if (!traced) continue
        course(traced.path,camera,"seventh-letter",false,{"data-seventh-letter":traced.id,
          "data-seventh-letter-stage":traced.roles.rezippered ? "SIXTH" : "SEVENTH",
          "data-seventh-letter-source":traced.source,"data-seventh-letter-revision":traced.revision})
      }
    }
    if (seventh.enabled) {
      const shoes=localSuccessions.map(footing=>footingSubjects(geometry,footing))
      const examined=letter && letterSubject(letter.earlier ? {authored:letter.earlier} : letter)
      const standingTable=tableSubject(geometry,table)
      const subjects=[standingTable,...shoes.map(([footing])=>footing),examined].filter(Boolean)
      const selected=subjects.find(subject=>subject.id===seventh.subject?.id &&
        subject.revision===seventh.subject.revision && subject.source===seventh.subject.source)
      if (selected) {
        encounter=eighthEncounter({subject:selected,direction:seventh.eighthReciprocal ? "ZERO TO NINE" : "NINE TO ZERO",
          origin,cob,pointing:placement.pointing,table,
          purchase:selected===standingTable ? selected.paths[0][seventh.subject.address] : selected.point,intermediates:[
            "NINTH",eighthOffice,"SEVENTH",origin.standing.id,origin.here.id,origin.zeroeth.id,
          ]})
        const pair=shoes.find(([footing])=>footing?.id===selected.id)
        if (pair) glass=glassComparison(pair,seventh.glassReciprocal,seventh.prospectiveGlass)
      }
      if (encounter) for (const [index,path] of encounter.flat.world.entries())
        course(path,camera,"seventh-source",false,{"data-seventh-flat":encounter.subject.id,
          "data-seventh-flat-path":index,"data-seventh-flat-revision":encounter.flat.revision,"data-seventh-flat-source":encounter.flat.source})
      if (glass) {
        for (const [record,style] of [[glass.reference,"seventh-reference"],[glass.subject,"seventh-source"]])
          for (const path of record.paths)
            course(path,camera,style,false,{"data-seventh-glass-source":record.id,"data-seventh-glass-revision":record.revision})
        if (glass.prospective) for (const path of glass.prospective.paths)
          course(path,camera,"seventh-prospective",false,{
            "data-seventh-prospective":glass.prospective.support,
            "data-seventh-variation":glass.prospective.id,
            "data-seventh-variation-source":glass.prospective.source,
            "data-seventh-variation-revision":glass.prospective.revision,
            "data-seventh-variation-reference":glass.reference.id,
            "data-seventh-variation-subject":glass.subject.id,
          })
      }
      for (const subject of subjects) {
        const points=subject===standingTable ? subject.paths[0] : [subject.point]
        const visible=points.map((point,index)=>({point,index,at:project(point,camera,600)}))
          .filter(({at})=>at.depth>near && at.x>22 && at.x<578 && at.y>22 && at.y<578)
          .sort((a,b)=>Math.hypot(a.at.x-300,a.at.y-300)-Math.hypot(b.at.x-300,b.at.y-300))
        const anchor=visible[0]
        if (!anchor) continue
        const at=purchaseAt("seventh:"+subject.id,anchor.point,"Point toward "+subject.name,
          {r:20,"data-seventh-purchase":subject.id,"data-seventh-purchase-address":anchor.index,"data-seventh-purchase-revision":subject.revision},
          {seventh:{id:subject.id,revision:subject.revision,source:subject.source,address:anchor.index}})
        if (at) text(at.x+(at.x>490?-17:17),at.y-15,subject.name,{
          "text-anchor":at.x>490?"end":"start",class:"embodied-caption","data-seventh-label":subject.id})
      }
    }
    cobSkin(cob,material.term)
    course([cob.origin,table.place(placement.pointing.toward)],camera,"embodied-pointer",false,
      {"data-pointing-able-thing":"registered native JANUSITE section and COB UP ONE"})
    if (material.term?.text) {
      const p=project(cob.origin,camera,600)
      text(p.x,p.y,[...material.term.text].slice(0,12).join(""),{"text-anchor":"middle",class:"embodied-inscription",
        "data-cob-text":material.term.material,"data-revision":material.term.revision})
    }
    mark(table.id,table.center,"")
    if (material.term || canAuthor && eligibleCobEdit(state)) {
      const direct=Boolean(canAuthor && eligibleCobEdit(state))
      const at=project(cob.origin,camera,600)
      if (at.depth>near && at.x>12 && at.x<588 && at.y>12 && at.y<588) {
        const id=direct ? "cob-author" : "cob-consoling", edge=Math.max(22,Math.min(578,at.x))
        consoling={id:cob.id,edge}
        const expanded=material.term ? disclosureOpen(material.term) : direct
        if (expanded) {
          svg("path",{d:"M"+at.x+" "+at.y+" Q"+edge+" "+Math.min(at.y+80,590)+" "+edge+" 600",
            class:"embodied-consoling-chain","data-consoling-tether":cob.id})
        }
        purchaseAt(id,cob.origin,direct ? "Begin Stringing upon the COB" : "Reopen the COB Consoling Surface",
          {[direct ? "data-author-purchase" : "data-consoling-purchase"]:cob.id,
            "aria-controls":direct ? "embodied-author" : "embodied-surface","aria-expanded":String(expanded)},
          {action:direct ? "author" : "consoling"})
        const left=at.x>540
        text(at.x+(left?-20:20),at.y+4,"COB",{class:"embodied-cob-label","text-anchor":left?"end":"start"})
      }
    }
  }
  if (assembly && !full && phase!=="closed") {
    const view=registeredAssembly(), adapt=useTable ? table.place : point=>point
    const show=(points,closed=false)=>course(points.map(adapt),camera,"ordinary-assembly-geometry",closed,
      {"data-assembly-joint":assembly,"data-assembly-sample":sample})
    if (assembly==="embodied") {
      show([view.embodied.origin,view.embodied.monitor.origin,view.embodied.mainProjectioning])
      show(view.embodied.reference.corners,true)
    } else if (assembly==="coiling") {
      view.coiling.standing.paths.forEach(points=>show(points))
      show(geometry.operating.assembly.coil)
    } else if (assembly==="cloth") {
      const id=view.cloth.source[sample] ?? view.cloth.source[0]
      const section=geometry.operating.route.ribbon.find(item=>item.id===id)
      show(section.vertices,true)
      for (const points of view.cloth.glass.way) show(points)
      show([view.cloth.collar.collar.origin,section.point,view.cloth.cloth.anchor])
    } else if (assembly==="seam") {
      show((view.seam.fold[sample] ?? view.seam.fold[0]).vertices,true)
      show(view.seam.seam.endpoints)
    }
  }
  const embodiment=seventh.embodiment
  if (embodiment && !full && useTable) for (const path of embodiment.paths)
    course(path.points,camera,"seventh-embodied",false,{"data-seventh-embodiment":path.id,"data-seventh-role":path.role})
  drawing.dataset.constitutionalView=JSON.stringify({camera,office,registration,fixedTable})
  drawing.dataset.embodiedPhase=phase
  drawing.dataset.seam=phase==="exterior"?"closed":phase==="closed"?"unregarded":"represented"
  drawing.dataset.cobStation=useTable?"UP ONE":""
  const pixels=drawing.getBoundingClientRect().width
  return {camera,office,registration,targets:candidates,expectedRole,tolerance:pixels ? 600*6/pixels : 6,table,origin,consoling,encounter,glass,letter,embodiment}
}
