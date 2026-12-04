import { add, pitch, sub, times, yaw } from "./model.mjs";

const original=Object.freeze({yaw:-34,pitch:-18,zoom:1,distance:20,x:0,y:0,center:null,projection:"volume"});
const wrap=a=>((a+180)%360+360)%360-180;
const clamp=(value,lo,hi)=>Math.min(hi,Math.max(lo,value));

export function makeRoundabout(svg, defaultCenter, refresh, prefix, {width=780,height=520,starting={},enabled=()=>true} = {}) {
  let state={...original,...starting};
  const defaultState=()=>({...original,...starting});
  const pointers=new Map();
  const btn=id=>document.getElementById(prefix+"-"+id);
  const notify=()=>{describe();refresh();};
  function change(dx,dy,pan) {
    state.projection="volume";
    if (pan) {state.x+=dx;state.y+=dy;}
    else {state.yaw=wrap(state.yaw+dx*.48);state.pitch=wrap(state.pitch+dy*.48);}
    notify();
  }
  function zoom(factor) {
    state.zoom=clamp(state.zoom*factor,.28,8);
    notify();
  }
  function approach(factor) {
    state.projection="volume";
    state.distance=clamp(state.distance*factor,.48,70);
    notify();
  }
  function describe() {
    for (const attr of ["yaw","pitch","zoom","distance"]) svg.dataset[attr]=String(state[attr]);
    svg.dataset.center=(state.center ?? defaultCenter).join(",");
    svg.dataset.eye=add(state.center ?? defaultCenter,yaw(pitch([0,0,state.distance],-state.pitch),-state.yaw)).join(",");
    svg.dataset.pan=[state.x,state.y].join(",");
    btn("projection").value=state.projection;
    btn("bearing").textContent=state.projection==="volume" ?
      Math.round(state.yaw)+"° ROUNDABOUT · "+Math.round(state.pitch)+"° elevation · distance "+state.distance.toFixed(2)+" extents · "+Math.round(state.zoom*100)+"%" :
      "Flat "+state.projection+" · "+Math.round(state.zoom*100)+"%";
  }
  svg.addEventListener("pointerdown",event=>{
    if (!enabled(event)||![0,1].includes(event.button)) return;
    pointers.set(event.pointerId,{x:event.clientX,y:event.clientY,pan:event.shiftKey||event.button===1});
    svg.setPointerCapture(event.pointerId);
  });
  svg.addEventListener("pointermove",event=>{
    const last=pointers.get(event.pointerId);
    if (!last) return;
    const dx=event.clientX-last.x, dy=event.clientY-last.y;
    if (!dx&&!dy) return;
    if (pointers.size===2) {
      const other=[...pointers.values()].find(p=>p!==last);
      const before=Math.hypot(last.x-other.x,last.y-other.y);
      const after=Math.hypot(event.clientX-other.x,event.clientY-other.y);
      if (before>5 && after>5) approach(before/after);
    } else if (pointers.size===1) {
      if (last.pan) {
        const ratio=width/svg.getBoundingClientRect().width;
        change(dx*ratio,dy*ratio,true);
      } else change(dx,dy,false);
    }
    last.x=event.clientX;
    last.y=event.clientY;
  });
  const done=event=>pointers.delete(event.pointerId);
  svg.addEventListener("pointerup",done);
  svg.addEventListener("pointercancel",done);
  svg.addEventListener("lostpointercapture",done);
  svg.addEventListener("wheel",event=>{
    if (!enabled(event)) return;
    event.preventDefault();
    const delta=clamp(event.deltaY*(event.deltaMode===1 ? 16 : 1)/550,-.55,.55);
    if (event.ctrlKey) zoom(Math.exp(-delta));
    else approach(Math.exp(delta));
  },{passive:false});
  svg.addEventListener("keydown",event=>{
    if (!enabled(event)) return;
    const dirs={ArrowLeft:[-20,0],ArrowRight:[20,0],ArrowUp:[0,-20],ArrowDown:[0,20]};
    if (dirs[event.key]) change(...dirs[event.key],event.shiftKey);
    else if (["=","+"].includes(event.key)) zoom(1.18);
    else if (event.key==="-") zoom(1/1.18);
    else if (event.key==="PageUp") approach(.83);
    else if (event.key==="PageDown") approach(1/.83);
    else if (event.key==="Home") reset();
    else return;
    event.preventDefault();
  });
  btn("plus").addEventListener("click",()=>zoom(1.18));
  btn("minus").addEventListener("click",()=>zoom(1/1.18));
  btn("approach").addEventListener("click",()=>approach(.78));
  btn("withdraw").addEventListener("click",()=>approach(1/.78));
  btn("home").addEventListener("click",reset);
  btn("projection").addEventListener("change",event=>{state.projection=event.target.value;notify();});
  function reset() {state=defaultState();notify();}
  function focus(center) {state={...original,center,distance:center ? 5 : original.distance};notify();}
  describe();
  function align(center,direction,reciprocal=false, distance) {
    const [x,y,z]=direction;
    const degrees=180/Math.PI;
    state={...original,center,distance:distance??5,zoom:distance ? state.zoom : original.zoom,projection:"volume",
      yaw:wrap(-Math.atan2(x,z)*degrees-(reciprocal?180:0)),
      pitch:-Math.atan2(y,Math.hypot(x,z))*degrees};
    notify();
  }
  function projection(scale=48,reciprocal=false) {
    const origin=state.center ?? defaultCenter;
    const angles={front:[0,0],plan:[0,90],section:[-90,0]};
    const [angle,tilt]=angles[state.projection] ?? [state.yaw,state.pitch];
    const vol=state.projection==="volume";
    const heading=angle+(reciprocal?180:0);
    svg.dataset.eye=add(origin,yaw(pitch([0,0,state.distance],-tilt),-heading)).join(",");
    const rotate=p=>pitch(yaw(sub(p,origin),heading),tilt);
    const near=.12;
    const depth=p=>state.distance-rotate(p)[2];
    const project=p=>{
      const [x,y,z]=rotate(p);
      const d=state.distance-z;
      if (vol && d<near-1e-8) return null;
      const gain=scale*state.zoom*(vol ? original.distance/d : 1);
      return [width/2+state.x+x*gain,height/2+state.y-y*gain];
    };
    project.clip=(a,b)=>{
      if (!vol) return [a,b];
      const da=depth(a), db=depth(b);
      if (da<near && db<near) return null;
      if (da>=near && db>=near) return [a,b];
      const intersection=add(a,times(sub(b,a),(near-da)/(db-da)));
      return da<near ? [intersection,b] : [a,intersection];
    };
    return project;
  }
  return {reset,focus,align,projection,pan:(x,y)=>change(x,y,true),offset:()=>({...state}),restore(offset){state={...offset};notify();}};
}

export function cameraControls(prefix) {
  const host=document.getElementById(prefix+"-camera");
  const control=(id,tag,text)=>{
    const n=document.createElement(tag);
    n.id=prefix+"-"+id;
    n.textContent=text;
    return n;
  };
  const flat=control("projection","select","");
  flat.setAttribute("aria-label","Flat or volumetric Presentationing");
  flat.append(...[["volume","Volumetric"],["front","Flat · front"],["plan","Flat · plan"],["section","Flat · section"]]
    .map(([value,name])=>Object.assign(document.createElement("option"),{value,textContent:name})));
  const plus=control("plus","button","Magnify"), minus=control("minus","button","Reduce");
  const home=control("home","button","Machine center");
  const approach=control("approach","button","Approach"), withdraw=control("withdraw","button","Withdraw");
  for (const button of [plus,minus,home,approach,withdraw]) button.type="button";
  const help=control("help","p","Drag or use arrows to PIVOT. Shift-drag pans. Scroll, pinch or use Page Up/Down to approach or withdraw. Use + and − to magnify.");
  help.className="muted";
  host.append(flat,approach,withdraw,plus,minus,home,control("bearing","output",""),help);
}
