import assert from "node:assert/strict";
import {readFileSync, writeFileSync} from "node:fs";
import {composeSeventeenthCQuarter} from "./seventeenth-c-quarter.mjs";
import {composeSeventeenthBSupport} from "./seventeenth-b-support.mjs";
import {targetRegistration} from "./engineering-storybooking/follow-the-material/steering/model.mjs";
import {sevenAt} from "./seventeenth-d-material.mjs";

const revision = "d9e483157e0600b0c3f9a4cce482adc8049966e9";
const root = new URL("../../../../", import.meta.url);
const atlas = "docs/architecture/inspectioning/one-working-machine/";
const priv = "priv/grounding/twentieth/";
const inputs = {
  composition: atlas + "composition.json",
  frames: atlas + "vamp-sources.json",
  card: priv + "card-sources.json",
  optical: atlas + "seventeenth-f-ledger.json",
  prior: priv + "continuing-relationings.json",
  squares: priv + "lawful-relationings.json",
  quarter: atlas + "seventeenth-c-quarter.mjs",
  returnBearing: atlas + "seventeenth-b-support.mjs",
  interpolation: atlas + "seventeenth-d-material.mjs",
  address: atlas + "seventeenth-purchase-authority.json",
  monitor: "priv/grounding/eighteenth/configurationings.json",
  landings: atlas + "motor-witness.json"
};
const read = path => JSON.parse(readFileSync(new URL(inputs[path], root), "utf8"));
const frames = read("frames"), registered = read("squares"), inheritance = read("prior");
const optical = read("optical"), card = read("card"), monitor = read("monitor");
const quarter = composeSeventeenthCQuarter(), cup = composeSeventeenthBSupport().returnBearing;
const stock = Object.fromEntries(read("composition").things.map(item => [item.id, item]));
const add = (a,b) => a.map((n,i) => n+b[i]);
const sub = (a,b) => a.map((n,i) => n-b[i]);
const scale = (a,s) => a.map(n => n*s);
const norm = a => Math.hypot(...a);
const unit = a => scale(a, 1/norm(a));
const dot = (a,b) => a.reduce((sum,n,i) => sum+n*b[i],0);
const pointAt = (segment,t) => add(segment[0],scale(sub(segment[1],segment[0]),t));
const close = corners => [...corners,corners[0]];
const {center: here, u, v, normal} = registered.squares[1];
const priorCenter = inheritance.wedging.center;
const pockets = quarter.pocketings.records.map(p => ({
  ...p,
  halfSpans: targetRegistration(p).halfSpans,
  basis: p.signedRay ? [
    [-p.signedRay[2],0,p.signedRay[0]], [0,1,0], scale(p.signedRay,-1)
  ] : null
}));
const {native, comparison} = registered.foot;
const fitting = optical.bridge.mount.support;
const footing = [native.at(-1),comparison.at(-1)];
const axle = [[fitting.pivot[0],fitting.low[1],fitting.pivot[2]],fitting.pivot];
const footingDirection = unit(sub(footing[1],footing[0]));
const axleDirection = unit(sub(axle[1],axle[0]));
const throat = frames.cross.center;
const slate = stock.slate;
const glass = frames.slate;
const pane = z => close([[glass[0][0],glass[0][1],z],[glass[1][0],glass[0][1],z],
  [glass[1][0],glass[1][1],z],[glass[0][0],glass[1][1],z]]);
const far = [throat[0],throat[1],glass[1][2]];
const mouth = stock.voice.anchor;
const shaft = cup.needle.nativeShaft;
const vA = unit(sub(shaft[1],shaft[0]));
const vB = registered.chart.basis[1];
const material = [0,.25,.5,.75,1].map(fraction => {
  const {corners, rigid, chordEdges, excursion} = sevenAt(fraction);
  return {fraction,corners,rigid,chordEdges,excursion};
});

// Split the inherited quarter-arc into half lengths in its analytical chart.
const arc = quarter.arcs.towardHere;
const length = arc.points.slice(1).reduce((sum, p,i) => sum+norm(sub(p,arc.points[i])),0);
const halfSections = [];
let previous = 0;
let walked = 0;
let section = [arc.points[0]];
for (let i=1;i<arc.points.length;i++) {
  const segment = [arc.points[i-1],arc.points[i]];
  const leg = norm(sub(segment[1],segment[0]));
  while (walked+leg >= previous+.5-1e-12) {
    const split = pointAt(segment, (previous+.5-walked)/leg);
    section.push(split);
    halfSections.push({extent:previous+.5, path:section});
    previous += .5;
    section = [split];
  }
  walked += leg;
  section.push(segment[1]);
}
const {landingings, interval} = frames.coil.transitions[0];
const result = {
  revision, inputs,
  questions: {
    rooming:"Where does THIS ONE CONSTITUTIONING HUMAN stand FROM, FROM HERE?",
    pocketing:"What stands UP for you FROM THERE, FROM OVER ACROSS HERE?",
    looking:"Of the Things standing UP for you AMONG Things standing OUTING AMONG WITH Things FROM HERE, what stands OUT for you AMONG those Things standing UP FOR your Regarding FROM HERE?"
  },
  wording:"UP BY ONE THROUGHBY OUT BY ONE",
  here: {center:here,basis:[u,v,normal],ground:registered.groundward,
    fromGround:sub(here,registered.groundward),seat:registered.seat,sacral:registered.pivot,wedging:priorCenter},
  pockets, address:read("address").pocketing, material,
  direction:{
    up:{bearing:axleDirection,from:registered.groundward,toward:registered.seat,reference:"Standing from Groundward through the Traversaling Seat"},
    out:{bearing:footingDirection,from:comparison[0],toward:comparison[1],reference:"Projectioning through the registered LONGHOUSE receiver"}
  },
  tongue:{
    footing,axle,footingDirection,axleDirection,
    rotation:{axis:[1,0,0],degrees:-45},
    chartSamples:[0,.5,1].map(t=>({t,footing:pointAt(footing,t),axle:pointAt(axle,t)})),
    pan:registered.threshold.pan,
    needle:{shaft,from:vA,reciprocal:vB,angle:-90,axis:[1,0,0],
      offCenter:cup.needle.oldResidual,installedFlip:null,receipt:null},
    cup:{center:cup.centers.rear,signedBearing:cup.axisOffers.centerAndLine.candidateNeedle,
      rail:quarter.needle.rail,local:cup.axisOffers.signedReference,centers:cup.centers}
  },
  seam:{
    half:0.5,totalSampleLength:length,halfSections,far,throat,
    quarterInterval:interval,eighth:read("squares").foot.coil.phase,
    farPlane:glass[1][2],nearPlane:glass[0][2],
    slatePlane:slate.frame.origin[2],perch:monitor.things.ninth.point,
    tenthCorner:null
  },
  slate:{
    center:slate.frame.origin,basis:slate.frame.axes,native:slate.paths,
    squareWitness:optical.observation[0].section.boundary,
    door:stock["gallery-door"].anchor,
    monitorPlane:throat[2],nearPlane:glass[0][2],farPlane:glass[1][2]
  },
  bellows:card.slice.map((section, i) => ({
    ...section,
    opening: optical.observation[i].aperture.opening,
    sight: optical.observation[i].regarding.line,
    comparator: optical.observation[i].comparator.line,
    nativeOcclusion: optical.observation[i].aperture.compareNative,
    rayFits: optical.observation[i].aperture.rayFits
  })),
  paths:{
    "c-slate":slate.paths,
    "c-seam":quarter.bars.native.paths,
    "c-slate-square":[optical.observation[0].section.boundary],
    "c-pane-near":[pane(glass[0][2])],
    "c-pane-far":[pane(glass[1][2])],
    "c-monitor":[registered.squares[2].boundary],
    "c-voice":stock.voice.paths,
    "c-mouth-to-slate":[[mouth,slate.frame.origin]],
    "c-cup":stock["cup-variance"].paths,
    "c-cup-rail":[[cup.centers.rear,cup.centers.lowerRailMidpoint],
      [cup.rail.from,cup.rail.toward]],
    "c-needle-origin":[shaft],
    "c-cage":stock.cage.paths,
    "c-bow":stock.bowstring.paths,
    "c-up-by":[[registered.groundward,registered.seat]],
    "c-out-by":[comparison],
    "c-axle-interval":[axle],
    "c-footing-interval":[footing],
    "c-two":[close(frames.cross.corners)],
    "c-four":[close(frames.crossing.corners)],
    "c-seam-quarter":[arc.points, quarter.arcs.overAcross.points, [far,throat]],
    "c-landinging":stock.landinging.paths,
    "c-landing-frames":landingings.map(row=>close(row.face))
  }
};
const jointDetails = {
  "ground-optical":["Slate Face and both finite Glass Panes are registered independently of originating HERE and the actual Monitor.",
    "c-slate","The native Slate center lies at Z −1.035, the Glass bounds at −1.034 and −1.025, and the Monitor at −1.000. The Slate reading advances by .010 to the far face and by .035 to the Monitor. Calibrated incidence and finite mounting need a survey.","composition"],
  "hinge-glass":["The retained Glass far face furnishes FROM Standing through the THREE SEAM and the signed quarter comparison. Its first finite half extent is available.",
    "c-seam-quarter","The .733052389 edge discrepancy survives. A finite hinge seat, the installed half-extent drive, optical correspondence and exact TENTH Segmentationing corner need source evidence.","quarter"],
  "occupied-mount":["The invariant Slate stands with the one embodied carrier, Seat, common sacral datum and reciprocal Cup reference.",
    "c-voice","Occupancy and supported joining across the Slate, Cup and common sacral bearing remain unmeasured. Native Pan station 24 still refuses at −.15 extent.","returnBearing"],
  "load-path":["The Tongue maps the Footing's signed interval to the native .94–1.04 axle/Pan comparison by oriented equal extent.",
    "c-axle-interval","The affine correspondence needs installed contact, a load path and clearance. It leaves the native Pan intact.","optical"],
  "field-side":["THIS ONE CONSTITUTIONING HUMAN furnishes field-side Appointmenting TOWARD YT through Voicing Boxing, Mouthing, Needle and Cage.",
    "c-voice","Need the occupied fit and the commissioned transfer from FROM material custody to a particular YT Standing.","composition"],
  "wedging-optical":["The retained WEDGING purchase and invariant Slate coordinate the TWO and FOUR sections, native Bellows and prospective corner interpolation.",
    "c-slate-square","Survey finite transfer through the chosen window, including the carried Eye, occulting stock and the installed Projectioning Thing.","optical"],
  "footing-join":["The signed .90-to-ONE interval and independent originating HERE HERE both stand through the Tongue comparison.",
    "c-footing-interval","The native /12 platform, signed receiving endpoint and axle/Pan interval require independently measured mounted joining faces and clearance.","prior"],
  "tongue-lockings":["A selected and particularized Pocketing affords READYING-MENTING. The inherited incoming and outgoing openings and proper signed Needle direction furnish bounded comparison.",
    "c-needle-origin","The finite flip pivot, axis and signed angle under occupied engagement, the two sealing faces and qualified SEAM passage need evidence. The signed chart change is reversible but supplies no mechanical engagement.","returnBearing"],
  "tail-pinning":["An elected Pocketing HERE HERE supplies a recoverable signed purchase beside the native Needle, held material and YT Wall.",
    "c-needle-origin","A source-addressed fitted Tail seat and exact securing operation at the elected Wall remain YELLOW.","quarter"]
};
result.jointDetails = Object.fromEntries(inheritance.joints.map(joint=>{
  const [composed, geometry, remaining, source] = jointDetails[joint.id];
  return [joint.id,{composed, geometry, remaining, source:inputs[source]}];
}));

assert.ok(Math.abs(norm(sub(footing[1],footing[0]))-.1)<1e-12);
assert.ok(Math.abs(norm(sub(axle[1],axle[0]))-.1)<1e-12);
const s = Math.SQRT1_2, [x,y,z] = footingDirection;
assert.ok(norm(sub([x,s*y+s*z,-s*y+s*z],axleDirection))<1e-12);
assert.notEqual(dot(footingDirection,axleDirection),1);
assert.deepEqual(vA,[0,1,0]);
assert.deepEqual(vB,[0,0,-1]);
assert.ok(pockets.every(p=>{
  const [u,v,n] = p.basis;
  const det = dot([u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0]],n);
  return Math.abs(det-1)<1e-12;
}));
assert.ok(halfSections.length > 0);
assert.ok(Object.values(result.paths).every(paths=>paths.every(path=>path.every(p=>p?.length===3&&p.every(Number.isFinite)))));
const file = new URL(priv+"twentieth-c-relationings.json", root);
const expected = JSON.stringify(result)+"\n";
if(process.argv.includes("--write")) writeFileSync(file, expected);
else assert.equal(readFileSync(file,"utf8"), expected);
