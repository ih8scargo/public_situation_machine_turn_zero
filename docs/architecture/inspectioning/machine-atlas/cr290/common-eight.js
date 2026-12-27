"use strict";
const get=id=>document.getElementById(id);
const data=JSON.parse(get("common-eight-evidence").textContent);
const fields=["door","pocket","operation","view","chart","direction","zoom","x","y","z","azimuth","elevation"];
const controls=Object.fromEntries(fields.map(id=>[id,get("eight-"+id)]));
const defaults={door:"2",pocket:"1",operation:"own",view:"comparison",chart:"A",direction:"forward",zoom:"1",
  x:"0",y:".1",z:"0",azimuth:"18.435",elevation:"0"};
const operationNames={own:"Linear ray from H",angular:"Angular HALF from H",moved:"Moved origin at M",
  centered:"Centered ray from M",axis:"H–M–C axis",pretend:"Virtual viewpoint"};
const sign=([x,y,z],c)=>c==="B"?[x+3,z+5.02,.4-y]:[x,y,z];
const sub=(a,b)=>a.map((x,i)=>x-b[i]);
const add=(a,b,t=1)=>a.map((x,i)=>x+t*b[i]);
const dot=(a,b)=>a.reduce((sum,x,i)=>sum+x*b[i],0);
const cross=([x,y,z],[a,b,c])=>[y*c-z*b,z*a-x*c,x*b-y*a];
const signedVector=([x,y,z],c)=>c==="B"?[x,z,-y]:[x,y,z];
const norm=p=>Math.hypot(...p);
const unit=p=>p.map(x=>x/norm(p));
const epsilon=1e-9;
const num=n=>n===null||n===undefined?"—":Math.abs(n)<1e-9?"0":n.toFixed(6);
const point=p=>p?"("+p.map(num).join(", ")+")":"Unavailable";
const az=([x,,z])=>Math.atan2(x,z)*180/Math.PI;
const detail=get("eight-detail");
const inspection=JSON.parse(get("eight-bearing-inspection").textContent);
const currentReading=()=>Object.fromEntries(fields.map(k=>[k,controls[k].value]));
let lastReading=defaults, entering=null, lastFocus="door";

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
function saveReading(focus=lastFocus){
  try{sessionStorage.setItem("cr291-eight-reading",JSON.stringify({reading:currentReading(),focus,entering}));}catch{}
}
function openReading(reading,focus){
  for(const k of fields)controls[k].value=reading[k]??defaults[k];
  lastReading=currentReading();
  lastFocus=controls[focus]?focus:"door";
  if(controls[focus])controls[focus].focus({preventScroll:true});
  render();
}
function restore(){
  const state=getSaved();
  entering=state.entering||null;
  openReading(state.reading||state,state.focus);
}

function planeCut(origin,direction,[a,b,,d]){
  const u=sub(b,a),v=sub(d,a),n=unit(cross(u,v));
  const side=dot(direction,n);
  if(Math.abs(side)<epsilon)return {state:"Parallel to plane"};
  const t=dot(sub(a,origin),n)/side;
  const p=add(origin,direction,t), offset=sub(p,a);
  const uv=[dot(offset,u)/dot(u,u),dot(offset,v)/dot(v,v)];
  const horizontal=Math.min(uv[0],1-uv[0])*norm(u);
  const vertical=Math.min(uv[1],1-uv[1])*norm(v);
  const margin=Math.min(horizontal,vertical);
  let state="Forward finite opening";
  if(t< -epsilon)state="Plane extension behind origin";
  else if(t<=epsilon)state="Plane at origin";
  else if(margin< -epsilon)state="Forward plane outside opening";
  else if(margin<=epsilon)state="Forward ordered edge";
  return {p,t,uv,horizontal,vertical,side,state};
}

function planShell(origin,dir){
  const [lo,hi]=data.face;
  const candidates=[0,2].flatMap((axis,i)=>{
    if(Math.abs(dir[axis])<epsilon)return [];
    return [lo[i],hi[i]].map(edge=>(edge-origin[axis])/dir[axis]);
  }).sort((a,b)=>a-b);
  for(const t of candidates){
    const p=add(origin,dir,t);
    if(t>epsilon && p[0]>=lo[0]-epsilon && p[0]<=hi[0]+epsilon && p[2]>=lo[1]-epsilon && p[2]<=hi[1]+epsilon)return {point:p,t};
  }
  return null;
}

function monitorCut(origin,dir){
  const [low,high]=inspection.monitorBounds;
  let enter=-Infinity,exit=Infinity;
  for(const [i,start] of origin.entries()){
    if(Math.abs(dir[i])<epsilon){
      if(start<low[i]||start>high[i])return null;
      continue;
    }
    const one=(low[i]-start)/dir[i],two=(high[i]-start)/dir[i];
    enter=Math.max(enter,Math.min(one,two));
    exit=Math.min(exit,Math.max(one,two));
  }
  if(exit<Math.max(enter,0))return null;
  const t=Math.max(0,enter);
  return {t,point:add(origin,dir,t)};
}

function selected(door,pocket,op,view){
  if(op==="pretend"){
    const values=["x","y","z","azimuth","elevation"].map(k=>controls[k].valueAsNumber);
    if(values.some(v=>!Number.isFinite(v))||Math.abs(values[4])>90)return null;
    const [x,y,z,az,el]=values,[a,e]=[az,el].map(x=>x*Math.PI/180);
    const from=add(door.own.from,[x,y,z]);
    const dir=[Math.sin(a)*Math.cos(e),Math.sin(e),Math.cos(a)*Math.cos(e)];
    return {from,dir,name:operationNames.pretend,drawAhead:true};
  }
  if(view!=="comparison"){
    const target=view==="light"?pocket.center:view==="camera-shell"?door.Q:door.camera.target;
    const from=view==="light"?data.light:door.camera.from;
    return {from,target,dir:unit(sub(target,from)),
      name:view==="light"?"Aimed Light":view==="camera-shell"?"TABLE Camera toward Q":"TABLE Camera toward D"};
  }
  if(op==="axis")return {from:door.own.from,dir:unit(sub(data.axisTrial.shell.point,door.own.from)),name:operationNames.axis};
  const config=door[op];
  return config?{from:config.from,dir:config.ray,name:operationNames[op]}:null;
}

function renderPlot(door,pocket,ray,zoom){
  const drawing=get("eight-drawing");
  drawing.replaceChildren();
  const create=(tag,attrs,container=drawing)=>{
    const node=document.createElementNS("http://www.w3.org/2000/svg",tag);
    for(const [key,value] of Object.entries(attrs))node.setAttribute(key,value);
    container.append(node);return node;
  };
  const txt=(title,attrs,container)=>create("text",attrs,container).textContent=title;
  const defs=create("defs",{});
  const [lo,hi]=data.face;
  const stock=[[lo[0],0,lo[1]],[hi[0],0,lo[1]],[hi[0],0,hi[1]],[lo[0],0,hi[1]],[lo[0],0,lo[1]]];
  const initial=ray?.from||door.own.from;
  const flat=ray?Math.hypot(ray.dir[0],ray.dir[2]):0;
  const along=flat>epsilon?[ray.dir[0]/flat,0,ray.dir[2]/flat]:door.own.ray;
  const plane=ray?.opening?.p, shell=ray?.shell?.point;
  const extent=Math.max(5,plane?Math.abs(ray.opening.t):0,shell?ray.shell.t:0);
  const [dotted,green,rose]=["#8d9f94","#08736c","#a13247"];
  for(const [i,heading,center] of [[0,"Native plan · XZ",181],[1,"Elevation along the entered bearing",540]]){
    const clip=create("clipPath",{id:"eight-clip-"+i},defs);
    create("rect",{x:center-171,y:28,width:342,height:195},clip);
    const picture=create("g",{"clip-path":"url(#eight-clip-"+i+")"});
    const factor=Math.min(17,138/extent)*zoom;
    const project=p=>i===0
      ?[center+(p[0]-(data.M[0]+initial[0])/2)*factor,117-(p[2]-(data.M[1]+initial[2])/2)*factor]
      :[center+dot(sub(p,initial),along)*factor,182-p[1]*12*zoom];
    const line=(points,color,dash="")=>create("polyline",{
      points:points.map(p=>project(p).join(",")).join(" "),fill:"none",stroke:color,"stroke-width":2,"stroke-dasharray":dash},picture);
    const mark=(label,p,color,dy=-7)=>{
      const [cx,cy]=project(p);
      create("circle",{cx,cy,r:3.5,fill:color},picture);
      const left=cx>center+92;
      txt(label,{x:cx+(left?-5:5),y:cy+dy,"text-anchor":left?"end":"start"},picture);
    };
    if(i===0)line(stock,dotted);
    else line([add([initial[0],0,initial[2]],along,-40),add([initial[0],0,initial[2]],along,40)],dotted);
    line([...door.ordered,door.ordered[0]],"#7b968e");
    line([...pocket.ordered,pocket.ordered[0]],"#a48254","3 4");
    if(ray){
      line([initial,shell||add(initial,ray.dir,4.6)],green);
      if(ray.drawAhead)line([initial,add(initial,ray.dir,Math.max(9,ray.shell?.t+2||0))],"#896b9b","3 3");
      if(plane){
        const behind=ray.opening.t< -epsilon;
        line([initial,plane],behind?rose:green,behind?"5 4":"2 3");
        mark(behind?"Plane behind":"Door plane",plane,behind?rose:green,14);
      }
      if(shell)mark("Forward shell",shell,green);
      if(ray.monitor)mark("Monitor",ray.monitor.point,"#9b4400",23);
      mark("Origin",initial,"#182d33");
    }
    mark("Seat",door.own.from.map((v,j)=>j===1?1:v),"#92550c",14);
    if(i===1)mark("TABLE Camera",door.camera.from,"#896b9b");
    txt(heading,{x:center,y:17,"text-anchor":"middle"});
  }
  create("path",{d:"M360,26 V224",stroke:"#9db4a8"});
  txt("Solid green · forward shell course   /   Dashed rose · plane behind the entered origin",{x:18,y:247});
}

function render(){
  const choice=k=>controls[k].value;
  const door=data.gallery[Number(choice("door"))-1];
  const pocket=door.pockets[Number(choice("pocket"))-1];
  const mode=choice("operation"),view=choice("view"),chart=choice("chart");
  const proposal=mode==="pretend";
  get("eight-pretend").hidden=!proposal;
  controls.view.disabled=proposal;
  const ray=selected(door,pocket,mode,view);
  const reverse=choice("direction")==="reverse";
  if(ray){
    ray.opening=planeCut(ray.from,ray.dir,door.ordered);
    ray.pocketing=planeCut(ray.from,ray.dir,pocket.ordered);
    ray.shell=planShell(ray.from,ray.dir);
    ray.monitor=monitorCut(ray.from,ray.dir);
  }
  const why=door.index===2?(pocket.index===1 ?
    " Light reaches Pocketing ONE from the wrong side." : " The Eye meets opaque Monitor before Pocketing TWO."):"";
  const read=ray?(ray.opening.state+". "+(reverse?"Read back toward the origin.":"Read forward.")):"";
  const title="Door "+door.name+" · You are still seated at the Horse Stanchion. ";
  const summary=title+(ray?ray.name+". "+read:proposal?"Enter a complete virtual origin and aim.":"Angular HALF is appointed at the even Doors.")+
    why+(door.nativeReceipts?" Door ONE keeps its own receipts.":" Directed receiver absent.");
  if(get("eight-status").textContent!==summary)get("eight-status").textContent=summary;
  const anchor=p=>point(p?sign(p,chart):null);
  const course=(end,t)=>{
    if(!end||!ray)return "No endpoint";
    const [first,last]=reverse?[end,ray.from]:[ray.from,end];
    return anchor(first)+" → "+anchor(last)+" · "+(t>epsilon?"+":"")+num(t)+" EX-TENT from entered origin";
  };
  const uvm=r=>point(r.uv)+" · jamb "+num(r.horizontal)+" · vertical "+num(r.vertical)+" EX-TENT · signed side "+num(r.side);
  const rows=[
    ["Held Seat and Q",anchor([data.H[0],1,data.H[1]])+" · "+anchor(door.Q)],
    ["Entered origin",ray?anchor(ray.from):"—"],
    ["Named operation",ray?ray.name:"Choose a valid comparison"],
    ["Entered forward direction",ray?point(signedVector(ray.dir,chart))+" · "+(Math.hypot(ray.dir[0],ray.dir[2])>epsilon?num(az(ray.dir))+"° azimuth":"vertical")+" · "+num(Math.asin(Math.max(-1,Math.min(1,ray.dir[1])))*180/Math.PI)+"° elevation":"—"],
    ["Aimed target",ray?.target?anchor(ray.target)+" · "+num(norm(sub(ray.target,ray.from)))+" EX-TENT":"—"],
    ["Forward shell endpoint",ray?.shell?course(ray.shell.point,ray.shell.t):"No forward plan shell"],
    ["Selected Door plane endpoint",ray?course(ray.opening.p,ray.opening.t)+" · "+ray.opening.state:"—"],
    ["Ordered Door incidence",ray?uvm(ray.opening):"—"],
    ["Selected Pocketing",ray?course(ray.pocketing.p,ray.pocketing.t)+" · "+ray.pocketing.state+" · "+uvm(ray.pocketing):"—"],
    ["Registered Monitor along this ray",ray?.monitor?course(ray.monitor.point,ray.monitor.t):"No forward Monitor cut in this comparison"],
    ["Prepared stock and optics",anchor(pocket.center)+" · shell margin "+num(pocket.shell)+" · signed Light "+num(pocket.signedLight)+" EX-TENT"],
    ["Receiving scope",door.nativeReceipts?"Existing Door ONE locative readings. Mounted support remains open.":"Prepared comparison. Directed receiving and mounted support remain open."],
    ["Return",ray?"Reverse from the chosen endpoint to "+anchor(ray.from)+". The held Seat and authorized Particular stay in place.":"Choose a comparison to read its Return."]
  ];
  detail.replaceChildren(...rows.flatMap(([key,value])=>{
    const dt=document.createElement("dt"),dd=document.createElement("dd");
    dt.textContent=key;dd.textContent=value;return [dt,dd];
  }));
  renderPlot(door,pocket,ray,Number(choice("zoom")));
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

for(const entry of inspection.places){
  row(get("eight-register-places"),[entry.name,point(entry.A),point(entry.B)]);
}
for(const entry of inspection.offices){
  row(get("eight-register-offices"),[entry.id+" · "+entry.title,entry.disposition,entry.limit]);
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
  control.addEventListener("change",()=>{
    if(!entering)entering={reading:lastReading,focus:name};
    lastReading=currentReading();
    lastFocus=name;
    saveReading();
    render();
  });
}
for(const link of document.querySelectorAll(".camera-header a,.camera-nav a")){
  link.addEventListener("click",()=>saveReading());
}
get("eight-hold-view").addEventListener("click",()=>{
  entering={reading:currentReading(),focus:lastFocus};
  saveReading();
  render();
});
get("eight-return").addEventListener("click",()=>{
  const prior=entering||{reading:lastReading,focus:lastFocus};
  entering=null;
  openReading(prior.reading,prior.focus);
  saveReading();
});
get("eight-reset").addEventListener("click",()=>{
  if(!entering)entering={reading:lastReading,focus:lastFocus};
  openReading(defaults,"door");
  saveReading();
});
get("wall-door").addEventListener("change",showWall);
get("wall-condition").addEventListener("change",showWall);
window.addEventListener("pageshow",restore);
showWall();
