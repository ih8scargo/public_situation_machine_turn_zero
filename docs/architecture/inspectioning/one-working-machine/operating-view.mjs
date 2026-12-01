import { center } from "./model.mjs";
import { cameraControls, makeRoundabout } from "./roundabout.mjs";
import { operate, probe } from "./operating.mjs";
import { issuing } from "./refinement.mjs";
import { drawOperating } from "./operating-scene.mjs";

const el = id => document.getElementById(id);
const initial = Object.freeze({ focus:"ONE Machine",regard:"forward",stock:"trial",foot:"left",
  speed:"ordinary",pose:0,probe:"none",joint:"01" });
const vec = xyz => "(" + xyz.map(n=>+n.toFixed(6)).join(", ") + ")";
const number = n => +n.toFixed(6);
const sourceClass = {A:"Registered and demonstrated",B:"Furnished engineering trial",C:"Measured refusal"};
const option = (value,name) => Object.assign(document.createElement("option"),{value,textContent:name});

export function operatingView(data, register, schedule, readback) {
  const issue = issuing(data,register);
  const model = operate(data,register,{id:issue.id,width:issue.widthExtent,thickness:issue.thickness});
  const state = {...initial};
  const groups = new Map(schedule.map(item=>[item[0],item]));
  const joint = el("operating-joint");
  const posesList = el("operating-pose");
  joint.append(...schedule.map(([id,label])=>option(id,id+" · "+label)));
  let timer;
  let populated;
  cameraControls("operating");
  const scene=el("operating-scene");
  const camera=makeRoundabout(scene,center(data.world.eight),render,"operating");
  const focusPoint={"ONE Machine":null,Framings:model.assembly.frames[1].origin,Approach:model.joint.origin,Course:model.route.cage};
  const poses = () => state.stock==="native" ? model.nativePoses : model.poses;
  const active = () => poses()[state.pose];
  function nextPose(displacement) {
    const next = state.pose+displacement;
    return poses()[next]?.observationOnly ? next+displacement : next;
  }
  const q = () => state.probe==="inside" ? probe(model,.25,.25) :
    state.probe==="outside" ? probe(model,.8,.8) : null;

  function stop() {
    clearInterval(timer);
    timer = undefined;
  }
  function render() {
    if (el("operating-view").hidden) return;
    if (populated !== state.stock) {
      populated = state.stock;
      posesList.replaceChildren(...poses().map(p=>option(p.index,p.index+" · "+p.id)));
    }
    for (const key of Object.keys(initial)) el("operating-"+key).value = state[key];
    const pose = active();
    const group = groups.get(state.joint);
    const proof = q();
    scene.dataset.pose=pose.id;
    scene.dataset.material=pose.material ?? "";
    scene.dataset.acquired=String(pose.acquired);
    drawOperating(el("operating-marks"),data,model,pose,state,proof,camera);
    el("operating-scope").textContent = "Governed FROM HERE TOWARD THERE · " +
      (state.regard==="forward" ? "forward Regarding" : "reciprocal Regarding through the same records") +
      " · Human FROM NINTH retained · gold marker is the COB.";
    el("operating-current").textContent = pose.index+" · "+pose.id+" · "+pose.condition+" · "+pose.operation+
      " · "+pose.room;
    const sign = state.regard==="forward" ? 1 : -1;
    const within = index => index>=0 && index<poses().length;
    el("operating-back").disabled = !within(nextPose(-sign));
    el("operating-next").disabled = !within(nextPose(sign));
    el("operating-play").textContent = timer ? "Stop preview" :
      state.speed==="slow" ? "Play PRETEND slowly" : "Play trial";
    el("operating-probe-result").textContent = proof ? (proof.prospective ??
      "REFUSED · outside triangular WEDGING") + " · " + proof.reference +
      " · " + (proof.event?.conditional ?? "") + " · working extent " + number(proof.reach) : "Select a registered probe without moving material.";

    const trans = model.assembly.transitions.find(t=>t.id===pose.transition);
    const latter = state.stock==="native" ? model.route.native : model.route.installed;
    const frame = model.assembly.frames.find(f=>f.id===pose.frame);
    const [id,name,standing,,,office] = group;
    const rows = [["Operation",pose.operation],["Pose predecessor",pose.predecessor ?? "None · AT REST"],
      ["Registered Framing",frame.id],["Framing predecessor",frame.predecessor ?? "Origin"],
      ["World / local",vec(pose.world)+" / "+vec(pose.local)],
      ["FROM → TOWARD",vec(pose.from)+" → "+vec(pose.toward)],
      ["XT →",pose.XT.map(vec).join(" → ")],["YT / UP / OUT",[pose.YT,pose.UP,pose.OUT].map(vec).join(" / ")],
      ["Retained Human / COB",vec(model.joint.forward.at(-1))+" / "+vec(pose.cob)],
      ["Material",pose.material ?? "Retained geometry only"],["Trial disposition",pose.materialReadback.phase],["Application receipt, payout and acquisition","None"]];
    if (pose.observationOnly) rows.push(["Optional Regarding", "COB at EIGHT, ZERO through the open aperture · separate from the RE-STEP succession"]);
    if (trans) rows.push(["Signed TURN and displacement",trans.angle+"° about "+vec(trans.axis)+
      " · "+vec(trans.displacement)],["Inherited station interval","/"+trans.interval.join(" → /")],
      ...trans.landingings.map(landing=>[landing.office,landing.frame]));
    if (state.focus==="Approach" || (Number(id)>=6 && Number(id)<=11)) {
      rows.push(["Monitor articulation",number(model.joint.angle)+"° · axis "+vec(model.joint.axis)],
        ["Groundward / native Seat / sacral offset",vec(model.joint.constitutionalGroundward)+" / "+
          vec(model.datum.seat)+" / "+vec(model.datum.sacralFromContact)]);
    }
    if (Number(id)===11) {
      rows.push(...model.datum.shoes.map(shoe=>[
        (shoe.side==="L") === (state.foot==="left") ? "RE-STEPPING Pedal" : "THIS ONE FOOT-RESTINGING THING",
        (shoe.side==="L" ? "Left · " : "Right · ")+vec(shoe.heel)+" → "+vec(shoe.toe)
      ]));
    }
    if (Number(id)===2) rows.push(["Five ordered Relationings",model.orderedRelations.join(" → ")]);
    if (state.focus==="Course" || Number(id)>=13) {
      rows.push(["Swept separating margin",number(latter.minimumSeparatingMargin)+" extent · "+(latter.clear ? "bounded clear" : "refused")],
        ["LAST section at the Table","lowest "+number(model.route.support.lowest)+" · top "+number(model.route.support.top)],
        ["Operative level chart shift",number(model.route.level.fromLonghouse)+" in World Y · native supports retain their registers"]);
    }
    readback(name,sourceClass[standing],office,rows);
  }
  function move(direction, auto=false) {
    const displacement = state.regard==="forward" ? direction : -direction;
    const next = nextPose(displacement);
    if (next<0 || next>=poses().length) stop();
    else {
      state.pose=next;
      if (auto && active().refusal) stop();
    }
    render();
  }

  for (const key of Object.keys(initial)) {
    el("operating-"+key).addEventListener("change", event=>{
      stop();
      const value=event.target.value;
      const id=active().id;
      state[key]=key==="pose" ? Number(value) : value;
      const priorFocus=state.focus;
      if (key==="stock") {
        const match=poses().findIndex(p=>p.id===id);
        state.pose=match<0 ? poses().length-1 : match;
      }
      if (key==="joint") {
        const group=groups.get(value);
        state.focus=group[3];
        const match=poses().findIndex(p=>p.id===group[4]);
        if (match>=0) state.pose=match;
      }
      if(key==="focus"||priorFocus!==state.focus) camera.focus(focusPoint[state.focus]);
      else render();
    });
  }
  el("operating-back").addEventListener("click",()=>{stop();move(-1);});
  el("operating-next").addEventListener("click",()=>{stop();move(1);});
  el("operating-first-step").addEventListener("click",()=>{
    stop();
    state.pose=poses().findIndex(p=>p.operation==="RE-STEP trial");
    state.focus="Framings";
    state.joint="03";
    camera.focus(focusPoint.Framings);
  });
  el("operating-play").addEventListener("click",()=>{
    if (timer) stop();
    else {
      if (state.regard==="forward" && state.pose===poses().length-1) state.pose=0;
      if (state.regard==="reciprocal" && state.pose===0) state.pose=poses().length-1;
      timer=setInterval(()=>move(1,true),state.speed==="slow" ? 700 : 100);
    }
    render();
  });
  el("operating-home").addEventListener("click",()=>{state.focus="ONE Machine";render();});
  return {model,render,stop,reset:()=>{stop();Object.assign(state,initial);camera.reset();}};
}
