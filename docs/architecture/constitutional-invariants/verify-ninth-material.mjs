import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFileSync} from "node:fs"
import {diagonalRoad,materialReservations,resolvedRoadOccupation,securedNinthMaterial} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/ninth-material.mjs"
import {projectAddress,quarterProjection} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/projectioning.mjs"
import fixture from "./ninth-material-expectations.json" with {type:"json"}

const root=new URL("../../../",import.meta.url)
const near=(actual,expected)=>assert.ok(Math.abs(actual-expected)<1e-8,actual+" versus "+expected)
const sources=Object.fromEntries(Object.entries(fixture.sourceSHA256).map(([path,expected])=>{
  const bytes=readFileSync(new URL(path,root))
  assert.equal(createHash("sha256").update(bytes).digest("hex"),expected,path)
  return [path.split("/").at(-1),bytes.toString()]
}))
const {motor,operating}={motor:JSON.parse(sources["motor-witness.json"]),operating:JSON.parse(sources["operating-witness.json"])}
const human=readFileSync(new URL("./../constitutional-operationings/round-nine-appointmenting.txt",import.meta.url))
assert.equal(createHash("sha256").update(human).digest("hex"),fixture.humanAppointmentingSHA256)
assert.ok(sources["diagonal-b-addendum-2026-11-13.txt"].includes("NOTHING NEW IS AUTOMATICALLY PROJECTIONING BEYOND DIAGONAL B"))
const wording=sources["developmental-inscriptionings.md"]
for (const line of ["Standing up HERE,","OVER ACROSS FROM THERE,","by way of the ZEROETH Bearinging,",
  "FROM WITHIN THIS OUR CURRENT LOCAL MOMENT,","Now standing TOWARD some other discrete piece of Time,","where THERE now stands TOWARD HERE,"]) assert.ok(wording.includes(line),line)

assert.deepEqual(operating.datum.axleFoot,fixture.current.sixthCenter)
const central=motor.composition.monitor.origin.map((n,i)=>(n+motor.composition.sacral[i])/2)
const rise=motor.composition.monitor.origin.map((n,i)=>n-motor.composition.sacral[i])
const across=motor.composition.monitor.axes[0]
const measured=([-1,1]).map(sign=>central.map((n,i)=>n+2*sign*(across[i]-rise[i]/Math.hypot(...rise))))
measured[0].forEach((n,i)=>near(n,fixture.road.from[i]))
measured[1].forEach((n,i)=>near(n,fixture.road.toward[i]))
near(Math.hypot(...fixture.road.from.map((n,i)=>n-fixture.road.toward[i])),fixture.road.length)
near(6*Math.SQRT2,fixture.road.historicalSix)
assert.notEqual(fixture.road.length,fixture.road.historicalSix)
const outer={id:fixture.road.frame,width:fixture.road.width,revision:"source-appointment",corners:[null,measured[1],null,measured[0]]}
const signed={...fixture.road,id:"ninth:diagonal-B-current-ROAD",source:"R05 and R20 · originating signed FOUR HERE Crossing",
  revision:outer.revision,bearing:"XT TOWARD YT",interval:[0,fixture.road.length],continuation:null}
const turn={id:"registered-discrete-turn"}
const footing={id:operating.assembly.footings[0].id,station:12}
const road=diagonalRoad(signed,outer,turn,footing)
assert.equal(road.turn,turn.id)
assert.equal(road.footing.station,operating.assembly.footings[0].station)
assert.deepEqual(road.index,fixture.road.index)
assert.equal(road.length,fixture.road.length)
assert.equal(road.bearing,fixture.road.bearing)
const deliberate=(label,actual)=>{assert.equal(actual,null,label);console.log("Expected Ninth numerical refusal · "+label)}
deliberate("index without length",diagonalRoad({...signed,length:undefined},outer,turn,footing))
deliberate("unappointed SIX measure",diagonalRoad({...signed,length:fixture.road.historicalSix},outer,turn,footing))
deliberate("unappointed source frame",diagonalRoad({...signed,frame:"restep-frame/1"},outer,turn,footing))
deliberate("unappointed diagonal reversal",diagonalRoad({...signed,from:signed.toward,toward:signed.from},outer,turn,footing))
deliberate("automatic YT continuation",diagonalRoad({...signed,continuation:{bearing:"YT TOWARD YT"}},outer,turn,footing))

const chart=quarterProjection([0,0,0],[fixture.current.projected,0,0],[0,1,0])
near(chart.developed,fixture.current.developed)
const boundaries=[0,.2,.6,.85,1]
const spaces=fixture.current.markOrder.map((character,index)=>({
  slot:"slot/"+index,id:"mark/"+index,character,allocation:"ONE-CUBICAL source address",
  leadingToe:{id:"from/"+index,...projectAddress(chart,boundaries[index])},
  trailingToe:{id:"toward/"+index,...projectAddress(chart,boundaries[index+1])},
}))
const mapped=materialReservations(road,{chart,spaces},0)
assert.deepEqual(mapped.map(item=>item.ordinal),[0,1,2,3])
mapped.forEach((item,index)=>{
  near(item.interval[0],fixture.current.developed*boundaries[index])
  near(item.interval[1],fixture.current.developed*boundaries[index+1])
})
assert.notEqual(mapped[0].interval[1]-mapped[0].interval[0],mapped[1].interval[1]-mapped[1].interval[0])
near(resolvedRoadOccupation(road,mapped).occupied,fixture.current.developed)
deliberate("Toe displaced off its registered developed address",materialReservations(road,{chart,spaces:[
  {...spaces[0],leadingToe:{...spaces[0].leadingToe,curved:[.004,0,0]}},...spaces.slice(1),
]},0))
deliberate("available Road exhausted",materialReservations(road,{chart,spaces},road.length))
deliberate("NAV-STEP measure substituted for signed material chart",
  materialReservations(road,{chart:{...chart,law:"NAV-STEPPING",developed:4},spaces},0))
const historical=fixture.historicalWindow
const historicalRoad={...road,toward:[road.from[0]+historical.length,road.from[1],road.from[2]],
  length:historical.length,interval:[0,historical.length]}
const claims=[...historical.intervals,historical.overlappingComparison].map(interval=>({interval,roadId:historicalRoad.id,unit:historicalRoad.unit}))
const union=resolvedRoadOccupation(historicalRoad,claims)
near(union.occupied,historical.occupied)
near(union.residual,historical.residual)
assert.notEqual(union.occupied,historical.oldProjected)
deliberate("measured developed Road cannot subtract a projected chart",resolvedRoadOccupation(historicalRoad,
  [{...claims[0],unit:"projected"},...claims.slice(1)]))

const term={id:"authored-term",material:"room-string/1",revision:1,source:{id:"typed"}}
const seal={turn:turn.id,frame:"restep-frame/1",projection:{pocketing:"pocketing:1",chart}}
const prospect={term:term.id,material:term.material,revision:term.revision,source:term.source.id,turn:turn.id,
  frame:seal.frame,pocket:seal.projection.pocketing,placement:{head:chart.head,tail:chart.tail},receipt:null,
  actualAcquisitionDelta:0,accounts:{road:union,chaining:{acquisition:false,disposition:"prospective",reservations:mapped}}}
const secured=securedNinthMaterial(prospect,term,seal)
assert.ok(secured.office.startsWith("FIVE"))
assert.deepEqual(secured.accounts.chaining.reservations,prospect.accounts.chaining.reservations)
assert.equal(prospect.accounts.chaining.disposition,"prospective")
deliberate("acquisition substituted for prospective Chaining",securedNinthMaterial({...prospect,actualAcquisitionDelta:1},term,seal))
deliberate("unrelated chronological TURN cannot qualify this TERM",securedNinthMaterial(prospect,term,{...seal,turn:"elsewhen"}))
console.log("Ninth material · exact R05/R20 World chord, distinct measured addresses, overlap-safe occupation, exact authored qualification and ZEROETH source passed")
