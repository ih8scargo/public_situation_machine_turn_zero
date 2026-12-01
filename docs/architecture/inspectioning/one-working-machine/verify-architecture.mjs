import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { firstBoxHit } from "./second-geometry.mjs";

const root=fileURLToPath(new URL("../../../../",import.meta.url));
const atlas="docs/architecture/inspectioning/one-working-machine";
const historic=(revision,path)=>JSON.parse(execFileSync("git",["show",revision+":"+path],{cwd:root,maxBuffer:8*1024*1024}));
const inaugural="45ec3ee77e012920340d0e932bc8697dc528e154";
const prior=historic(inaugural,atlas+"/composition.json");
const perch=historic("db940619107af36f2ab5c95e1f781c4a27e85f2a",
  "docs/architecture/inspectioning/machine-atlas/third/perch-plates/measurements.json");
const originalWorld=historic(inaugural,"docs/architecture/inspectioning/machine-atlas/source-world.json");
const originalMotor=historic(inaugural,atlas+"/motor-witness.json");
const v12=historic("63f93dff0c37c7924fcc2b0d530af121a9094e75",
  "docs/architecture/geometry/diagrams/room-from-here-v12-witness.json");
const v13=historic("63f93dff0c37c7924fcc2b0d530af121a9094e75",
  "docs/architecture/geometry/diagrams/one-cubical-doorway-v13-witness.json");
const expectedRelations=[
  ["AR-01","table","pp-computer"],["AR-02","table","table-supports"],
  ["AR-03","table","table-camera"],["AR-04","quadrangling","here-square"],
  ["AR-05","pp-computer","staging-segmentation"],["AR-06","main-projection","pp-computer"],
  ["AR-07","table","cob-table-through"],["AR-08","eye","square"],["AR-09","rp-computer","axle"],["AR-10","pp-computer","table"],
  ["AR-11","corner-reference","corner-particular"],["AR-12","distributed-staging","distributed-wedging"],
  ["AR-13","landinging","seat"],["AR-14","landinging","groundward-wedging"],["AR-15","table","six"],["AR-16","landinging","table"],["AR-17","here-square","seven"],
  ["AR-18","head-string","interim-tail"],["AR-19","near-plane","monitor"],["AR-20","bridge","longhouse-wall"],
  ["AR-21","letter","leading-toe"],["AR-22","landinging","standing-footing-1"],["AR-23","seam","here-square"]
];
const pointEq=(a,b)=>a.length===b.length&&a.every((n,i)=>Math.abs(n-b[i])<1e-9);
const points=record=>record?.paths?.flat()??[];
const magnitude=(a,b)=>Math.hypot(...a.map((n,i)=>n-b[i]));
const unique=vertices=>new Set(vertices.map(p=>p.join(",")));

function requireCubical(record,side,id) {
  assert.ok(record,id+" missing required Thing");
  const vertices=points(record), corners=unique(vertices);
  assert.ok(corners.size===8 && record.faces?.length===6,id+" required six-faced CUBICAL volume");
  const axes=[0,1,2].map(i=>[...new Set(vertices.map(p=>p[i]))].sort((a,b)=>a-b));
  assert.ok(axes.every(values=>values.length===2&&Math.abs(values[1]-values[0]-side)<1e-9),id+" appointed extent "+side);
  assert.ok(record.faces.every(face=>face.length===4&&unique(face).size===4&&
    face.every(p=>corners.has(p.join(",")))&&[0,1,2].filter(i=>face.every(p=>p[i]===face[0][i])).length===1),
    id+" CUBICAL surface boundary");
  assert.equal(new Set(record.faces.map(face=>[...unique(face)].sort().join("|"))).size,6,id+" distinct faces");
}

export function verifyArchitecture(snapshot) {
  const things=new Map(snapshot.things.map(item=>[item.id,item]));
  const ledger=new Map(snapshot.ledger.things.map(item=>[item.thing??item.id,item]));
  const native=perch.table;
  const table=things.get("table");
  const landing=things.get("landinging");
  assert.ok(landing,"missing circular THIS ONE STANDINGING LANDINGING");
  const circular=v12.circular_offices.find(row=>row.id==="cb:standing-circle");
  assert.ok(pointEq(landing.anchor,circular.center) && !pointEq(landing.anchor,table.anchor) &&
    landing.paths.length===8 && landing.paths.every(sector=>sector.length===5&&sector.every(p=>
      p[1]===circular.center[1]&&Math.abs(magnitude(p,circular.center)-circular.radius)<1e-9)),
    "Groundward Landinging requires its independent circular geometry and eight sectors");
  assert.deepEqual(landing.paths,v12.sectors.flatMap(row=>row.lines),"Groundward signed sector ancestry");
  assert.ok(v12.sectors.every((row,i)=>things.get("standing-sector-"+(i+1))?.details.sourceIdentity===row.id),
    "Eight selectable Groundward sectors");
  requireCubical(things.get("pp-computer"),3,"pp-computer");
  requireCubical(things.get("quadrangling"),4,"quadrangling");
  assert.ok(prior.things.every(item=>things.has(item.id)),"inherited Thing identity absent");
  for(const thing of snapshot.things) {
    const entry=ledger.get(thing.id);
    const vertices=points(thing);
    assert.ok(thing.name&&entry&&entry.address==="atlas:thing/"+thing.id,thing.id+" Ledger identity");
    assert.ok(vertices.length&&vertices.every(p=>p.length===3&&p.every(Number.isFinite)),thing.id+" usable signed geometry");
    assert.ok(entry.source.path&&/^[a-f0-9]{40}$/.test(entry.source.revision),thing.id+" exact source");
    assert.ok((thing.related??[]).every(id=>things.has(id)),thing.id+" related identity");
  }
  assert.equal(things.size,snapshot.things.length,"duplicate geometry identity");
  assert.equal(ledger.size,snapshot.ledger.things.length,"duplicate Ledger identity");
  const rings=table.paths;
  const expectedY=[native.top,originalWorld.stock["cb:table"].bounds[0][1]];
  assert.equal(rings.length,4,"Table requires finite circular stock and bore");
  rings.forEach((ring,i)=>{
    const radius=i%2?native.boreRadius:native.radius;
    assert.ok(ring.length>=33 && pointEq(ring[0],ring.at(-1)) &&
      ring.every(([x,y,z])=>Math.abs(Math.hypot(x-native.center[0],z-native.center[2])-radius)<1e-9 && y===expectedY[i>>1]),
    "Table appointed THREE diameter and open bore");
    assert.ok(Math.abs(Math.max(...ring.map(p=>p[0]))-Math.min(...ring.map(p=>p[0]))-2*radius)<1e-9,
      "Table appointed THREE diameter");
  });
  assert.ok(table.faces?.length>=128 && table.faces.every(f=>f.length===4),"Table requires annular surface faces");
  const supports=things.get("table-supports"), contacts=points(supports);
  assert.ok(contacts.length===4&&unique(contacts).size===4&&contacts.every(p=>p[1]===expectedY[1])&&
    supports.standing.includes("YELLOW")&&!supports.related.includes("table-camera"),"Table independent four-point support");
  const camera=things.get("table-camera"), main=things.get("main-projection");
  assert.ok(pointEq(camera.anchor,perch.invariantCamera.provisionalWorldMapping)&&
    pointEq(camera.paths[0][1],native.center),"Camera fixed THREE UP signed reference");
  assert.ok(!pointEq(camera.anchor,main.anchor)&&!points(main).some(p=>pointEq(p,camera.anchor)),
    "Camera and Main Projectioning Thing conflated");
  assert.ok(snapshot.poses.every(pose=>!("table-camera" in pose.overrides)&&
    pose.alternatives.every(alt=>!("table-camera" in (alt.overrides??{})))),"Camera moved during embodied Regarding");
  for(const [id,from,to] of expectedRelations) {
    const row=snapshot.architectureRelations[id];
    const entry=snapshot.ledger.relations.find(r=>r.id===id);
    assert.ok(row?.from===from&&row?.to===to&&entry?.from===from&&entry?.to===to&&
      row.paths.flat().length>0,id+" required signed Relationing witness");
  }
  const relations=snapshot.architectureRelations;
  assert.deepEqual(relations["AR-02"].paths,[[[native.center[0],expectedY[1],native.center[2]]],...supports.paths],
    "Table independent four-point support witness");
  assert.deepEqual(relations["AR-03"].paths[0],[native.center,camera.anchor],"Camera signed relation endpoints");
  assert.ok(pointEq(points(relations["AR-07"])[1],native.center.map((n,i)=>n+(i===1?1:0))),"COB +ONE signed relation");
  assert.deepEqual(relations["AR-08"].paths[0],originalMotor.neutral.ray,"AT REST Eye / carried Square");
  assert.deepEqual(relations["AR-13"].paths[0],[circular.center,originalMotor.composition.seat],
    "Groundward axle/Seat ONE signed locality");
  assert.deepEqual(relations["AR-14"].paths,v12.sectors.flatMap(row=>row.lines),"Groundward WEDGING boundary carries its sector source");
  const [sixPlan,threeRim,margin]=relations["AR-15"].paths;
  assert.ok(Math.abs(magnitude(sixPlan[0],sixPlan[1])-6)<1e-9 &&
    threeRim.every(p=>Math.abs(magnitude(p,native.center)-1.5)<1e-9) &&
    Math.abs(magnitude(...margin)-1.5)<1e-9,"THREE circle THROUGHBY SIX bounded plan");
  assert.deepEqual(relations["AR-16"].paths[0],[circular.center,native.center],"Two different circular loci");
  assert.ok(relations["AR-17"].paths.every(path=>Math.abs(magnitude(...path)-Math.sqrt(32))<1e-9),"R05 intact FOUR chart chords");
  assert.deepEqual(relations["AR-18"].paths[0],[originalMotor.composition.closure.head,
    originalMotor.composition.closure.bend,originalMotor.composition.closure.tail],"Closure retains measured endpoints");
  assert.ok(Math.abs(magnitude(...relations["AR-19"].paths[0])-1.5)<1e-9,"Separate Shell and monitor chart separation");
  const corners=things.get("corner-reference");
  const vertices=corners.paths[0];
  assert.ok(vertices.length===5&&pointEq(vertices[0],vertices[4])&&[0,1,2,3].every(i=>
    Math.abs(magnitude(vertices[i],vertices[i+1])-3)<1e-10&&Math.abs(magnitude(vertices[i],native.center)-Math.sqrt(4.5))<1e-10),
    "AR-10 independent exact THREE square and corner radii");
  assert.ok(Math.abs(magnitude(vertices[0],vertices[2])-Math.sqrt(18))<1e-10,"AR-10 diagonal");
  const radial=relations["AR-10"].paths;
  assert.ok(radial.length===4&&radial.every((line,i)=>pointEq(line[0],native.center)&&pointEq(line[2],vertices[i])&&
    Math.abs(magnitude(line[0],line[1])-1.5)<1e-10&&Math.abs(magnitude(line[1],line[2])-(Math.sqrt(4.5)-1.5))<1e-10),
    "AR-10 radial center, circle and signed corners");
  assert.deepEqual(corners.details.corners.map(c=>c.bearing),[45,-45,-135,135],"AR-10 directed bearings");
  const particular=things.get("corner-particular"), comparison=snapshot.poses.find(row=>row.id==="corner-circle");
  const rigid=particular.details.referenceToParticular, varying=comparison.alternatives[1].overrides["corner-particular"].details.referenceToParticular;
  assert.ok(rigid.every((c,i)=>Math.abs(c.radius-Math.sqrt(4.5))<1e-10&&Math.abs(c.bearing-corners.details.corners[i].bearing-15)<1e-9),
    "AR-11 rigid TURN retains radial magnitude");
  assert.ok(varying.some(c=>Math.abs(c.radius-Math.sqrt(4.5))>.02)&&
    comparison.alternatives.every(alt=>!("corner-reference" in (alt.overrides??{}))),"AR-11 particular transverse variance retains invariant");
  assert.deepEqual(snapshot.cornerComparison.cameraHeights.map(row=>row.cobSeparation),[0,1,2,3],"Camera height and independent COB datum");
  assert.deepEqual(snapshot.cornerComparison.cameraHeights.filter(row=>row.appointed).map(row=>row.origin),[camera.anchor],
    "Appointed Camera distinct from height comparators");
  assert.equal(unique(relations["AR-12"].paths.map(path=>path[0])).size,4,"AR-12 distributed source endpoints");
  const cabinet=v13.parts.find(part=>part.id==="doorway:pretend-tc").source_mesh;
  assert.deepEqual(things.get("rp-computer").faces,cabinet.faces.map(f=>f.map(i=>cabinet.vertices[i])),
    "v13 independent finite cabinet, signed footprint and axle bore");
  assert.deepEqual(snapshot.material,prior.material,"held authorized fixture invariant");
  const light=things.get("illumination-ray"), eye=things.get("regarding-ray");
  assert.ok(magnitude(light.paths[0][0],eye.paths[0][0])>.1 &&
    magnitude(light.details.direction,originalMotor.neutral.n)>.02,"independent Ray of Light and source");
  const blocked=light.details.samples.find(s=>s.id==="beyond-native-monitor");
  const controls={"cb:glass":originalWorld.stock["cb:glass"],"cb:monitor":originalWorld.stock["cb:monitor"]};
  assert.equal(firstBoxHit(eye.paths[0][0],blocked.point,controls)?.id,"cb:glass","pinned finite obstruction");
  assert.ok(!blocked.visible&&blocked.eyeHit?.id==="cb:glass","obstruction contradicts claimed visible");
  const offset=light.details.samples.find(s=>s.id==="monitor-edge-offset-trial");
  assert.ok(offset.inRegarding && offset.inLight && !offset.visible && offset.lit,"Parallax comparison separates illumination and Eye occlusion");
  const [a,b,c]=["clasping","un-clasping","common-onward"].map(id=>snapshot.poses.find(p=>p.id===id));
  assert.ok(a&&b&&c && unique([a,b,c].map(p=>p.overrides["human-bearing"].details.direction)).size===3,
    "Three represented embodied bearings");
  assert.ok(b.overrides["posture-attachment"].paths.length===0 && c.note.includes("unresolved"),
    "Released attachment and COMMON ONWARD uncertainty remain registered");
}

if (process.argv[1]===fileURLToPath(import.meta.url)) {
  const snapshot=JSON.parse(readFileSync(process.argv[2]??new URL("composition.json",import.meta.url)));
  verifyArchitecture(snapshot);
  console.log("Pinned architecture gates passed: complete CUBICALS, circular Table and bore, independent support, fixed Camera, signed Relations and finite optical obstruction.");
}
