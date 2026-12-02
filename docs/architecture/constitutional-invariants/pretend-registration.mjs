import appointed from "./expectations-v2.json" with {type:"json"}
import nativeInscription from "./native-inscription.json" with {type:"json"}
import {add,cross,dot,look,scale,subtract,unit} from "../../../assets/js/workshop/floatationing/renderer.js"
import {turnAbout} from "../../../assets/js/workshop/floatationing/aperture.js"
import {expectation as predecessor,protect,samePoint,verifyCircle} from "./origin-registration.mjs"

export const pretendRevision = appointed.revision
export const pretendChart = "World · second corrective PRETEND section"
const X=[1,0,0], Y=[0,1,0], Z=[0,0,1]
const magnitude=vector=>Math.hypot(...vector)
const close=(a,b)=>Math.abs(a-b)<1e-8
const mean=(a,b)=>scale(add(a,b),.5)
const length=points=>points.slice(1).reduce((sum,point,i)=>sum+magnitude(subtract(point,points[i])),0)
const projected=points=>length(points.map(([x,,z])=>[x,0,z]))
const closed=points=>[...points,points[0]]
const equalPath=(a,b)=>a?.length===b?.length && a.every((point,i)=>samePoint(point,b[i]))
const sameBasis=(a,b)=>equalPath(a,b)
const finite=paths=>paths.length>0 && paths.every(path=>path.length>0 &&
  path.every(point=>point?.length===3 && point.every(Number.isFinite)))
const nativeSource="motor-witness.json#/composition; operating-witness.json#/route; composition.json"
const degree=180/Math.PI

function shape(id,name,mode,anchor,paths,source,purchase,depends=[],basis=[X,Y,Z],fitment="Source scope only") {
  return {id,name,mode,anchor,paths,source,purchase,depends,basis,chart:pretendChart,
    revision:pretendRevision,fitment}
}
function native(things,key,name = null,depends = []) {
  const entry=things.get(key)
  return shape(key,name ?? entry.name,"authoritative",entry.anchor,entry.paths,
    entry.source ?? "composition.json#"+key,entry.anchor,depends)
}
function sectionPoints(section) {
  return closed(section.vertices)
}
function rectangle(origin,u,v,width,height) {
  return closed([origin,add(origin,scale(u,width)),add(origin,add(scale(u,width),scale(v,height))),add(origin,scale(v,height))])
}

function varianceAtRest(geometry, origin, collarFactory) {
  const {firstSample,lastSample} = appointed.seventh
  const source=geometry.operating.route.ribbon
  const sections=source.slice(firstSample,lastSample+1)
  const purchase=sections[0].point
  const {axis,angle, inverseResidual}=collarFactory(sections.at(-1).axis)
  const radians=angle/degree
  const forward=point=>turnAbout(point,purchase,axis,radians)
  const inverse=point=>turnAbout(point,purchase,axis,-radians)
  const points=sections.map(section=>section.point)
  const moved=points.map(forward)
  const local=points.map(point=>appointed.sixth.basis.map(axis=>dot(subtract(point,origin.standing.center),axis)))
  const rest={
    id:"sixth:at-rest", locality:appointed.sixth.locality, support:origin.standing.id,
    source:geometry.composition.material.id, revision:geometry.composition.material.revision,
    origin:origin.standing.center, basis:appointed.sixth.basis, local,
    points, sections, developed:length(points), projected:projected(points)
  }
  const variance={
    id:"seventh:variance", from:rest.id, source:rest.source, revision:rest.revision,
    chart:pretendChart, law:appointed.seventh.motion, purchase, axis, angle,
    points:moved, developed:length(moved), projected:projected(moved), collarInverse:inverseResidual,
    sections:sections.map(section=>({...section,point:forward(section.point),vertices:section.vertices.map(forward)})),
    reciprocal:moved.map(inverse), motion:"M04"
  }
  return {rest,variance}
}

export function foldedNinth(model, degrees) {
  protect(Number.isFinite(degrees) && degrees>=0 && degrees<=90,"CI-042/045","registered Fold","bounded DOWN interval 0–90°")
  const {seam,fold:nine}=model
  return nine.vertices.map(point=>turnAbout(point,seam.eye,seam.axis,-degrees/degree))
}
export function returnNinth(model, degrees) {
  return foldedNinth(model,degrees).map(point=>turnAbout(point,model.seam.eye,model.seam.axis,degrees/degree))
}

export function composePretend(geometry, origin, theatre, collarFactory) {
  const things=new Map(geometry.composition.things.map(thing=>[thing.id,thing]))
  const rim=origin.standing
  const floor=origin.floor
  const {rest,variance}=varianceAtRest(geometry,origin,collarFactory)
  const endpoints=origin.seam.projected
  const eye=mean(...endpoints)
  const axis=unit(subtract(endpoints[1],endpoints[0]))
  const ground=add(geometry.operating.datum.axleFoot,[0,0,origin.references.bar.trial[2]-geometry.operating.datum.axleFoot[2]])
  const nativeRear=[eye[0],0,origin.references.ceiling.rearEdge[0][2]]
  const directed=subtract(eye,ground)
  const seam={id:"AI:seam", endpoints, eye, axis, span:magnitude(subtract(...endpoints)), from:origin.here.id,
    stock:origin.seam.native, aperture:"Bug-Eyed aperture → NINE / Stage Apron", chart:pretendChart}
  const snail={id:appointed.ceiling.id, eye, support:seam.id, ordering:origin.references.ceiling.orderedReferences,
    fromTableCamera:appointed.ceiling.fromTableCamera, zeroeth:origin.zeroeth.id, nativeRear, sectionReference:ground,
    adapter:subtract(ground,nativeRear), angle:Math.atan2(directed[1],Math.hypot(directed[0],directed[2]))*degree,
    nativeAngle:Math.atan2(eye[1]-nativeRear[1],Math.hypot(eye[0]-nativeRear[0],eye[2]-nativeRear[2]))*degree,
    basis:[axis,Y,Z], aim:mean(geometry.motor.composition.table.center,rest.points[0]),
    mount:null, chart:pretendChart}
  const table={id:predecessor.table.id,datum:geometry.motor.composition.table.center,
    eye:things.get("table-camera").anchor, depth:geometry.motor.composition.table.top}
  const bar=origin.references.bar
  const barEnds=([- .35,.35]).map(extent=>add(bar.trial,scale(bar.axis,extent)))
  const fold={id:"nine:fold", vertices:rectangle(endpoints[0],axis,Y,4,2), purchase:endpoints, axis,
    bar:bar.trial, alternateBar:bar.alternate, bound:[0,90], supportMount:null, motion:"M02"}
  const apron=rectangle(endpoints[0],axis,scale(origin.next.basis[1],-1),4,4)
  const nativeHeight=geometry.operating.datum.nativeGroundY
  const stage=geometry.operating.route
  const tube=geometry.motor.composition.tube
  const letters=nativeInscription.letters
  const letterFrame={origin:tube.receiver.origin,basis:tube.receiver.axes,
    native:"InscriptionResolution.model/0 · ordered trial arc", fitment:"unit-metric signed comparison, no fitted inter-letter clearance"}
  const mountLetter=point=>letterFrame.basis.reduce((at,axis,i)=>add(at,scale(axis,point[i])),letterFrame.origin)
  const issuingCursor=appointed.issuance.cursor
  const route=stage.ribbon.map(section=>section.point)
  const tableTop=[table.datum[0],table.depth,table.datum[2]]
  const nozzle={id:"table:issuing-nozzle",origin:table.datum,top:tableTop,authority:appointed.issuance.source,
    bore:geometry.motor.composition.table.boreRadius, pin:{id:predecessor.squares.pin,support:origin.zeroeth.id,
      from:origin.here.center,toward:origin.next.center}, receiver:things.get("table-receiver").anchor,
    bridgeGap:magnitude(subtract(things.get("bridge").paths[0].at(-1),tube.receiver.origin))}
  const place={id:"this-one-place", name:appointed.sixth.place, from:"Human UPON appointed Landinging",
    human:appointed.sixth.human, support:rim.id, step:"ON Ground is distinct", point:rim.center,
    seat:origin.seat, atRest:rest.id, scope:"Groundward Resolutioning · no occupancy inferred"}
  const nativeIds=["world","six","axle","groundward-zero","human","seat","sacral","eye","monitor","near-plane","glass",
    "sail","roundabout-gallery","lower-door","table","table-bore","table-supports","lower-crossing","cage","doll",
    "letter","letter-g","leading-toe","trailing-toe","return-interval","bridge","rail","longhouse-wall","table-receiver","illumination-ray","pp-computer"]
  const nativeNames={"world":"EIGHT CUBICAL","six":"Rigid SIXTH enclosure","monitor":"Native finite monitor",
    "near-plane":"Native Bug-Eyed aperture comparison","eye":"Represented Eye TWO","sail":"Sail Cloth · acquired Projectioning office",
    "lower-door":"Native Gallery Door","lower-crossing":"Projectioning Crossing","cage":"Letter Cage · finite inherited section",
    "pp-computer":"PRETEND PRETEND TERRESTRIAL COMPUTER · THREE","table-receiver":"Table receiver trial"}
  const records=nativeIds.map(id=>native(things,id,nativeNames[id]))
  const doorShape=door=>{
    const right=unit(cross(door.direction,Y)), width=.30, height=.20
    return rectangle(add(door.origin,add(scale(right,-width/2),scale(Y,-height/2))),right,Y,width,height)
  }
  const doors=theatre.gallery.map(door=>shape(door.id,"Gallery Door "+door.ordinal,"derived",door.origin,
    [door.path,doorShape(door)],door.source,door.origin,["theatre"],[unit(cross(door.direction,Y)),Y,scale(door.direction,-1)],
    "Native address and threshold; .30 × .20 finite aperture comparison; mounted jamb YELLOW"))
  records.push(...doors)
  for (const letter of letters) {
    const paths=[letter.samples.map(sample=>mountLetter(sample.point)),
      ...[0,1].map(side=>letter.samples.map(sample=>mountLetter(sample.edges[side])))]
    records.push(shape(letter.id,letter.word+" · "+letter.index+" "+letter.letter,"provisional",paths[0][0],paths,
      "InscriptionResolution.model/0 · "+letter.relations.join(", "),letterFrame.origin,["cage-bore"],letterFrame.basis,
      letterFrame.fitment))
  }
  const first=theatre.gallery[0]
  const wedgingFace=rectangle(add(first.toward,add(scale(unit(cross(first.direction,Y)),-.15),scale(Y,-.10))),
    unit(cross(first.direction,Y)),Y,.30,.20)
  records.push(
    shape(rim.id,rim.office,"derived",rim.center,rim.paths,appointed.sixth.source,rim.center,["axle","sixth-at-rest"],rim.basis,"Diameter EIGHT · comparison foot, mounted rim and EIGHT enclosure correspondence YELLOW"),
    shape(place.id,place.name,"derived",rim.center,[[rim.center,origin.seat]],appointed.sixth.source,rim.center,[rim.id,"human","sixth-at-rest"]),
    shape("sixth-at-rest","SIXTH · AT REST Ribbon FOR Resolutioning","derived",rest.points[0],[rest.points,...rest.sections.map(sectionPoints)],appointed.sixth.source,rim.center,[rim.id,"six","glass"],rim.basis),
    shape("seventh-variance","SEVENTH · particular variance","provisional",variance.purchase,[variance.points,...variance.sections.map(sectionPoints)],appointed.seventh.source,variance.purchase,["sixth-at-rest","collar","cup"],[X,Y,Z],"Signed reversible span comparison · constitutive law and strain under load remain open"),
    shape(origin.here.id,"HERE · FOUR × FOUR","derived",origin.here.center,[closed(origin.here.corners)],nativeSource,eye,[rim.id,seam.id,origin.zeroeth.id],origin.here.basis),
    shape(origin.next.id,"NEXT · FOUR × FOUR","derived",origin.next.center,[closed(origin.next.corners)],nativeSource,eye,[origin.here.id,origin.zeroeth.id],origin.next.basis),
    shape(origin.zeroeth.id,"ZEROETH BEARINGING","derived",origin.zeroeth.from,[[origin.zeroeth.from,origin.zeroeth.toward]],nativeSource,origin.here.center,[origin.here.id,origin.next.id]),
    shape("flooring-zero","FLOORING ZERO · Gallery Floor comparison","provisional",floor.origin,[floor.path,[rim.center,floor.origin]],nativeSource,rim.center,[rim.id,"gallery-floor"],floor.basis,"Signed Floor is native · issuing origin relative to SIXTH YELLOW"),
    shape("gallery-floor","Gallery Floor","authoritative",floor.origin,[floor.path],nativeSource,floor.origin,[],floor.basis),
    shape(seam.id,"Transverse Ribbon-shaped SEAM · FOUR","derived",eye,[endpoints],appointed.ceiling.source,eye,[origin.here.id,"near-plane","nine:fold"]),
    shape("bar","Transverse swinging bar · lower source trial","provisional",bar.trial,[barEnds,[origin.sacral,bar.trial],[bar.trial,eye]],appointed.ceiling.source,bar.trial,["seat","sacral",seam.id],undefined,"Separate +X native bar and proposed SEAM hinge · support-load reciprocity YELLOW"),
    shape(fold.id,"NINE · plane and signed Fold","provisional",eye,[fold.vertices],appointed.ceiling.source,eye,[seam.id,"bar","monitor"],undefined,"Outer afforded by actual Human Eyes upon Coming Aboard. Inner afforded THROUGH NINE. Installed mount YELLOW"),
    shape("apron","Integral Stage Apron · perpendicular NEXT office","provisional",eye,[apron],appointed.ceiling.source,eye,[fold.id,origin.next.id],origin.next.basis,"Named common SEAM hinge comparison. Mount, stock and swept clearance YELLOW"),
    shape(snail.id,"Snail House Camera · mounted PRETEND at SEAM center","provisional",eye,[[nativeRear,ground,eye],[eye,snail.aim]],appointed.ceiling.source,eye,[seam.id,table.id,origin.zeroeth.id,"bar"],snail.basis,"Native rear ray stays separate. 45° only in named displaced section; optical fit YELLOW"),
    shape(table.id,"Invariant Table Camera · native THREE UP","authoritative",table.eye,[[table.datum,table.eye]],predecessor.table.source,table.datum,["table"]),
    shape(nozzle.id,"Nozzle FOR IN-Stringing-Mentings · Table center","derived",nozzle.origin,[[nozzle.origin,nozzle.top]],nozzle.authority,nozzle.origin,["table","table-bore"]),
    shape("turn-nozzle","XT TOWARD YT · centrally PINNED Line FOR THIS TURN","derived",nozzle.pin.from,[[nozzle.pin.from,nozzle.pin.toward]],nativeSource,nozzle.pin.from,[origin.zeroeth.id,nozzle.id]),
    shape("issuing-cursor","Geometrical cursor · first issuing locality","provisional",issuingCursor,[[issuingCursor,add(issuingCursor,scale(X,appointed.issuance.cursorSpan))]],
      appointed.issuance.source,issuingCursor,[nozzle.id,"lower-crossing"],undefined,"Inherited detached near XT comparison · cursor-to-Table occupied transfer YELLOW. Ordinary caret remains independent."),
    shape("ribbon-course","Ribbon · actual finite issuing, Cage and Gallery course","derived",route[0],[route,...stage.gates.map(gate=>closed(gate.vertices ?? gate.corners ?? [] )).filter(path=>path.length>1)],nativeSource,nozzle.origin,
      [nozzle.id,"issuing-cursor","cage","longhouse-wall"],undefined,"Native Pan remains REFUSED; shown as retained computational course"),
    shape("cage-bore","Letter Cage · signed receiver and bore","derived",tube.receiver.origin,
      [[stage.cageMouth,stage.cage,stage.cageExit]],nativeSource,tube.receiver.origin,["cage","ribbon-course"],tube.receiver.axes),
    shape("snail","Snail House · inherited spiral","derived",geometry.operating.assembly.coil[0],[geometry.operating.assembly.coil],nativeSource,rim.center,[rim.id]),
    shape("theatre","Grand Furnished Theatre · eight native Door addresses","derived",rim.center,
      [closed(theatre.gallery.map(door=>door.origin)),...theatre.gallery.map(door=>door.path)],"measurements.json#/reinspection/roomings",rim.center,[rim.id,"roundabout-gallery","flooring-zero"]),
    shape("wedging","Particular ROOMING WEDGING · Door ONE","provisional",theatre.gallery[0].toward,
      [theatre.gallery[0].path,wedgingFace,[theatre.gallery[0].from,theatre.gallery[0].toward]],"measurements.json#/reinspection/roomings/0",theatre.gallery[0].origin,["theatre",rim.id],undefined,"Door margin known in inherited witness · joined WEDGING mount open"),
    shape("collar","JANUSITE Collar · particular signed purchase","derived",things.get("collar").anchor,things.get("collar").paths,
      appointed.seventh.source,variance.purchase,["seventh-variance","cup","sail"]),
    shape("cup","Sounding Cup · reciprocal readback","derived",origin.cup,[...things.get("cup").paths,origin.cupRay],
      appointed.seventh.source,origin.cup,["collar","seat","seventh-variance"]),
    shape("pan-refusal","Native Pan refusal · station 24","authoritative",geometry.operating.nativePoses[24].refusal.hit,
      [[geometry.operating.nativePoses[24].refusal.hit]],nativeSource,geometry.operating.nativePoses[24].refusal.hit,["ribbon-course"]),
  )
  const model={revision:pretendRevision, records, rim, floor, origin, place, rest, variance, seam, snail, table, fold, nozzle,
    letters, letterFrame, letterOrdinals:geometry.composition.returnLetters, sixBounds:geometry.motor.composition.six, twist:{from:18,to:19,source:geometry.composition.returnTwist}, nativeHeight, stage, custody:geometry.composition.material}
  return verifyComposition(model)
}

export function verifyComposition(model) {
  const {rim,place,rest,variance,seam,snail,table,fold,nozzle,origin,stage,letters,twist}=model
  const installed="complete registered PRETEND composition"
  verifyCircle(rim,installed)
  protect(rest.locality===appointed.sixth.locality && rest.support===rim.id && samePoint(rest.origin,rim.center) &&
    sameBasis(rest.basis,appointed.sixth.basis) && equalPath(model.sixBounds,appointed.sixth.bounds) && rest.sections[0].id===appointed.seventh.section &&
    rest.sections.length===appointed.seventh.lastSample-appointed.seventh.firstSample+1 &&
    equalPath(rest.points,stage.ribbon.slice(appointed.seventh.firstSample,appointed.seventh.lastSample+1).map(frame=>frame.point)) &&
    rest.local.every((point,i)=>samePoint(rest.points[i],point.reduce((at,n,j)=>add(at,scale(rest.basis[j],n)),rest.origin))),
  "CI-001/127",installed,"SIXTH locality, appointed Landinging and source signed AT REST material FOR Resolutioning")
  protect(place.name===appointed.sixth.place && place.human===appointed.sixth.human && place.support===rim.id &&
    place.atRest===rest.id && samePoint(place.point,rim.center) && samePoint(place.seat,origin.seat),
  "CI-128",installed,"THIS ONE PLACE stands through the Human UPON the appointed Landinging")
  protect(variance.from===rest.id && variance.source===rest.source && variance.revision===rest.revision &&
    variance.motion==="M04" && variance.law===appointed.seventh.motion && variance.collarInverse<1e-8 &&
    samePoint(variance.purchase,rest.points[0]) && close(magnitude(variance.axis),1) &&
    close(variance.developed,rest.developed) && close(rest.projected,projected(rest.points)) &&
    close(variance.projected,projected(variance.points)) &&
    !equalPath(variance.points,rest.points) && equalPath(variance.reciprocal,rest.points) &&
    variance.sections.every((section,i)=>equalPath(section.vertices,rest.sections[i].vertices.map(point=>
      turnAbout(point,variance.purchase,variance.axis,variance.angle/degree)))) &&
    equalPath(variance.points,rest.points.map(point=>turnAbout(point,variance.purchase,variance.axis,variance.angle/degree))),
  "CI-129",installed,"SEVENTH variance requires unchanged SIXTH, same identity, signed purchase and reciprocal transformation")
  const goal=appointed.ceiling
  protect(equalPath(seam.endpoints,goal.seam) && close(seam.span,4) && seam.from===origin.here.id &&
    samePoint(seam.eye,mean(...seam.endpoints)) && samePoint(snail.eye,seam.eye) && samePoint(snail.eye,goal.eye) &&
    snail.id===goal.id && snail.support===seam.id && snail.fromTableCamera===goal.fromTableCamera &&
    snail.zeroeth===origin.zeroeth.id && JSON.stringify(snail.ordering)===JSON.stringify(goal.orderedReferences),
  "CI-031/130",installed,"ceiling eye must be the FOUR SEAM midpoint and preserve ordered EIGHT, ZERO / ZERO, EIGHT")
  const axis=subtract(snail.eye,snail.sectionReference)
  protect(samePoint(snail.nativeRear,goal.nativeRear) && samePoint(snail.sectionReference,goal.sectionReference) &&
    samePoint(snail.adapter,goal.nativeToSection) && samePoint(subtract(snail.sectionReference,snail.nativeRear),snail.adapter) &&
    close(axis[1],Math.hypot(axis[0],axis[2])) && axis[1]>0 && close(snail.angle,goal.elevation) &&
    snail.nativeAngle<goal.elevation && snail.mount===null,
  "CI-131",installed,"signed 45° UP OVER uses the declared bar section; native rear correspondence remains separate")
  protect(table.id===predecessor.table.id && samePoint(table.eye,predecessor.table.eye) &&
    samePoint(table.datum,appointed.issuance.tableCenter) && nozzle.id==="table:issuing-nozzle" &&
    samePoint(nozzle.origin,table.datum) && samePoint(nozzle.top,appointed.issuance.tableTop) &&
    samePoint(nozzle.pin.from,origin.here.center) && nozzle.pin.support===origin.zeroeth.id &&
    !samePoint(nozzle.pin.from,nozzle.origin), "CI-034/134",installed,"fixed Table eye and Table-center issuance, differentiated from the centrally PINNED line")
  const map=new Map(model.records.map(record=>[record.id,record]))
  const target=map.get("issuing-cursor")
  protect(samePoint(target?.anchor,appointed.issuance.cursor) && samePoint(target.paths[0][0],appointed.issuance.cursor) &&
    samePoint(subtract(...target.paths[0].slice().reverse()),scale(appointed.issuance.cursorDirection,appointed.issuance.cursorSpan)) &&
    samePoint(map.get("cage-bore")?.paths[0][1],appointed.issuance.cageCenter) && samePoint(map.get("cage-bore").anchor,appointed.issuance.cageCenter) &&
    letters.map(item=>item.letter).join("")===appointed.issuance.letters && twist.from===18 && twist.to===19 &&
    letters[twist.from-1].letter==="N" && letters[twist.to-1].letter==="M",
  "CI-135/136",installed,"native issuing cursor direction, finite letter Cage, 25 letters and N-to-M RETURN")
  const {letterFrame,letterOrdinals}=model
  protect(samePoint(letterFrame.origin,appointed.issuance.cageCenter) && equalPath(letterFrame.basis,map.get("cage-bore").basis) &&
    letters.every((letter,i)=>letter.id===letterOrdinals[i].id && letter.letter===letterOrdinals[i].letter &&
      letter.samples.every((sample,j)=>[sample.point,...sample.edges].every((p,k)=>samePoint(map.get(letter.id).paths[k][j],
        letterFrame.basis.reduce((point,axis,m)=>add(point,scale(axis,p[m])),letterFrame.origin))))),
  "CI-136",installed,"retain all 25 native inscription sectional geometries in the signed Cage comparison")
  protect(fold.motion==="M02" && equalPath(fold.purchase,seam.endpoints) && equalPath(returnNinth(model,90),fold.vertices),
    "CI-042/045",installed,"accounted Fold DOWN and exact same-purchase reciprocal UP")
  protect(map.size===model.records.length && model.records.every(record=>finite(record.paths) && record.anchor?.length===3 &&
    record.source && record.depends.every(id=>map.has(id))),
  "CI-137",installed,"unique inspectable finite shapes and named conjoint dependency closure")
  return model
}

export function bodyPlacement(model,geometry,kind,term=null) {
  protect(kind==="table" || kind==="segmentationing","CI-132","COB Placementing","use an appointed source office")
  const section=model.stage.ribbon[appointed.seventh.firstSample]
  const placing=kind==="table" ? add(model.table.datum,appointed.body.tableUp) : section.point
  const bearing=kind==="table" ? unit(subtract(section.point,placing)) : section.axis
  const front=unit([bearing[0],0,bearing[2]])
  const axis=front.some(Boolean) ? front : X
  const body={id:appointed.body.id,origin:placing,forward:axis,right:unit(cross(axis,Y)),up:Y,
    section:section.id,form:term ? "Square" : "Globular",staging:"retained PRETEND",invariantCamera:model.table.id}
  const head=term?.extent?.head?.point ?? model.rest.points[0]
  const tail=term?.extent?.interimTail?.point ?? model.stage.ribbon.at(-1).point
  const identity={id:term?.material ?? model.custody.id,revision:term?.revision ?? model.custody.revision,
    time:term?.id ?? model.custody.held, head, tail}
  const through={section:section.id,frame:[section.width,section.up,section.axis],center:section.point,vertices:section.vertices}
  const incoming={...identity, from:model.nozzle.origin, purchase:placing, course:[model.nozzle.origin,model.nozzle.top,placing],office:"INTO COB · comparison joins"}
  const held={...identity,purchase:placing,office:appointed.body.heldOffice}
  const outgoing={...identity,from:placing,segment:section.id,course:[placing,section.point,...model.stage.ribbon.slice(20).map(s=>s.point)],
    office:"FROM COB INTO native JANUSITE Segmentationing"}
  const pointing={id:"AI:pointing",from:placing,toward:kind==="table" ? section.point : add(section.point,section.axis),section:section.id}
  const material={incoming,held,outgoing,activeExtent:[head,tail],receipt:null,actualAcquisitionDelta:0,
    refusal:geometry.operating.nativePoses[24].refusal,fitment:"Body-to-Nozzle and native first receiving join unmeasured; comparison connectors convey no acquisition"}
  const regarding=Object.fromEntries(["table","snail"].map(role=>{
    const camera=registeredCamera(model,role)
    const basis=[camera.right,camera.up,camera.forward]
    const coordinates=point=>basis.map(axis=>dot(subtract(point,camera.eye),axis))
    return [role,{eye:camera.eye,basis,body:coordinates(placing),section:coordinates(section.point)}]
  }))
  return verifyPlacement(model,{kind,body,through,pointing,material,regarding})
}
export function verifyPlacement(model,placement) {
  const {body,through,pointing,material,kind,regarding}=placement
  const section=model.rest.sections[0]
  protect(body.id===appointed.body.id && body.invariantCamera===model.table.id && model.snail.fromTableCamera===model.table.id &&
    body.section===appointed.body.particularSection && through.section===body.section && samePoint(through.center,section.point) &&
    equalPath(through.vertices,section.vertices) && samePoint(body.origin,kind==="table" ?
      add(model.table.datum,appointed.body.tableUp) : section.point) && pointing.section===body.section &&
    samePoint(pointing.from,body.origin) && samePoint(pointing.toward,kind==="table" ? section.point : add(section.point,section.axis)),
  "CI-130/132", "complete COB Placementing", "same native JANUSITE section, body-relative Pointer and invariant Table Camera")
  for (const role of ["table","snail"]) {
    const reading=regarding[role]
    const camera=registeredCamera(model,role)
    const reconstruct=values=>reading.basis.reduce((point,axis,i)=>add(point,scale(axis,values[i])),reading.eye)
    protect(samePoint(reading.eye,camera.eye) && equalPath(reading.basis,[camera.right,camera.up,camera.forward]) &&
      samePoint(reconstruct(reading.body), body.origin) && samePoint(reconstruct(reading.section),through.center),
    "CI-130","complete differentiated Regardings","both signed Camera charts recover the same COB and actual section")
  }
  const {incoming,held,outgoing}=material
  protect(incoming.id===held.id && held.id===outgoing.id && incoming.revision===held.revision && held.revision===outgoing.revision &&
    incoming.time===held.time && held.time===outgoing.time && [incoming,outgoing].every(item=>
      samePoint(item.head,held.head) && samePoint(item.tail,held.tail)) &&
    samePoint(incoming.from,model.nozzle.origin) && samePoint(incoming.course[0],model.nozzle.origin) &&
    samePoint(incoming.purchase,body.origin) && samePoint(incoming.course.at(-1),body.origin) && samePoint(held.purchase,body.origin) &&
    samePoint(outgoing.from,body.origin) && samePoint(outgoing.course[0],body.origin) && samePoint(outgoing.course[1],section.point) &&
    outgoing.segment===through.section && material.receipt===null && material.actualAcquisitionDelta===0 && material.refusal.margin<0,
  "CI-133/134", "complete material evaluator", "same String and held Time INTO, WITHIN and FROM COB through the registered Table and Segmentationing")
  return placement
}
export function registeredCamera(model,role,orbit) {
  if (role==="free") return orbit.camera([12,9,8],[3.75,1.85,-2.5],1.5)
  protect(role==="table" || role==="snail","CI-130","complete Regarding","choose a registered Camera")
  const source=role==="table" ? model.table : model.snail
  return {...look(source.eye,role==="table" ? source.datum : source.aim,role==="table" ? .95 : .72),aspect:1}
}
export function verifyConsumer(model,placement,camera,role,consumer) {
  verifyComposition(model)
  verifyPlacement(model,placement)
  protect(role==="free" || samePoint(camera.eye,(role==="snail" ? model.snail : model.table).eye),
    "CI-130",consumer,"registered Camera was substituted at its actual consuming view")
  return {scope:pretendChart, revision:pretendRevision, role, table:model.table.id, snail:model.snail.id,
    section:placement.through.section, body:placement.body.id, material:placement.material.held.id}
}
