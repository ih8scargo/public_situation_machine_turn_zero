import { add, box, center, pitch, sub, times, yaw } from "./model.mjs";
import { canvas } from "./scene.mjs";
import { boxOf } from "./operating.mjs";

export function drawOperating(container, data, model, pose, control, probe) {
  const {assembly, joint, datum, route, circularFold} = model;
  const focus = {
    "ONE Machine":[center(data.world.eight),32,-34,-15],
    Framings:[center(boxOf(assembly.frames.flatMap(f=>f.face))),46,-23,-19],
    Approach:[center([joint.forward[0],route.cob]),48,-91,-6],
    Course:[center([route.aperture,route.tableRim,route.floor]),69,-34,-22]
  }[control.focus];
  const [origin,scale,angle,tilt] = focus;
  const reciprocal = control.regard === "reciprocal";
  const project = p => {
    const [x,y] = pitch(yaw(sub(p,origin),angle + (reciprocal ? 180 : 0)),tilt);
    return [390 + x*scale,252 - y*scale];
  };
  const d = canvas(container,project,null);
  const frameOnly = control.focus==="Framings";
  const approachOnly = control.focus==="Approach";
  const courseOnly = control.focus==="Course";
  const overview = control.focus==="ONE Machine";
  const wire = (b,style) => box(b).forEach(path=>d.trace(path,style));
  const labelAt = (p,text,offset=[0,.13,0]) => d.label(add(p,offset),text,"caption");
  if (overview) {
    wire(data.world.eight,"enclosure");
    wire(data.world.six,"enclosure");
  }
  if (!frameOnly) {
    for (const [id,source] of Object.entries(route.stock)) {
      if (id==="cb:seat" && control.stock==="trial") for (const b of route.panRelief) wire(b,"stock");
      else wire(source.bounds,id==="cb:monitor" ? "plane" : "stock");
    }
  }
  if (!approachOnly && !courseOnly) {
    for (const [i,frame] of assembly.frames.entries()) {
      d.trace(frame.face, i===0 ? "plane" : "lift","framing",true);
      d.trace(frame.xt,"witness","framing");
      d.trace(frame.diagonals.A,"guide","framing");
      d.trace(frame.diagonals.B,"particular","framing");
      d.mark(frame.origin,"framing",4,"landmark");
      if (frameOnly) {
        labelAt(frame.xt[0], "XT", [0,.15,0]);
        labelAt(add(frame.origin,times(frame.up,2.9)),"Framing "+(i+1),[.15,0,0]);
      }
    }
    d.trace(assembly.ribbon.map(s=>s.point),"coil-material","framing");
    for (const footing of assembly.footings) d.trace(footing.platform,"lift","framing",true);
    d.trace(circularFold.rim,"guide","fold");
    d.trace(circularFold.fold,"particular","fold");
  }
  if (approachOnly || overview) {
    d.trace(joint.forward,"particular","joint");
    d.mark(joint.origin,"joint",5);
    d.mark(joint.forward.at(-1),"joint",5);
    d.trace(route.targets,"witness","sight");
    d.mark(route.cob,"sight",5,"secured");
    if (approachOnly) {
      labelAt(joint.forward.at(-1),"Human · retained NINTH");
      labelAt(route.cob,"COB · EIGHT, ZERO",[.10,.3,0]);
      labelAt(joint.origin,"Monitor articulation",[-.2,-.22,0]);
      labelAt(joint.constitutionalGroundward,"Seated-height intersection",[.13,-.2,0]);
      d.trace(joint.upturned,"guide","joint",true);
    }
    for (const shoe of datum.shoes) {
      const pedal = shoe.side==="L" ? control.foot==="left" : control.foot==="right";
      d.trace(shoe.pad,pedal ? "lift" : "plane","foot",true);
    }
    d.mark(datum.contact,"foot",4);
    d.trace([datum.contact,datum.sacral,datum.neck,datum.head],"body","foot");
  }
  if (!frameOnly && !approachOnly) {
    d.trace(route.ribbon.map(s=>s.point),"guide","route");
    const active = route.ribbon.findIndex(s=>s.id===pose.material);
    if (active>=0) {
      d.trace(route.ribbon.slice(0,active+1).map(s=>s.point),pose.refusal ? "refusal" : "witness","route");
      const selected = route.ribbon[active];
      d.trace(selected.vertices,"lift","route",true);
    }
    for (const g of route.gates) d.trace(g.aperture,"lift","route",true);
    if (courseOnly) {
      d.trace(route.fashioning.points,"particular","route");
      labelAt(route.aperture,"Crossing",[.03,.22,0]);
      labelAt(route.cage,"Cage",[.05,-.14,0]);
      labelAt(route.valve,"Valve",[-.28,-.20,0]);
      labelAt(route.tableRim,"Table receiver",[.15,.07,0]);
    }
    if (control.stock==="native") {
      for (const obstacle of route.native.refusals) d.mark(obstacle.hit,"route",7,"refusal");
    }
  }
  if (probe) {
    const first=assembly.frames[0];
    d.trace([first.face[0],first.face[1],first.face[3]],"tentative","probe",true);
    d.trace([probe.origin,probe.mouth],probe.prospective ? "witness" : "refusal","probe");
    d.mark(probe.mouth,"probe",5,probe.prospective ? "secured" : "refusal");
  }
  d.mark(pose.cob,"cob",6,pose.refusal ? "refusal" : "secured");
  d.show();
}
