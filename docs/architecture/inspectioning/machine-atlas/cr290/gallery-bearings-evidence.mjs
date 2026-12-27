// Reproduce the first-positive boundary and the signed render handoff from the public native capture.
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("../../../../../", import.meta.url));
const output = new URL("./gallery-bearings-evidence.json", import.meta.url);
const raw = process.argv[2] ?
  JSON.parse(readFileSync(process.argv[2], "utf8").split("\n").reverse().find(s=>s.startsWith("{"))) :
  JSON.parse(readFileSync(output,"utf8")).native;
const eps = 1e-9;
const add=(a,b,t=1)=>a.map((x,i)=>x+t*b[i]);
const sub=(a,b)=>add(a,b,-1);
const dot=(a,b)=>a.reduce((s,x,i)=>s+x*b[i],0);
const norm=a=>Math.hypot(...a);
const diff=(a,b)=>norm(sub(a,b));
const unit=a=>a.map(x=>x/norm(a));
const close=(a,b)=>assert.ok(Math.abs(a-b)<eps, a+" vs "+b);
const near=(a,b)=>close(diff(a,b),0);
const sign=([x,y,z],chart)=>chart==="B"?[x+3,z+5.02,.4-y]:[x,y,z];
const unSign=([x,y,z],chart)=>chart==="B"?[x-3,.4-z,y-5.02]:[x,y,z];
const angle=([x,z])=>Math.atan2(x,z)*180/Math.PI;
const wrap=degrees=>((degrees%360)+360)%360;
const mid=([a,b])=>a.map((x,i)=>(x+b[i])/2);
const plan=([x,,z])=>[x,z];
const H=plan(raw.fixed.seat);
const C=plan(raw.fixed.table_camera.invariant_camera);
const M=mid([H,C]);
const six=mid(raw.six), eight=mid(raw.eight);
near(H,[3,-3]);near(C,[6,-2]);near(M,[4.5,-2.5]);
near(six,[4.5,3,-2.5]);near(eight,[4.5,4,-2.5]);
close(diff(H,M),Math.sqrt(2.5));near(sub(M,H),sub(C,M));

function firstIntersection(origin,dir,bounds) {
  const hits=[];
  for(const [i,axis] of ["X","Z"].entries()){
    const component=dir[i];
    if(Math.abs(component)<eps) continue;
    const edge=bounds[component>0?1:0][i];
    const t=(edge-origin[i])/component;
    if(t>eps) hits.push({t,side:axis+(component>0?"+":"−")});
  }
  const t=Math.min(...hits.map(h=>h.t));
  return {t,faces:hits.filter(h=>Math.abs(h.t-t)<eps).map(h=>h.side),q:add(origin,dir,t)};
}

const shell=raw.eight.map(plan);
const planeClass=p=>{
  const [x,z]=plan(p);
  return x<shell[0][0]-eps||x>shell[1][0]+eps||z<shell[0][1]-eps||z>shell[1][1]+eps?"outside":"inside";
};
function turn(point,pivot,degrees) {
  const [x,y,z]=sub(point,pivot);
  const t=degrees*Math.PI/180;
  return add(pivot,[x*Math.cos(t)+z*Math.sin(t),y,-x*Math.sin(t)+z*Math.cos(t)]);
}
const fixed=[...raw.fixed.post,raw.fixed.seat,raw.fixed.eye.origin];
const doorNames=["ONE","TWO","THREE","FOUR","FIVE","SIX","SEVEN","EIGHT"];
const expectedQ=[[8.5,1.5],[4.5,1.5],[.5,1.5],[.5,-2.5],[.5,-6.5],[4.5,-6.5],[8.5,-6.5],[8.5,-2.5]];
const metrics=raw.arcs.map((r,i)=>{
  const d=plan(r.bearing);
  const hit=firstIntersection(H,d,shell);
  near(hit.q,expectedQ[i]);
  close(hit.t,r.shell);
  assert.equal(hit.faces.length,i%2===0?2:1);
  assert.equal(r.receipts,i===0?2:0);
  near(plan(r.center),add(H,d,4.6));
  near(r.pivot,raw.fixed.seat);
  near(r.returned_seat,raw.fixed.seat);
  for(const anchor of fixed)near(turn(anchor,r.pivot,r.rotation_degrees),anchor);
  const alteredPivot=[M[0],r.pivot[1],M[1]];
  const falseH=turn(r.pivot,alteredPivot,r.rotation_degrees);
  close(diff(falseH,r.pivot),2*Math.sqrt(2.5)*Math.abs(Math.sin(r.rotation_degrees*Math.PI/360)));
  let residual=0;
  for(const side of ["A","B"]){
    for(const p of [...fixed,raw.fixed.light.origin,raw.fixed.table_camera.invariant_camera,...r.ordered]){
      const signed=sign(p,side);
      const error=diff(unSign(signed,side),p);
      residual=Math.max(residual,error);
    }
    const opening=r.chart[side];
    near(opening.return,opening.eye);
    close(r.door_cut.parameter,4.6);
    for(const p of r.pockets){
      close(p.shell,hit.t-p.extent);
      assert.ok(p.native_inverse<eps);
      const before=turn(p.center,r.pivot,-r.rotation_degrees);
      near(turn(before,r.pivot,r.rotation_degrees),p.center);
      const antecedent=raw.arcs[0].pockets[p.ordinal-1];
      near(before,antecedent.center);
      p.ordered.forEach((point,j)=>near(turn(point,r.pivot,-r.rotation_degrees),antecedent.ordered[j]));
      if(p.transported_two.finite_hit) assert.equal(r.index,2);
    }
  }
  return {
    name:doorNames[i], q:hit.q, cut:hit.t, faces:hit.faces, delta:hit.t-4.6,
    fromH:angle(d), fromM:angle(sub(hit.q,M)), residual,
    finiteCorners:r.ordered.map(planeClass),
    finitePockets:r.pockets.map(p=>p.ordered.map(planeClass)),
    falseH,error:diff(falseH,r.pivot)
  };
});
assert.deepEqual(metrics.filter(r=>r.delta<0).map(r=>r.name),["FOUR","FIVE","SIX"]);
assert.equal(raw.arcs.flatMap(r=>r.pockets).filter(p=>p.transported_two.finite_hit).length,2);
assert.ok(raw.arcs[3].pockets[1].shell<0);

const halve=[1,3,5,7].map(i=>{
  const left=(i+7)%8, right=(i+1)%8;
  near(mid([metrics[left].q,metrics[right].q]),metrics[i].q);
  close(wrap(metrics[left].fromM-metrics[i].fromM),45);
  close(wrap(metrics[i].fromM-metrics[right].fromM),45);
  return {
    left:doorNames[left], door:doorNames[i], right:doorNames[right], point:metrics[i].q,
    chord:diff(metrics[left].q,metrics[i].q), halfAngle:22.5,
    spansH:[wrap(metrics[left].fromH-metrics[i].fromH),wrap(metrics[i].fromH-metrics[right].fromH)]
  };
});

const layout=([u,v,d])=>[304+37*u+14*v,174-27*v-140*d];
const pixels={};
for(const [chart,x] of Object.entries(raw.head_tail)){
  const origin=layout([2,2,0]),tail=layout(x.tail);
  assert.ok(Math.abs(diff(origin,tail)-1.232135241)<1e-6);
  pixels[chart]=x.steps.map(s=>({
    ...s,
    fromOrigin:diff(origin,tail),
    intrinsic:diff(tail,layout(s.head)),
    atUnitScale:diff(tail,layout(s.head)),
    atNarrowScale:diff(tail,layout(s.head))*.554
  }));
}
for(let i=0;i<3;i++){
  close(pixels.A[i].native_space,pixels.B[i].native_space);
  close(pixels.A[i].intrinsic,pixels.B[i].intrinsic);
}
assert.ok(Math.abs(pixels.A[0].intrinsic-1.324398448)<1e-6);
assert.ok(pixels.A[0].native_space>pixels.A[2].native_space);
assert.ok(pixels.A[0].intrinsic<pixels.A[2].intrinsic);

// Execute the exact installed JavaScript handler against public native A/B replies.
// The stub observes the arguments immediately before they enter the native renderer.
const js=execFileSync("git",["show",raw.executable+":assets/js/at-rest-aperture.js"],{cwd:root,encoding:"utf8"});
const handler=js.match(/  fourCrossingAction\(corner\) \{[\s\S]*?\n  \}(?=\n\n  cancelDoorGesture)/)?.[0];
assert.ok(handler);
assert.ok(js.includes("this.camera.position.set(...orbitOffset(this.model.view)).add(center)"));
const runHandler=new Function("document","tableCameraAccount","formatValue",
  "return ({"+handler+"}).fourCrossingAction");
const capture=[];
for(const chart of ["A","B"]){
  for(const row of raw.corners[chart].data.entrances){
    for(const name of ["corner","TABLE"]){
      const data={...raw.corners[chart].data,selected:row,mounted_registration:{aimed:{render:raw.corners[chart].table},mount:{returned_origin:raw.fixed.table_camera.invariant_camera}}};
      const focus={focus:()=>calls.push("focus")};
      const calls=[];
      const ext=runHandler({activeElement:focus},()=>"",String);
      const out={dataset:{}};
      const entering={center:{clone:()=>[9,8,7]}};
      const ctx={
        selected:"projectioning-crossing",fourCrossingCorner:row.corner,context:{selected:{source:"filed"}},
        model:{view:entering},root:{dataset:{build:raw.executable}},
        element:label=>label==="four-crossing-chart"?{value:chart}:out,
        sendPreference:(_event,_payload,respond)=>respond({reading:data}),
        viewFrom:(eye,target)=>calls.push({eye,target}),invalidate:()=>{}
      };
      ext.call(ctx,name==="TABLE"?"table-camera":row.corner);
      const result=calls[0];
      ext.call(ctx,"return");
      assert.equal(calls.at(-1),"focus");
      assert.deepEqual(ctx.model.view.center,[9,8,7]);
      const expectedEye=name==="TABLE"?raw.fixed.table_camera.invariant_camera:unSign(row.from,chart);
      const expectedTarget=unSign(data.regard.target,chart);
      if(chart==="A"||name==="TABLE"){near(expectedEye,result.eye);near(expectedTarget,result.target);}
      else{assert.ok(diff(expectedEye,result.eye)>4);assert.ok(diff(expectedTarget,result.target)>3);}
      capture.push({chart,corner:row.corner,name,reportedFrom:row.from,
        expectedEye,actualEye:result.eye,eyeError:diff(expectedEye,result.eye),
        expectedTarget,actualTarget:result.target,targetError:diff(expectedTarget,result.target)});
    }
  }
}
assert.equal(capture.filter(r=>r.eyeError>eps).length,4);

const result={native:raw,H,C,M,six,eight,metrics,halve,pixels,capture};
writeFileSync(output,JSON.stringify(result)+"\n");
for(const m of metrics)console.log(m.name,m.faces.join("+"),m.delta.toFixed(9),m.fromH.toFixed(9),m.fromM.toFixed(9),m.finiteCorners.join("/"),m.finitePockets.map(x=>x.join("/")).join(" | "),m.error.toFixed(9));
console.log("HALFs",JSON.stringify(halve),"B corner render errors",capture.filter(r=>r.eyeError>eps).map(r=>r.eyeError));
