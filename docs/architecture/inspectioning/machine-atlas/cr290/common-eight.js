"use strict";
const get=id=>document.getElementById(id);
const data=JSON.parse(get("common-eight-evidence").textContent);
const fields=["door","pocket","operation","view","chart","direction","zoom"];
const controls=Object.fromEntries(fields.map(id=>[id,get("eight-"+id)]));
const defaults={door:"2",pocket:"1",operation:"own",view:"comparison",chart:"A",direction:"forward",zoom:"1"};
const operationNames={own:"Linear ray from H",angular:"Angular HALF from H",moved:"Moved origin at M",
  centered:"Centered ray from M",axis:"H–M–C axis"};
const sign=([x,y,z],c)=>c==="B"?[x+3,z+5.02,.4-y]:[x,y,z];
const sub=(a,b)=>a.map((x,i)=>x-b[i]);
const norm=p=>Math.hypot(...p);
const num=n=>n===null||n===undefined?"—":Math.abs(n)<1e-9?"0":n.toFixed(6);
const point=p=>p?"("+p.map(num).join(", ")+")":"Unavailable";
const az=([x,,z])=>Math.atan2(x,z)*180/Math.PI;
const detail=get("eight-detail");

function option(parent,n,title){
  const o=document.createElement("option");o.value=n;o.textContent=title;parent.append(o);
}
for(const d of data.gallery) option(controls.door,d.index,"Door "+d.name);
for(let i=0;i<data.wallComparisons.length;i++){
  const w=data.wallComparisons[i];
  option(get("wall-door"),i,w.fromDoor+" → "+w.toDoor);
}
get("wall-door").value="3";

function getSaved(){
  try{return JSON.parse(sessionStorage.getItem("cr291-eight-reading")||"{}");}
  catch{return {};}
}
function saveReading(focus){
  const obj=Object.fromEntries(fields.map(k=>[k,controls[k].value]));
  if(focus)obj.focus=focus;
  try{sessionStorage.setItem("cr291-eight-reading",JSON.stringify(obj));}catch{}
}
function restore(){
  const state=getSaved();
  for(const k of fields){
    controls[k].value=state[k]||defaults[k];
    if(!controls[k].value)controls[k].value=defaults[k];
  }
  if(state.focus&&controls[state.focus])controls[state.focus].focus({preventScroll:true});
  render();
}

function renderPlot(door,ray,zoom) {
  const drawing=get("eight-drawing");
  drawing.replaceChildren();
  const create=(tag,attrs,container=drawing)=>{
    const node=document.createElementNS("http://www.w3.org/2000/svg",tag);
    for(const [key,value] of Object.entries(attrs))node.setAttribute(key,value);
    container.append(node);return node;
  };
  const def=create("defs",{}),clip=create("clipPath",{id:"eight-plot-clip"},def);
  create("rect",{x:15,y:15,width:690,height:178},clip);
  const picture=create("g",{"clip-path":"url(#eight-plot-clip)"});
  const position=p=>[360+22*(p[0]-data.M[0])*zoom,105-19*(p[2]-data.M[1])*zoom];
  const line=(points,color,dash="")=>create("polyline",{
    points:points.map(p=>position(p).join(",")).join(" "),fill:"none",
    stroke:color,"stroke-width":2,"stroke-dasharray":dash},picture);
  const mark=(label,p,color)=>{
    const [cx,cy]=position(p);
    create("circle",{cx,cy,r:4,fill:color},picture);
    create("text",{x:cx+7,y:cy-6},picture).textContent=label;
  };
  const [a,b]=data.face;
  line([[a[0],0,a[1]],[b[0],0,a[1]],[b[0],0,b[1]],[a[0],0,b[1]],[a[0],0,a[1]]],"#7b968e");
  line(door.ordered.concat([door.ordered[0]]),"#08736c");
  mark("H",[data.H[0],1.63,data.H[1]],"#182d33");
  mark("M",[data.M[0],1.63,data.M[1]],"#92550c");
  mark("Q",door.Q,"#08736c");
  mark("D",door.center,"#3d6969");
  mark("C",door.camera.from,"#92550c");
  if(ray?.start&&ray.end){
    line([ray.start,ray.end],ray.read?.state==="outside"?"#a13247":"#08736c","5 4");
    mark("Selected cut",ray.end,ray.read?.state==="outside"?"#a13247":"#08736c");
  }
  create("text",{x:18,y:213}).textContent="Native plan · H remains fixed · chart changes the signed coordinates below";
}

function selected(door,pocket,op,view){
  if(view==="camera")return {start:door.camera.from,end:door.camera.target,name:"TABLE Camera toward D",
    read:data.threeBearings[door.index-1].cameraCut};
  if(view==="camera-shell")return {start:door.camera.from,end:door.Q,name:"TABLE Camera toward Q",
    read:{state:"shell mark",t:norm(sub(door.Q,door.camera.from))}};
  if(view==="light")return {start:data.light,end:pocket.center,name:"Aimed Light",read:{state:"signed arrival "+num(pocket.signedLight)}};
  if(op==="axis")return {start:door.own.from,end:data.axisTrial.shell.point,name:operationNames[op],
    read:data.axisTrial.cuts.find(x=>x.door===door.name).cut};
  const row=door[op];
  if(!row)return null;
  return {start:row.from,end:row.opening.p||row.shell.point,name:operationNames[op],read:row.opening};
}

function render(){
  const choice=k=>controls[k].value;
  const door=data.gallery[Number(choice("door"))-1];
  const pocket=door.pockets[Number(choice("pocket"))-1];
  const mode=choice("operation"),view=choice("view"),chart=choice("chart");
  const ray=selected(door,pocket,mode,view);
  const reverse=choice("direction")==="reverse";
  const fullName="Door "+door.name;
  const location=fullName+" · You are still seated at the Horse Stanchion.";
  const why=door.index===2?(pocket.index===1 ?
    " Light reaches Pocketing ONE from the wrong side." :
    " Pocketing TWO has a prepared directed pair and the Eye encounters opaque Monitor first."):"";
  const summary=location+(ray?" "+ray.name+" · "+ray.read.state+".":" Angular HALF is appointed at the even Doors.")+
    why+(door.nativeReceipts?" Native Door ONE keeps its own receipts.":" Directed receiver absent.");
  if(get("eight-status").textContent!==summary)get("eight-status").textContent=summary;
  const ordered=ray?(reverse?[ray.end,ray.start]:[ray.start,ray.end]).map(p=>sign(p,chart)):[null,null];
  const rows=[
    ["Own Seat and Q",point(sign([data.H[0],1,data.H[1]],chart))+" · "+point(sign(door.Q,chart))],
    ["Origin → cut",point(ordered[0])+" → "+point(ordered[1])],
    ["Named operation",ray?ray.name:"Angular HALF requires an even Door"],
    ["Native bearing",ray?num(az(sub(ray.end,ray.start)))+"° from +Z toward +X":"—"],
    ["Finite cut",ray?point(ray.read.uv)+" · parameter "+num(ray.read.t)+" · jamb margin "+num(ray.read.horizontal)+" EX-TENT":"—"],
    ["Signed direction",ray?point(sub(ordered[1],ordered[0])):"—"],
    ["Selected Pocketing",point(sign(pocket.center,chart))+" · signed Light "+num(pocket.signedLight)+" EX-TENT"],
    ["Return",ray?"Reverse the same signed displacement and recover "+point(ordered[0])+".":"Choose an even Door to measure its angular HALF."]
  ];
  detail.replaceChildren(...rows.flatMap(([key,value])=>{
    const dt=document.createElement("dt"),dd=document.createElement("dd");
    dt.textContent=key;dd.textContent=value;return [dt,dd];
  }));
  renderPlot(door,ray,Number(choice("zoom")));
}

function row(root,values){
  const tr=document.createElement("tr");
  values.forEach((value,i)=>{
    const el=document.createElement(i===0?"th":"td");
    if(i===0)el.scope="row";
    el.textContent=value;tr.append(el);
  });
  root.append(tr);
}
for(const d of data.gallery.filter(d=>d.angular)){
  row(get("eight-halves"),[d.name,num(az(d.own.ray))+"°",num(az(d.angular.ray))+"°",
    num(d.angular.opening.uv[0]),num(d.angular.opening.horizontal)]);
}
for(const d of data.opposites.slice(0,4)){
  row(get("eight-opposites"),[d.from+" ↔ "+d.to,point(d.q),num(d.offset),num(d.orderedScore.maximum)]);
}

for(const d of data.threeBearings){
  row(get("eight-bearing-table"),[d.door,num(d.H)+"°",num(d.M)+"°",num(d.C)+"°",num(d.cameraDepthMinusLight)]);
}

function showWall(){
  const row=data.wallComparisons[Number(get("wall-door").value)];
  const condition=get("wall-condition").value;
  const choices={
    pair:"Outward cut is at target; reverse returns from the same face point with opposite signed incidence. A mounted same-occurrence mate is still required.",
    outward:"Outward ray reaches the finite target. No reciprocal or directed receipt follows from that endpoint alone.",
    return:"Reverse starts on the face. Its parameter is zero, with the opposed signed incidence, and the native H is recovered.",
    exchange:"Exchanging the vectors without moving to their respective origins puts the face at t=−1 from H. The proper return starts on the face.",
    origin:"The TABLE Camera also reaches that face point, from an origin "+num(row.cameraSubstitution.shift)+" EX-TENT away. A shifted origin supplies no owning HERE.",
    face:"Reversing the ordered face flips the incidence from "+num(row.outward.side)+" to "+num(row.reversedFace.side)+
      " and changes u from "+num(row.outward.uv[0])+" to "+num(row.reversedFace.uv[0])+". The world point is fixed.",
    substitute:"The face center inverts with zero residual and is "+num(row.substitutionError)+" EX-TENT away from the off-center point. Point identity is required.",
    owner:"A foreign owner or Seat occasion cannot borrow the held Cross or original scoped derivative.",
    withdrawn:"The authorized original and its placement datum are unavailable to the withdrawn reader. No authored fifth_point is produced."
  };
  get("wall-case").textContent=row.fromDoor+" → "+row.toDoor+" · Detached face point "+point(row.point)+". "+choices[condition];
}

for(const [name,control] of Object.entries(controls)){
  control.addEventListener("change",()=>{saveReading(name);render();});
}
for(const link of document.querySelectorAll(".camera-header a,.camera-nav a")) {
  link.addEventListener("click",()=>saveReading(getSaved().focus));
}
get("eight-return").addEventListener("click",()=>{
  for(const k of fields)controls[k].value=defaults[k];
  controls.door.focus({preventScroll:true});saveReading("door");render();
});
get("wall-door").addEventListener("change",showWall);
get("wall-condition").addEventListener("change",showWall);
window.addEventListener("pageshow",restore);
showWall();
