import assert from "node:assert/strict";
import {test} from "node:test";
import registrations from "../../docs/architecture/constitutional-operationings/seventeenth-f-registrationings.json" with {type:"json"};
import {checkRegistration} from "../../docs/architecture/constitutional-invariants/seventeenth-f-registration.mjs";
import {fWitness,needleControls,finiteBridge,observation,gauge} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-f-geometry.mjs";
import {resolutionBoundary} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-f-boundary.mjs";
import {dist} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-d-material.mjs";
import {cages,boundaries,compareRail,defaultElection,railElection,assertComparison} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-e-rail.mjs";

const f=fWitness();
const close=(a,b,d=1e-9)=>assert.ok(Math.abs(a-b)<d,a+" differs from "+b);
const alter=(data,edit)=>{const x=structuredClone(data);edit(x);return x;};
const choose=params=>compareRail({...defaultElection,...params});
const source=which=>registrations.find(record=>record.id===which);

test("four registrations keep appointed laws, approvals and independent physical limits",()=>{
  assert.deepEqual(checkRegistration(registrations),registrations);
  assert.equal(source("bounded-origin-enforcement").humanApproval.standing,"accepted-in-scope");
  assert.equal(source("ribbon-atlas-usefulness").humanApproval.standing,"recognized-in-use");
  assert.equal(source("here-hinge").humanApproval.standing,"awaiting-particular-approval");
  assert.throws(()=>checkRegistration(alter(registrations,rows=>rows[4].appointment.standing="YELLOW")),/cannot demote/);
  assert.throws(()=>checkRegistration(alter(registrations,rows=>rows[5].humanApproval=rows[0].humanApproval)),/invented Human approval/);
  assert.throws(()=>checkRegistration(alter(registrations,rows=>rows[6].physical.receipt="pretend clears")),/no physical receipt/);
});

function verifyCatchUp(material) {
  assert.equal(material.identity.anchoredTurningIndex,null,"Refuse an invented anchored turning identity.");
  assert.equal(material.identity.posedCardOrdinal,null,"An Atlas ordinal cannot stand for the issuing address.");
  assert.equal(material.receiving.additionalReceipt,null,"Refuse an invented material receipt.");
  assert.equal(material.rate,null);
  assert.ok(material.stages.every(s=>s.actualTime===null&&!s.qualifies&&s.receipt===null));
}

test("anchored source custody, independent cages and particular reservation through finite catch-up",()=>{
  assert.equal(cages.length,10);
  assert.equal(boundaries.length,11);
  assert.ok(cages.every(c=>c.span===1));
  const c=f.catchUp;
  verifyCatchUp(c);
  assert.equal(c.identity.turn,f.frozen.record.turn);
  assert.deepEqual(c.identity.head,f.frozen.record.head);
  assert.deepEqual(c.identity.tail,f.frozen.record.tail);
  assert.equal(c.letters.length,25);
  assert.equal(c.letters.map(l=>l.letter).join(""),"THEPUBLICSITUATIONMACHINE");
  assert.deepEqual(c.sourceGroups,[3,6,9,7]);
  assert.deepEqual(c.sourceReturn,[18,19]);
  assert.ok(c.letters.every(row=>row.leadingToe.office!==row.trailingToe.office&&row.id));
  assert.deepEqual(c.stages.map(p=>p.reserved),[null,1,1,1,1,1]);
  assert.deepEqual(c.stages.map(p=>p.developed),[0,0,.38287657001954345,.38287657001954345,.7828765700195435,1]);
  assert.ok(c.stages[4].difference>0 && c.stages[5].difference===0);
  assert.throws(()=>verifyCatchUp(alter(c,s=>s.identity.anchoredTurningIndex=4)),/invented anchored/);
  assert.throws(()=>verifyCatchUp(alter(c,s=>s.receiving.additionalReceipt="registered")),/invented material receipt/);
});

test("Resolutioning keeps SIX and source identity while applying finite Projectioning at the elected boundary",()=>{
  const state={moment:"pair",card:4,sheet:15,opened:false,gathered:4,face:"back"};
  const r=resolutionBoundary(choose(state));
  assert.deepEqual(r,resolutionBoundary(choose(state)));
  assert.deepEqual(r.reliable,r.mounted??f.frozen.boundary.readbacks[0].reliable);
  assert.equal(r.boundary.pose,"pair");
  assert.equal(r.cage,"rail-line/4");
  assert.equal(r.bearing.source.angle,35);
  assert.equal(r.boundary.mountedParameter,null);
  assert.ok(Math.abs(r.chart.handedness)>1-1e-9);
  for(const s of r.material.sections.flat()){
    close(s.returned[0],s.offset[0]);
    close(s.returned[1],s.offset[1]);
    close(s.tangency,0);
  }
  close(r.seven.side[0],Math.sqrt(8));
  close(r.seven.rigidSide[0],4);
  close(r.seven.chordShortfall,1.171572875);
  close(f.frozen.boundary.commutes,0);
  close(r.seven.inverse,0);
  assert.throws(()=>assertComparison(alter(choose(state),s=>s.out.reciprocal.selected[0][0][0]+=1)),/shared signed source/);
});

function retainedNeedle(record) {
  assert.equal(record.continuing.mountedPurchase,null,"Invented mounted Needle Purchase.");
  assert.equal(record.succession.afterPurchase.mounted,null,"Invented mounted Needle Purchase.");
  assert.equal(record.succession.receipt,null);
}
test("Cup-to-Needle controls preserve exact source and refuse a changed reference",()=>{
  const {baseline,common,carried,continuing,succession}=f.needle;
  close(common.cupToNeedle.distance,baseline.cupToNeedle.distance);
  close(baseline.cupToNeedle.distance,2.408671833,1e-8);
  close(carried.cupToNeedle.distance,2.348444076,1e-8);
  close(carried.delta,-.060227757,1e-8);
  assert.deepEqual(carried.shaft,baseline.shaft);
  assert.deepEqual(continuing.shaft,baseline.shaft);
  assert.deepEqual(continuing.steps,[]);
  assert.notEqual(succession.toward.id,succession.from.id);
  assert.deepEqual(succession.steps.map(x=>x.office),["YT","XT TOWARD YT"]);
  close(succession.addressBearingChange,0);
  assert.notEqual(succession.delta,carried.delta);
  assert.notDeepEqual(succession.steps.at(-1).shaft,baseline.shaft);
  assert.ok(succession.steps.at(-1).collarToNeedle.finite.every(Number.isFinite));
  close(dist(succession.return.cup,baseline.cup),0);
  close(dist(succession.return.shaft[1],baseline.shaft[1]),0);
  assert.throws(()=>needleControls(["XT TOWARD YT","YT"]),/YT TURNS FIRST/);
  retainedNeedle(f.needle);
  assert.throws(()=>retainedNeedle(alter(f.needle,s=>s.continuing.mountedPurchase=35)),/Invented mounted/);
  assert.notEqual(succession.steps.at(-1).cupToNeedle.distance,2.348444076);
});

test("carried ZERO, HIP, Pan and square axle use separate witnesses and native physical refusal",()=>{
  const s=f.seat;
  assert.deepEqual(s.worldZero,[3,0,-2]);
  assert.deepEqual(s.groundward,[3,0,-3]);
  assert.deepEqual(s.before.zero,[3,1,-2]);
  close(s.afterward.zero[0],3.282112759);
  close(s.afterward.zero[1],1);
  close(s.hipSpacing,.35);
  close(s.hipProxy,1.5);
  assert.notDeepEqual(s.sacral,s.independentOneOnOne.point);
  close(s.support.shimExtent,.1);
  assert.equal(s.support.nativePan.station,24);
  assert.equal(s.support.nativePan.margin,-.15);
});

test("side Door tests whole finite profile and keeps Bridge before passage and resource identity",()=>{
  const b=f.bridge;
  close(b.bridgeFirst.ancestorLength,3.367541742);
  assert.equal(b.bridgeFirst.ancestorPan.length,0);
  assert.ok(b.supports.clear);
  assert.ok(b.door.clearance.every(value=>value>0));
  assert.deepEqual(b.tuple.cross.number,2);
  assert.equal(b.tuple.seam.number,3);
  assert.equal(b.tuple.table.number,2.5);
  close(b.receiver.difference,.1);
  assert.equal(b.receiver.constitutionalOffice,null);
  assert.equal(b.bridgeFirst.qualifiedPassage,false);
  for(const i of [0,1,2,3]){
    const candidate=finiteBridge(i);
    assert.deepEqual(candidate.mixing.file,b.mixing.file);
    close(dist(candidate.door.aligned,b.door.aligned),0);
  }
  assert.equal(f.boundsControl.bridgeFirst.ancestorPan.length,0);
  assert.equal(f.boundsControl.supports.clear,false);
  assert.equal(f.boundsControl.receipt,null);
});

test("HERE hinge, receiving tangent and adjoining finite WEDGING keep original tests and exact inverse",()=>{
  const s=f.seam;
  close(s.hinge.extent,4);
  close(s.hinge.oldMiss,.733052389);
  close(s.hinge.returnResidual,0);
  close(s.receiver.comparisonOffset[0],.9);
  close(s.receiver.comparisonOffset[1],.01);
  assert.deepEqual(s.receiver.tangents[1],[0,1,0]);
  assert.ok(s.receiver.marginAboveTable>0);
  assert.equal(s.receiver.physicalContact,null);
  assert.deepEqual(s.wedging.ids,["rail-line/3","rail-line/4"]);
  close(s.wedging.edgeResidual,0);
  assert.equal(s.wedging.faces.length,4);
  assert.notDeepEqual(s.wedging.faces[0],s.wedging.faces[1]);
  const frozen={...defaultElection,gathered:4,opened:false,moment:"at-step"};
  const back=railElection(railElection(frozen,"unfold"),"refold");
  assert.deepEqual(back,frozen);
  assert.deepEqual(choose(back).authority,choose(frozen).authority);
});

test("keeps the exact atomic event and signed Wall, Bow and Gauge",()=>{
  const {record,wall,bow}=f.frozen;
  assert.deepEqual(record.delta,[0,1,1]);
  assert.equal(record.before.revision,1);
  assert.equal(record.at.revision,2);
  assert.equal(record.before.groundingRevision,7);
  assert.equal(record.at.groundingRevision,8);
  assert.deepEqual(record.at.lockings,{incoming:false,outgoing:false});
  assert.equal(record.at.rezippered,true);
  assert.equal(record.writes,false);
  assert.equal(wall.bearing,"XT TOWARD YT TOWARD YT TOWARD YT");
  assert.deepEqual(wall.term,record.term);
  assert.deepEqual(bow.before,bow.at);
  close(bow.sample,.796997128);
  close(bow.endChord,.749666593);
  assert.equal(bow.loaded,null);
  assert.notEqual(bow.subsequent.developed,bow.before.developed);
  assert.equal(gauge().title,"THIS ONE OSCILLATIONING AIRINESS GAUGE");
  assert.deepEqual(gauge().variances,[-.5,0,.5]);
  assert.equal(gauge().thresholds,null);
});

test("Bellows native obstructions survive a constrained separate optical and material comparison",()=>{
  for(const [index,angle] of [0,12,24,36].entries()){
    const s=observation(index);
    assert.equal(s.source.angle,angle);
    assert.equal(s.inherited.authoredMisses,0);
    assert.equal(s.inherited.centerRaysOccluded,3);
    assert.equal(s.aperture.rayFits,true);
    assert.equal(s.aperture.physicalLeftInPlace,true);
    assert.equal(Boolean(s.inherited.nativeHit),index!==0);
    assert.notDeepEqual(s.regarding.line,s.light.line);
    assert.equal(s.light.independent,true);
    assert.equal(s.aperture.cutAuthorization,null);
    assert.equal(s.recording,null);
    close(s.comparator.incidence,0);
    close(s.comparator.inverse,0);
  }
});
