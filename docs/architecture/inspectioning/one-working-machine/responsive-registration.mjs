import {writeFileSync} from "node:fs";
import {composeFourteenthGeometry} from "./fourteenth-geometry.mjs";
import {architecture} from "./seventeenth-d-turn.mjs";
import {registeredTable} from "./seventeenth-d-architecture.mjs";
import atlas from "./composition.json" with {type:"json"};
import filing from "../../../../priv/grounding/eighteenth/configurationings.json" with {type:"json"};

const native=id=>atlas.things.find(t=>t.id===id);
export function responsiveRegistration() {
  const theatre=composeFourteenthGeometry().theatre;
  const cylinder=filing.things["lower-door"];
  const card=filing.things["pp-computer"];
  const door=(id,points,first,threshold,bearing,source)=>({
    id,points:points.slice(0,4),first,threshold,bearing,source,
    jamb:[points[0],points[3]],width:Math.hypot(...points[1].map((n,i)=>n-points[0][i])),
    height:Math.hypot(...points[3].map((n,i)=>n-points[0][i])),installed:null,
  });
  return {
    filing:filing.revision,
    table:filing.things.table,
    pointer:architecture.common.optics.nativePointing,
    floor:theatre.flooring, origin:theatre.doors[0].origin, mounting:theatre.fittedJambs,
    doors:theatre.doors.map(d=>door(d.id,d.corners,d.first,d.threshold,d.bearing,theatre.nativeAddress)),
    cylinder:door(cylinder.id,cylinder.paths[0],cylinder.point,cylinder.point,cylinder.bearing,cylinder.filing),
    screens:{
      side:3, basis:registeredTable.basis, source:card.filing, cabinet:native("pp-computer").paths,cabinetCenter:card.point,
      perch:filing.optical.perch.corners, hinge:[filing.folding.hinge,filing.folding.toward],
      apron:filing.folding.folded, down:filing.folding.down, here:filing.things["here-square"].paths[0],
      seating:filing.things.seat.point, mounted:null
    }
  };
}
if(process.argv.includes("--write")){
  writeFileSync("priv/grounding/eighteenth/responsive-registration.json",JSON.stringify(responsiveRegistration())+"\n");
}
