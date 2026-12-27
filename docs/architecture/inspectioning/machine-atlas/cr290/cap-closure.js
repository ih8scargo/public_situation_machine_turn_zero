"use strict";
const get=id=>document.getElementById("closure-"+id);
const data=JSON.parse(get("evidence").textContent);
const defaults={door:"6",pocket:"1",course:"normal",chart:"A",direction:"forward",view:"seated",fold:"before"};
const controls=Object.fromEntries(Object.keys(defaults).map(key=>[key,get(key)]));
const storage="cr291-k05-closure";
const names={6:"SIX",5:"FIVE"};
const phases={".38":"HOLDING IN STANDING",".39":"PRETEND at .39"};
const position=([x,y,z],chart)=>chart==="B"?[x+3,z+5.02,.4-y]:[x,y,z];
const vector=([x,y,z],chart)=>chart==="B"?[x,z,-y]:[x,y,z];
const number=(n,d=6)=>Math.abs(n)<1e-9?"0":n.toFixed(d);
const print=p=>"("+p.map(x=>number(x)).join(", ")+")";
const diff=(a,b)=>a.map((x,i)=>x-b[i]);
let depth=".39", last=defaults, entry=null, draftStart=null, focusName="door";
const reading=()=>Object.fromEntries(Object.entries(controls).map(([key,c])=>[key,c.value]));
const snapshot=()=>({reading:reading(),depth,draftStart,focus:focusName});

function save(){
  try{sessionStorage.setItem(storage,JSON.stringify({now:snapshot(),entry}));}catch{}
}
function apply(s){
  depth=s.depth===".38"?".38":".39";
  draftStart=s.draftStart??null;
  for(const [key,input] of Object.entries(controls))input.value=s.reading[key]??defaults[key];
  last=reading();
  if(controls[s.focus]){
    focusName=s.focus;
    controls[s.focus].focus({preventScroll:true});
  }
  render();
}
function load(){
  let packet={};
  try{packet=JSON.parse(sessionStorage.getItem(storage)||"{}");}catch{}
  entry=packet.entry||null;
  apply(packet.now||{reading:defaults,depth:".39"});
}
function controlChange(name){
  if(!entry)entry={reading:last,depth,focus:name};
  last=reading();
  focusName=name;
  save();render();
}
function setDepth(change){
  if(!entry)entry=snapshot();
  if(depth!==change)draftStart=depth;
  depth=change;
  save();render();
}
function rowList(id,rows){
  get(id).replaceChildren(...rows.flatMap(([key,value])=>{
    const dt=document.createElement("dt"),dd=document.createElement("dd");
    dt.textContent=key;dd.textContent=value;return [dt,dd];
  }));
}

function screen(proposal, folded){
  const root=get("screen");
  root.replaceChildren();
  const node=(tag,attrs)=>{
    const el=document.createElementNS("http://www.w3.org/2000/svg",tag);
    for(const [key,value] of Object.entries(attrs))el.setAttribute(key,value);
    root.append(el);return el;
  };
  const xy=([x,y])=>[170+59*(x-3),283-59*(y-.4)];
  const outline=(p,stroke,dash="")=>node("polygon",{
    points:p.map(q=>xy(q).join(",")).join(" "),fill:"none",stroke,"stroke-width":2,"stroke-dasharray":dash
  });
  const label=(x,y,text)=>node("text",{x,y}).textContent=text;
  outline(data.ninth.parent,"#08736c");
  outline(data.ninth.readable.corners,"#8d550e");
  for(const stock of data.ninth.aperture)outline(stock,"#718575","4 4");
  const [cx,cy]=xy(proposal);
  node("circle",{cx,cy,r:6,fill:"#a23c52"});
  label(14,20,"NINTH Parent · native XY");
  label(34,109,"Readable Flat");
  label(182,110,"Finite opening");
  label(54,314,folded?"Projected Closure comparison":"Projected .39 comparison");
}

function render(){
  const s=reading();
  const row=data.rows.find(r=>r.door===Number(s.door)&&r.pocket===Number(s.pocket));
  const pair=row.operations[s.course];
  const forward=s.direction==="forward";
  const from=forward?pair.start:pair.finish;
  const toward=forward?pair.finish:pair.start;
  const current=depth===".38"?pair.finish:pair.start;
  const screenPoint=pair.projected[depth===".38"?1:0];
  const raised=pair.raised[depth===".38"?1:0];
  const optical=row.reaim.find(r=>r.key===s.view);
  const signed=p=>print(position(p,s.chart));
  const sourcePoint=row.lookup[0].original;
  const sameSeat=signed(data.ninth.seat);
  const numberOfView={
    seated:"Registered Eye",upper:"+.10 horizontal",clear:"+.13 horizontal",
    center:"+.13 to original center",inset:"+.13 to .09975 above center"
  }[s.view];
  const status=`${names[s.door]} Pocketing ${s.pocket}, chart ${s.chart}, ${forward?"forward":"return"}. ${phases[depth]}. The final .01 remains available for Particularizing. ${numberOfView}. ${optical.cap?"Seat-back encounter.":"Seat-back clear."} ${optical.finite.replaceAll("_"," ")}. TURN ZERO.`;
  if(get("status").textContent!==status)get("status").textContent=status;
  rowList("detail",[
    ["Held Seat and registered Eye",sameSeat+" · "+signed(data.ninth.eye)],
    ["Exact retained near cut",signed(sourcePoint)],
    ["Prepared Closure course",signed(from)+" → "+signed(toward)],
    ["Signed changed point",signed(current)+" · "+print(vector(diff(toward,from),s.chart))+" · "+number(pair.extent,9)+" EX-TENT"],
    ["Finite rear clearance",number(optical.rear,9)+" EX-TENT vertically on this sightline"],
    ["Selected face and Monitor",`U/V ${print(optical.uv)} · ${optical.monitor?"opaque Monitor cut reported":"no named Monitor cut"}`],
    ["The final hundredth","0.01 EX-TENT available. No debit, mounted receipt or consequential movement in this comparison."]
  ]);
  const depths=forward?row.lookup:row.lookup.slice().reverse();
  get("rows").replaceChildren(...depths.map(cut=>{
    const tr=document.createElement("tr");
    const values=[cut.depth.toFixed(2),signed(cut.original),signed(cut.raised),signed(cut.projection)];
    values.forEach((v,i)=>{
      const cell=document.createElement(i===0?"th":"td");
      if(i===0)cell.scope="row";
      cell.textContent=v;tr.append(cell);
    });
    return tr;
  }));
  screen(screenPoint,depth===".38");
  rowList("screen-reading",[
    ["Shown surface","NINTH parent Square · 4 × 4 EX-TENTS"],
    ["Raised and projected",signed(raised)+" → "+signed(screenPoint)],
    ["Direction on this view","YT TOWARD YT TOWARD HERE · reversible comparison"],
    ["Original Return","Undo +1.94 Z, reverse +90° about the FORE EDGE axis, and restore saved Eye height "+number(current[1])+" EX-TENT."],
    ["Available for Particularizing","0.01 EX-TENT. The owner’s Confirmationing requires a separate election."]
  ]);
  const f=data.folded;
  get("fold-read").textContent=`${f.id} · ${s.fold} ${signed(f[s.fold])}. Same moving face and signed basis. The installed hinge and the original-to-Door FIVE mate remain open.`;
}

for(const [name,control] of Object.entries(controls))control.addEventListener("change",()=>controlChange(name));
get("resolve").addEventListener("click",()=>setDepth(".38"));
get("renew").addEventListener("click",()=>setDepth(".39"));
get("cancel").addEventListener("click",()=>{if(draftStart)depth=draftStart;draftStart=null;save();render();});
get("keep").addEventListener("click",()=>{entry=snapshot();save();});
get("back").addEventListener("click",()=>{const prior=entry||snapshot();entry=null;apply(prior);save();});
get("reset").addEventListener("click",()=>{if(!entry)entry=snapshot();apply({reading:defaults,depth:".39",focus:"door"});save();});
window.addEventListener("pageshow",load);
