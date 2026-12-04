import assert from "node:assert/strict";
import {test} from "node:test";
import {
  assertCages,assertComparison,boundaries,cages,carriedArchitecture,compareRail,defaultElection,
  doorComparison,needleSuccession,railElection,workshop,
} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-e-rail.mjs";
import {dist,dot} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-d-material.mjs";

const close=(a,b)=>assert.ok(Math.abs(a-b)<1e-10,a+" differs from "+b);
const at=(fields={})=>compareRail({...defaultElection,...fields});
const mutate=(scene,change)=>{const substitution=structuredClone(scene);change(substitution);return substitution;};

test("ten originating cages and eleven fixed boundaries retain both faces",()=>{
  assert.deepEqual(boundaries,[0,1,2,3,4,5,6,7,8,9,10]);
  assert.equal(workshop.world.tableAtTuple,2.5);
  assert.deepEqual(workshop.world.table,[6,3,-2]);
  assert.equal(workshop.cards.length,cages.length);
  for(const [index,{id,front,back}] of at().material.ribbons.entries()){
    assert.equal(id,cages[index].id);
    assert.notDeepEqual(front,back);
  }
  assert.throws(()=>assertCages(cages.map((c,i)=>i===2?{...c,span:1.2}:c)),/equal originating cages/);
  assert.throws(()=>assertCages(cages.slice(1)),/ten identities/);
});

test("finite probe stations retain width, thickness, developed length and aligned joints in both folds",()=>{
  for(const fold of ["here","toward"]) for(const [scale,developed] of [["six",6],["four",4],["foot",1.5]]){
    const scene=at({scale,fold,opened:false,card:9,gathered:9,sheet:15});
    close(scene.material.ribbons.reduce((s,r)=>s+r.developed,0),developed);
    close(scene.material.stockGap,0);
    for(const {width,thickness,developed:d,points} of scene.material.ribbons){
      close(d,developed/10);
      close(width,.12);
      close(thickness,.02);
      for(const {corners} of points){
        close(dist(corners[0],corners[1]),width);
        close(dist(corners[1],corners[2]),thickness);
      }
    }
    assertComparison(scene);
    assert.throws(()=>assertComparison(mutate(scene,s=>s.material.ribbons[0].developed+=.1)),/Finite ribbon/);
    assert.throws(()=>assertComparison(mutate(scene,s=>s.material.ribbons[1].id="rail-line/0")),/originating number/);
  }
});

test("ordered Gathering inherits every preceding identity during Return and UN-FOLDING",()=>{
  const first=railElection({...defaultElection,card:4,moment:"at-step"},"gather");
  const later=railElection({...first,card:7},"gather");
  const composition=compareRail(later);
  const opening=railElection(later,"unfold");
  assert.equal(composition.material.prefix.length,8);
  assert.deepEqual(compareRail(opening).material.prefix,composition.material.prefix);
  assert.deepEqual(compareRail(railElection(opening,"refold")),composition);
  assert.equal(railElection(later,"return").card,0);
  assert.equal(railElection(later,"return").moment,"at-step");
  assert.equal(railElection(later,"return").gathered,7);
  assert.deepEqual(railElection({...later,card:1},"gather"),{...later,card:1});
  assert.throws(()=>railElection(defaultElection,"refold"),/Gather an ordered/);
  assert.throws(()=>assertComparison(mutate(composition,s=>s.material.prefix.shift())),/Gathering prefix/);
  assert.throws(()=>assertComparison(mutate(composition,s=>s.authority.recorded.revision=1)),/no authoritative write/);
});

test("carried ZERO, HIP and ONE ON ONE retain separate signed origins",()=>{
  const before=carriedArchitecture(0);
  const after=carriedArchitecture(15);
  assert.deepEqual(before.worldZero,[3,0,-2]);
  assert.deepEqual(before.moved.zero,[3,1,-2]);
  assert.deepEqual(after.worldZero,before.worldZero);
  assert.notDeepEqual(after.moved.zero,before.moved.zero);
  assert.notDeepEqual(after.hip,after.pivotOne);
  assert.deepEqual(after.pivotOne,before.pivotOne);
  close(after.seatedRise,1);
  close(after.offsetResidual,0);
  close(after.inverseResidual,0);
  close(after.hipSpacing,.35);
  close(after.hipProxy,1.5);
  close(dist(after.moved.cup,after.moved.cloth),0);
  assert.throws(()=>assertComparison(mutate(at({sheet:15}),s=>s.turned.moved.zero=s.turned.worldZero)),/separate references/);
});

test("lateral bearing can align the same resource and compare a Bridge with no authority",()=>{
  const natural=doorComparison(0,false);
  assert.equal(natural.bridge,null);
  for(let i=0;i<4;i++){
    const result=doorComparison(i,true);
    assert.equal(result.source.id,natural.source.id);
    close(dist(result.aligned,natural.aligned),0);
    close(result.panClearance,.19);
    assert.ok(result.planObstruction>.44&&result.planObstruction<.46);
    assert.equal(result.bridge.physicalPassage,null);
    assert.equal(result.receipt,null);
    assert.equal(result.availablePassage,false);
  }
  assert.equal(workshop.discrepancies.pan.margin,-.15);
  assert.equal(workshop.discrepancies.pan.station,24);
  assert.throws(()=>assertComparison(mutate(at({bridge:true}),s=>s.authority.receipt="qualified")),/no authoritative write or receipt/);
});

test("Needle retains its Purchase and refuses a reversed reappointmenting succession",()=>{
  const continuing=needleSuccession("refashion");
  const turning=needleSuccession("new-pocketing");
  assert.deepEqual(continuing.stages,[]);
  assert.deepEqual(continuing.inherited,continuing.bearing);
  assert.deepEqual(turning.inherited,continuing.bearing);
  assert.deepEqual(turning.stages.map(s=>s.office),["YT","XT TOWARD YT"]);
  assert.notDeepEqual(turning.bearing,continuing.bearing);
  assert.throws(()=>needleSuccession("new-pocketing",{order:["XT TOWARD YT","YT"]}),/YT TURNS FIRST/);
  assert.throws(()=>railElection(defaultElection,"needle","reset"),/registered ribbon investigation/);
});

test("repeat, Table inverse and all supported surfaces use one elected scene",()=>{
  const election={card:4,perch:9,sheet:15,moment:"pair",opened:false,gathered:4,face:"back"};
  const scene=at(election);
  assert.deepEqual(scene,at(election));
  close(scene.out.roundTrip,0);
  close(dot(scene.planes[0].normal,scene.planes[1].normal),0);
  close(dot(scene.planes[0].normal,scene.planes[2].normal),1);
  assert.equal(scene.out.purchase.angle,35);
  assert.equal(scene.out.originTuple,"PRETEND Tuple TWO");
  assert.equal(scene.out.presentTuple,9);
  assert.notDeepEqual(scene.out.here.seven,at({...election,sheet:0}).out.here.seven);
  assert.notDeepEqual(scene.out.here.bow,at({...election,sheet:0}).out.here.bow);
  assert.throws(()=>assertComparison(mutate(scene,s=>s.out.purchase.angle=15)),/originating Needle Purchase/);
  assert.throws(()=>assertComparison(mutate(scene,s=>s.out.reciprocal.selected[0][0][0]+=.1)),/shared signed source/);
  assert.throws(()=>assertComparison(mutate(scene,s=>s.authority.canWrite=true)),/no authoritative write/);
});

test("D recorded FT atomic boundary is preserved independently of the finite E comparison",()=>{
  const before=at({moment:"before",card:8,gathered:8,opened:false});
  const after=at({moment:"at-step",card:8,gathered:8,opened:false});
  assert.deepEqual(before.out.here,after.out.here);
  assert.deepEqual(before.bow,after.bow);
  assert.equal(before.authority.recorded.hasQualifiedB,false);
  assert.equal(after.authority.recorded.hasQualifiedB,true);
  assert.equal(before.authority.recorded.revision,1);
  assert.equal(after.authority.recorded.revision,2);
  assert.equal(before.authority.recorded.groundingRevision,7);
  assert.equal(after.authority.recorded.groundingRevision,8);
  assert.deepEqual(before.authority.recorded.lockings,{incoming:true,outgoing:false});
  assert.deepEqual(after.authority.recorded.lockings,{incoming:false,outgoing:false});
  for(const moment of workshop.frozen)
    assert.deepEqual(at({moment:moment.id}).material.ribbons.map(r=>r.id),cages.map(c=>c.id));
  assert.equal(workshop.slices.finiteIntersections,0);
  assert.equal(workshop.slices.centerRaysOccluded,3);
});
