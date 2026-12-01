const repoRoot = new URL("../../../../", import.meta.url);
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { add, cross, distance, dot, sub, times } from "./model.mjs";
import { operate, probe, rotate } from "./operating.mjs";
import { issuing } from "./refinement.mjs";

const read = path => JSON.parse(readFileSync(new URL(path,import.meta.url)));
const register = read("register.json"), sources = read("sources.json");
const data = Object.fromEntries(Object.entries(sources).filter(([,v])=>v.geometry)
  .map(([id,value])=>[id,JSON.parse(readFileSync(new URL(value.path,repoRoot)))]));
const section = issuing(data,register);
const profile = {id:section.id,width:section.widthExtent,thickness:section.thickness};
const model = operate(data,register,profile);
const {assembly,joint,route,poses,nativePoses,datum} = model;
const tol = 1e-9;
const close = (a,b)=>assert.ok(Math.abs(a-b)<tol,a+" != "+b);
const near = (a,b)=>close(distance(a,b),0);
const oldLock = JSON.parse(execFileSync("git",["show",model.baseline+
  ":docs/architecture/inspectioning/one-working-machine/sources.json"],{cwd:fileURLToPath(repoRoot)}));
for (const [id,file] of Object.entries(oldLock)) assert.deepEqual(sources[id],file);

assert.equal(model.direction,"FROM HERE TOWARD THERE");
assert.equal(model.xt,"FROM THE LEFT");
assert.deepEqual(model.orderedRelations,register.relations);
assert.equal(assembly.frames.length,3);
assert.equal(assembly.transitions.length,2);
assert.equal(assembly.frames[0].predecessor,null);
assert.equal(assembly.capacity,2);
assert.deepEqual(assembly.footings.map(f=>f.station),[12,24,36,48]);
assert.equal(assembly.roll,-90);
assert.equal(assembly.coil.length,145);
assert.equal(assembly.ribbon.length,49);
assert.ok(assembly.swept.clear);
assert.ok(assembly.footings.every(f=>f.footprintMargin>0 && f.phase===-45));
const bounds = data.world.eight;
for (const f of assembly.frames) {
  near(cross(f.basis[0],f.basis[1]),f.basis[2]);
  close(distance(...f.xt),1);
  close(distance(...f.diagonals.A),4*Math.SQRT2);
  close(distance(...f.diagonals.B),4*Math.SQRT2);
  for (const pt of f.face) assert.ok(pt.every((n,i)=>n>=bounds[0][i] && n<=bounds[1][i]));
}
for (const [i,t] of assembly.transitions.entries()) {
  const [from,to] = assembly.frames.slice(i,i+2);
  assert.equal(to.predecessor,from.id);
  assert.equal(t.angle,-90);
  assert.equal(t.inverse.angle,90);
  near(add(from.up,from.out),t.displacement);
  near(add(from.origin,t.displacement),to.origin);
  near(add(to.origin,t.inverse.translation),from.origin);
  for (const [j,axis] of from.basis.entries()) {
    near(rotate(axis,t.axis,t.angle),to.basis[j]);
    near(rotate(to.basis[j],t.inverse.axis,t.inverse.angle),axis);
  }
  near(to.origin,assembly.ribbon[t.interval[1]].point);
  assert.deepEqual(t.landingings.map(p=>p.frame),[from.id,to.id]);
}
assert.ok(model.alternatives.coilRolls.find(t=>t.roll===0).swept.refusals.some(r=>r.solid==="cb:monitor"));
assert.ok(model.alternatives.normalOrdering.contacts.length>0);
assert.notEqual(datum.contact[1],datum.nativeGroundY);
near(datum.sacralFromContact,sub(datum.sacral,datum.contact));
assert.equal(datum.shoes.length,2);
for (const item of datum.shoes) for (const p of item.pad) close(p[1],item.toe[1]);
near(rotate(joint.incoming,joint.axis,joint.angle),joint.outgoing);
near(rotate(joint.outgoing,joint.inverse.axis,joint.inverse.angle),joint.incoming);
assert.deepEqual(joint.reciprocal,joint.forward.toReversed());
assert.notDeepEqual(joint.constitutionalGroundward,datum.worldZero);
assert.notDeepEqual(joint.constitutionalGroundward,datum.axleFoot);
assert.deepEqual(joint.bands,[[-6.5,-2.5],[-2.5,1.5]]);
assert.deepEqual(joint.bandReadback,[[-5,-1],[-1,3]]);
near(joint.sourceToReadback,[0,0,1.5]);
near(add(joint.sourceToReadback,joint.readbackToSource),[0,0,0]);
assert.ok(joint.upturned.every(p=>Math.abs(p[2]-joint.upturned[0][2])<tol));
assert.ok(model.circularFold.fold.length>8);
assert.equal(probe(model,.25,.25).event.execution,null);
assert.equal(probe(model,.8,.8).prospective,null);

assert.deepEqual(route.sightRefusals,[]);
close(route.cob[1]-route.targets[0][1],route.cob[2]-route.targets[0][2]);
close(route.cob[2],bounds[1][2]);
close(distance(route.fashioning.points[0],route.fashioning.points.at(-1)),3);
const halfNodes = route.ribbon.filter(f=>f.id.startsWith("Crossing "));
for (const p of halfNodes) close(distance(p.point,route.aperture),.5);
close(dot(sub(halfNodes[1].point,route.aperture),route.fashioning.axis),.5);
assert.ok(route.initialOpeningOverlap>0);
close(route.gates[0].margin,.155);
assert.equal(route.gates.length,5);
assert.ok(route.gates.every(g=>g.margin>0 && Math.abs(g.basisError)<tol));
assert.equal(route.native.refusals[0].solid,"cb:seat");
near(route.native.refusals[0].hit,[3.18,1.04,-3.02]);
assert.ok(route.installed.clear);
assert.ok(route.tableApproach.clear);
assert.ok(route.combined.nearest.margin>0);
assert.equal(route.combined.conflicts.length,0);
assert.equal(route.securing.sharedFiniteEnd,true);
assert.equal(route.railJoin.last,"flick-to-approach-v2/006");
for (const sample of data.rail.samples.slice(0,7)) {
  const placed = route.ribbon.find(s=>s.id===sample.id);
  near(placed.point,sample.point);
  near(placed.normal,sample.tangent);
}
close(route.support.lowest,route.support.top);
assert.ok(route.support.marginAtRim>0 && route.support.marginFromBore>0);
close(route.cobAtTable[1]-route.tableRim[1],1);
close(route.level.fromLonghouse+route.level.longhouse,route.level.roundabout);

for (const list of [poses,nativePoses]) {
  for (const [i,p] of list.entries()) {
    assert.equal(p.index,i);
    assert.equal(p.receipt,null);
    const predecessor = list.slice(0,i).findLast(prior=>!prior.observationOnly);
    assert.equal(p.predecessor,predecessor?.id??null);
    near(p.from,predecessor?.world??p.world);
    near(add(p.from,p.delta),p.toward);
    assert.ok(p.XT && p.YT && p.UP && p.OUT);
  }
  assert.deepEqual(list.filter(p=>p.observationOnly).map(p=>p.id),["EIGHT, ZERO"]);
}
assert.equal(nativePoses.find(p=>p.id==="Groundward Selectioning Valve").condition,"REFUSED · cb:seat");
assert.ok(nativePoses.every(p=>p.operation!=="COB RE-ZIPPERING trial"));
assert.equal(poses.at(-2).operation,"COB RE-ZIPPERING trial");
assert.equal(poses.at(-1).operation,"ROUNDABOUT readback");
const retained = JSON.stringify(model);
const reread = poses.toReversed();
assert.deepEqual(reread.toReversed(),poses);
assert.equal(JSON.stringify(model),retained);
assert.deepEqual(model.custody,{receipt:null,payout:null,acquired:[],released:[]});
const schedule = read("schedule.json");
assert.equal(schedule.length,25);
assert.equal(new Set(schedule.map(s=>s[0])).size,25);
assert.ok(schedule.every((s,i)=>Number(s[0])===i+1 && poses.some(p=>p.id===s[4])));
const file = new URL("operating-witness.json",import.meta.url);
const bytes = JSON.stringify(model,null,2)+"\n";
if (process.argv.includes("--export")) writeFileSync(file,bytes);
assert.equal(readFileSync(file,"utf8"),bytes);
console.log("Prior pins retained. Three signed Framings, four Footings, both direction readings and 25 joint anchors passed.");
console.log("Monitor inverse, foot/probe comparisons, finite native refusal and relieved route, RAIL joins, Table support and exact receipts-null custody passed.");
console.log(poses.length+" derived readbacks including one optional Regarding Stand ("+nativePoses.length+
  " with native stock), exact witness bytes verified.");
