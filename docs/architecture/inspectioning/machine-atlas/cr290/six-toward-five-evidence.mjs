import assert from "node:assert/strict";
import {readFileSync,writeFileSync} from "node:fs";
const source=JSON.parse(readFileSync(process.argv[2],"utf8"));
const epsilon=1e-9;
const add=(a,b,s=1)=>a.map((x,i)=>x+s*b[i]);
const sub=(a,b)=>add(a,b,-1);
const dot=(a,b)=>a.reduce((s,x,i)=>s+x*b[i],0);
const norm=a=>Math.hypot(...a);
const unit=a=>a.map(v=>v/norm(a));
const cross=([a,b,c],[d,e,f])=>[b*f-c*e,c*d-a*f,a*e-b*d];
const sign=([x,y,z])=>[x+3,z+5.02,.4-y];
const vector=([x,y,z])=>[x,z,-y];
const inverse=([x,y,z])=>[x-3,.4-z,y-5.02];
const close=(a,b,t=epsilon)=>assert.ok(Math.abs(a-b)<t,`${a} ≠ ${b}`);
const near=(a,b,t=epsilon)=>close(norm(sub(a,b)),0,t);
const native=source.eye;
const back=source.back.registration;
const bounds=source.stock["cb:seat-back"].bounds;
const ids=["cb:seat-back","cb:seat","cb:glass","cb:monitor","cb:square-axle"];
const axisNames=["X","Y","Z"];

function slab(origin,direction,distance,[low,high]){
  let enter=-Infinity,exit=Infinity,enterFaces=[],exitFaces=[];
  for(const [i,start] of origin.entries()){
    if(Math.abs(direction[i])<epsilon){
      if(start<low[i]-epsilon||start>high[i]+epsilon)return null;
      continue;
    }
    const steps=[low[i],high[i]].map((edge,j)=>({t:(edge-start)/direction[i],face:axisNames[i]+(j?"+":"−")}));
    steps.sort((a,b)=>a.t-b.t);
    const [lo,hi]=steps;
    if(lo.t>enter+epsilon){enter=lo.t;enterFaces=[lo.face];}
    else if(Math.abs(lo.t-enter)<epsilon)enterFaces.push(lo.face);
    if(hi.t<exit-epsilon){exit=hi.t;exitFaces=[hi.face];}
    else if(Math.abs(hi.t-exit)<epsilon)exitFaces.push(hi.face);
  }
  const from=Math.max(enter,0),to=Math.min(exit,distance);
  if(to<from-epsilon)return null;
  const flags={
    contactOnly:to-from<epsilon,
    startsInside:enter< -epsilon,
    endsInside:exit>distance+epsilon,
    tangentFace:origin.some((x,i)=>Math.abs(direction[i])<epsilon&&(Math.abs(x-low[i])<epsilon||Math.abs(x-high[i])<epsilon))
  };
  return {entry:from,exit:to,crossed:Math.max(0,to-from),entryPoint:add(origin,direction,from),
    exitPoint:add(origin,direction,to),entryFaces:flags.startsInside?[]:enterFaces,
    exitFaces:flags.endsInside?[]:exitFaces,...flags};
}

function plane(origin,direction,toward,[a,b,,d],declared){
  const u=sub(b,a),v=sub(d,a),winding=unit(cross(u,v)),using=declared||winding;
  const signed=dot(direction,using);
  if(Math.abs(signed)<epsilon)return {state:"parallel"};
  const t=dot(sub(a,origin),using)/signed;
  const point=add(origin,direction,t),offset=sub(point,a);
  const uv=[dot(offset,u)/dot(u,u),dot(offset,v)/dot(v,v)];
  const margin=Math.min(uv[0]*norm(u),(1-uv[0])*norm(u),uv[1]*norm(v),(1-uv[1])*norm(v));
  let state="finite interior";
  if(t< -epsilon)state="behind origin";
  else if(t>toward+epsilon)state="beyond endpoint";
  else if(margin< -epsilon)state="outside ordered face";
  else if(margin<epsilon)state="ordered edge";
  else if(t<epsilon)state="at origin";
  return {t,point,uv,margin,signed,windingSigned:dot(direction,winding),state};
}

const rearWinding=unit(cross(sub(back.corners[1],back.corners[0]),sub(back.corners[3],back.corners[0])));
near(rearWinding,[0,0,1]);
near(back.normal,[0,0,-1]);

function trace(target,start,point){
  const delta=sub(point,start),length=norm(delta),dir=unit(delta),reverseDir=dir.map(v=>-v);
  const ordered=target.ordered;
  const encounter=plane(start,dir,length,ordered);
  const rear=plane(start,dir,length,back.corners,back.normal);
  const returning=plane(point,reverseDir,length,back.corners,back.normal);
  const stock=ids.flatMap(key=>{
    const a=slab(start,dir,length,source.stock[key].bounds);
    if(!a)return [];
    const b=slab(point,reverseDir,length,source.stock[key].bounds);
    assert.ok(b,key+" missing on inverse");
    close(a.entry+b.exit,length);
    close(a.exit+b.entry,length);
    near(a.entryPoint,b.exitPoint);near(a.exitPoint,b.entryPoint);
    return [{key,forward:a,reverse:b}];
  }).sort((a,b)=>a.forward.entry-b.forward.entry);
  const cap=stock.find(s=>s.key==="cb:seat-back")??null;
  if(cap && rear.state==="finite interior"){
    near(cap.forward.exitPoint,rear.point);
    near(returning.point,rear.point);
    close(returning.t+rear.t,length);
    close(rear.signed,-rear.windingSigned);
    const b=plane(sign(start),vector(dir),length,back.corners.map(sign),vector(back.normal));
    const reversed=plane(sign(point),vector(reverseDir),length,back.corners.map(sign),vector(back.normal));
    near(inverse(b.point),rear.point);
    near(inverse(reversed.point),rear.point);
    near(inverse(add(b.point,vector(dir),-b.t)),start);
    close(rear.signed,b.signed);
    close(reversed.signed,-b.signed);
  }
  return {start,point,length,dir,encounter,rear,returning,stock,cap};
}

const modes=[
  ["seated","Seated Eye",0],["raise10","PRETEND +.10",.10],["raise13","PRETEND +.13",.13],
  ["camera","Invariant TABLE Camera",null],["light","Independent Light",null]
];
const rows=source.doors.flatMap((door,i)=>door.targets.map(target=>{
  const results=Object.fromEntries(modes.map(([key,,dy])=>{
    const origin=key==="camera"?source.camera.invariant_camera:key==="light"?target.light:add(native,[0,dy,0]);
    const point=dy===null?target.center:add(target.center,[0,dy,0]);
    return [key,trace(target,origin,point)];
  }));
  const own=results.seated;
  close(own.length,target.ordinal===1?1.5:3.228035085);
  near(own.dir,door.bearing);
  for(const row of Object.values(results)){
    near(inverse(sign(row.start)),row.start);
    near(inverse(add(sign(row.point),vector(sub(row.point,row.start)),-1)),row.start);
  }
  for(const kind of ["raise10","raise13"]){
    near(results[kind].dir,own.dir);
    close(results[kind].point[0],own.point[0]);
    close(results[kind].point[2],own.point[2]);
  }
  return {door:i+1,id:door.id,pocket:target.ordinal,shell:target.shell_margin,opaqueMonitor:target.opaque_monitor,
    opticalLight:target.light_arrival,ordinary:target.ordinary,results};
}));
assert.deepEqual(rows.filter(r=>r.results.seated.cap).map(r=>[r.door,r.pocket]),[[5,1],[5,2],[6,1],[6,2]]);
assert.deepEqual(rows.filter(r=>r.results.raise10.cap).map(r=>[r.door,r.pocket]),[[5,1],[5,2],[6,1],[6,2]]);
assert.equal(rows.filter(r=>r.results.raise13.cap).length,0);
for(const row of rows){
  for(const [mode,a] of Object.entries(row.ordinary)){
    assert.equal(a.receiver,null);
    assert.equal(a.physical_support,null);
    near(a.charts.A.constitutional_return,native);
    near(a.charts.B.constitutional_return,native);
    if(row.door===5||row.door===6){
      assert.equal(a.first_limit,{seated:"finite_hit",raise10:"edge",raise13:"outside"}[mode]);
    }
  }
}
for(const [id,entry,rear] of [[5,.417827227,.491561444],[6,.369908979,.435187035]]){
  const sample=rows.find(r=>r.door===id).results.seated;
  close(sample.cap.forward.entry,entry);
  close(sample.rear.t,rear);
  close(sign(sample.rear.point)[1],1.62);
  close(sign(sample.cap.forward.entryPoint)[1],1.68);
  close(sign(sample.rear.point)[2],-1.23);
}
const graze=slab([2.25,1.75,-3.0],unit([1,0,-1]),2,bounds);
assert.ok(graze.contactOnly && graze.tangentFace);
const ties=slab([2.31,1.63,-3],unit([1,0,-1]),2,bounds);
assert.equal(ties.entryFaces.length,2);
const startsInside=slab([3,1.63,-3.36],[0,0,-1],2,bounds);
assert.ok(startsInside.startsInside);
close(startsInside.entry,0);
const before=slab(native,source.doors[4].bearing,.2,bounds);
assert.equal(before,null);

const axis25=-78.75*Math.PI/180;
const station25Plane=plane(native,[Math.sin(axis25),0,Math.cos(axis25)],Infinity,source.doors[3].ordered);
const ownFour=plane(native,source.doors[3].bearing,Infinity,source.doors[3].ordered);
close(ownFour.uv[0],.5);
assert.equal(station25Plane.state,"finite interior");

const cumulative=[0];
for(const [i,point] of source.path.slice(1).entries())cumulative.push(cumulative.at(-1)+norm(sub(point,source.path[i])));
close(cumulative.at(-1),source.developed);
function at(address){
  const length=source.developed*address;
  const end=cumulative.findIndex(x=>x>=length-epsilon);
  const start=Math.max(0,end-1),f=(length-cumulative[start])/(cumulative[end]-cumulative[start]||1);
  return {address,length,segment:[start,end],fraction:f,point:add(source.path[start],sub(source.path[end],source.path[start]),f)};
}
const stations=[48,45,42,39,36].map((sample,i)=>{
  const address=sample/144,located=at(address);
  const turn=source.path[sample];
  near(located.point,turn);
  near(inverse(sign(turn)),turn);
  const station=source.frame.points[i].native;
  const raw=source.gauge_overlay[i*3];
  const center=source.gauge_table.surface;
  const gauge=sub(raw,center);
  const fac=[source.fixed.post[0][0],station[1],source.fixed.post[0][2]];
  const relative=sub(station,fac);
  near(unit(gauge),unit(relative).map(x=>-x));
  close(norm(gauge)-norm(relative),.20);
  const letter=source.letters["8"].find(x=>x.interval[0]<address&&address<x.interval[1]);
  const rise=turn[1]-source.path[48][1];
  close(rise,i/32);
  return {number:24+i,division:i*3,sample,bearing:11.25*i,trial:source.trial[i],rise,
    ratio:address,letter:letter.letter+letter.index,letterId:letter.id,point:turn,B:sign(turn),gaugeSeparation:norm(gauge)-norm(relative)};
});

const sample42=at(7/24);
near(sample42.point,source.gauge.A.sample_42.point);
near(sample42.point,inverse(source.gauge.B.sample_42.point));
const comparisons=[4,8].map(divisions=>{
  const letter=source.letters[String(divisions)].find(x=>x.index===8);
  const pair=letter.samples.slice(1).map((right,i)=>[letter.samples[i],right])
    .find(([a,b])=>a.address<sample42.address&&b.address>sample42.address);
  const [left,right]=pair;
  const f=(sample42.address-left.address)/(right.address-left.address);
  const line=add(left.point,sub(right.point,left.point),f);
  const snap=f<.5?left:right;
  return {divisions,interval:pair.map(x=>x.address),snap:snap.address,linear:line,
    linearError:norm(sub(line,sample42.point)),snapError:norm(sub(snap.point,sample42.point))};
});
const seams=[{before:"C9",after:"I8",...at(.32)},{before:"I8",after:"L7",...at(.28)}];
for(const row of seams){
  const i=row.address===.32?7:6;
  const [left,right]=source.letters["8"].slice(i,i+2);
  near(left.samples.at(-1).point,right.samples[0].point);
  near(row.point,right.samples[0].point);
}
const toes=Object.fromEntries(Object.entries(source.n18).map(([name,value])=>{
  const {toes,faces}=value.face_registration;
  const face=faces.find(f=>f.id===toes.leading.face);
  return [name,{carrier:value.carrier,source:value.source,leading:toes.leading,trailing:toes.trailing,face}];
}));
const toeGap=norm(sub(toes.A4.leading.point,toes.A8.leading.point));
close(toeGap,.022277572);
close(norm(sub(toes.B4.leading.point,toes.B8.leading.point)),toeGap);
near(toes.A4.leading.rim_center,toes.A8.leading.rim_center);
for(const division of [4,8]){
  for(const name of ["leading","trailing"]){
    near(inverse(toes["B"+division][name].point),toes["A"+division][name].point);
  }
}

const winding=[0,8,16].map(i=>source.coil.stations[i]);
near(sub(winding[1].point,winding[0].point),[0,1,0]);
near(sub(winding[2].point,winding[1].point),[0,1,0]);
close(source.coil.radius,1.5);
const trans={line:unit([-1,1,0]),opening:45,bearing:135,workshop:source.workshop,u13:source.u13,
  collarGap:3.860836,collarTangent:151.688535,gaugeLeg:.066900188};
close(Math.acos(trans.line[0])*180/Math.PI,135);
for(const chart of ["A","B"]){
  const data=trans.workshop[chart];
  close(data.forward.parameter,.6);close(data.reverse.parameter,.4);
  near(data.forward.point,data.reverse.point);
}
assert.equal(source.u13.actual_return.finite_line,null);
const result={executable:source.executable,native,seat:source.seat,bounds,back,rows,
  modes:modes.map(([id,label])=>({id,label})),contraries:{graze,ties,startsInside,before,station25Plane,ownFour},
  stations,comparison:comparisons,sample42,seams,toes,toeGap,winding,trans,
  gauge:source.gauge,caging:{u13:source.caging.A.u13,n18:source.caging.A.n18},
  doorCenters:source.doors.map(d=>d.ordered[0].map((_,i)=>d.ordered.reduce((s,p)=>s+p[i],0)/4)),
  developed:source.developed,count:source.path.length};
writeFileSync(new URL("six-toward-five-evidence.json",import.meta.url),JSON.stringify(result)+"\n");
console.log("16 targets × 5 viewpoints, CAP A/B and signed inverse, 5 Stations, both Letter resolutions, N18 Toes, Workshop U13.");
console.log(JSON.stringify({sample42,comparisons,stations,toeGap,station25:station25Plane.uv,
  forward:rows.filter(r=>r.results.seated.cap).map(r=>[r.door,r.pocket,r.results.seated.cap.forward.entry,r.results.seated.rear.t])}));

const INK="#163133",TEAL="#08736c",AMBER="#8d550e",ROSE="#a23c52",GRAY="#5d7070";
const escape=s=>String(s).replaceAll("&","&amp;").replaceAll("<","&lt;");
const text=(x,y,s,size=15,color=INK,weight=500)=>`<text x="${x}" y="${y}" font-size="${size}" fill="${color}" font-weight="${weight}">${escape(s)}</text>`;
const line=(points,color=INK,width=2,dash="")=>`<polyline points="${points.map(p=>p.join(",")).join(" ")}" stroke="${color}" stroke-width="${width}" stroke-dasharray="${dash}" fill="none"/>`;
const mark=(p,color,r=4)=>`<circle cx="${p[0]}" cy="${p[1]}" r="${r}" fill="${color}"/>`;
const rect=(x,y,w,h,fill,stroke="#d4e0d8")=>`<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="6" fill="${fill}" stroke="${stroke}"/>`;
const panel=(x,y,w,h,title)=>rect(x,y,w,h,"#fffdf6")+text(x+16,y+26,title,17,INK,700);
let draw=text(24,34,"CR-291 · K-05 · AT REST YELLOW · TURN ZERO",14,TEAL,700)+text(24,79,"THROUGH SIX TOWARD FIVE",37,INK,700);
draw+=panel(24,105,535,305,"Seated plan · FIVE and SIX");
const plot=([x,,z])=>[285+(x-3)*66,165+(-3-z)*52];
const [lo,hi]=bounds;
const rim=[[lo[0],0,lo[2]],[hi[0],0,lo[2]],[hi[0],0,hi[2]],[lo[0],0,hi[2]],[lo[0],0,lo[2]]];
draw+=line(rim.map(plot),ROSE,4);
for(const [door,color] of [[5,TEAL],[6,AMBER]]){
  const row=rows.find(r=>r.door===door&&r.pocket===2), ray=row.results.seated;
  draw+=line([plot(native),plot(ray.point)],color,2.4);
  draw+=mark(plot(ray.cap.forward.entryPoint),color)+mark(plot(ray.rear.point),ROSE);
  for(const pocket of [1,2]){
    const q=rows.find(r=>r.door===door&&r.pocket===pocket).results.seated.point;
    const [x,y]=plot(q);
    draw+=mark([x,y],color)+text(x+(door===5?-52:7),y-7,`${door} / ${pocket}`,13,color,700);
  }
}
draw+=mark(plot(native),INK,5)+text(294,159,"H · Eye",13,INK,650);
draw+=text(36,363,"Both courses meet the bounds before either prepared Pocketing.",13,GRAY)+text(36,390,"Near entry and named rear face retain separate addresses.",13,GRAY);

draw+=panel(579,105,517,305,"Section · bounds and named rear");
const sx=z=>675+(-3-z)*515, sy=y=>378-(y-1.1)*285;
draw+=rect(sx(-3.34),sy(1.75),sx(-3.4)-sx(-3.34),sy(1.1)-sy(1.75),"#f4dce1",ROSE);
draw+=line([[sx(-3.4),sy(1.75)],[sx(-3.4),sy(1.1)]],ROSE,4);
for(const [y,label,color] of [[1.76,"+ .13 clears bounds",TEAL],[1.73,"+ .10 still meets",AMBER],[1.63,"Seated Eye meets",INK]]){
  draw+=line([[sx(-3),sy(y)],[sx(-3.52),sy(y)]],color,2,y===1.63?"":"5 5");
  draw+=text(930,sy(y)+(y===1.76?-2:y===1.73?9:2),label,13,color,650);
}
draw+=text(672,392,"Z = −3.34 entry  /  −3.40 named rear",13,ROSE,650);
draw+=text(936,374,"Y in EX-TENT",12,GRAY);

draw+=panel(24,430,535,265,"Stations 24–28 · winding and prepared trial");
const xy=(i,h)=>[89+i*99,630-h*920];
draw+=line(stations.map((s,i)=>xy(i,s.rise)),TEAL,3)+line(stations.map((s,i)=>xy(i,s.trial)),AMBER,2,"5 4");
for(const [i,s] of stations.entries()){
  draw+=mark(xy(i,s.rise),TEAL)+mark(xy(i,s.trial),AMBER);
  draw+=text(77+i*99,651,`${s.number}`,14,INK,700)+text(68+i*99,674,`${s.sample} / ${s.letter}`,12,GRAY);
}
draw+=text(43,499,"Winding UP",13,TEAL,700)+text(43,520,"Prepared trial UP",13,AMBER,700);
draw+=text(250,555,"26 · sample 42 · I8",14,TEAL,700);
draw+=panel(579,430,517,265,"Transverse middle U · two phases");
const center=[763,574],end=[709,520];
draw+=line([[685,574],[842,574]],GRAY,1)+line([[763,605],[763,490]],GRAY,1);
draw+=`<path d="M 824,574 A 61,61 0 0 0 720,531" fill="none" stroke="${TEAL}" stroke-width="2.4"/>`;
draw+=`<path d="M 720,531 A 61,61 0 0 0 702,574" fill="none" stroke="${AMBER}" stroke-width="2.4" stroke-dasharray="5 4"/>`;
draw+=line([center,end],TEAL,2.4)+text(755,506,"135°",13,TEAL,700)+text(690,557,"45°",12,AMBER,700);
draw+=text(855,531,"Before · Valve Collar",13,INK,650)+text(855,554,"After · Seat-back and Cup",13,INK,650);
draw+=text(605,635,"Registered transverse direction. The Wall and actual Return still require",13,GRAY)+text(605,659,"same-occurrence support and the signed original-to-Door mate at FIVE.",13,GRAY);
draw+=text(25,729,`Native geometry · ${source.executable.slice(0,8)} · exact placed-chord evidence from public sources`,12,GRAY);
writeFileSync(new URL("plates/six-toward-five.svg",import.meta.url),
  `<svg xmlns="http://www.w3.org/2000/svg" width="1120" height="750" viewBox="0 0 1120 750" role="img" aria-labelledby="title"><title id="title">CR-291 Through SIX Toward FIVE</title><rect width="1120" height="750" fill="#f0f4e9"/><g font-family="system-ui, sans-serif">${draw}</g></svg>\n`);
const htmlURL=new URL("six-toward-five.html",import.meta.url);
const html=readFileSync(htmlURL,"utf8");
const slot=/(<script type="application\/json" id="cap-evidence">).*?(<\/script>)/s;
assert.match(html,slot);
writeFileSync(htmlURL,html.replace(slot,(_,a,b)=>a+JSON.stringify(result).replaceAll("<","\\u003c")+b));
