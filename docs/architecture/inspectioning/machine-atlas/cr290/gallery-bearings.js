"use strict";
const get=id=>document.getElementById(id);
const data=JSON.parse(get("gallery-bearings-evidence").textContent);
const fields=["bearing-door","bearing-pocket","bearing-regard","bearing-chart","bearing-side","bearing-zoom"];
const defaults=["2","1","eye","A","forward","1"];
const choices=Object.fromEntries(fields.map((id,i)=>[id,{element:get(id),default:defaults[i]}]));
const labels={eye:"Seated Eye",camera:"TABLE Camera",light:"Aimed Light",transport:"Transported TWO bearing"};
const sign=([x,y,z],c)=>c==="B"?[x+3,z+5.02,.4-y]:[x,y,z];
const num=n=>Math.abs(n)<1e-9?"0":n.toFixed(6);
const signed=n=>(n>0?"+":"")+num(n);
const point=values=>values?"("+values.map(num).join(", ")+")":"Unavailable";
const norm=p=>Math.hypot(...p);
const sub=(a,b)=>a.map((x,i)=>x-b[i]);
const add=(a,b,t=1)=>a.map((x,i)=>x+t*b[i]);
const unit=a=>a.map(x=>x/norm(a));
const average=points=>points[0].map((_,i)=>points.reduce((s,p)=>s+p[i],0)/points.length);

for(const d of data.metrics){
  const option=document.createElement("option");
  option.value=d.index;
  option.textContent="Door "+d.name;
  choices["bearing-door"].element.append(option);
}
function value(id){return choices["bearing-"+id].element.value;}
function stored(){
  try{return JSON.parse(sessionStorage.getItem("cr290-gallery-bearing")||"{}");}
  catch{return {};}
}
function remember(focus){
  const state=Object.fromEntries(fields.map(k=>[k,choices[k].element.value]));
  if(focus)state.focus=focus;
  try{sessionStorage.setItem("cr290-gallery-bearing",JSON.stringify(state));}catch{}
}
function restore(){
  const state=stored();
  for(const [id,{element,default:initial}] of Object.entries(choices)){
    element.value=state[id]||initial;
    if(!element.value)element.value=initial;
  }
  if(state.focus&&choices[state.focus])choices[state.focus].element.focus({preventScroll:true});
  render();
}
function row(table,entries){
  const el=document.createElement("tr");
  entries.forEach((content,i)=>{
    const col=document.createElement(i===0?"th":"td");
    if(i===0)col.scope="row";
    col.textContent=content;
    el.append(col);
  });
  table.append(el);
}

function coverage(p){
  return (p.directed?"Prepared directed optics":"Directed miss")+" · shell "+signed(p.shell)+" EX-TENT";
}
function tables(){
  data.metrics.forEach(d=>{
    row(get("bearing-measures"),[d.name,point(d.q),num(d.fromH)+"° / "+num(d.fromM)+"°",
      d.faces.join(" and "),num(d.cut)+" / "+signed(d.delta),d.outside.join(" / ")+" of 4 each"]);
    row(get("bearing-receivers"),[d.name,coverage(d.pockets[0]),coverage(d.pockets[1]),d.receipts?
      "Native locative and later successor reopen":"Directed receiver absent at both"]);
  });
  data.pixels.forEach((s,i)=>row(get("bearing-scale"),[["ZERO","HALF","ONE"][i],
    num(s.native_space),num(s.intrinsic),num(s.atNarrowScale)]));
}

function optical(door,pocket,mode){
  const start=mode==="camera"?data.fixed.camera:mode==="light"?data.fixed.light:data.fixed.eye;
  if(mode==="transport"){
    const dir=data.twoBearing;
    const p=pocket.transport.t ? add(start,dir,pocket.transport.t) : null;
    return {start,end:p||pocket.center,label:pocket.transport.hit?"Finite prepared target":"Finite transported sight misses"};
  }
  if(mode==="light")return {start,end:pocket.center,label:"Light signed arrival "+signed(pocket.signedLight)+" EX-TENT"};
  if(mode==="camera")return {start,end:door.center,label:"Aimed TABLE Camera "+num(door.cameraRange)+" EX-TENT"};
  return {start,end:door.eyeHit,label:"Seated finite opening "+num(door.eyeRange)+" EX-TENT"};
}

function draw(door,pocket,mode,trip,zoom){
  const svg=get("bearing-move");
  const make=(name,attrs,parent=svg)=>{
    const node=document.createElementNS("http://www.w3.org/2000/svg",name);
    Object.entries(attrs).forEach(([key,v])=>node.setAttribute(key,v));parent.append(node);return node;
  };
  svg.replaceChildren();
  const defs=make("defs",{});
  const selected=trip[1];
  const nameInfo=[["Native plan · XZ",182,[door.q[0],0,door.q[1]],p=>[p[0],p[2]],22],
    ["Elevation along the selected ray",538,selected,p=>[0,p[1]],22]];
  nameInfo.forEach(([title,screenX,center,coordinates,ratio],i)=>{
    const clip=make("clipPath",{id:"g03-plot-"+i},defs);
    make("rect",{x:screenX-166,y:27,width:332,height:188},clip);
    const clipped=make("g",{"clip-path":"url(#g03-plot-"+i+")"});
    let direction=null;
    if(i===1)direction=unit([trip[1][0]-trip[0][0],0,trip[1][2]-trip[0][2]]);
    const local=p=>{
      const d=sub(p,center);
      const [a,b]=coordinates(d);
      return [screenX+(i===0?a:(d[0]*direction[0]+d[2]*direction[2]))*ratio*zoom,
        118-b*ratio*zoom];
    };
    const path=(points,color,dash="")=>make("polyline",{
      points:points.map(p=>local(p).join(",")).join(" "),fill:"none",stroke:color,
      "stroke-width":2,"stroke-dasharray":dash
    },clipped);
    const mark=(p,color)=>{
      const [cx,cy]=local(p);
      make("circle",{cx,cy,r:4,fill:color},clipped);
    };
    if(i===0){
      const [lo,hi]=data.shell;
      path([[lo[0],0,lo[1]],[hi[0],0,lo[1]],[hi[0],0,hi[1]],
        [lo[0],0,hi[1]],[lo[0],0,lo[1]]],"#6f8d84");
      path([[data.M[0],0,data.M[1]],[door.q[0],0,door.q[1]]],"#92550c","4 4");
      mark([door.q[0],0,door.q[1]],"#a13247");
      for(const p of [data.fixed.seat,data.fixed.camera])mark(p,"#182d33");
    } else path(door.ordered.concat([door.ordered[0]]),"#6f8d84");
    path(pocket.ordered.concat([pocket.ordered[0]]),"#92550c","4 4");
    path(trip,"#08736c");trip.forEach(p=>mark(p,"#08736c"));
    make("text",{x:screenX,y:17,"text-anchor":"middle"}).textContent=title;
  });
  make("line",{x1:360,x2:360,y1:18,y2:212,stroke:"#9db4a8"});
  make("text",{x:360,y:228,"text-anchor":"middle"}).textContent="The geometry stays native while selecting chart or Return.";
}

function render(){
  const door=data.metrics[Number(value("door"))-1];
  const pocket=door.pockets[Number(value("pocket"))-1];
  const mode=value("regard"),chart=value("chart"),reverse=value("side")==="inverse";
  const ray=optical(door,pocket,mode);
  const trip=reverse?[ray.end,ray.start]:[ray.start,ray.end];
  const status=door.index===2&&mode==="camera"?
    "You are still seated at the Horse Stanchion. Door TWO is ahead. The TABLE Camera sees the center from above.":
    "Horse Stanchion held. Door "+door.name+" · "+labels[mode]+".";
  const pocketText=door.index===2?(pocket.index===1?
    "Pocketing ONE: Light arrives on the wrong side at finite CENTER.":
    "Pocketing TWO: prepared directed pair. The Eye first meets opaque Monitor.") :
    "Pocketing "+pocket.index+" · "+(pocket.directed?"prepared directed pair":"directed optical miss")+".";
  const statement=status+" "+pocketText+(door.receipts?"":" Ordinary receiver absent.");
  if(get("bearing-status").textContent!==statement)get("bearing-status").textContent=statement;
  const shell=door.delta<0?"EIGHT before the center by "+num(-door.delta):"Door center before EIGHT by "+num(door.delta);
  const start=sign(trip[0],chart), end=sign(trip[1],chart);
  const rows=[
    ["Held Seat and Post",point(sign(data.fixed.seat,chart))+" · "+point(sign(data.fixed.post[0],chart))+" → "+point(sign(data.fixed.post[1],chart))],
    ["Origin → target",point(start)+" → "+point(end)+" · "+ray.label],
    ["Entered sight direction",point(unit(sub(end,start)))+" · "+num(norm(sub(end,start)))+" EX-TENT"],
    ["Native Q and shell",point(door.q)+" · "+door.faces.join(" and ")+" · "+shell+" EX-TENT"],
    ["Pocketing",point(sign(pocket.center,chart))+" · Gallery shell margin "+signed(pocket.shell)+" EX-TENT."],
    ["Source",door.source+" · known material scope "+(door.receipts?"two distinct Door ONE receipts":"receiving office unavailable")],
    ["Inverse","Recover "+point(start)+" by subtracting the displacement. The fixed Seat, original authoring scope and elected Purchase remain held."]
  ];
  get("bearing-detail").replaceChildren(...rows.flatMap(([label,text])=>{
    const a=document.createElement("dt"),b=document.createElement("dd");
    a.textContent=label;b.textContent=text;return [a,b];
  }));
  draw(door,pocket,mode,trip,Number(value("zoom")));
}
fields.forEach(k=>choices[k].element.addEventListener("change",()=>{remember(k);render();}));
for(const a of document.querySelectorAll(".camera-header a,.camera-nav a"))a.addEventListener("click",()=>remember(stored().focus));
tables();
window.addEventListener("pageshow",restore);
