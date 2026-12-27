import assert from "node:assert/strict";
import {readFileSync,writeFileSync} from "node:fs";
const n=JSON.parse(readFileSync(process.argv[2],"utf8"));
const here=n.fixed.post[0];
const eps=1e-9;
const add=(a,b,s=1)=>a.map((x,i)=>x+s*b[i]);
const sub=(a,b)=>add(a,b,-1);
const dot=(a,b)=>a.reduce((c,x,i)=>c+x*b[i],0);
const cross=([a,b,c],[d,e,f])=>[b*f-c*e,c*d-a*f,a*e-b*d];
const norm=a=>Math.hypot(...a);
const unit=a=>a.map(x=>x/norm(a));
const point=([x,y,z])=>[x+3,z+5.02,.4-y];
const vector=([x,y,z])=>[x,z,-y];
const native=([x,y,z])=>[x-3,.4-z,y-5.02];
const near=(a,b)=>assert.ok(norm(sub(a,b))<eps,JSON.stringify({a,b}));
const close=(a,b)=>assert.ok(Math.abs(a-b)<eps,`${a} ≠ ${b}`);
const ordered=[...n.back.corners];
const winding=unit(cross(sub(ordered[1],ordered[0]),sub(ordered[3],ordered[0])));
near(winding,[0,0,1]);near(n.back.normal,[0,0,-1]);
const axle=n.edge.A.fore_edge;
const [start,end]=axle.forward;
near(axle.axis,[1,0,0]);near(start,[2.94,0,-2.94]);near(end,[3.06,0,-2.94]);
near(n.edge.B.fore_edge.axis,vector(axle.axis));
n.edge.B.fore_edge.forward.forEach((p,i)=>near(native(p),axle.forward[i]));

function rotate(p,origin,axis,angle){
  const radians=angle*Math.PI/180, d=sub(p,origin);
  return add(origin,add(add(d.map(x=>x*Math.cos(radians)),cross(axis,d),Math.sin(radians)),axis,dot(axis,d)*(1-Math.cos(radians))));
}
const lift=original=>rotate([original[0],here[1],original[2]],start,axle.axis,90);
const unlift=(raised,y)=>{
  const restored=rotate(raised,start,axle.axis,-90);
  return [restored[0],y,restored[2]];
};
const inside=(p,corners)=>{
  const [a,b,,d]=corners,u=sub(b,a),v=sub(d,a),span=sub(p,a);
  const uv=[dot(span,u)/dot(u,u),dot(span,v)/dot(v,v)];
  return {uv,edge:uv.some(k=>Math.abs(k)<eps||Math.abs(k-1)<eps),inside:uv.every(k=>k>=-eps&&k<=1+eps)};
};
const overhang=x=>Math.max(start[0]-x,x-end[0],0);
const endpoint=(from,direction,depth)=>add(from,direction,(here[2]-depth-from[2])/direction[2]);
const depths=[.34,.36,.38,.39,.40];

const rows=n.cases.map(({door,pocket,views})=>{
  const isCAP=[5,6].includes(door),original=views.seated.from;
  const ray=unit(sub(views.seated.to,original));
  if(isCAP){
    for(const [key,state,finite] of [["seated","crossing","finite_hit"],["upper","crossing","edge"],
      ["clear",null,"outside"],["center","crossing","finite_hit"],["inset",null,"finite_hit"]]){
      assert.equal(views[key].cap?.state??null,state);
      assert.equal(views[key].ordinary.first_limit,finite);
    }
  }
  const lookup=depths.map(depth=>{
    const original=endpoint(views.seated.from,ray,depth);
    const raised=lift(original);
    close(raised[1],depth+.06);
    near(unlift(raised,original[1]),original);
    near(native(point(raised)),raised);
    const projection=add(raised,[0,0,1.94]);
    near(unlift(add(projection,[0,0,-1.94]),original[1]),original);
    return {depth,original,raised,projection,overhang:overhang(original[0]),
      square:inside(projection,n.ninth.parent),readable:inside(projection,n.ninth.readable.corners)};
  });
  const retain=lookup[3].original, oblique=lookup[2].original, normal=add(retain,[0,0,.01]);
  const operations=Object.fromEntries([["normal",normal],["oblique",oblique]].map(([key,finish])=>{
    const step=sub(finish,retain), liftedStart=lift(retain), liftedEnd=lift(finish);
    near(add(finish,step,-1),retain);
    near(native(add(point(finish),vector(step),-1)),retain);
    for(let i=0;i<20;i++)near(add(add(retain,step),step,-1),retain);
    return [key,{start:retain,finish,step,extent:norm(step),raised:[liftedStart,liftedEnd],
      projected:[add(liftedStart,[0,0,1.94]),add(liftedEnd,[0,0,1.94])]}];
  }));
  const reaim=Object.entries(views).map(([key,trace])=>{
    const s=sub(trace.to,trace.from);
    const at=(z)=>add(trace.from,s,(z-trace.from[2])/s[2]);
    const nearCut=at(n.bounds[1][2]),rearCut=at(n.bounds[0][2]);
    const rear=rearCut[1]-n.bounds[1][1],nearGap=nearCut[1]-n.bounds[1][1];
    if(isCAP&&key==="inset"){
      assert.ok(rear>0);
      close(trace.ordinary.reading.incidence.uv[0],.5);
      close(trace.ordinary.reading.incidence.uv[1],.99875);
    }
    return {key,nearGap,rear,from:trace.from,to:trace.to,finite:trace.ordinary.first_limit,
      uv:trace.ordinary.reading.incidence?.uv,monitor:Boolean(trace.ordinary.obstruction),
      cap:trace.cap?.state??null,entry:trace.cap?.entry?.point,exit:trace.cap?.exit?.point,
      reverse:trace.cap?.charts?.B.reverse};
  });
  if(isCAP){
    near(views.seated.cap.entry.point,lookup[0].original);
    near(views.seated.cap.exit.point,lookup[4].original);
    near(views.seated.reverse.entry.point,lookup[4].original);
    near(views.seated.reverse.exit.point,lookup[0].original);
    close(operations.normal.extent,.01);
    close(operations.oblique.extent,door===5?.012289036:.010879676);
  }
  return {door,pocket,isCAP,reaim,lookup:isCAP?lookup:null,operations:isCAP?operations:null};
});
const five1=rows.find(r=>r.door===5&&r.pocket===1);
const six1=rows.find(r=>r.door===6&&r.pocket===1);
close(five1.reaim.find(x=>x.key==="inset").rear,.000086844);
near(six1.lookup[0].projection,[3.1457142857142857,.4,-1]);
assert.ok(six1.lookup[0].square.inside&&six1.lookup[0].square.edge&&!six1.lookup[0].readable.inside);
assert.ok([five1,six1].every(d=>[d.lookup[0],d.lookup[4]].every(c=>c.overhang>0)));

const folds=n.pairs.A.fold;
const id=folds.vertices.find(x=>x.station.join(",")==="4,4");
const B=n.pairs.B.fold.vertices.find(x=>x.id===id.id);
near(native(B.point),id.point);near(id.before,native(B.before));
const basis=folds.basis;
const diagonal=folds.diagonals.b.directed;
const axis=unit(sub(diagonal[1],diagonal[0]));
const bent=rotate(id.before,diagonal[0],axis,30);
near(bent,id.point);
const swept=rotate(bent,here,[0,1,0],25);
const backed=rotate(swept,here,[0,1,0],-25);
const unfolded=rotate(backed,diagonal[0],axis,-30);
near(unfolded,id.before);
near(native(point(swept)),swept);
const normal=rotate(basis[2],[0,0,0],axis,30);
const sweepNormal=rotate(normal,[0,0,0],[0,1,0],25);
near(rotate(rotate(sweepNormal,[0,0,0],[0,1,0],-25),[0,0,0],axis,-30),basis[2]);
const sweptBasis=basis.map(axisVector=>rotate(rotate(axisVector,[0,0,0],axis,30),[0,0,0],[0,1,0],25));

const sides=["A","B"];
const collar={};
for(const chart of sides){
  const p=n.pairs[chart], c=p.collar.cupToCollar;
  assert.equal(c.purchases.length,4);
  for(const [i,before] of c.purchases.entries())near(c.recovered[i],before);
  close(c.inverseResidual,0);
  close(p.collar.valve.roundTripResidual,0);
  assert.equal(p.collar.valve.matchedAttachment,null);
  collar[chart]={before:c.purchases,placed:c.transported,recovered:c.recovered,cloth:p.cloth.purchases,order:p.valve_order,
    inverse:c.inverseResidual,valveInverse:p.collar.valve.roundTripResidual};
}
for(const family of ["before","placed","recovered","cloth"]){
  collar.A[family].forEach((a,i)=>{near(native(collar.B[family][i]),a);near(point(a),collar.B[family][i]);});
}

const heights=n.stage.offsets.map((y,i)=>({station:i+24,height:n.stage.height+y}));
close(heights.at(-1).height,n.camera.finished_table[1]);
const out=unit(n.five.offset).map(x=>x*.01);
const result={executable:n.executable,rows,here,edge:axle,occupiedAxis:n.edge.A.occupied_axis,
  bounds:n.bounds,ninth:n.ninth,upright:{center:[3,1.10,-1],radius:2},ground:{center:here,radius:1.5},
  reserve:.01,heights,tail:n.stage.tail,stageResidual:n.stage.inverse_residual,
  table:n.camera,tableTrial:3.01,ringDisplacement:.380761184457,five:{point:n.five.point,out,return:n.five.point},
  folded:{id:id.id,side:id.side,before:id.before,bent,swept,backed,unfolded,sweptBasis,diagonal,corners:folds.before,
    nativeResidual:folds.inverse_residual,mounted:folds.mounted_hinge},
  collar,valveSections:[{office:"Mixing",intervals:3},{office:"Valve closure",intervals:2},{office:"Pan",intervals:3}],
  closure:n.closure,inscriptions:[
    {words:"FORE EDGE FROM TURN ZERO",frame:"Finite ordered axle edge",address:axle.forward,orientation:axle.axis,scope:"Established text beside the native edge; documentary comparison"},
    {words:"HOLDING IN STANDING",frame:"Appointed .38 Closure",address:six1.operations.normal.finish,orientation:[1,0,0],course:[0,0,1],scope:"Appointed Closure, with prepared comparison address; no installed mark"},
    {words:"YT TOWARD YT TOWARD HERE",frame:"NINTH parent comparison",address:six1.lookup[0].projection,orientation:[1,0,0],presentedReturn:[0,0,-1],scope:"Established direction displayed at a reversible proposal; receiver and Confirmationing remain separate"}
  ]};
writeFileSync(new URL("cap-closure-evidence.json",import.meta.url),JSON.stringify(result)+"\n");
console.log("80 ordinary ray reads, both .01 courses, four overhangs, reversible Fold and NINTH Parent with both native Collar charts.");
console.log(JSON.stringify([five1,six1].map(r=>({door:r.door,operations:r.operations,overhang:[r.lookup[0].overhang,r.lookup[4].overhang],minimum:r.reaim.find(x=>x.key==="inset").rear}))));

const INK="#163133",TEAL="#08736c",AMBER="#8d550e",ROSE="#a23c52",GRAY="#5d7070";
const esc=x=>String(x).replaceAll("&","&amp;").replaceAll("<","&lt;");
const text=(x,y,value,size=14,color=INK,weight=500)=>`<text x="${x}" y="${y}" font-size="${size}" fill="${color}" font-weight="${weight}">${esc(value)}</text>`;
const rect=(x,y,w,h,fill="#fffdf6",stroke="#d4e0d8")=>`<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="5" fill="${fill}" stroke="${stroke}"/>`;
const line=(p,color=INK,width=2,dash="")=>`<polyline points="${p.map(x=>x.join(",")).join(" ")}" fill="none" stroke="${color}" stroke-width="${width}" stroke-dasharray="${dash}"/>`;
const marker=(p,color=TEAL,r=4)=>`<circle cx="${p[0]}" cy="${p[1]}" r="${r}" fill="${color}"/>`;
const ring=(x,y,r,color)=>`<circle cx="${x}" cy="${y}" r="${r}" fill="none" stroke="${color}" stroke-width="2"/>`;
const panel=(x,y,w,h,title)=>rect(x,y,w,h)+text(x+15,y+25,title,17,INK,700);
const d5=five1, d6=six1;
let drawing=text(24,35,"CR-291 · K-05 CONTINUATION · AT REST YELLOW · TURN ZERO",14,TEAL,700)
  +text(24,79,"FROM .39 BACK TO .38",39,INK,700);
drawing+=panel(24,103,541,269,"CAP plan · fixed X and retained-bearing Return");
const plot=([x,,z])=>[291+(x-3)*395,158+(-z-3.34)*2230];
const capCorners=[[2.65,0,-3.34],[3.35,0,-3.34],[3.35,0,-3.4],[2.65,0,-3.4],[2.65,0,-3.34]];
drawing+=line(capCorners.map(plot),ROSE,3);
for(const [row,color] of [[d5,TEAL],[d6,AMBER]]){
  const pts=row.lookup.map(x=>plot(x.original));
  drawing+=line(pts,color,2.1);
  pts.forEach((p,i)=>{drawing+=marker(p,color,i===2?5:3);});
  drawing+=line([plot(row.operations.normal.start),plot(row.operations.normal.finish)],color,3,"3 3");
}
drawing+=text(39,319,"Near .34 · named rear .40 · depth FROM Groundward G",13,ROSE,650)
  +text(39,345,"Solid · original Eye bearing   /   Dash · keep X fixed",13,GRAY);
drawing+=text(86,212,"FIVE",13,TEAL,700)+text(371,210,"SIX",13,AMBER,700);
drawing+=text(275,250,".38  ←  .39",13,INK,700);

drawing+=panel(585,103,511,269,"Raise about the extended FORE EDGE");
const over=(x,y)=>[828+(x-3)*400,310-y*254];
drawing+=line([over(2.67,0),over(3.33,0)],GRAY,1,"4 4");
drawing+=line([over(2.94,0),over(3.06,0)],INK,4);
drawing+=text(645,339,"FORE EDGE FROM TURN ZERO · finite X 2.94–3.06",13,INK,650);
for(const [r,c] of [[d5,TEAL],[d6,AMBER]]){
  for(const idx of [0,4]){
    const p=r.lookup[idx].raised;
    drawing+=marker(over(p[0],p[1]),c);
    drawing+=line([over(p[0],p[1]),over(p[0],0)],c,1,"4 4");
  }
}
drawing+=text(611,160,"+90° about +X",14,TEAL,650)+text(611,183,"−Z raises · +Z lowers",13,GRAY);
drawing+=text(602,362,"All four raised points fall outside the finite hinge width.",13,ROSE,650);

drawing+=panel(24,392,541,309,"Two Landinging references through Groundward HERE");
drawing+=ring(161,520,70,TEAL)+ring(404,520,86,AMBER);
drawing+=line([[161,445],[161,595]],TEAL,1,"4 4")+line([[86,520],[236,520]],TEAL,1,"4 4");
drawing+=line([[404,429],[404,611]],AMBER,1,"4 4")+line([[313,520],[495,520]],AMBER,1,"4 4");
drawing+=marker([161,520],TEAL)+marker([404,520],AMBER);
drawing+=text(72,625,"Groundward XZ · diameter 3",13,TEAL,650)+text(306,625,"Upright XY · radius 2",13,AMBER,650);
drawing+=text(41,651,"G (3, 0, −3)",13,TEAL)+text(307,651,"Center (3, 1.10, −1)",13,AMBER);
drawing+=text(40,680,"Seat and Eye stay above G. Sacral (3, 1.10, −3.175) is its own pivot.",13,GRAY);

drawing+=panel(585,392,511,309,"NINTH Parent · returning Square comparison");
const face=([x,y])=>[813+(x-3)*57,665-(y-.4)*55];
const contour=positions=>positions.concat([positions[0]]).map(face);
drawing+=line(contour(n.ninth.parent),TEAL,2.4);
drawing+=line(contour(n.ninth.readable.corners),AMBER,2.5);
for(const opening of n.ninth.aperture.slice(0,1))drawing+=line(contour(opening),GRAY,1.1,"4 3");
drawing+=marker(face(d6.lookup[0].projection),ROSE,5);
drawing+=text(713,687,"Raised SIX near · lower parent edge",13,ROSE,650);
drawing+=text(610,448,"Higher readable Flat",13,AMBER,650);
drawing+=text(604,547,"YT TOWARD YT",12,TEAL,700)+text(604,565,"TOWARD HERE",12,TEAL,700);
drawing+=text(899,527,"Consoling comparison",12,GRAY)+text(899,547,"separate election",12,GRAY)
  +text(899,595,"HOLDING IN STANDING",11,INK,700)+text(899,614,".38 · .01 available",13,TEAL,700);
drawing+=text(26,730,`Native ordinary reference ${n.executable.slice(0,8)} · Documentary PRETEND · No new receipt`,12,GRAY);
writeFileSync(new URL("plates/cap-closure.svg",import.meta.url),
  `<svg xmlns="http://www.w3.org/2000/svg" width="1120" height="750" viewBox="0 0 1120 750" role="img" aria-labelledby="title"><title id="title">CR-291 FROM .39 BACK TO .38</title><rect width="1120" height="750" fill="#f0f4e9"/><g font-family="system-ui,sans-serif">${drawing}</g></svg>\n`);
const path=new URL("cap-closure.html",import.meta.url);
const slot=/(<script type="application\/json" id="closure-evidence">).*?(<\/script>)/s;
const html=readFileSync(path,"utf8");
assert.match(html,slot);
writeFileSync(path,html.replace(slot,(_,a,b)=>a+JSON.stringify(result).replaceAll("<","\\u003c")+b));
