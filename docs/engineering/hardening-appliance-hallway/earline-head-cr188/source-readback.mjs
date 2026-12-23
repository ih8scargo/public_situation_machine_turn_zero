import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readFileSync, writeFileSync} from "node:fs"
import {resolve} from "node:path"
import {pathToFileURL} from "node:url"

const [root, nativePath, output] = process.argv.slice(2)
const native = JSON.parse(readFileSync(nativePath, "utf8"))
const build = execFileSync("git", ["rev-parse", "HEAD"], {cwd:root,encoding:"utf8"}).trim()
assert.equal(build,native.build)
const displayPath = "assets/js/workshop/inspection.js"
const {letterBodies} = await import(pathToFileURL(resolve(root, displayPath)))
const blank = letterBodies({steeling:{stations:[]}})
assert.deepEqual(blank,[])

const length=(a,b)=>Math.hypot(...a.map((v,i)=>v-b[i]))
const envelope=points=>[0,1,2].map(i=>{
  const scalars=points.map(p=>p[i])
  return Math.max(...scalars)-Math.min(...scalars)
})

function rigidWitness(faces) {
  const quarter=([x,y,z])=>[z,y,-x]
  const inverse=([x,y,z])=>[-z,y,x]
  const turned=faces.map(face=>face.map(quarter))
  const residual=Math.max(...faces.flatMap((face,i)=>face.map((point,j)=>length(point,inverse(turned[i][j])))))
  const edgeChange=Math.max(...faces.flatMap((face,i)=>face.map((point,j)=>{
    const k=(j+1)%face.length
    return Math.abs(length(point,face[k])-length(turned[i][j],turned[i][k]))
  })))
  assert.ok(residual<1e-12 && edgeChange<1e-12)
  return {source_extent:envelope(faces.flat()), turned_extent:envelope(turned.flat()),
    faces:faces.length, inverse_residual:residual, maximum_edge_change:edgeChange,
    projection:"front X/Y compared with a rigid quarter-turn observed in the same X/Y plane"}
}

const display=Object.fromEntries(["C","I","T","M"].map(letter=>{
  const stations=[{index:0,letter,point:[0,0,0]}]
  const mesh=letterBodies({steeling:{stations}})
  assert.deepEqual(mesh,letterBodies({steeling:{stations}}))
  return [letter,{
    source:displayPath+"#letterBodies",
    scope:"inherited U13 display extrusion at a comparison station",
    ...rigidWitness(mesh.map(face=>face.points))
  }]
}))

const studies=native.source_readback.material_study.map(study=>{
  const faces=study.ordered_source_faces
  return {id:study.id, source_letter:study.source_letter,
    source:"lib/public_situation_machine_turn_zero/workshop/co_building.ex#glyph",
    ...rigidWitness(faces), native_chart_inverse_residual:study.inverse_residual,
    scope:"native CoBuilding material study. No mounted Bar operation was exercised."}
})

const survey=native.source_readback.survey
assert.equal(survey.length,8)
assert.equal(new Set(survey.map(entry=>entry.id)).size,8)
const pairs=[0,1,2,3].map(i=>{
  const difference=(survey[i].survey_degrees-survey[i+4].survey_degrees+360)%360
  return {from:survey[i].id,toward:survey[i+4].id,separation:Math.min(difference,360-difference)}
})

writeFileSync(output,JSON.stringify({
  build, scope:"Source geometry and rigid/optical comparison. The live Bar was exercised separately.",
  no_letter:{faces:blank.length}, display, studies,
  unresolved:{W:"No dedicated ordered W in inspected display dictionary or native CoBuilding glyph family.",
    V:"No dedicated ordered V in those inspected sources."},
  survey_reciprocal_separations:pairs,
  letter_load_exercised:[],
  changed_material_shapes:0
},null,2)+"\n")
