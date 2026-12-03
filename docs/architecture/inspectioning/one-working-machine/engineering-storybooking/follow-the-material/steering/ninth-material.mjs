import {currentTerm} from "./model.mjs"
import {graphemes,termProjection,sectionProfile} from "./reservations.mjs"
import {projectAddress,projectioningLaw} from "./projectioning.mjs"
import {retainedOrdinaryTerms} from "./sixth-ordinary.mjs"

const tolerance = 1e-8
const close = (a,b) => Number.isFinite(a) && Number.isFinite(b) && Math.abs(a-b) < tolerance
const samePoint = (a,b) => Array.isArray(a) && Array.isArray(b) && a.length === 3 && b.length === 3 && a.every((n,i)=>close(n,b[i]))
const pointAt = (from,toward,index) => from.map((n,i)=>n + (toward[i]-n)*index)
const distance = (from,toward) => Math.hypot(...toward.map((n,i)=>n-from[i]))
const sameOrder = (a,b) => a.length===b.length && a.every((value,index)=>value===b[index])

export function diagonalRoad(reference,outer,turn,footing) {
  const {from,toward,length}=reference
  if (!close(outer.width,4) || !close(length,4*Math.SQRT2) || reference.frame!==outer.id ||
      reference.revision!==outer.revision || !samePoint(from,outer.corners[3]) ||
      !samePoint(toward,outer.corners[1]) || !sameOrder(reference.index,[0,1]) || reference.continuation!==null ||
      reference.id!=="ninth:diagonal-B-current-ROAD" || reference.source!=="R05 and R20 · originating signed FOUR HERE Crossing" ||
      reference.unit!=="extent" || reference.bearing!=="XT TOWARD YT") return null
  return {...reference,id:turn.id+"/diagonal-B",geometry:reference.id,bearing:"XT TOWARD YT FROM HERE",turn:turn.id,footing,
    measure:"developed arclength of the bounded straight Road B comparison",installedDeveloped:null,
    continuation:null,predecessor:turn.priorStanding ?? null}
}

export function resolvedRoadOccupation(road,claims) {
  if (!road || !(road.length>0) || !close(distance(road.from,road.toward),road.length) ||
      !sameOrder(road.index,[0,1]) || !close(road.interval[0],0) || !close(road.interval[1],road.length) ||
      road.continuation!==null) return null
  if (!claims.every(({roadId,unit,interval})=>roadId===road.id && unit===road.unit && interval.length===2 &&
      interval.every(Number.isFinite) && interval[0]>=0 && interval[1]>=interval[0] && interval[1]<=road.length+tolerance)) return null
  const union=[]
  for (const [from,toward] of claims.map(claim=>claim.interval).sort((a,b)=>a[0]-b[0])) {
    if (union.length && from<=union.at(-1)[1]+tolerance) union.at(-1)[1]=Math.max(union.at(-1)[1],toward)
    else union.push([from,toward])
  }
  const occupied=union.reduce((sum,[from,toward])=>sum+toward-from,0)
  const residual=road.length-occupied
  return {chart:road.id,unit:road.unit,union,occupied,residual:Math.abs(residual)<tolerance ? 0 : residual}
}

export function materialReservations(road,projection,start) {
  const {chart,spaces}=projection
  if (!road || !chart || chart.law!==projectioningLaw || !close(chart.developed,chart.radius*chart.sweep) ||
      !close(chart.length,distance(chart.head,chart.tail)) || !close(chart.sweep,Math.PI/2) ||
      !close(chart.radius,chart.length/Math.SQRT2) || !Number.isFinite(start) || start<0 ||
      start+chart.developed>road.length+tolerance) return null
  const result=[]
  for (const slot of spaces) {
    const {leadingToe, trailingToe}=slot
    const a=leadingToe.q,b=trailingToe.q
    if (!close(a,result.at(-1)?.addresses[1] ?? 0) || !(b>a && b<=1)) return null
    const leading=projectAddress(chart,a),trailing=projectAddress(chart,b)
    if (!samePoint(leadingToe.curved,leading.curved) || !samePoint(trailingToe.curved,trailing.curved)) return null
    // The inherited signed circular chart supplies a measured developed address for each exact Toe.
    const interval=[start+chart.radius*chart.sweep*a,start+chart.radius*chart.sweep*b]
    const pointFor=address=>pointAt(road.from,road.toward,address/road.length)
    result.push({id:slot.slot,mark:slot.id,character:slot.character,ordinal:result.length,
      allocation:slot.allocation,addresses:[a,b],roadId:road.id,unit:road.unit,interval,
      leadingToe:{id:leadingToe.id,source:leadingToe.curved,road:pointFor(interval[0])},
      trailingToe:{id:trailingToe.id,source:trailingToe.curved,road:pointFor(interval[1])},
      physicalStitching:null})
  }
  return result.length && close(result.at(-1).addresses[1],1) ? result : null
}

function appointedFooting(state,geometry,turn,target) {
  const matching=item=>item?.turn===turn.id && item.pocket===target.key
  const actual=[state.embodied.localFootingQualification,...(state.embodied.localSuccessions ?? [])].find(matching)
  const reference=state.framework.registers.sourceSlots[0]
  const local=geometry.operating.appointments.footingTurn
  return actual ? {id:actual.id,station:actual.source.station,section:actual.source.section,local,disposition:"qualified local PRETEND"} :
    {id:state.framework.registers.current.id+"/footing-reference/"+reference?.station,station:reference?.station ?? null,
      section:reference?.section ?? null,local,disposition:"inherited signed Footing availability"}
}

export function ordinaryNinthMaterial(state,geometry,origin,registered,turn) {
  const term=currentTerm(state), target=state.grounding[state.held?.pocket]
  if (!term?.text.trim() || !target || !term.embodiedOrigin || !registered) return null
  if (!turn || turn.openedFrame!==state.framework.registers.current.id) return null
  const road=diagonalRoad(registered.ninth.road,registered.frames.outer,turn,appointedFooting(state,geometry,turn,target))
  const projection=termProjection(term,target,sectionProfile(geometry))
  if (!road || !projection?.chart || projection.material!==term.material || projection.revision!==term.revision ||
      projection.source!==term.source.id || projection.pocketing!==target.key || projection.road!==target.road ||
      !samePoint(projection.chart.head,term.extent.head.point) || !samePoint(projection.chart.tail,term.extent.interimTail.point)) return null
  if (!sameOrder(projection.spaces.map(slot=>slot.character),graphemes(term.text))) return null
  const earlier=retainedOrdinaryTerms(state,target.room).filter(item=>item.ninth?.road.id===road.id)
  const existing=earlier.flatMap(item=>item.ninth.accounts.chaining.reservations)
  const start=existing.reduce((maximum,item)=>Math.max(maximum,item.interval[1]),0)
  const reservations=materialReservations(road,projection,start)
  if (!reservations) return null
  const measured=resolvedRoadOccupation(road,[...existing,...reservations])
  if (!measured) return null
  const {chart}=projection, {standing,zeroeth}=origin
  const marking=geometry.motor.composition.tube.marking
  const placement={head:chart.head,tail:chart.tail,chord:chart.length,developed:chart.developed,
    projected:term.extent.length,map:chart.law,
    path:Array.from({length:9},(_,index)=>projectAddress(chart,index/8).curved)}
  return {
    office:"TWO · prospective Chaining FOR Standing",term:term.id,turn:turn.id,material:term.material,
    revision:term.revision,source:term.source.id,text:term.text,room:target.room,pocket:target.key,frame:turn.openedFrame,road,placement,
    sixth:{id:standing.id,center:standing.center,basis:standing.basis,revision:origin.revision},
    seventh:{revision:term.revision,material:term.material,source:term.source.id,chart,
      profile:projection.profile,signed:{axis:chart.axis,across:chart.across,binormal:chart.binormal},reservationMeasure:placement.developed},
    pointer:{...term.extent.pointer,extent:term.extent.length,head:term.extent.head.point,tail:term.extent.interimTail.point,
      aperture:registered.frames.inner.id,availableRoad:road.length},
    zeroeth:{id:zeroeth.id,from:zeroeth.from,toward:zeroeth.toward,direction:zeroeth.direction,
      currentLocalMoment:"FROM WITHIN THIS OUR CURRENT LOCAL MOMENT",term:term.id,turn:turn.id,
      provenance:term.revisions,regardingRequiresOriginalOccasion:false,
      cob:state.cob.identity ?? state.cob.id},
    accounts:{
      road:{...measured,disposition:"available and prospective Road comparison",carriage:{source:marking.sourceID,upperLoop:marking.upperLoop}},
      stringing:{office:"THIS ONE NEVER-ENDING BOBBINING STRINGING THING IS THE COB",
        cob:state.cob.identity ?? state.cob.id,appointedComparison:"ONE-AND-A-HALF",originatingLine:term.embodiedOrigin.id,
        course:{source:registered.seamAddress.source,points:registered.seamAddress.path,
          seamPoint:registered.seamAddress.point,developedComparison:registered.seamAddress.total},
        head:placement.head,terminalTail:placement.tail,initialStock:null,issued:null,outstanding:null,supported:null,retained:null,gathered:null},
      authored:{office:"Human IN-Stringing-Mentings",source:term.source.id,text:term.text,revision:term.revision,
        projected:placement.projected,developed:placement.developed,head:placement.head,interimTail:placement.tail},
      chaining:{office:"Globular reservations FOR Projectioning",reservations,disposition:"prospective",acquisition:false},
      navigation:{office:"NAV-STEPPING · Regarding on the furnished geometry",bearing:"ALONG THROUGH",materialCharge:null},
    },
    earlier:earlier.map(item=>({term:item.id,revision:item.revision,turn:item.secured.turn})),
    receipt:null,actualAcquisitionDelta:0,
  }
}

export function securedNinthMaterial(prospective,term,seal) {
  if (!prospective || prospective.term!==term.id || prospective.material!==term.material ||
      prospective.revision!==term.revision || prospective.source!==term.source.id || prospective.turn!==seal?.turn ||
      prospective.frame!==seal.frame || prospective.pocket!==seal.projection.pocketing ||
      prospective.actualAcquisitionDelta!==0 || prospective.receipt!==null || prospective.accounts.chaining.acquisition!==false ||
      prospective.accounts.chaining.disposition!=="prospective" ||
      !samePoint(prospective.placement.head,seal.projection.chart.head) || !samePoint(prospective.placement.tail,seal.projection.chart.tail))
    return null
  return {...prospective,office:"FIVE · secured computational PRETEND through COB RE-ZIPPERING",
    accounts:{...prospective.accounts,road:{...prospective.accounts.road,disposition:"qualified developed Road comparison"},
      chaining:{...prospective.accounts.chaining,disposition:"resolved for the same qualified TERM"}}}
}
