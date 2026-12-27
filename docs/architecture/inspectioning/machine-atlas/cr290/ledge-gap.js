"use strict";

const get=id=>document.getElementById(id);
const data=JSON.parse(get("ledge-gap-evidence").textContent);
const inputs=Object.fromEntries(["regard","ledge-chart","ledge-course","ledge-position"].map(id=>[id,get(id)]));
const panes={ledge:get("from-ledge"),under:get("from-under")};
const defaults={regard:"ledge","ledge-chart":"A","ledge-course":"fixed","ledge-position":"500"};
const sign=(p,c)=>c==="B"?[p[0]+3,p[2]+5.02,.4-p[1]]:p;
const num=n=>Math.abs(n)<1e-9?"0":n.toFixed(6);
const point=p=>"("+p.map(num).join(", ")+")";
const metric=n=>(n>=0?"+":"")+num(n);
const sub=(a,b)=>a.map((n,i)=>n-b[i]);
const dot=(a,b)=>a.reduce((s,n,i)=>s+n*b[i],0);
const norm=p=>Math.hypot(...p);
const add=(a,b,n=1)=>a.map((v,i)=>v+n*b[i]);
const unit=p=>p.map(x=>x/norm(p));
const boxDistance=(p,[a,b])=>norm(p.map((n,i)=>Math.max(0,a[i]-n,n-b[i])));
const cutDistance=p=>Math.min(...data.cuts.map(cut=>{
  const [a,b,,d]=cut.corners, u=unit(sub(b,a)), v=unit(sub(d,a));
  const delta=sub(p,a);
  const clip=(x,limit)=>Math.min(Math.max(0,x),limit);
  const q=add(add(a,u,clip(dot(delta,u),.16)),v,clip(dot(delta,v),.04));
  return norm(sub(p,q));
}));
const paths={
  fixed:()=>[3,data.throat,-3],
  gap:t=>[3,data.throat+.8*(t-.5),-3],
  seat:t=>t<=.5?[3,.24+1.2*t,-2.35]:[3,.84+.65*Math.sin(Math.PI*(t-.5)),-3+.65*Math.cos(Math.PI*(t-.5))]
};
const vectorCross=([a,b,c],[d,e,f])=>[b*f-c*e,c*d-a*f,a*e-b*d];
const poseNames={fixed:"Held comparison at GAP throat",gap:"Centered archived GAP sweep",seat:"Separate prepared Seat sweep"};
const panelNames={ledge:"FROM the PRETENDING ledge",under:"FROM DOWN UNDER"};

function persist(focus) {
  const state=Object.fromEntries(Object.entries(inputs).map(([id,control])=>[id,control.value]));
  if(focus) state.focus=focus;
  try {sessionStorage.setItem("cr290-ledge-gap",JSON.stringify(state));} catch {}
}
function saved() {
  try {return JSON.parse(sessionStorage.getItem("cr290-ledge-gap")||"{}");} catch {return {};}
}
function restore() {
  const state=saved();
  for(const [id,control] of Object.entries(inputs))control.value=state[id]||defaults[id];
  if(state.focus && inputs[state.focus])inputs[state.focus].focus({preventScroll:true});
  render();
}

function drawMotion(p, course, readings) {
  const svg=get("ledge-motion");
  const element=(name,attrs,parent=svg)=>{
    const node=document.createElementNS("http://www.w3.org/2000/svg",name);
    for(const [key,value] of Object.entries(attrs)) node.setAttribute(key,value);
    parent.append(node);
    return node;
  };
  const center=course==="seat"?[3,.86,-2.7]:[3,data.throat,-3];
  const ratio=course==="seat"?76:155;
  svg.replaceChildren();
  for (const [i,[key,view]] of Object.entries(Object.entries(data.views))) {
    const screenX=180+360*Number(i);
    const forward=unit(sub(center,view.origin));
    const across=unit(vectorCross(forward,[0,1,0]));
    const up=vectorCross(across,forward);
    const xy=value=>{
      const delta=sub(value,center);
      return [screenX+ratio*dot(delta,across),100-ratio*dot(delta,up)];
    };
    const defs=element("defs",{});
    const clip=element("clipPath",{id:"ledge-motion-"+key},defs);
    element("rect",{x:screenX-157,y:23,width:314,height:145},clip);
    const group=element("g",{"clip-path":"url(#ledge-motion-"+key+")"});
    const path=(values,color,width,dash="")=>element("polyline",{
      points:values.map(value=>xy(value).join(",")).join(" "),fill:"none",stroke:color,
      "stroke-width":width,"stroke-dasharray":dash
    },group);
    if(course==="seat") {
      const [a,b]=data.stock.pan;
      path([[3,a[1],a[2]],[3,b[1],a[2]],[3,b[1],b[2]],[3,a[1],b[2]],[3,a[1],a[2]]],"#08736c",2);
      path(data.seat.path,"#92550c",2,"5 4");
    } else {
      for(const cut of data.cuts)path([...cut.corners,cut.corners[0]],"#08736c",3);
      path([paths.gap(0),paths.gap(1)],"#92550c",1.3,"5 4");
      path(data.contact.map(y=>[3,y,-3]),"#a13247",2,"2 4");
    }
    const [cx,cy]=xy(p);
    const hidden=readings[key].includes("hides");
    element("circle",{cx,cy,r:ratio*data.radius,fill:"none",stroke:hidden?"#a13247":"#92550c",
      "stroke-width":2,"stroke-dasharray":"4 3"},group);
    element("circle",{cx,cy,r:4,fill:hidden?"#a13247":"#08736c"},group);
    element("text",{x:screenX,y:15,"text-anchor":"middle"}).textContent=panelNames[key];
  }
  element("line",{x1:360,x2:360,y1:9,y2:182,stroke:"#9db4a8"});
  element("text",{x:360,y:182,"text-anchor":"middle"}).textContent=
    "Matched orientation scale · marker is the passive center · dashed outline is the full envelope";
}

function render() {
  const chart=inputs["ledge-chart"].value, course=inputs["ledge-course"].value;
  const t=Number(inputs["ledge-position"].value)/1000;
  const focus=inputs.regard.value;
  const p=paths[course](t);
  const paneMargin=boxDistance(p,data.stock.pan)-data.radius;
  const clearance=course==="seat"?paneMargin:cutDistance(p)-data.radius;
  const fixed=course==="fixed";
  inputs["ledge-position"].disabled=fixed;
  get("position-label").textContent=fixed?"Held throat position":"Sweep position · "+Math.round(t*100)+"%";
  const readings={};
  for(const [id,view] of Object.entries(data.views)){
    const sight=course==="seat"?"Sight of this Seat comparison is unmeasured":
      view.sight.groups.some(([a,b])=>a<=p[1]&&p[1]<=b)?"Retained Footing hides the center":
        "Center sight clear of the retained Footing";
    readings[id]=sight;
    const panel=panes[id];
    panel.dataset.active=String(id===focus);
    panel.querySelector(".ledge-sight").textContent=sight+".";
    panel.querySelector(".ledge-origin").textContent="Detached origin "+point(sign(view.origin,chart))+" · shared center "+point(sign(p,chart))+".";
  }
  drawMotion(p,course,readings);
  const passage=clearance<=0?"passive envelope contact":"positive passive clearance";
  const text=panelNames[focus]+" · "+poseNames[course]+" · chart "+chart+". "+
    readings[focus]+". "+passage+". Same Purchase and datum held.";
  if(get("ledge-status").textContent!==text)get("ledge-status").textContent=text;
  const contact=data.contact.map(y=>sign([3,y,-3],chart));
  const edges=["Wall L inner","Wall R inner"].map(key=>point(sign(data.pointIds[key],chart))).join(" ↔ ");
  const rows=[["Current passive center",point(sign(p,chart))+" EX-TENT"],
    ["Narrow inner edges",edges],["Signed clearance",metric(clearance)+" EX-TENT · "+(course==="seat"?"bare Pan":"both historical cut rectangles")],
    ["First stock contact",course==="seat"?"The separate bare Pan comparison remains clear":point(contact[0])+" EX-TENT"],
    ["First visible limit",course==="seat"?"Seat sight at this comparison is unmeasured":
      "Ledge-side sight reaches retained face 177 at "+point(sign([3,data.views.ledge.sight.first.interval[0],-3],chart))+"."],
    ["Actual loaded passage","Oriented loaded envelope, same-occurrence ledge support and mounted OAG walls remain unmeasured"],
    ["Return","Restore the fixed pose under the same registered chart and Regard, with the same Purchase, prior FOUR and held authority."]];
  get("ledge-detail").replaceChildren(...rows.flatMap(([label,value])=>{
    const dt=document.createElement("dt"), dd=document.createElement("dd");
    dt.textContent=label;dd.textContent=value;return [dt,dd];
  }));
}
function gallery() {
  const rows=document.createDocumentFragment();
  for(const door of data.camera.gallery) {
    const row=document.createElement("tr");
    const pocket=p=>(p.native.directed?"Prepared directed":"Directed miss")+" · "+(p.receiver?
      "scoped native receiver":"receiver absent")+(p.shell<0?" · shell excess "+num(-p.shell):"");
    const yes=hit=>hit?.sorted?"finite hit":"miss";
    const forward=[yes(door.opening),...door.pockets.map(p=>yes(p.transported))];
    [door.id,...door.pockets.map(pocket),"Opening / P1 / P2: "+forward.join(" / "),
      metric(door.depthDifference)].forEach((value,i)=>{
      const cell=document.createElement(i===0?"th":"td");
      if(i===0)cell.scope="row";
      cell.textContent=value;row.append(cell);
    });
    rows.append(row);
  }
  get("ledge-gallery").replaceChildren(rows);
}
Object.entries(inputs).forEach(([id,control])=>{
  control.addEventListener(id==="ledge-position"?"input":"change",()=>{persist(id);render();});
});
for(const link of document.querySelectorAll(".camera-header a,.camera-nav a")) {
  link.addEventListener("click",()=>persist(saved().focus));
}
get("ledge-return").addEventListener("click",()=>{
  inputs["ledge-course"].value="fixed";
  inputs["ledge-position"].value="500";
  inputs.regard.focus({preventScroll:true});
  persist("regard");render();
});
gallery();
window.addEventListener("pageshow",restore);
