import {currentTerm, pocket} from "./model.mjs"
import {foldCandidate, sourceLength} from "./footing-geometry.mjs"

const noAcquisition = {actualAcquired:false, actualAcquisitionDelta:0, receipt:null, payout:null}

export function ordinaryReferences(state, geometry, target) {
  const room = state.inhabitation.rooms[target?.room]
  if (!room) return null
  const {registers} = state.framework
  const {frame} = registers.current
  const address = geometry.addresses.find(candidate => candidate.key === room.id)
  const floorY = geometry.cubical.model.frame.ground + address.rise
  return {
    ground: {id:"World ZERO", point:geometry.operating.datum.worldZero, source:"operating-witness.json#/datum/worldZero"},
    framing: {id:registers.current.id, source:"operating-witness.json#/assembly/frames/"+state.framework.frameIndex, origin:frame.origin, basis:frame.basis, face:registers.here.face,
      groundwardFace:frame.groundFace, quarterTurn:geometry.operating.appointments.framingTurn},
    rooming: {id:room.id, opening:room.opening, level:room.level, floor:{
      id:room.id+"/floor", source:"cubical-witness.json#/model/frame/ground and registered ROOMING rise",
      origin:[room.opening.edge[0],floorY,room.opening.edge[2]], normal:[0,1,0]}},
  }
}

export function stagingSource(geometry,door) {
  const sample=geometry.room.snapshots.find(item=>item.state.phase==="reserved")
  return {
    office:"STAGING FOR STAGING", galleryDoor:door.id, point:door.origin, source:door.source,
    sample:{letter:sample.state.reservation.letter, digest:sample.source_digest},
    disposition:"Inherited Gallery source available FOR tracing · no material appointed or issued",
  }
}

export function retainedOrdinaryTerms(state, room) {
  return Object.values(state.towardStanding).flatMap(file =>
    state.grounding[file.grounding]?.room === room ? file.terms.filter(term => term.secured) : [])
    .sort((left,right)=>(left.secured.sequence ?? 0)-(right.secured.sequence ?? 0))
}

// The inherited finite station register furnishes the two qualified examples.
export function nextLocalFootingSource(state, geometry) {
  const {registers, frameIndex} = state.framework
  const transition = geometry.operating.assembly.transitions[frameIndex]
  const count = (state.embodied.localSuccessions ?? []).filter(item => item.framing.id === registers.current.id).length
  const station = transition?.footingStations[count]
  return geometry.operating.assembly.footings.find(item => item.station === station && item.parent === transition?.predecessor) ?? null
}

export function qualifyLocalFooting(state, geometry, target, turn) {
  const term = currentTerm(state)
  const {registers, frameIndex} = state.framework
  const previous = (state.embodied.localSuccessions ?? []).filter(item => item.framing.id === registers.current.id)
  const ordinal = previous.length + 1
  if (!state.aboard || state.computing.operation || !turn || target?.key !== state.held?.pocket ||
      !term?.text.trim() || term.extent.interimTail.distance > target.limit - .10 ||
      previous.some(item => item.pocket === target.key)) return null
  const next = pocket(geometry,state.view.index,{room:target.room,tail:term.extent.interimTail.distance,pocketOrdinal:target.ordinal})
  if (!next || state.grounding[next.key]) return null
  const {assembly, appointments} = geometry.operating
  const transition = assembly.transitions[frameIndex]
  const inherited = nextLocalFootingSource(state,geometry)
  if (!inherited) return null
  const station = inherited.station
  const references = ordinaryReferences(state,geometry,target)
  const lastDistance = previous.at(-1)?.sourceInterval[1] ?? 0
  const length = sourceLength(ordinal)
  const record = {
    ...references, id:registers.current.id+"/ordinary-local-footing/"+ordinal,
    office:"Little ROUNDING Footing THROUGH THIS HERE APPROACHING LANDINGING",
    scope:"qualified local PRETEND succession through exact TERM and occupied fold comparison",
    ordinal, capacity:registers.capacity, predecessor:previous.at(-1)?.id ?? null,
    pocket:target.key, road:target.road, term:term.id, material:term.material, revision:term.revision, turn:turn.id,
    extent:term.extent, length, sourceInterval:[lastDistance,lastDistance+length],
    relation:{name:"UP ONE THROUGHBY OUT BY ONE", up:appointments.up, out:appointments.out,
      signedFramingDisplacement:transition.displacement, localTurn:appointments.footingTurn,
      signedLocalDegrees:inherited.phase, signedFramingDegrees:transition.angle},
    source:{station, section:inherited.section, contact:inherited.contact, platform:inherited.platform,
      before:assembly.ribbon[previous.at(-1)?.source.station ?? transition.interval[0]].point,
      at:assembly.ribbon[station].point},
    coil:{from:previous.at(-1)?.source.station ?? transition.interval[0], toward:station},
    nextPocketing:{...next, adjacentTo:target.key, localFooting:registers.current.id+"/ordinary-local-footing/"+ordinal},
    ...noAcquisition,
  }
  const ribbon = foldCandidate([...previous,record],registers)
  if (!ribbon.feed.admitted || ribbon.sweep.firstRefusal) return null
  return {...record, qualification:{feedMargins:ribbon.feed.margins, samples:ribbon.sweep.stations.length,
    occupiedOverpass:ribbon.overpass, authority:"PRETEND only", actualFootingAcquisition:"separately qualified"}}
}

export function settleLocalFooting(state, geometry, seal, term) {
  const pending = state.embodied?.localFootingQualification
  const {footing} = seal
  if (!footing) return state
  if (pending !== footing || footing.term !== term.id || footing.revision !== term.revision) return null
  const {nextPocketing} = footing
  const target = state.grounding[footing.pocket]
  const references = ordinaryReferences(state,geometry,target)
  if (JSON.stringify(references) !== JSON.stringify({ground:footing.ground,framing:footing.framing,rooming:footing.rooming}) ||
      state.grounding[nextPocketing.key]) return null
  return {
    ...state,
    grounding:{...state.grounding,[nextPocketing.key]:nextPocketing},
    embodied:{...state.embodied, localFootingQualification:null,
      localSuccessions:[...(state.embodied.localSuccessions ?? []),footing]},
  }
}
