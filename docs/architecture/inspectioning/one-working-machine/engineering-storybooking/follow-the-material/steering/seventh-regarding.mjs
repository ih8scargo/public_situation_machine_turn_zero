import {add, dot, scale, subtract, unit} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {termProjection, sectionProfile} from "./reservations.mjs"
import {projectAddress} from "./projectioning.mjs"

const unchanged={actualAcquisitionDelta:0, receipt:null}
export function embodimentViewing(paths,orbit) {
  const points=paths.flatMap(path=>path.points)
  const aim=[0,1,2].map(i=>(Math.min(...points.map(point=>point[i]))+Math.max(...points.map(point=>point[i])))/2)
  const radius=Math.max(...points.map(point=>Math.hypot(...subtract(point,aim))))
  return orbit.camera(add(aim,scale(unit([5,4,6]),radius*2.75)),aim,1.6)
}

export const eighthOffice="EIGHTH · EN-Vizionizing-Menting of the constituted Machine"
export const cobInscription="THE COB STANDS UP OVER ACROSS FROM THERE TOWARD HERE, FROM MY REGARDING FROM HERE OVER ACROSS TOWARD THERE."

export function tableSubject(geometry,table) {
  return {id:table.id,name:"RE-Surfacing Table",revision:geometry.composition.revision,
    source:table.source,point:table.center,paths:[table.rings.at(-1).points],frame:[table.face.right,table.face.up,table.face.normal],
    office:"THREE · source-furnished Table center and outer registered ring"}
}

export function footingSubjects(geometry,footing) {
  const native=footing ? geometry.operating.assembly.ribbon[footing.source.station] : null
  if (!native || native.id!==footing.source.section) return []
  const medium=geometry.atlas.shoeTrial
  const width=medium.widths[1]
  const at=offset=>add(native.point,scale(native.width,offset))
  const profile=[at(-width/2),at(width/2)]
  return [{
    id:footing.id,name:"Little ROUNDING Footing",revision:footing.revision,
    source:"operating-witness.json#/assembly/ribbon/"+native.station,
    point:footing.source.contact,paths:[footing.source.platform,native.vertices],
    frame:[native.width,native.up,native.normal],section:native.id,
    office:"Retained qualified local PRETEND Footing · TWO-LIGHT LANTERNING BUG",
  },{
    id:"atlas:medium-shoe",name:"Medium Shoe",revision:geometry.atlas.reinspection?.shoeTrial?.revision ?? geometry.atlas.baseline,
    source:"measurements.json#/shoeTrial/widths/1",
    point:native.point,paths:[profile],frame:[native.width,native.up,native.normal],
    offsetTrial:geometry.atlas.reinspection.shoes[1].turnOffsets[1],
    section:native.id,width,qualification:"Centered signed section comparison. Loaded fit YELLOW.",
    office:"Medium Shoe · STEADY PLUS STEADY",
  }]
}

function formed(source) {
  return Boolean(source?.id && source.revision!==undefined && source.source &&
    source.frame?.length===3 && source.paths?.length && source.paths.every(path=>path.length))
}

export function eighthEncounter({subject,direction,origin,cob,pointing,table,purchase,intermediates}) {
  if (!formed(subject) || !["NINE TO ZERO","ZERO TO NINE"].includes(direction) ||
      !purchase?.every(Number.isFinite) || !pointing.section || cob.id!=="AI:cob") return null
  const reciprocal=direction==="ZERO TO NINE"
  const [u,v,n]=subject.frame
  const basis=reciprocal ? [scale(u,-1),v,scale(n,-1)] : [u,v,n]
  const world=reciprocal ? subject.paths.map(path=>[...path].reverse()) : subject.paths
  const flat=world.map(path=>path.map(point=>basis.map(axis=>dot(subtract(point,subject.point),axis))))
  return {office:eighthOffice, relation:direction, antecedent:reciprocal ? "FROM ZERO TOWARD NINE" : "FROM NINE TOWARD ZERO",
    ordered:reciprocal ? [...intermediates].reverse() : intermediates,
    traversal:{readings:["ALONG THROUGH","THROUGH ALONG"],
      source:"developmental-inscriptionings.md · THIS ONE INSCRIPTIONING STANDING ALONG THROUGH",
      signAssignment:null},
    cob:cob.id, inscription:cobInscription,
    pointing:{id:pointing.id, embodiedFrom:origin.sacral, body:cob.origin, section:pointing.section,
      registeredFrom:table.place(pointing.from),registeredToward:table.place(pointing.toward),
      particularToward:purchase,direction:unit(subtract(purchase,cob.origin)),
      reach:Math.hypot(...subtract(purchase,cob.origin)),source:subject.source,disposition:"Registered purchase FOR Regarding"},
    subject, flat:{source:subject.source,revision:subject.revision,world,basis,coordinates:flat},
    ...unchanged}
}

export function glassComparison(subjects,reversed=false,prospective=false) {
  if (subjects.length!==2 || !subjects.every(formed)) return null
  const [footing,shoe]=subjects
  const [reference,subject]=reversed ? [shoe,footing] : [footing,shoe]
  const basis=reversed ? [scale(reference.frame[0],-1),reference.frame[1],scale(reference.frame[2],-1)] : reference.frame
  return {office:"Looking THROUGHING THROUGHING Glass",reference,subject,basis,
    signed:subject.paths.map(path=>path.map(point=>basis.map(axis=>dot(subtract(point,reference.point),axis)))),
    prospective:prospective ? {office:"PRETEND reciprocal impression",id:shoe.id,name:shoe.name,
      source:shoe.source,revision:shoe.revision,
      support:footing.section,plane:basis[2],offset:shoe.offsetTrial,
      paths:shoe.paths.map(path=>path.map(point=>add(point,scale(shoe.frame[0],shoe.offsetTrial)))),
      condition:"Inherited offset comparison · no appointed installed displacement"} : null,
    occupiedFit:null,...unchanged}
}

export function letterContinuity(geometry,origin,term,target) {
  const reserved=geometry.room.snapshots.find(sample=>sample.state.phase==="reserved")
  const native=reserved.state.reservation
  const resolved=geometry.room.snapshots.find(sample=>sample.state.phase==="review" && sample.state.reservation?.source_identity===native.source_identity)
  const marking=geometry.motor.composition.tube.marking
  const letters=geometry.composition.returnLetters
  const inscription=Array.from(new Set(letters.map(letter=>letter.word)))
  const allocations=inscription.map(word=>letters.filter(letter=>letter.word===word).length)
  const projection=termProjection(term,target,sectionProfile(geometry))
  const letter=projection?.spaces.find(item=>item.character===native.letter)
  const occupied=term && letter ? {id:letter.id,letter:letter.character,term:term.id,material:term.material,
    revision:term.revision,source:projection.source,scope:"One Human-authored character traced in correspondence with the inherited specimen",
    turn:term.secured?.turn ?? term.ordinaryTurn ?? null,pocketing:projection.pocketing,
    reference:term.embodiedOrigin?.registration,slots:[letter.leadingToe,letter.trailingToe],
    roles:{
      tracing:"THIS ONE QUILLING STITCHING NEEDLE",
      cage:{source:native.source_identity,allocation:native.allocation},
      pointing:{character:letter.id,addresses:[letter.leadingToe.q,letter.trailingToe.q]},
      stitching:{office:"THIS ONE CO-SITUATIONING DOLL",addresses:[letter.leadingToe.id,letter.trailingToe.id],physical:null},
      purchase:term.embodiedOrigin?.pin,
      standing:term.secured ? "SIXTH · retained computational Standing" : "SEVENTH · STAGING FOR STANDING",
      rezippered:Boolean(term.secured),
    },retained:term.secured?.placement ?? null, forward:[letter.leadingToe,letter.trailingToe],
    reciprocal:term.secured ? [letter.trailingToe,letter.leadingToe] : null,
    frame:[projection.chart.axis,projection.chart.across,projection.chart.binormal],
    path:Array.from({length:9},(_,index)=>
      projectAddress(projection.chart,letter.leadingToe.q+(letter.trailingToe.q-letter.leadingToe.q)*index/8).curved),
    ...unchanged} : null
  return {native:{id:native.source_identity,marking:marking.sourceID,reservation:native.id,
      source:reserved.source_digest,sourceHash:native.source_hash,reservationRevision:reserved.revision,
      resolvingRevision:resolved.revision,letter:native.letter,allocation:native.allocation,
      nativeToes:[marking.leading,marking.trailing],carriage:{points:marking.upperLoop,stitch:false},
      inscription:inscription.join(" "),allocations,return:letters.slice(17,19)},
    atRest:{id:origin.standing.id,center:origin.standing.center,source:origin.standing.native.id,revision:origin.revision},
    authored:occupied}
}

export function letterSubject(continuity) {
  const authored=continuity.authored
  return authored ? {id:authored.id,name:"Letter "+authored.letter,revision:authored.revision,source:authored.source,
    point:authored.path[4],paths:[authored.path],frame:authored.frame,office:authored.roles.standing,
    material:authored.material,term:authored.term} : null
}
