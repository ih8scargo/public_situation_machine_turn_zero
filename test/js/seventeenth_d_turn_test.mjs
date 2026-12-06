import assert from "node:assert/strict";
import {test} from "node:test";
import {createHash} from "node:crypto";
import {readFileSync} from "node:fs";
import {architecture,authority,events,frozenLedger,frozenMoment,specimens} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-d-turn.mjs";
import {composeRibbon,dist,sevenAt} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-d-material.mjs";
import {foldedHere} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-d-lip.mjs";
import {registeredTable} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-d-architecture.mjs";

const close=(a,b,tolerance=1e-8)=>assert.ok(Math.abs(a-b)<tolerance,a+" versus "+b);

test("17D-03–09 · all poses retain the exact references and each specimen keeps its own developed interval",()=>{
  const rest=frozenMoment();
  assert.deepEqual(rest.foregoing.worldZero,[3,0,-2]);
  assert.deepEqual(rest.foregoing.groundward,[3,0,-3]);
  assert.deepEqual(rest.foregoing.tableDatum,[6,3,-2]);
  assert.equal(rest.foregoing.perpendicular.angleDegrees,90);
  assert.deepEqual(rest.foregoing.pointDisplacement,[0,0,1]);
  const specs=Object.keys(specimens);
  for (const event of events) {
    for (const id of specs) {
      const pose=frozenMoment(event.id,id);
      const ribbon=pose.ribbon;
      assert.deepEqual(pose.foregoing,rest.foregoing);
      assert.equal(ribbon.developed,specimens[id].length);
      assert.equal(ribbon.half.length,2*ribbon.developed);
      close(ribbon.profile.width,.12);
      close(ribbon.profile.thickness,.02);
      assert.ok(ribbon.headTail<=ribbon.developed+1e-9);
      close(ribbon.datumResidual,0);
      close(ribbon.deformationResidual,0);
      close(ribbon.projectionResidual,0);
      assert.equal(ribbon.half.at(-1).corresponding,id==="foot"?null:ribbon.half.length-1);
      assert.equal(ribbon.authority,"bounded PRETEND developed-station comparator");
    }
  }
  const three=specs.map(id=>frozenMoment("standing",id).ribbon);
  assert.deepEqual(three.map(x=>x.held),["Head","Tail","Intermediate Bearing"]);
  assert.deepEqual(three.map(x=>x.bending.length),[2,1,1]);
  three.flatMap(x=>x.bending).forEach(bend=>{
    close(dist(bend.center,bend.start),bend.radius);
    close(dist(bend.center,bend.toward),bend.radius);
    assert.ok(bend.halves.length);
  });
  assert.throws(()=>composeRibbon("invented",{phase:[0,0]}),/registered specimen/);
});

test("17D-10–15 · immediately before and at RE-STEP differ in B authority while the comparison holds",()=>{
  const ledger=frozenLedger();
  assert.deepEqual(ledger.immediate,{predecessor:"before",consequence:"at-step",
    specimenResidual:0,sevenResidual:0,viewBChanged:true,retainedPlacementResidual:0});
  const before=frozenMoment("before");
  const after=frozenMoment("at-step");
  assert.equal(before.authority.lockings.incoming,true);
  assert.equal(after.authority.lockings.incoming,false);
  assert.equal(before.authority.lockings.outgoing,after.authority.lockings.outgoing);
  assert.equal(before.authority.holdingOperative,true);
  assert.equal(after.authority.holdingOperative,false);
  assert.ok(after.status.includes("PRETEND"));
  for (const pose of ledger.poses) {
    assert.equal(pose.viewA.source,pose.viewB.source);
    assert.equal(pose.material.source,authority.material.source);
    assert.equal(pose.authority.doesAdvance,false);
    assert.equal(pose.return.ancestry.undo,false);
    assert.equal(pose.authority.receipt,null);
  }
  assert.equal(ledger.poses.filter(pose=>pose.authority.authoritativeWrite).length,1);
  assert.equal(frozenMoment("standing").readbacks.b.placement[0],authority.afterStep.placement);
  assert.deepEqual(sevenAt(0).corners,sevenAt(.5).rest);
  assert.deepEqual(sevenAt(1).corners,sevenAt(.5).toward);
  close(sevenAt(.5).chordEdges[0],Math.sqrt(8));
  close(sevenAt(.5).rigidEdges[0],4);
  assert.ok(sevenAt(.5).held.length);
  assert.throws(()=>sevenAt(-1),/bounded SEVEN/);
});

test("17D-16–21 · body, Bellows sections and Stage Apron preserve the source offices",()=>{
  const hash=createHash("sha256").update(readFileSync(architecture.bodySource.path)).digest("hex");
  assert.equal(hash,architecture.bodySource.sha256);
  for (const body of architecture.anatomy) {
    assert.deepEqual(body.sacral,architecture.ante.pittoning);
    close(body.hipSpacing,.35);
    close(body.turningProxy,1.5);
    assert.equal(body.segments.length,15);
  }
  const xt=architecture.anatomy.find(p=>p.id==="scissor-xt");
  const yt=architecture.anatomy.find(p=>p.id==="scissor-yt");
  assert.deepEqual(xt.kneePaths,yt.kneePaths);
  assert.notEqual(xt.footRoles.operativeFoot,yt.footRoles.operativeFoot);
  assert.deepEqual(xt.lean.physicalRoll,yt.lean.physicalRoll);
  assert.deepEqual(architecture.slices.frames.map(f=>f.angle),[0,12,24,36]);
  for (const section of architecture.slices.frames) {
    assert.equal(section.actualTime,null);
    assert.equal(section.authoredPlaneIntersections.length,0);
    close(section.netting.planeInverseResidual,0);
    close(section.inverseResidual,0);
  }
  assert.equal(architecture.slices.frames.filter(f=>f.occlusions.length).length,3);
  assert.equal(architecture.apron.turn,45);
  assert.notDeepEqual(architecture.apron.seam,architecture.apron.nativeBar[0]);
  assert.equal(architecture.apron.understage.mountedThreshold,null);
});

test("17D particular addendum · folding is a second reading of HERE and has an exact numerical inverse",()=>{
  const rest=foldedHere(architecture,registeredTable,0);
  const done=foldedHere(architecture,registeredTable,1);
  assert.deepEqual(rest.reliable,done.reliable);
  assert.equal(done.reliable.id,done.folding.id);
  done.folding.lengths.forEach(length=>close(length,4));
  close(done.folding.angle,59.13319054886292);
  close(done.folding.finiteHingeMiss,.7330523886126938);
  close(done.folding.nativeCenterMiss,done.folding.finiteHingeMiss);
  close(done.folding.inverseResidual,0);
  close(done.arc.inverseResidual,0);
  assert.notEqual(done.folding.freeEdgeSweepRadius,done.arc.radius);
  assert.equal(done.arc.tableCrossings.length,1);
  assert.equal(done.arc.tableCrossings[0].withinFiniteAnnulus,true);
  close(done.arc.tableCrossings[0].radius,1.1948895409015734);
  close(done.cob.relative[0],.90);
  close(done.cob.relative[1],.01);
  assert.deepEqual(done.cob.imageFrom,[6,4.02,-2]);
  assert.equal(done.passage.signedUPBearing,45);
  assert.equal(done.folding.hingeInstalled,null);
  assert.equal(done.passage.formTransition,null);
  assert.equal(done.passage.mountedPassage,null);
  assert.throws(()=>foldedHere(architecture,registeredTable,1.01),/elected HERE/);
});
