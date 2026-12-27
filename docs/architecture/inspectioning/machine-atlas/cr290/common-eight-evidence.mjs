// Public detached geometry. No source-owner data or material state is read or written.
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { fileURLToPath } from "node:url";
import { readFileSync, writeFileSync } from "node:fs";

const packet = JSON.parse(readFileSync(new URL("./gallery-bearings-evidence.json", import.meta.url)));
const {H,M,C} = packet;
const epoch = packet.native.executable;
const eye = packet.native.fixed.eye.origin;
const arcs = packet.native.arcs;
const epsilon = 1e-9;
const add = (a,b,s=1)=>a.map((x,i)=>x+s*b[i]);
const sub = (a,b)=>add(a,b,-1);
const dot = (a,b)=>a.reduce((s,x,i)=>s+x*b[i],0);
const norm = a=>Math.hypot(...a);
const cross = ([a,b,c],[d,e,f])=>[b*f-c*e,c*d-a*f,a*e-b*d];
const unit = a=>a.map(v=>v/norm(a));
const plan = ([x,,z])=>[x,z];
const atEye = ([x,z])=>[x,eye[1],z];
const sign = ([x,y,z],side)=>side==="B"?[x+3,z+5.02,.4-y]:[x,y,z];
const vector = ([x,y,z],side)=>side==="B"?[x,z,-y]:[x,y,z];
const unsign = ([x,y,z],side)=>side==="B"?[x-3,.4-z,y-5.02]:[x,y,z];
const near = (a,b)=>assert.ok(norm(sub(a,b))<epsilon,JSON.stringify({a,b}));
const close = (a,b)=>assert.ok(Math.abs(a-b)<epsilon,a+" vs "+b);
const bearing = ([x,,z])=>Math.atan2(x,z)*180/Math.PI;
const shortest = d=>((d+540)%360)-180;
const faces = packet.native.eight.map(plan);
const sumHC=add(atEye(H),atEye(C));

function cut(origin,ray,ordered) {
  const [a,b,,d]=ordered;
  const u=sub(b,a), v=sub(d,a);
  const n=unit(cross(u,v));
  const side=dot(ray,n);
  if(Math.abs(side)<epsilon)return {state:"parallel"};
  const t=dot(sub(a,origin),n)/side;
  const p=add(origin,ray,t);
  const offset=sub(p,a);
  const [x,y]=[dot(offset,u)/dot(u,u),dot(offset,v)/dot(v,v)];
  const horizontal=Math.min(x,1-x)*norm(u);
  const vertical=Math.min(y,1-y)*norm(v);
  return {state:t>epsilon&&Math.min(horizontal,vertical)>epsilon?"finite":
    t<=epsilon?"at or behind origin":"outside",
    origin, ray, p, t, side, uv:[x,y], horizontal, vertical, normal:n};
}

function signedCut(origin,ray,face) {
  const A=cut(origin,ray,face);
  const B=cut(sign(origin,"B"),vector(ray,"B"),face.map(p=>sign(p,"B")));
  assert.equal(A.state,B.state);
  if(A.p){
    near(unsign(B.p,"B"),A.p);
    near(A.uv,B.uv);
    close(A.t,B.t);
    close(A.horizontal,B.horizontal);
    close(B.side,A.side);
    near(add(A.p,A.ray,-A.t),origin);
    near(unsign(add(B.p,B.ray,-B.t),"B"),origin);
  }
  return A;
}

function firstPlan(origin,ray) {
  const o=plan(origin), d=plan(ray);
  const hits=[];
  for(const [i,axis] of ["X","Z"].entries()){
    if(Math.abs(d[i])<epsilon)continue;
    const index=d[i]>0?1:0;
    const t=(faces[index][i]-o[i])/d[i];
    if(t>epsilon)hits.push({t,face:axis+(index?"+":"−")});
  }
  const t=Math.min(...hits.map(x=>x.t));
  return {t,faces:hits.filter(x=>Math.abs(x.t-t)<epsilon).map(x=>x.face),point:add(origin,ray,t)};
}

function compact(r) {
  return r.p ? {state:r.state,p:r.p,t:r.t,uv:r.uv,side:r.side,horizontal:r.horizontal,vertical:r.vertical} : r;
}

const Q=packet.metrics.map(m=>atEye(m.q));
const gallery=arcs.map((door,i)=>{
  const m=packet.metrics[i];
  const linear=unit(sub(Q[i],eye));
  near(linear,door.bearing);
  const orig=signedCut(eye,linear,door.ordered);
  close(orig.uv[0],.5);
  close(orig.t,4.6);
  const angular=i%2===1?unit(add(unit(sub(Q[i-1],eye)),unit(sub(Q[(i+1)%8],eye)))):null;
  const angularCut=angular?signedCut(eye,angular,door.ordered):null;
  const move=signedCut(atEye(M),linear,door.ordered);
  const centeredRay=unit(sub(Q[i],atEye(M)));
  const center=signedCut(atEye(M),centeredRay,door.ordered);
  const main=firstPlan(eye,linear);
  near(main.point,Q[i]);
  assert.equal(main.faces.length,i%2===0?2:1);
  const wrong=firstPlan(atEye(M),linear);
  const measure=(from,ray,result)=>({from,ray,opening:compact(result),shell:firstPlan(from,ray)});
  return {
    id:door.id,name:m.name,index:i+1, ordered:door.ordered, center:door.center,Q:Q[i],
    own:measure(eye,linear,orig),
    angular:angular?{...measure(eye,angular,angularCut),difference:shortest(bearing(linear)-bearing(angular))}:null,
    moved:measure(atEye(M),linear,move),
    centered:measure(atEye(M),centeredRay,center),
    camera:{from:packet.native.fixed.table_camera.invariant_camera,target:door.center,
      result:door.table_aim.A.aimed.ray.state, extent:door.table_aim.A.aimed.ray.cut?.parameter},
    pockets:door.pockets.map(p=>({
      index:p.ordinal,center:p.center,ordered:p.ordered,shell:p.shell,
      directed:p.optics.A.directed,signedLight:p.optics.A.light.receiving.signed,
      monitor:p.optics.A.monitor,footprint:p.prepared.opening_margins,
      own:compact(signedCut(eye,linear,p.ordered)),
      centered:compact(signedCut(atEye(M),centeredRay,p.ordered))
    })),
    nativeReceipts:door.receipts, firstMissing:door.first_missing,
    recenteredShellDifference:norm(sub(wrong.point,Q[i]))
  };
});
near(gallery[1].Q,add(Q[0],sub(Q[2],Q[0]),.5));
close(gallery[1].angular.difference,7.60695430371076);
close(gallery[1].recenteredShellDifference,4/3);
assert.deepEqual(gallery.filter(d=>d.angular).map(d=>d.angular.opening.state),["outside","outside","outside","finite"]);
close(gallery[6].centered.opening.horizontal,-.006489423);
close(gallery[7].moved.opening.uv[0],.068877400);
assert.deepEqual(gallery.filter(d=>d.moved.opening.state==="finite").map(d=>d.index),[8]);
assert.deepEqual(gallery.flatMap(d=>d.pockets.filter(p=>p.centered.state==="finite").map(p=>[d.index,p.index])),[[4,2]]);
close(gallery[3].pockets[1].shell,-.678525328);

const transport = gallery.map(source=>({
  source:source.name,
  hits:gallery.flatMap(d=>d.pockets.map(p=>({
    door:d.index,pocket:p.index,cut:compact(signedCut(eye,source.own.ray,p.ordered))
  })).filter(x=>x.cut.state==="finite").map(x=>[x.door,x.pocket]))
}));
for (const [i, row] of transport.entries()) assert.deepEqual(row.hits, [[i+1,1],[i+1,2]]);

const rotateHalf = p=>[2*M[0]-p[0],p[1],2*M[1]-p[2]];
const opposites = gallery.map((d,i)=>{
  const other=gallery[(i+4)%8];
  near(add(d.Q,other.Q),sumHC);
  near(sub(d.Q,atEye(H)),sub(atEye(C),other.Q));
  near(rotateHalf(d.Q),other.Q);
  near(rotateHalf(rotateHalf(d.center)),d.center);
  const offset=norm(sub(rotateHalf(d.center),other.center));
  const orderedScore=[0,1,2,3].map(shift=>{
    const corners=d.ordered.map((p,j)=>norm(sub(rotateHalf(p),other.ordered[(j+shift)%4])));
    return {shift,corners,maximum:Math.max(...corners)};
  }).sort((a,b)=>a.maximum-b.maximum)[0];
  const camera=packet.native.fixed.table_camera.invariant_camera;
  const reflectedCamera=rotateHalf(camera);
  const cameraEyeOffset=norm(sub(reflectedCamera,eye));
  return {from:d.name,to:other.name,q:other.Q,offset,orderedScore,cameraEyeOffset,
    reflectedFocus:rotateHalf(d.center),otherCenter:other.center};
});
close(opposites[3].offset,2.9468357120612207);
close(opposites[3].cameraEyeOffset,4.37);

// An extra address test: going straight along H→M→C does not name a Gallery Door.
const centerAxis=unit(sub(atEye(C),eye));
const axisTrial={bearing:bearing(centerAxis),shell:firstPlan(eye,centerAxis),
  cuts:gallery.map(d=>({door:d.name,cut:compact(signedCut(eye,centerAxis,d.ordered))}))};
near(axisTrial.shell.point,[8.5,1.63,-7/6]);
assert.equal(axisTrial.cuts.filter(row=>row.cut.state==="finite").length,0);

const camera = packet.native.fixed.table_camera.invariant_camera;
const light = packet.native.fixed.light.origin;
near(camera,[6,6,-2]);
near(sub(camera,[6,3,-2]),[0,3,0]);
near(sub(camera,light),[3,2.37,-1]);
const threeBearings = gallery.map(door => {
  const cameraRay = unit(sub(door.center,camera));
  const cameraCut = signedCut(camera,cameraRay,door.ordered);
  near(cameraCut.p,door.center);
  return {
    door:door.name,
    H:bearing(door.own.ray),
    M:bearing(door.centered.ray),
    C:bearing(cameraRay),
    cameraDepthMinusLight:dot(sub(camera,light),door.own.ray),
    cameraSightline:cameraCut.t, cameraCut:compact(cameraCut),
    beforeDoor:door.own.opening.t-door.own.shell.t
  };
});
close(threeBearings[1].cameraDepthMinusLight,0);
close(norm(sub(camera,light)),3.951822364);
const fourth=gallery[3];
const cameraAtQ4=bearing(sub(fourth.Q,camera));
close(fourth.own.shell.t,2.549509757);
assert.equal(threeBearings[3].cameraSightline.toFixed(6),"9.009461");
close(cameraAtQ4,-95.194428908);
const shellCourses=[[4,8],[2,6],[3,4,5]].map(route => {
  const points=route.map(n=>Q[n-1]);
  const steps=points.slice(1).map((point,i)=>sub(point,points[i]));
  for(const chart of ["A","B"]){
    let end=sign(points[0],chart);
    for(const step of steps) end=add(end,vector(step,chart));
    near(unsign(end,chart),points.at(-1));
    for(const step of steps.slice().reverse()) end=add(end,vector(step,chart),-1);
    near(unsign(end,chart),points[0]);
  }
  return {route,points,steps};
});
near(add(Q[3],Q[7],-1),[-8,0,0]);
near(add(Q[1],Q[5],-1),[0,0,8]);
near(add(Q[2],sub(Q[4],Q[2]),.5),Q[3]);

const wallComparisons = gallery.map((door,i)=>{
  const next=gallery[(i+1)%8];
  const u=unit(sub(next.ordered[1],next.ordered[0]));
  const up=unit(sub(next.ordered[3],next.ordered[0]));
  const point=add(add(next.center,u,.10),up,.12);
  const from=eye;
  const delta=sub(point,from);
  const glance=cut(from,delta,next.ordered);
  const reciprocal=cut(point,sub(from,point),next.ordered);
  const oppositeFace=[next.ordered[1],next.ordered[0],next.ordered[3],next.ordered[2]];
  const reflected=cut(from,delta,oppositeFace);
  const exchanged=cut(from,delta.map(x=>-x),next.ordered);
  close(exchanged.t,-1);
  const changedOrigin=packet.native.fixed.table_camera.invariant_camera;
  const substituted=cut(changedOrigin,sub(point,changedOrigin),next.ordered);
  near(glance.p,point);near(reciprocal.p,point);close(glance.t,1);close(reciprocal.t,0);
  close(glance.side,-reciprocal.side);close(glance.side,-reflected.side);
  near(substituted.p,point);
  near(add(glance.p,delta,-1),from);
  const g=sign(glance.p,"B"), d=vector(delta,"B");
  near(unsign(add(g,d,-1),"B"),from);
  return {
    fromDoor:door.name,toDoor:next.name, point, expect:"detached face-only control",
    outward:compact(glance), return:compact(reciprocal), reversedFace:compact(reflected),
    exchanged:compact(exchanged), substitutionError:norm(sub(next.center,point)),
    cameraSubstitution:{origin:changedOrigin,shift:norm(sub(changedOrigin,from)),sameEndpoint:true,side:substituted.side},
    missingMate:"Own Wall/Seat, ordered FIVE face and authorized same-occurrence point/datum transform"
  };
});

// A mathematically correct inverse can return a substituted point.
const detached = wallComparisons[3];
const replacement = gallery[4].center;
const substituteRoundTrip = unsign(sign(replacement,"B"),"B");
near(substituteRoundTrip,replacement);
const substitution = {
  recovered:substituteRoundTrip,
  inverseResidual:norm(sub(substituteRoundTrip,replacement)),
  heldPointError:norm(sub(substituteRoundTrip,detached.point))
};
close(substitution.heldPointError,Math.hypot(.10,.12));

// Verify the later sealed consumer with the published native pair, without issuing an ordinary election.
const changed = "16d6a3883343467437383e52b144c074da938e63";
const root = fileURLToPath(new URL("../../../../../", import.meta.url));
const file = (sha,path)=>execFileSync("git",["show",sha+":"+path],{cwd:root,encoding:"utf8"});
const source = file(changed,"lib/public_situation_machine_turn_zero/architecture/projectioning_manifold.ex");
assert.ok(source.includes("render: %{origin: Map.fetch!(points, corner), target: center}"));
const js = file(changed,"assets/js/at-rest-aperture.js");
const body = js.match(/  fourCrossingAction\(corner\) \{[\s\S]*?\n  \}(?=\n\n  cancelDoorGesture)/)?.[0];
assert.ok(body);
const exercise = new Function("document","tableCameraAccount","formatValue","return ({"+body+"}).fourCrossingAction");
const changedReturns=[];
for(const chart of ["A","B"]){
  const source=packet.native.corners[chart].data;
  for(const selected of source.entrances){
    const intended={origin:unsign(selected.from,chart),target:unsign(source.regard.target,chart)};
    for(const office of ["corner","TABLE"]){
      const frames=[];
      const focus={focus:()=>frames.push("focus")};
      const originView=[8,2,1];
      const out={dataset:{}};
      const actual=exercise({activeElement:focus},()=>"",String);
      const reply={...source,selected,render:intended,
        mounted_registration:{aimed:{render:packet.native.corners[chart].table},mount:{returned_origin:packet.native.fixed.table_camera.invariant_camera}}};
      const ctx={selected:"projectioning-crossing",fourCrossingCorner:selected.corner,
        context:{selected:{source:"filed source"}},model:{view:{center:{clone:()=>originView}}},
        root:{dataset:{build:changed}},element:x=>x==="four-crossing-chart"?{value:chart}:out,
        sendPreference:(_event,_params,done)=>done({reading:reply}),
        viewFrom:(a,b)=>frames.push({origin:a,target:b}),invalidate:()=>{}};
      actual.call(ctx,office==="TABLE"?"table-camera":selected.corner);
      const reference=office==="TABLE"?packet.native.corners.A.table:intended;
      near(frames[0].origin,reference.origin);
      near(frames[0].target,reference.target);
      near(unit(sub(frames[0].target,frames[0].origin)),unit(sub(reference.target,reference.origin)));
      actual.call(ctx,"return");
      assert.deepEqual(ctx.model.view.center,originView);
      assert.equal(frames.at(-1),"focus");
      changedReturns.push({chart,corner:selected.corner,office,origin:frames[0].origin,target:frames[0].target,
        focusRestored:true,signedOrigin:selected.from});
    }
  }
}
assert.equal(changedReturns.length,16);
for(const corner of packet.native.corners.A.data.entrances){
  const [a,b]=changedReturns.filter(r=>r.office==="corner"&&r.corner===corner.corner);
  near(a.origin,b.origin);near(a.target,b.target);
  assert.ok(norm(sub(a.signedOrigin,b.signedOrigin))>4);
}

const result={epoch,H,M,C,gallery,opposites,transport,axisTrial,threeBearings,cameraAtQ4,shellCourses,wallComparisons,substitution,face:faces,changed,changedReturns};
writeFileSync(new URL("./common-eight-evidence.json",import.meta.url),JSON.stringify(result)+"\n");
for(const d of gallery.filter(d=>d.angular)){
  console.log(d.name,bearing(d.angular.ray),d.angular.opening.uv[0],d.angular.opening.horizontal,
              d.angular.opening.state,d.angular.difference);
}
console.log("even transports",transport.filter((_,i)=>i%2));
console.log("axial control",axisTrial.bearing,axisTrial.shell);
console.log("opposite center residuals",opposites.slice(0,4).map(x=>[x.from,x.to,x.offset,x.orderedScore.maximum]));
console.log("FOUR→FIVE face control",wallComparisons[3]);
console.log("Changed exact renderer",changed,"native origin, target, direction and focus",changedReturns.length);
console.log("Three bearings",threeBearings);
console.log("Q4 bearing from Camera",cameraAtQ4,"wrong recovered point",substitution);
