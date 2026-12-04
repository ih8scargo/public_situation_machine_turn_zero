import {test} from "node:test";
import assert from "node:assert/strict";
import ninth from "../../docs/architecture/constitutional-invariants/ninth-geometry-witness.json" with {type:"json"};
import origin from "../../docs/architecture/constitutional-invariants/expectations.json" with {type:"json"};
import atlas from "../../docs/architecture/inspectioning/machine-atlas/third/measurements.json" with {type:"json"};
import {composeSeventeenthCPassage as compose}
  from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-c-passage.mjs";

const close = (got,want) => assert.ok(Math.abs(got-want)<1e-9, `${got} differs from ${want}`);
const point = (got,want) => got.forEach((value,i)=>close(value,want[i]));
const room = "rooming:pretend/01";
const turn = room+"/TURN/pocket/2";
const firstHead = atlas.reinspection.roomings[0].first;
const authoredAxis = atlas.reinspection.roomings[0].u;
const {cross} = ninth.measures;
const anchor = {id:"pittoning:test-lane",file:{id:"garden-notes"}};
const address = (id,[u,v]) => ({
  id:"here-here:"+id,pittoning:anchor.id,file:anchor.file,segmentation:room+"/pocketing/01/HERE-HERE",
  hereHere:cross.id,sourceRevision:cross.revision,address:[u,v],
  anchor:[cross.center[0]+u,cross.center[1]+v,cross.center[2]],receipt:null,
});
const first = address("first",[.18,-.10]);
const second = {...address("second",[-.24,.16]),predecessor:first.id};
const grounding = {pittoning:anchor,particularReference:second,earlierReferences:[first],
  lockings:{incoming:false,outgoing:false}};

function qualifiedRecords(reference=first) {
  const term = room+"/pocketing/01/term/1";
  const source = term+"/authored-string";
  const material = "room-string/1";
  const text = "UP OVER";
  const revision = 1;
  const chord = Math.hypot(.045*text.length,.14);
  const radius = chord/Math.SQRT2;
  const developed = radius*Math.PI/2;
  const basis = ninth.road;
  const road = {...basis,id:turn+"/diagonal-B",geometry:basis.id,turn};
  const path = Array.from({length:9},(_,i)=>{
    const beta = Math.PI/4*(1-i/4);
    const along = radius*(Math.sin(Math.PI/4)-Math.sin(beta));
    const rise = radius*(Math.cos(beta)-Math.cos(Math.PI/4));
    return firstHead.map((value,axis)=>value+along*authoredAxis[axis]+(axis===1 ? rise : 0));
  });
  const tail = path.at(-1);
  const toe = {id:term+"/character/7/trailing-toe",source:tail,road:basis.from.map((n,i)=>n+developed*basis.axis[i])};
  const draft = {term,turn,material,source,text,revision,room,pocket:room+"/pocketing/01",road,
    wedging:{choice:"particular",purchase:reference,bearing:"XT TOWARD YT FROM HERE OVER ACROSS"},
    placement:{head:firstHead,tail,path,projected:chord,developed},
    pointer:{head:firstHead,tail},zeroeth:{id:origin.squares.zeroeth,from:origin.squares.comparisonHere,
      toward:origin.squares.comparisonNext,direction:[0,Math.SQRT1_2,Math.SQRT1_2]},
    accounts:{stringing:{head:firstHead,terminalTail:tail,originatingLine:source},
      chaining:{reservations:[{trailingToe:toe}]}},receipt:null};
  const pin = {id:"tuple:re-step-wall",line:"XT TOWARD YT TOWARD YT TOWARD YT",term,turn,material,revision,
    materialSource:source,tail,tailAddress:toe.id,tailRoad:toe.road,turnAddress:term+"/TURN"};
  const custody = {state:"held within Mixing Region",term,material,source,reference,pin,origin:anchor,receipt:null};
  const [x,y,z] = reference.anchor;
  const out = [x,y+1,z+1], up = [x,y+1,z];
  const placement = [6.75+.25*reference.address[0],3.02,-2-.25*reference.address[1]];
  const consequence = {...custody,state:"furnished to reciprocal B",
    consequent:{from:reference.anchor,through:up,toward:out,return:[out,up,reference.anchor],term,turn,material,
      delta:[0,1,1],occupied:false,receipt:null}};
  const standing = {...draft,rezippered:true,seventeenth:consequence,
    passage:{term,origination:source,draftRevision:revision,occupiedReceipt:null,
      backPlane:{source:reference.anchor,origin:placement}},
    contraption:{valveClosure:{term,source,incomingAfter:false,outgoing:false,receipt:null}}};
  return {draft,custody,standing};
}

test("17C-13 and 17C-19 · each finite Placementing keeps relative lower-left and exact chart return",()=>{
  const p = compose({grounding,reference:first});
  const q = compose({grounding,reference:second});
  assert.deepEqual(p.pocketings.map(({reference})=>reference.id),[first.id,second.id]);
  assert.deepEqual(p.pocketings.map(({reference})=>reference.pittoning),[anchor.id,anchor.id]);
  assert.deepEqual(p.head.flat.relativeHead,[0,0]);
  assert.deepEqual(q.head.flat.relativeHead,[0,0]);
  assert.equal(p.head.flat.head,p.head.flat.corners[0]);
  point(p.head.flat.head,[3.15,2.27,-1]);
  point(q.head.flat.head,[2.73,2.53,-1]);
  close(p.head.inverseResidual,0);
  close(q.head.inverseResidual,0);
  point(p.head.nativeHead,firstHead);
  assert.equal(p.head.nativeCorrespondence,null);
  assert.deepEqual(compose({grounding:{...grounding,pittoning:{id:"unrelated"}}}).pocketings,[]);
  const substituted = {...first,hereHere:"unrelated-cross"};
  assert.notEqual(compose({grounding,reference:substituted}).head.flat.id,first.id);
});

test("17C-20 and 17C-21 · ZEROETH and the projected lower-left independently constrain the forward Needle inquiry",()=>{
  const {head,needle} = compose();
  point(head.zeroeth.direction,[0,Math.SQRT1_2,Math.SQRT1_2]);
  close(head.roadAngleZeroeth,133.29093301732846);
  assert.ok(head.projectedAngleZeroeth>60 && head.projectedAngleZeroeth<65);
  assert.equal(needle.collarWithinVerticalInterval,true);
  point(needle.planFromCollar,[.14354143466934843,0,.07177071733467466]);
  close(needle.planOffset,.16048420275425426);
  close(needle.rearFiniteDistance,2.4086718331894033);
  close(needle.rearAxisDistance,2.3945980873624704);
  point(needle.signedRearDifference,[.70,.26,-2.29]);
  point(needle.depthParticulars,[.60,2.09,-.40]);
  close(needle.summedDepth,2.29);
  point(needle.reciprocal.fromForward,[0,1,0]);
  point(needle.reciprocal.fromReciprocal,[0,1,0]);
  assert.equal(needle.earlierInclined.angle,-90);
  assert.deepEqual(needle.earlierInclined.eighths,[.125,.125]);
  point(needle.earlierInclined.hit,[2.3,1.775,-1]);
  point(needle.earlierInclined.reportedTwoMiss,[.7,.625,0]);
  close(needle.verticalPlaneDistance,.40);
  assert.equal(needle.completeInverse,null);
  assert.equal(needle.mounted,false);
});

test("17C-06 through 17C-08 · controlled reading retains prospect, consequence and independent closure",()=>{
  const {draft,custody,standing} = qualifiedRecords();
  const before = compose({grounding,materialState:{draft,seventeenthHolding:custody}});
  const after = compose({grounding,materialState:{standing},reference:first});
  assert.notEqual(before.placement.selected,grounding.particularReference.id);
  assert.deepEqual(before.placement.prospective,after.placement.consequent);
  assert.deepEqual(before.placement.table.prospective,after.placement.table.consequent);
  assert.equal(before.placement.matched,false);
  assert.equal(after.placement.matched,true);
  assert.equal(after.placement.table.matched,true);
  assert.equal(after.placement.physicallyAlongside,null);
  assert.equal(after.material.turnAddress,standing.seventeenth.pin.turnAddress);
  assert.deepEqual(after.material,before.material);
  assert.equal(before.holding.availableForMaterial,true);
  assert.equal(after.holding.availableForMaterial,false);
  assert.equal(after.holding.originalBearing.pocketing,first.id);
  assert.equal(after.holding.lockings.incoming.closedForTerm,true);
  assert.equal(after.holding.lockings.outgoing.separate,true);
  assert.equal(after.holding.lockings.outgoing.open,false);
  assert.equal(after.placement.receipt,null);
  const otherTurn = {...custody,pin:{...custody.pin,turnAddress:"different-turn"}};
  assert.equal(compose({grounding,materialState:{draft,seventeenthHolding:otherTurn}}).holding.availableForMaterial,false);
  const relocatedB = {...standing,passage:{...standing.passage,backPlane:{
    ...standing.passage.backPlane,origin:[4,3,0],
  }}};
  assert.equal(compose({grounding,materialState:{standing:relocatedB}}).placement.table.matched,false);
  assert.equal(compose({grounding,materialState:{standing},reference:second}).material,null);
});

test("17C-22 through 17C-25 · a native refusal bounds the authored material course and its separate receivers",()=>{
  const {draft,custody} = qualifiedRecords();
  const result = compose({grounding,materialState:{draft,seventeenthHolding:custody}});
  assert.deepEqual(result.course.quarter.map(entry=>entry.fraction),[0,.25,.5,.75,1]);
  assert.ok(result.course.quarter.every(entry=>entry.towardHere.authoredComparison.finiteMiss>0 &&
    entry.overAcross.authoredComparison.finiteMiss>0 && entry.occupied===false && entry.receipt===null));
  assert.equal(result.course.stopsAt,"native-ribbon:station-24");
  assert.equal(result.course.optical.sameOrigin,false);
  assert.equal(result.course.optical.lineIsMaterial,false);
  assert.ok(result.course.sections.every(section=>section.receipt===null && section.term===draft.term));
  close(result.holding.gross,.46720);
  close(result.holding.free,.35512);
  close(result.holding.seatPlanOverlap,.64);
  close(result.holding.longhousePlanOverlap,0);
  close(result.holding.lockings.incoming.normalResidual,.002269234);
  close(result.holding.lockings.incoming.finitePinDistance,.641864278);
  assert.deepEqual(result.holding.surveyContacts,[]);
  assert.equal(result.holding.nativeRefusal.station,24);
  assert.equal(result.holding.nativeRefusal.margin,-.15);
  assert.equal(result.holding.physicalSeal,null);
  assert.equal(result.authority.actualAcquisitionDelta,0);
});
