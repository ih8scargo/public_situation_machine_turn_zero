import {architecture} from "./seventeenth-d-turn.mjs";
import motor from "./motor-witness.json" with {type:"json"};
import filing from "../../../../priv/grounding/eighteenth/configurationings.json" with {type:"json"};
import letters from "../../constitutional-invariants/native-inscription.json" with {type:"json"};
import {cross,dot,sub,unit} from "./seventeenth-d-material.mjs";

export function directArrival() {
  const pose=architecture.anatomy.find(item=>item.id==="medium-up");
  const {seat,sacral,monitor,eye}=motor.composition;
  const native=architecture.common.planes.find(plane=>plane.id==="monitor-native-here-face");
  const stock=architecture.common.optics.monitor.stock;
  const axes=monitor.axes;
  // The perpendicular seated comparison uses UP and forward at the sacral
  // purchase. The anatomical back landmark remains the recorded medium point.
  const perpendicular=unit(cross(axes[1],axes[2]));
  const separation=dot(sub(native.origin,seat),native.normal);
  const monitorStock=[stock.high[0]-stock.low[0],stock.high[1]-stock.low[1]];
  const viewing=[2,10].map(feet=>({feet,horizontalAngle:2*Math.atan(1/feet)*180/Math.PI}));
  return {
    id:"direct-arrival/medium-1",medium:pose.id, settings:pose.settings,
    seat,sacral,hips:pose.hips,eye,mediumEye:pose.eye,backLandmark:pose.landmarks.back,
    backComparison:{origin:sacral,basis:[axes[1],axes[2]],normal:perpendicular},
    monitor:{id:native.id,origin:native.origin,stock:monitorStock,normal:native.normal,
      seatOffset:separation,perpendicularResidual:dot(native.normal,perpendicular)},
    viewing:{exampleWidthFeet:2,distances:viewing,turn:null},
    perch:filing.things.ninth.point,apron:filing.folding,landinging:filing.things.landinging.point,
    cob:filing.things.cob,inscription:{version:letters.version,source:letters.source,letters:letters.letters},
    evidence:{pose:pose.source,monitor:"motor-witness.json#/composition/monitor and Seventeenth D native monitor plane",
      filed:filing.revision,scope:"Registered perpendicular reference comparison. Anatomical mounting and physical calibration YELLOW."}
  };
}
