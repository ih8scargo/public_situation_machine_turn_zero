const repoRoot = new URL("../../../../", import.meta.url);
import assert from "node:assert/strict";
import {execFileSync} from "node:child_process";
import {readFileSync,writeFileSync} from "node:fs";
import {fileURLToPath} from "node:url";
import {add,cross,distance,dot,sub,times} from "./model.mjs";
import {operate,rotate} from "./operating.mjs";
import {issuing} from "./refinement.mjs";
import {local,makeMotor,motorEvent,motorInitial,readMotor,transfer,world} from "./motor.mjs";

const read = n=>JSON.parse(readFileSync(new URL(n,import.meta.url)));
const [register,sources,inventory,toys]=["register.json","sources.json","inheritance.json","toy-box.json"].map(read);
const data=Object.fromEntries(Object.entries(sources).filter(([,entry])=>entry.geometry)
  .map(([id,s])=>[id,JSON.parse(readFileSync(new URL(s.path,repoRoot)))]));
const {id,widthExtent:width,thickness}=issuing(data,register);
const prior=operate(data,register,{id,width,thickness});
const m=makeMotor(data,register,prior);
const close=(a,b)=>assert.ok(Math.abs(a-b)<1e-8,`${a} ≠ ${b}`);
const near=(a,b)=>close(distance(a,b),0);
const seen=JSON.stringify(m);
const revision=inventory.baseline;
// Standing invariants are distinct from the signed trial shapes tested below.
assert.equal(m.direction,"FROM HERE TOWARD THERE");
assert.deepEqual(m.relations,["XT TO XT","XT TOWARD XT","XT TOWARD YT","YT TOWARD YT","YT TOWARD XT"]);
near(sub(m.seat,m.ground),[0,1,0]);
assert.notDeepEqual(m.ground,m.worldZERO);
assert.notDeepEqual(m.sacral,m.hip);
close(distance(...prior.assembly.frames[0].xt),1);
for (const t of prior.assembly.transitions) {
  assert.equal(Math.abs(t.angle),90);
  assert.equal(t.footingStations.length,2);
}
for (const f of prior.assembly.footings) assert.equal(Math.abs(f.phase),45);
assert.equal(prior.assembly.capacity,2);
assert.ok(m.revision.endsWith(revision));
for (const a of m.alignment) {
  near(rotate(a.from.axes[2],a.rotation.axis,a.rotation.turn),a.to.axes[2]);
  const p=world(a.from,[.12,-.04,.31]);
  near(transfer(transfer(p,a.from,a.to),a.to,a.from),p);
}
for (const a of [m.tube.source,m.tube.receiver,m.tube.marking.receivedFrame]) {
  near(cross(a.axes[0],a.axes[1]),a.axes[2]);
  near(world(a,local(a,m.eye)),m.eye);
}
near(rotate(m.tube.source.axes[2],m.tube.projection.axis,m.tube.projection.turn),m.tube.receiver.axes[2]);
near(transfer(transfer(m.eye,m.tube.source,m.tube.receiver),m.tube.receiver,m.tube.source),m.eye);
assert.deepEqual(m.closure.circuit,["XT TO XT","XT TOWARD YT","Closure","YT TOWARD YT","YT TO XT"]);
near(cross(sub(m.closure.bend,m.eye),sub(m.near.origin,m.eye)),[0,0,0]);
close(dot(m.closure.transverse,m.near.axes[2]),0);
assert.equal(m.closure.rolls.derived,null);
near(m.landings.upOne,prior.assembly.transitions[0].receiver);
assert.equal(m.tube.id,"renewal:pocketing/interval-R");
assert.equal(m.tube.course[0].id,prior.route.ribbon[0].id);
for (const s of m.tube.course.filter(s=>s.id.startsWith("flick-"))) {
  const original=prior.route.ribbon.find(a=>a.id===s.id);
  assert.deepEqual(s,original);
}
assert.ok(m.tube.course.at(-1).id.includes("Table"));
assert.deepEqual(m.tube.limitingInher.cells,["snail:coil/11","snail:coil/12","snail:coil/14","snail:coil/15"]);
close(m.tube.limitingInher.margin,.001403078728695939);
close(m.tube.priorStock,.0423678656958586);
assert.ok(m.tube.attempts[0].relieved.uncertain.length>0);
assert.ok(m.tube.attempts.at(-1).relieved.clear);
assert.equal(m.tube.selected,"East corridor");
assert.ok(m.tube.attempts[1].relieved.clear);
assert.equal(m.tube.attempts[1].native.refusals[0].solid,"cb:seat");
near(m.tube.attempts[1].native.refusals[0].hit,[3.18,1.04,-3.02]);
assert.ok(m.tube.attempts[2].neighboring.some(p=>p.radius!==null&&p.radius<.06));
assert.ok(m.tube.probes[0].envelope.refusals.length>0 && m.tube.probes[0].cageMargin<0);
assert.ok(m.tube.probes[1].envelope.refusals.length>0);
assert.ok(m.tube.probes[2].envelope.uncertain.length>0);
assert.ok(m.tube.probes[3].envelope.clear);
assert.ok(m.tube.marking.uprightContact>0 && m.tube.marking.halfTwistedContact<0);
near(transfer(m.tube.marking.atTable,m.tube.marking.receivedFrame,m.tube.marking.materialFrame),m.tube.marking.atCage);
for (const p of m.tube.carrier) near(cross(p.width,p.up),p.normal);
const neutral=readMotor(m,motorInitial);
const yawed=readMotor(m,{...motorInitial,yaw:30,pitch:20});
near(neutral.regard.c,m.near.origin);
assert.ok(neutral.regard.corners.every((p,i)=>Math.abs(distance(p,neutral.regard.corners[(i+1)%4])-m.side)<1e-8));
assert.ok(yawed.regard.wedges.length>0);
for (const reg of [neutral.regard,yawed.regard]) {
  near(cross(reg.u,reg.v),reg.n);
  const ref=reg.arc[3], [u,v,d]=ref.delta;
  near(add(add(times(reg.u,u),times(reg.v,v)),times(reg.n,d)),sub(ref.particular,ref.reference));
}
assert.equal(motorEvent(motorInitial,"elect"),motorInitial);
const held=motorEvent(motorEvent(motorInitial,"appoint"),"close");
const witness=readMotor(m,held);
const reciprocal=readMotor(m,{...held,yaw:40,pitch:-25,regard:"reciprocal"});
assert.equal(reciprocal.revision,witness.revision);
assert.equal(reciprocal.held,witness.held);
assert.equal(reciprocal.closure,witness.closure);
assert.equal(reciprocal.inherited,witness.inherited);
assert.deepEqual(reciprocal.direction,witness.direction.toReversed());
const elected=motorEvent(held,"elect");
assert.ok(!readMotor(m,motorEvent(elected,"withhold")).eligible);
assert.equal(readMotor(m,motorEvent(elected,"withhold")).held,m.authored);
const attempted=readMotor(m,{...elected,stage:"secure",phase:600});
const relieved=readMotor(m,{...elected,stock:"relieved",stage:"secure"});
assert.equal(attempted.refusal.solid,"cb:seat");
assert.ok(attempted.index<relieved.index);
assert.ok(relieved.solved);
for (const r of [witness,reciprocal,attempted,relieved]) {
  assert.equal(r.receipt,null);
  assert.equal(r.payout,null);
  assert.equal(r.acquired,false);
}
assert.deepEqual(motorEvent(elected,"return"),motorInitial);
assert.equal(JSON.stringify(m),seen);

const named=new Set();
for (const t of toys) {
  assert.ok(!named.has(t.id) && t.name && t.office && t.standing && t.ancestry,t.id);
  named.add(t.id);
  if(t.ancestry!=="renewal.md") {
    const [file,line]=t.ancestry.split("#L");
    const contents=readFileSync(new URL(file,repoRoot),"utf8");
    assert.ok(Number(line)>0 && Number(line)<=contents.split("\n").length,t.ancestry);
  }
}
for(const expected of ["reg-square","tube","voice","cage","sail","peri","valve","doll","cob"]) assert.ok(named.has(expected));
const git=(...args)=>execFileSync("git",args,{cwd:fileURLToPath(repoRoot)}).toString();
const objects=(rows)=>rows.map(([path,oid,checkpoint])=>[path,oid,checkpoint]);
const standing=objects(inventory.entries).map(([path,oid])=>[path,oid,revision]);
const historic=objects(inventory.historicalVariants);
for (const ref of new Set([...standing,...historic].map(t=>t[2]))) {
  const list=new Map(git("ls-tree","-rz",ref).split("\0").filter(Boolean).map(l=>{
    const [spec,path]=l.split("\t");return [path,spec.split(" ")[2]];
  }));
  for (const [path,oid,checkpoint] of [...standing,...historic]) {
    if(checkpoint===ref) assert.equal(list.get(path),oid,ref+":"+path);
  }
}

// The filed motor-witness is protected archival geometry. Check the current Station
// identities first, then compare only the original archive schema to that witness.
for (const regard of [neutral.regard, yawed.regard]) {
  assert.deepEqual(regard.arc.map(row => row.station), [24,25,26,27,28]);
  assert.equal(regard.arcMaximum.station,26);
  close(regard.arcMaximum.signedUp,.050);
  assert.equal(regard.arcRefusal,null);
}
const {rows, maximum, refusal, ...archiveArc} = m.arc;
const archiveRegard = ({arc, arcMaximum, arcRefusal, ...regard}) => ({
  ...regard,
  arc: arc.map(({station, signedUp, magnitude, ...row}, i) => ({station: archiveArc.stations[i], ...row}))
});
const witnessFile=new URL("motor-witness.json",import.meta.url);
const asArchived = ({angles,c,n,u,v,corners,breadth,wedges,arc,ray,pivot,caps,projections}) =>
  ({angles,c,n,u,v,corners,breadth,wedges,arc,ray,pivot,caps,projections});
const exported=JSON.stringify({composition:{...m,arc:archiveArc},neutral:asArchived(archiveRegard(neutral.regard)),
  swept:asArchived(archiveRegard(yawed.regard)),sourceRevision:revision,
  sharedReadbacks:[witness.direction,reciprocal.direction]},null,1)+"\n";
const pval=n=>n.toFixed(2);
const svgPath=(pts,map)=>pts.map(p=>map(p).map(pval).join(",")).join(" ");
const trace=(pts,map,stroke,closed=false)=>`<${closed?"polygon":"polyline"} points="${svgPath(pts,map)}" stroke="${stroke}"/>`;
const front=([x,y])=>[52+x*62,575-y*61];
const side=([,y,z])=>[1050+z*65,575-y*61];
const plan=([x,,z])=>[1050+(x-4)*55,675-z*43];
const body=m.points.slice(0,-1);
const plate=`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1270 1020" role="img" aria-labelledby="t">
<title id="t">Signed Motor, carried Square FOR Regarding and the finite Pocketing</title>
<rect width="1270" height="1020" fill="#142027"/>
<g font-family="system-ui" fill="#f1e4cf"><text x="34" y="52" font-size="26">The conjoint Motor · one signed source</text>
<text x="34" y="90" font-size="15">World elevation from front · +X right, +Y up</text>
<text x="680" y="90" font-size="15">World section · +Z right, +Y up</text>
<text x="680" y="605" font-size="15">World plan · +X right, +Z up</text>
<text x="34" y="733" font-size="16">Blue · carried Square and sampled WEDGING</text>
<text x="34" y="773" font-size="16">Gold · Groundward, Seat and Eye → monitor</text>
<text x="34" y="813" font-size="16">Green · Pocketing, lower monitor to Cage and Table</text>
<text x="34" y="853" font-size="16">Violet · retained and particular arcs · no appointed deformation law</text>
<text x="34" y="935" font-size="15">PRETEND engineering construction · relieved stock, loaded joins YELLOW</text></g>
<g fill="none" stroke-width="2.1">
${[front,side,plan].map(map=>[
  trace(body,map,"#e1ab60"),trace(neutral.regard.corners,map,"#60b1de",true),
  ...yawed.regard.breadth.map(p=>trace(p,map,"#54879d",true)),trace(m.arc.points,map,"#bc8ce9"),
  trace(m.arc.trial,map,"#ead2ff"), trace(m.tube.course.map(s=>s.point),map,"#9bdca4")
].join("\n")).join("\n")}
</g></svg>\n`;
const plateFile=new URL("motor.svg",import.meta.url);
if(process.argv.includes("--export")) {
  writeFileSync(witnessFile,exported);
  writeFileSync(plateFile,plate);
}
assert.equal(readFileSync(witnessFile,"utf8"),exported);
assert.equal(readFileSync(plateFile,"utf8"),plate);
console.log("Standing invariants, immutable reciprocal Motor, carried Square and held appointments passed.");
console.log("Bounded Tube attempts, negative stock and full-size controls, reversible carrier and twist witness passed.");
console.log(`${standing.length} base inventory paths, ${historic.length} historical variants and ${toys.length} Toy Box addresses verified.`);
