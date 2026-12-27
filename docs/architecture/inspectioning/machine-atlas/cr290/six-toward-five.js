"use strict";
const get=id=>document.getElementById(id);
const evidence=JSON.parse(get("cap-evidence").textContent);
const defaults={door:"5",pocket:"1",view:"seated",chart:"A",direction:"forward",station:"26",resolution:"8",phase:"before"};
const controls=Object.fromEntries(Object.keys(defaults).map(id=>[id,get("cap-"+id)]));
const sessionKey="cr291-six-toward-five";
const names=["ONE","TWO","THREE","FOUR","FIVE","SIX","SEVEN","EIGHT"];
const modes=Object.fromEntries(evidence.modes.map(({id,label})=>[id,label]));
const fmt=(n,places=6)=>Math.abs(n)<1e-9?"0":n.toFixed(places);
const chartPoint=([x,y,z],chart)=>chart==="B"?[x+3,z+5.02,.4-y]:[x,y,z];
const chartVector=([x,y,z],chart)=>chart==="B"?[x,z,-y]:[x,y,z];
const print=p=>"("+p.map(x=>fmt(x)).join(", ")+")";
const sub=(a,b)=>a.map((x,i)=>x-b[i]);
const add=(a,b,s=1)=>a.map((x,i)=>x+s*b[i]);
const norm=p=>Math.hypot(...p);
const unit=p=>p.map(x=>x/norm(p));
const dot=(a,b)=>a.reduce((sum,x,i)=>sum+x*b[i],0);
const reading=()=>Object.fromEntries(Object.entries(controls).map(([key,control])=>[key,control.value]));
let previous=defaults, heldView=null, focusName="door";

function options(control,rows){
  for(const [value,label] of rows){
    const option=document.createElement("option");
    option.value=value;option.textContent=label;control.append(option);
  }
}
options(controls.door,names.map((name,i)=>[i+1,"Door "+name]));
options(controls.view,evidence.modes.map(row=>[row.id,row.label]));
options(controls.station,evidence.stations.map(row=>[row.number,"Station "+row.number]));

function place(state,focus){
  for(const [k,control] of Object.entries(controls))control.value=state[k]??defaults[k];
  previous=reading();
  if(controls[focus]){
    focusName=focus;
    controls[focus].focus({preventScroll:true});
  }
  render();
}
function persist(){
  try{sessionStorage.setItem(sessionKey,JSON.stringify({reading:reading(),heldView,focus:focusName}));}catch{}
}
function load(){
  let saved;
  try{saved=JSON.parse(sessionStorage.getItem(sessionKey)||"{}");}catch{saved={};}
  heldView=saved.heldView||null;
  place(saved.reading||defaults,saved.focus);
}

function svg(view,reciprocal){
  const root=get("cap-drawing");
  root.replaceChildren();
  const make=(name,attrs,parent=root)=>{
    const item=document.createElementNS("http://www.w3.org/2000/svg",name);
    for(const [k,v] of Object.entries(attrs))item.setAttribute(k,v);
    parent.append(item);return item;
  };
  const label=(x,y,value)=>make("text",{x,y}).textContent=value;
  const dir=unit([view.dir[0],0,view.dir[2]]);
  const [lo,hi]=evidence.bounds;
  const low=[lo[0],lo[1],lo[2]],max=[hi[0],hi[1],hi[2]];
  const flat=[low,[max[0],lo[1],low[2]],max,[low[0],hi[1],max[2]],low];
  const endpoints=[view.start,view.point];
  const contact=view.cap?.forward;
  const span=norm(sub(view.point,view.start));
  const mids=[(view.start[0]+view.point[0])/2,(view.start[2]+view.point[2])/2];
  for(const [index,title] of ["Native plan · XZ","Section along the selected line"].entries()){
    const shift=index*380;
    label(shift+12,22,title);
    const scale=Math.min(110,240/Math.max(span,1.3));
    const [small,large]=[Math.min(view.start[1],view.point[1],lo[1])-.23,Math.max(view.start[1],view.point[1],hi[1])+.32];
    const vertical=184/(large-small);
    const xy=p=>index===0?[190+(p[0]-mids[0])*scale,141+(p[2]-mids[1])*scale]:
      [580+(dot(sub(p,view.start),dir)-span/2)*scale,232-(p[1]-small)*vertical];
    const path=(points,color,dash="")=>make("polyline",{points:points.map(p=>xy(p).join(",")).join(" "),fill:"none",stroke:color,"stroke-width":2.5,"stroke-dasharray":dash});
    const mark=(p,name,color,dy)=>{
      const [cx,cy]=xy(p);
      make("circle",{cx,cy,r:4,fill:color});
      label(cx+5,cy+dy,name);
    };
    if(index===0)path(flat,"#a23c52","4 3");
    else{
      const levels=[1.63,1.73,1.76];
      const nearRear=evidence.rows.find(r=>r.door===5).results.seated.cap.forward;
      const left=contact?.entryPoint??nearRear.entryPoint;
      const right=contact?.exitPoint??nearRear.exitPoint;
      path([[left[0],lo[1],left[2]],[right[0],lo[1],right[2]],[right[0],hi[1],right[2]],[left[0],hi[1],left[2]],[left[0],lo[1],left[2]]],"#a23c52");
      for(const y of levels)path([add([view.start[0],y,view.start[2]],dir,-1),add([view.start[0],y,view.start[2]],dir,1)],"#b6c8b8","3 4");
    }
    path(reciprocal?endpoints.slice().reverse():endpoints,"#08736c");
    mark(view.start,"Origin","#163133",-8);
    mark(view.point,"Target","#08736c",16);
    if(contact){
      mark(contact.entryPoint,"Bounds entry","#8d550e",-14);
      mark(contact.exitPoint,"Named rear","#a23c52",21);
    }
  }
  make("line",{x1:379,y1:25,x2:379,y2:250,stroke:"#95afa4"});
  label(12,260,"The drawing stays native. The selected chart signs the same points in the readback.");
}

function render(){
  const state=reading();
  const row=evidence.rows.find(r=>r.door===Number(state.door)&&r.pocket===Number(state.pocket));
  const ray=row.results[state.view];
  const reverse=state.direction==="reverse";
  const a=reverse?ray.point:ray.start,b=reverse?ray.start:ray.point;
  const point=p=>print(chartPoint(p,state.chart));
  const signed=n=>n>0?"+"+fmt(n):fmt(n);
  const displacement=print(chartVector(sub(b,a),state.chart));
  const cap=ray.cap;
  const opaque=state.view==="seated"&&row.opaqueMonitor;
  const scope=state.view.startsWith("raise")?" The Seat stays fixed during PRETEND.":" You are still seated at the Horse Stanchion.";
  const outcome=cap?(reverse?"Returning through the Seat-back rear, then the bounds entry.":"The line meets the Seat-back before the selected Pocketing."):
    opaque?"The native Eye read meets the opaque Monitor.":"Seat-back clear in this comparison.";
  const text=`Door ${names[row.door-1]}, Pocketing ${names[row.pocket-1]}. ${modes[state.view]}. ${outcome} ${ray.encounter.state}.${scope}`;
  if(get("cap-status").textContent!==text)get("cap-status").textContent=text;
  const cut=cap&&(reverse?cap.reverse:cap.forward);
  const capRows=cut?[
    [reverse?"Rear first on Return":"Bounds entry",point(cut.entryPoint)+" · "+signed(cut.entry)+" EX-TENT · "+cut.entryFaces.join(" / ")],
    [reverse?"Bounds entry on Return":"Named rear",point(cut.exitPoint)+" · "+signed(cut.exit)+" EX-TENT · "+cut.exitFaces.join(" / ")],
    ["Through bounds",fmt(cut.crossed)+" EX-TENT"],
    ["Rear signed incidence",signed((reverse?ray.returning:ray.rear).signed)+" along declared normal "+print(chartVector(evidence.back.normal,state.chart))+" · ordered winding gives the opposite sign"]
  ]:[["Seat-back","No cut on the clipped course"]];
  const readings=[
    ["Fixed Seat",point(evidence.seat)],
    ["Ordered course",point(a)+" → "+point(b)+" · "+fmt(ray.length)+" EX-TENT"],
    ["Signed displacement",displacement],
    ...capRows,
    ["Selected Pocketing plane",ray.encounter.state+" · U/V "+(ray.encounter.uv?print(ray.encounter.uv):"—")+" · signed shell margin "+signed(row.shell)+" EX-TENT"],
    ["Other registered stock",ray.stock.filter(x=>x.key!=="cb:seat-back").map(x=>x.key.replace("cb:","")+" at "+fmt((reverse?x.reverse:x.forward).entry)).join(" · ")||"No additional stock on this clipped course"],
    ["Optical office",opaque?"The ordinary Eye read names opaque Monitor.":state.view==="light"?"Independent directed Light arrival "+signed(row.opticalLight.signed)+" EX-TENT.":"Seat-back opacity remains open."],
    ["Receiving and support","The original Purchase still needs its signed receiving mate."],
    ["Signed inverse","Subtract the course displacement at "+point(b)+" to recover "+point(a)+"."]
  ];
  get("cap-detail").replaceChildren(...readings.flatMap(([k,v])=>{
    const dt=document.createElement("dt"),dd=document.createElement("dd");
    dt.textContent=k;dd.textContent=v;return [dt,dd];
  }));
  svg(ray,reverse);
  table(reverse);

  const station=evidence.stations.find(r=>r.number===Number(state.station));
  const letter=evidence.comparison.find(r=>r.divisions===Number(state.resolution));
  const capText=`Station ${station.number} → sample ${station.sample} → ${station.letter}. Placed point ${point(station.point)}. `;
  get("cap-letter-read").textContent=capText+(station.number===26? `At 7/24, snapping to ${fmt(letter.snap,3)} moves ${fmt(letter.snapError,9)} EX-TENT. The straight interval gives a residual of ${fmt(letter.linearError,9)} EX-TENT.`:
    `This occurrence uses its own address ${station.sample}/144. Exact I8 comparisons are at Station 26.`);
  get("cap-seams").textContent=reverse?"Reverse through L7→I8 at .28 and I8→C9 at .32. The two I8 Station addresses stay distinct.":
    "Descend through C9→I8 at .32 and I8→L7 at .28. The two N18 leading Toes at a common CENTER differ by "+fmt(evidence.toeGap,9)+" EX-TENT.";
  const u=evidence.trans.workshop[state.chart];
  const phase=state.phase==="before"
    ?"Before RE-STEPPING, the Valve Collar is the appointed comparison. The inherited direct gap is 3.860836 EX-TENT and tangent separation is 151.688535°."
    :"After RE-STEPPING, compare the Traversaling Seat-back and Sounding Cupping contacts independently. Each requires its own installed support.";
  get("cap-phase-read").textContent=phase+
    ` The Workshop U13 comparison gives CENTER ${print(u.center)} at ${fmt((reverse?u.reverse:u.forward).parameter)} of its signed course. The mounted Return Line remains open.`;
}

function table(reverse){
  const root=get("cap-stations");
  const rows=reverse?evidence.stations.slice().reverse():evidence.stations;
  root.replaceChildren(...rows.map(row=>{
    const tr=document.createElement("tr");
    const cells=[row.number,row.division,row.sample,fmt(row.bearing,2)+"°",fmt(row.rise,5),fmt(row.trial,5),row.letter];
    cells.forEach((v,i)=>{
      const cell=document.createElement(i===0?"th":"td");
      if(i===0)cell.scope="row";
      cell.textContent=v;tr.append(cell);
    });
    return tr;
  }));
}
for(const [key,control] of Object.entries(controls)){
  control.addEventListener("change",()=>{
    if(!heldView)heldView={reading:previous,focus:key};
    previous=reading();focusName=key;persist();render();
  });
}
get("cap-keep").addEventListener("click",()=>{heldView={reading:reading(),focus:focusName};persist();});
get("cap-return").addEventListener("click",()=>{
  const prior=heldView||{reading:previous,focus:focusName};
  heldView=null;place(prior.reading,prior.focus);persist();
});
get("cap-reset").addEventListener("click",()=>{
  if(!heldView)heldView={reading:previous,focus:focusName};
  place(defaults,"door");persist();
});
window.addEventListener("pageshow",load);
