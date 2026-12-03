import assert from "node:assert/strict"
import {readFile,writeFile} from "node:fs/promises"
import expected from "./expectations-v5.json" with {type:"json"}
import {prepare,sources} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/model.mjs"
import {originate} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/embodied-geometry.mjs"
import {furnishTheatre} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/theatre.mjs"
import {embodied,collarTransfer} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/impression.mjs"
import {assemblyComparison,roadToPhase,phaseToRoad,successorRelation,humanOffice,contraption} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/assembly-comparison.mjs"
import {projectAddress,quarterProjection,finiteSection,recoverSection,calibratedSquare} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/projectioning.mjs"
import {graphemes,reserveCharacters,termProjection} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/reservations.mjs"
import {nativeSealBoundary,termTurn} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/embodied-use.mjs"
import {composePretend} from "./pretend-registration.mjs"

const root=new URL("../../../",import.meta.url)
const source=Object.fromEntries(await Promise.all(Object.entries(sources).map(async ([key,path])=>
  [key,JSON.parse(await readFile(new URL(path,root)))])))
const geometry=prepare(source,{minLevel:-2})
const origin=originate(geometry), theatre=furnishTheatre(geometry,origin)
const model=composePretend(geometry,origin,theatre,direction=>collarTransfer(geometry,embodied(geometry),direction,true).transfer)
const assembly=assemblyComparison(geometry,origin,theatre,model)
const tolerance=1e-8
const close=(actual,wanted)=>assert.ok(Math.abs(actual-wanted)<tolerance,JSON.stringify({actual,wanted}))
const same=(actual,wanted)=>{assert.equal(actual.length,wanted.length); actual.forEach((n,i)=>close(n,wanted[i]))}
const {projection:p,coiling,mounting:m,morphology}=expected
const chart=quarterProjection(p.fixtureHead,p.fixtureTail,p.up)
close(chart.radius,p.radius)
close(chart.developed,p.developed)
close(chart.sweep*180/Math.PI,p.quarterDegrees)
same(projectAddress(chart,.5).curved,p.halfway)
same(projectAddress(chart,0).difference,[0,0,0])
same(projectAddress(chart,1).difference,[0,0,0])
close(Math.atan2(...projectAddress(chart,0).tangent.slice(0,2).reverse())*180/Math.PI,p.tangentDegrees)
for (const sign of [1,-1]) {
  const directed=quarterProjection(p.fixtureHead,p.fixtureTail,p.up,sign)
  close(projectAddress(directed,.5).curved[1],sign*p.halfway[1])
  for (const q of [0,.18,.25,.5,.79,1]) {
    for (const [u,v] of [[0,0],[.045,.009],[-.06,-.01]]) {
      const world=finiteSection(directed,p.profile,q,u,v)
      same(Object.values(recoverSection(directed,p.profile,world)),[q,u,v])
    }
  }
}
assert.equal(quarterProjection(p.fixtureHead,p.fixtureHead,p.up),null)
assert.throws(()=>quarterProjection(p.fixtureHead,p.fixtureTail,[1,1,0]),/CI-139/)
assert.throws(()=>quarterProjection(p.fixtureHead,p.fixtureTail,p.up,0),/CI-139/)
assert.throws(()=>projectAddress(chart,-.1),/CI-139/)
assert.equal(finiteSection(chart,p.profile,.5,.07,0),null)
assert.equal(finiteSection(chart,[.06,3],.5,0,0),null)
assert.equal(recoverSection(chart,p.profile,[0,0,2]),null)
const testHistorical=structuredClone(chart)
testHistorical.radius=.85
assert.notEqual(projectAddress(testHistorical,.5).curved[1],p.halfway[1])
for (const side of [310,740]) {
  const target=calibratedSquare({left:32,top:58,side})
  same(target.reciprocal(target.forward([.25,.50])),[.25,.50])
}
assert.throws(()=>calibratedSquare({left:1,top:1,side:300,ux:[-1,0]}),/CI-142/)

assert.equal(assembly.coiling.standing.radius,coiling.radius)
assert.equal(assembly.coiling.standing.radius*2,coiling.diameter)
assert.equal(model.table.eye[1]-model.table.datum[1],3)
assert.equal(assembly.coiling.road,coiling.road)
close(assembly.coiling.quarterArc,coiling.quarterArc)
close(assembly.coiling.quarterChord,coiling.quarterChord)
assert.notEqual(coiling.quarterArc,coiling.road)
assert.notEqual(coiling.quarterChord,coiling.road)
assert.equal(assembly.coiling.sourceHelix.radius,coiling.nativeHelixRadius)
assert.equal(assembly.coiling.layeringZero.radius,coiling.earlierLayeringRadius)
assert.equal(assembly.coiling.footing,coiling.footing)
assert.equal(assembly.coiling.opening,coiling.opening)
assert.deepEqual(assembly.coiling.offset,coiling.offset)
for (const dir of [1,-1]) for (const s of [0,1.2,3,5.3,6]) close(phaseToRoad(roadToPhase(s,.77,dir),.77,dir),s)
assert.equal(roadToPhase(12,0,1),null)
close(assembly.embodied.bearings.transverse,90)
assert.notDeepEqual(assembly.embodied.monitor.origin,assembly.embodied.mainProjectioning)
assert.deepEqual(assembly.embodied.origin,origin.sacral)
same(assembly.cloth.signedVariance.turning,assembly.cloth.signedVariance.cubic)
same(assembly.cloth.signedVariance.axis,m.axis)
close(assembly.cloth.signedVariance.angle,m.angle)
same(assembly.cloth.signedVariance.inverse,assembly.cloth.signedVariance.bearing45)
assert.ok(assembly.cloth.collar.inverseResidual<tolerance)
assert.deepEqual(assembly.seam.seam.endpoints,m.seamEndpoints)
assert.deepEqual(assembly.seam.seam.eye,m.commonCenter)
assert.deepEqual(assembly.seam.camera.eye,m.commonCenter)
assert.deepEqual(assembly.seam.xt.return,m.seamEndpoints[1])
assert.equal(assembly.seam.xt.read,0)
assert.deepEqual(assembly.seam.table.eye,m.tableEye)
assert.deepEqual(assembly.seam.nozzle.origin,m.tableNozzle)
close(assembly.seam.bridgeGap,m.bridgeGap)
assert.equal(assembly.seam.nativeBoundary.station,m.pan.station)
assert.equal(assembly.seam.nativeBoundary.solid,m.pan.solid)
close(assembly.seam.nativeBoundary.margin,m.pan.margin)
assert.deepEqual(geometry.operating.route.stock["cb:seat"].bounds,[[2.65,1.04,-3.35],[3.35,1.1,-2.65]])
assert.ok(nativeSealBoundary(geometry))
const badPan=structuredClone(geometry)
badPan.operating.nativePoses[24].refusal.margin=.001
assert.equal(nativeSealBoundary(badPan),false)
assert.equal(assembly.seam.fold.length,19)
assert.ok(assembly.seam.fold.every(item=>item.inverseError<tolerance))
assert.ok(assembly.seam.fold.slice(1,-1).some(item=>item.nonseparated.length))
assert.equal(successorRelation,morphology.successor)
assert.equal(humanOffice,morphology.embodied)
assert.equal(contraption,morphology.contraption)
assert.deepEqual(graphemes("á 🇨🇦\n"),["á"," ","🇨🇦","\n"])
const term={id:"test/term/1",material:"test/string/1",revision:1,text:"ROOM",
  extent:{head:{point:p.fixtureHead},interimTail:{point:p.fixtureTail},length:4}}
const first={...term,...reserveCharacters(term,"ROOM")}
const change=reserveCharacters(first,"MORX")
assert.equal(change.characters[0].id,first.characters[3].id)
assert.equal(change.characters[2].id,first.characters[0].id)
assert.notEqual(change.characters[3].id,first.characters[3].id)
const material=termProjection(first,{key:"P",road:"RAIL"},p.profile)
assert.equal(material.spaces[0].slot,"test/term/1/space/1")
assert.notEqual(material.head.id,material.spaces[0].id)
assert.notEqual(material.tail.id,material.spaces.at(-1).trailingToe.id)
assert.equal(material.accounts.gatheredPhysical,null)
assert.equal(termProjection({...term,text:""},{key:"P",road:"RAIL"},p.profile).chart,null)
const pocketingTurn={id:"turn/1",target:"P",mode:"pocket",openedFrame:"frame/1",authority:"one Human-appointed discrete TURN"}
const heldAtOpening={theatre:{turns:[pocketingTurn]},framework:{registers:{current:{id:"frame/1"}}}}
assert.equal(termTurn(heldAtOpening,"P"),pocketingTurn)
assert.equal(termTurn(heldAtOpening,"different-Pocketing"),null)
const withNextFrame={...heldAtOpening,framework:{registers:{current:{id:"frame/2"}}}}
assert.equal(termTurn(withNextFrame,"P"),null,"a qualified TURN from an earlier frame cannot authorize a further TERM")

const exported=new URL("fifth-assembly-witness.json",import.meta.url)
const serialized=JSON.stringify(assembly,null,2)+"\n"
if (process.argv.includes("--write")) await writeFile(exported,serialized)
else assert.equal(await readFile(exported,"utf8"),serialized,"signed assembly export has diverged")
console.log("Fifth signed verification passed · directed quarter-circle and finite inverse, two display charts, independent A/B and coiling, stationary Pan refusal, nineteen intermediate Fold samples and grapheme custody.")
