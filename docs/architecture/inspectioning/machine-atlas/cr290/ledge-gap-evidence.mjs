// Detached public readback of archived stock and the exact entered optical comparison.
import assert from "node:assert/strict";
import { readFileSync, writeFileSync } from "node:fs";
import {
  back, axle, boxDistance, center, cutDistance, cutPoint, cuts, gapContact,
  halfGap, overlap, pan, radius, rimDistance, seatPoint, throat, toA, toB
} from "../../../../../assets/js/at-rest-scoop.js";
import { groundwardTrial } from "../../../../../assets/js/at-rest-groundward-ledge.js";

const read = name => JSON.parse(readFileSync(new URL(name, import.meta.url)));
const camera = read("./camera-evidence.json");
const archive = read("../third/conjoint/layering-zero.json");
const epsilon = 1e-9;
const dot = (a,b) => a.reduce((sum,n,i)=>sum+n*b[i],0);
const sub = (a,b) => a.map((n,i)=>n-b[i]);
const add = (a,b,t=1) => a.map((n,i)=>n+t*b[i]);
const cross = ([a,b,c],[d,e,f]) => [b*f-c*e, c*d-a*f, a*e-b*d];
const norm = a => Math.hypot(...a);
const unit = a => a.map(n=>n/norm(a));
const signedDirection = ([x,y,z])=>[x,z,-y];
const close = (a,b)=>assert.ok(Math.abs(a-b)<epsilon, a+" vs "+b);
const near = (a,b)=>close(norm(sub(a,b)),0);
const viewNames = ["ledge","under"];
const views = {
  ledge: {origin:[2.6,3.3,-2.8], scope:"detached native sight origin, unbound to the mm ledge"},
  under: {origin:[3,1.80,-3.70], scope:"detached under-view, independent of the native Seat"}
};

const mm = groundwardTrial({across:0,up:0,out:0,tip:0,turn:0,aimUp:0,aimAcross:0,slide:0});
const retained = archive.pieces.find(piece=>piece.id==="footing:first").faces;
const opening = archive.pieces.find(piece=>piece.id==="footing:opening").paths;
assert.equal(retained.length,180);
opening.forEach((points,i)=>points.forEach((p,j)=>near(p,cuts[i].corners[j%4])));

function sectionInPlane(face, origin, n) {
  const points = [];
  face.forEach((point,i)=>{
    const next=face[(i+1)%face.length];
    const a=dot(sub(point,origin),n);
    const b=dot(sub(next,origin),n);
    if(Math.abs(a)<epsilon) points.push(point);
    if(a*b < -epsilon*epsilon) points.push(add(point,sub(next,point),a/(a-b)));
  });
  return points;
}

function sightIntervals(origin, faces) {
  const run = [3-origin[0],0,-3-origin[2]];
  const normal = cross(run,[0,1,0]);
  const lam = p=>dot(sub(p,origin),run)/dot(run,run);
  const intervals=[];
  faces.forEach((face,i)=>{
    const points=sectionInPlane(face,origin,normal);
    if(points.length<2) return;
    const clipped=points.filter(p=>lam(p)>epsilon && lam(p)<1-epsilon);
    for(let k=0;k<points.length;k++){
      const a=points[k], b=points[(k+1)%points.length];
      for(const boundary of [epsilon,1-epsilon]){
        const low=lam(a)-boundary, high=lam(b)-boundary;
        if(low*high<0) clipped.push(add(a,sub(b,a),low/(low-high)));
      }
    }
    if(clipped.length<2) return;
    const projected=clipped.map(p=>origin[1]+(p[1]-origin[1])/lam(p));
    const interval=[Math.max(cutPoint(0)[1],Math.min(...projected)),Math.min(cutPoint(1)[1],Math.max(...projected))];
    if(interval[0] <= interval[1]) intervals.push({face:i, interval});
  });
  intervals.sort((a,b)=>a.interval[0]-b.interval[0]);
  const groups=[];
  for(const row of intervals){
    const last=groups.at(-1);
    if(last && row.interval[0]<=last[1]+epsilon) last[1]=Math.max(last[1],row.interval[1]);
    else groups.push([...row.interval]);
  }
  return {groups, first:intervals[0]??null};
}

function rectangleRay(from,dir,corners) {
  const [a,b,,d]=corners;
  const u=sub(b,a), v=sub(d,a), n=unit(cross(u,v));
  const signed=dot(dir,n);
  if(Math.abs(signed)<epsilon) return null;
  const t=dot(sub(a,from),n)/signed;
  const p=add(from,dir,t);
  const q=sub(p,a);
  const uv=[dot(q,u)/dot(u,u),dot(q,v)/dot(v,v)];
  return {t,p,uv,sorted:t>epsilon && uv.every(x=>x>epsilon&&x<1-epsilon)};
}

function slab(from,target,bounds) {
  const d=sub(target,from);
  let start=0, stop=1;
  for(let i=0;i<3;i++){
    if(Math.abs(d[i])<epsilon){
      if(from[i]<bounds[0][i] || from[i]>bounds[1][i]) return null;
      continue;
    }
    const a=(bounds[0][i]-from[i])/d[i], b=(bounds[1][i]-from[i])/d[i];
    start=Math.max(start,Math.min(a,b));stop=Math.min(stop,Math.max(a,b));
    if(start>stop) return null;
  }
  return start<1-epsilon && stop>epsilon ? {t:start,p:add(from,d,start)} : null;
}

function stockCuts(from,target) {
  return [["Glass","cb:glass"],["opaque Monitor","cb:monitor"]]
    .map(([name,id])=>({name,cut:slab(from,target,camera.boxes[id])}))
    .filter(row=>row.cut)
    .sort((a,b)=>a.cut.t-b.cut.t);
}

const {eye,light,camera:cam}=camera.signed.A;
const separation=sub(cam,light);
const bearing=camera.doors[1].bearing;
const angle=Math.atan2(bearing[0],bearing[2]);
const dropped=2*Math.cos(angle+Math.PI/8)-1.5;
close(dot(separation,bearing),0);
assert.ok(dropped>0);
close(norm(separation),3.9518223644288466);

const gallery=camera.doors.map(door=>{
  const theta=Math.atan2(door.bearing[0],door.bearing[2]);
  const depthDifference=dot(separation,door.bearing);
  const formula=2*Math.cos(theta)-1.5;
  close(formula,door.pockets[0].rays.A[3]);
  return {
    id:door.id, theta:theta*180/Math.PI, depthDifference, formula,
    opening:rectangleRay(eye,bearing,door.corners),
    pockets:door.pockets.map(p=>{
      const native=p.rays.A;
      const n=unit(cross(sub(p.footprint[1],p.footprint[0]),sub(p.footprint[3],p.footprint[0])));
      const replacement=dot(sub(p.center,cam),n);
      close(replacement-native[3],depthDifference);
      const transported=rectangleRay(eye,bearing,p.footprint);
      if(transported) near(toA(toB(transported.p)),transported.p);
      for(const start of [eye,light,cam])near(toA(toB(start)),start);
      return {
        index:p.ordinal, center:p.center, footprint:p.footprint, shell:p.shell,
        native:{directed:native[0],monitor:native[1],signedEye:native[2],signedLight:native[3]},
        substitute:{signed:replacement,cuts:stockCuts(cam,p.center)},
        lightCuts:stockCuts(light,p.center), eyeCuts:stockCuts(eye,p.center),
        transported, receiver:door.native_receivers > 0
      };
    })
  };
});
assert.equal(gallery[1].pockets[0].native.directed,false);
assert.equal(gallery[1].pockets[1].native.directed,true);
assert.ok(gallery[1].pockets[1].eyeCuts.some(x=>x.name==="opaque Monitor"));
assert.equal(gallery.filter(row=>Math.abs(row.depthDifference)<epsilon).length,1);

const pointIds = {
  "Groundward":[3,0,-3], "Seat":[3,1,-3], "GAP midpoint":center,
  "Station center":[3,3.6,-3],
  "Wall L inner":[3-halfGap,throat,-3], "Wall R inner":[3+halfGap,throat,-3],
  "GAP entry":cutPoint(0), "GAP exit":cutPoint(1),
  "UP OVER entry":seatPoint(0), "UP OVER exit":seatPoint(1),
  "Horse Stanchion foot":camera.stanchion[0], "Horse Stanchion Seat":camera.stanchion[1]
};
for(const p of Object.values(pointIds))near(toA(toB(p)),p);
near(signedDirection([0,.1,0]),[0,0,-.1]);
near(sub(toB(add(center,[0,.1,0])),toB(center)),[0,0,-.1]);
close(pointIds["Station center"][1]-center[1],.60);
close(cutDistance([3,throat,-3]),halfGap);
close(cutDistance([3,gapContact[0],-3]),radius);
close(cutDistance([3,gapContact[1],-3]),radius);
assert.equal(overlap(y=>cutDistance([3,y,-3]),throat,throat-.4,throat+.4,.12),null);
assert.ok(boxDistance(seatPoint(.5+Math.atan2(.26,.35)/Math.PI),pan)-radius>0);

const data={
  executable:camera.executable, archive:"7232e717c0185f251ee58904d0aefd6066d33e3a",
  pointIds, views:Object.fromEntries(viewNames.map(name=>[name,{
    ...views[name], sight:sightIntervals(views[name].origin,retained)
  }])), cuts:cuts.map(({origin,corners})=>({origin,corners})),
  wallSkin:retained.filter((_,index)=>index<12||index>=168),
  stock:{pan,back,axle},
  mm:{plane:mm.ground.origin[1],four:mm.approach.corners,points:mm.ground.corners,issued:mm.approach.origin,foot:mm.ground.origin},
  throat,halfGap,radius,contact:gapContact,minGap:halfGap-radius,
  station:camera.stations.map(([n,a,deg,r])=>[n,a,deg-270,r]),
  seat:{path:Array.from({length:81},(_,i)=>seatPoint(i/80)), panMinimum:rimDistance-radius,
    maximumProtrusion:rimDistance-radius-.025, cushionMinimum:.65-Math.hypot(.34,.44)-radius,
    separatedFromGap:norm(sub(seatPoint(1),cutPoint(0)))},
  camera:{eye,light,cam, separation, detachedRemainder:dropped,
    eyePlaneOffset:norm(sub(sub(cam,eye), [0,cam[1]-eye[1],0]).map((n,i)=>n-dot(sub(cam,eye),bearing)*bearing[i])),
    gallery}
};
close(data.camera.eyePlaneOffset,2.529822128);
const firstOcclusion=data.views.ledge.sight.first;
assert.equal(firstOcclusion.face,177);
assert.equal(data.views.under.sight.first,null);
close(firstOcclusion.interval[0],2.673144875776838);
close(firstOcclusion.interval[1],2.891737870856736);
assert.ok(firstOcclusion.interval[0] < gapContact[0] && firstOcclusion.interval[1] > gapContact[0]);
assert.ok(firstOcclusion.interval[1] < throat);
assert.deepEqual(gallery.map(d=>d.opening.sorted),[false,true,false,false,false,false,false,false]);
assert.deepEqual(gallery.map(d=>d.pockets.map(p=>p.transported.sorted)),
  [[false,false],[true,true],[false,false],[false,false],[false,false],[false,false],[false,false],[false,false]]);
for(const y of [firstOcclusion.interval[0],throat,...gapContact])near(toA(toB([3,y,-3])),[3,y,-3]);
writeFileSync(new URL("./ledge-gap-evidence.json",import.meta.url), JSON.stringify(data)+"\n");
console.log(JSON.stringify({sight:data.views, gallery:gallery.map(d=>[d.id,d.depthDifference,d.opening?.sorted,d.pockets.map(p=>p.transported?.sorted)]), angles:dropped},null,2));
