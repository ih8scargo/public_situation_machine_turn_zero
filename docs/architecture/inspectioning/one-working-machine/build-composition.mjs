import { readFileSync, writeFileSync } from "node:fs";
import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { addSecondComposition } from "./second-geometry.mjs";
import { architecturalLedger } from "./architecture-ledger.mjs";
import { add, box, center, times, planes, arrivalStock, sub, norm } from "./model.mjs";

const load = path => JSON.parse(readFileSync(new URL(path, import.meta.url)));
const motorSource = load("motor-witness.json");
const { composition: m, neutral, swept } = motorSource;
const prior = load("operating-witness.json");
const register = load("register.json");
const world = load("../machine-atlas/source-world.json");
const joints = load("../machine-atlas/third/joints-witness.json");
const rail = load("../machine-atlas/third/rail-source.json");
const perch = load("../machine-atlas/third/perch-plates/measurements.json");
const localities = "../machine-atlas/third/localities.md";
const projection = "../machine-atlas/third/conjoint-inspectioning.md#regarding-and-weather";
const acquisition = "../machine-atlas/third/ninth-perch-seam-and-table.md";
const current = "motor-witness.json";
const measured = "renewal.md#4-pocketing-is-the-tube";
const contract = "../../constitutional-operationings/aperture-and-seam.md";
const jointsSource = "../machine-atlas/third/joints-witness.json";
const orientation = "../../../workshop-rail-recovery-half-twist.md";
const engine = "operating-witness.json";
const sourceWorld = "../machine-atlas/source-world.json";
const worldAxes = [[1,0,0],[0,1,0],[0,0,1]];
const invariant = "Invariant reference";
const evidence = "Measured witness";
const candidate = "YELLOW · Proposed registration";
const historical = "Historical witness";
const staging = "Prospective STAGING";
const retained = "Retained Standing · historical fixture";
const particular = "Particular DEFORMATIONING";
const historicalChart = "Detached Coming Aboard chart";
const point = p => [[p]];
const line = (...p) => [p];
const face = p => [[...p, p[0]]];
const stock = name => box(world.stock[name].bounds);
const polygon = (origin, u, v, width, height) => face([[-1,-1],[1,-1],[1,1],[-1,1]].map(([a,b]) =>
  add(origin, add(times(u,a*width/2),times(v,b*height/2)))));
const ring = (origin, radius, u, v) => [Array.from({length:33}, (_,i) => {
  const theta = i * Math.PI / 16;
  return add(origin, add(times(u,radius*Math.cos(theta)),times(v,radius*Math.sin(theta))));
})];
const things = [];
function furnish(id, name, group, standing, paths, office, source, options = {}) {
  const anchor = options.anchor ?? center(paths.flat());
  things.push({id, name, group, standing, paths, anchor, office, source, ...options});
}
const frame = (origin, axes = worldAxes) => ({origin,axes});
const { voice, closure, tube } = m;
const { floor, door, longhouse } = joints.exchange;
const nativePan = tube.attempts[1].native.refusals[0].hit;
const frames = m.alignment.map(a => a.from);
const material = [tube.marking.trailing, tube.marking.atCage, tube.marking.leading];
const upperGlass = center(world.stock["cb:glass"].bounds);
const main = perch.invariantCamera.provisionalWorldMapping;
const bridge = [[3,.65,-2.5],[3,1.65,-1.5]];
const prospectInkwell = [joints.needle.inkwell[0], joints.needle.inkwell[1], m.monitor.origin[2]];
const references = planes({world});
const groups = ["Machine", "Human Motor", "Projectioning", "Material", "LONGHOUSE", "Refusals"];
furnish("world", "Native World EIGHT", groups[0], invariant, box(world.eight), "Common World registration.", sourceWorld,{dimensions:["8 × 8 × 8 extents"]});
furnish("six", "Rigid SIX at rest", groups[0], invariant, box(m.six), "Invariant rest chart. Retain the five ordered Relationings and the fourfold circuit.", contract,{dimensions:["6 × 6 × 6 extents"]});
furnish("seat", "THIS ONE TRAVERSALING SEAT", groups[1], invariant, [...stock("cb:seat"),...stock("cb:seat-back")], "Persistent support through seated conjunction, disengagement and return. Seat stock stays fixed during prospective STAGING.", sourceWorld,{frame:frames[0],related:["seated-one","seat-contact","pan"]});
furnish("axle", "Square axle", groups[1], evidence, stock("cb:square-axle"), "Finite stock witness. Its intended contact and the occupied stock refusal have separate offices.", sourceWorld,{dimensions:[".12 × .12 transverse extents"]});
furnish("groundward-zero", "Groundward ZERO", groups[1], invariant, point(m.ground), "Axle floor support locality, distinct from World ZERO.", current);
furnish("world-zero", "World ZERO", groups[0], invariant, point(m.worldZERO), "World ZERO reference at its independent address.", current);
furnish("seated-one", "Seated UP ONE", groups[1], invariant, point(m.seat), "The Human supplies the conditional relation to the sacral reference while seated.", current,{frame:frames[0],related:["seat","sacral","conjunction"]});
furnish("seat-contact", "Seat contact · synthetic witness", groups[1], evidence, point(m.contact), "Archived contact separate from the hip proxy and the sacral comparison.", current);
furnish("sacral", "Sacral PITTONING · proposed", groups[1], candidate, point(m.sacral), "Conditional embodied locality. Physical mounting and contact under load require survey.", current,{frame:frames[1],related:["seated-one","hip","collar"]});
furnish("hip", "Hip · archived proxy", groups[1], historical, point(m.hip), "Torso pivot proxy. Retained independently of contact and sacral PITTONING.", current);
furnish("neck", "Neck · PIVOTING proxy", groups[1], evidence, point(m.points[3]), "Carried Eye and Square rotate about the separate retained Neck proxy in the comparison.", current,{frame:frames[2]});
furnish("head", "Head · anatomical proxy", groups[1], evidence, point(m.points[4]), "Head locality in the synthetic anatomical chain.", current,{frame:frames[3]});
furnish("eye", "Eye · anatomical proxy", groups[1], evidence, point(m.eye), "Origin of the carried Regarding comparison.", current,{frame:frames[4],related:["square","regarding-ray"]});
furnish("conjunction", "Human seated conjunction", groups[1], candidate, line(m.seat,m.sacral), "Conditional contact comparison, represented as a relation. Disengagement withholds this relation while Seat stock stays fixed.", current,{related:["seat","sacral"]});
furnish("cup", "Rear Sounding Cup", groups[1], evidence, point(voice.rear), "Retained rear sounding locality. Compare the candidate Cup displacement and the fixed Cloth purchases.", current,{related:["cup-variance","sail","hook","voice"]});
furnish("cup-variance", "Sounding Cup · displaced section", groups[1], particular, face(voice.cupTrial), "Candidate asymmetric depth witness. Physical drive and acoustic transmission remain YELLOW.", current);
furnish("sail", "Sail Cloth", groups[1], evidence, face(voice.cloth), "Four ordered purchases stay fixed. Loaded curvature and linkage remain YELLOW.", current,{related:["purchase","cup","collar"]});
voice.cloth.forEach((position,index) => furnish("sail-purchase-"+(index+1), "Sail Cloth purchase "+(index+1), groups[1], evidence, point(position), "Ordered fixed purchase of the Cloth trial.", current));
furnish("purchase", "Retained purchase", groups[1], evidence, [voice.retainedPurchase], "Remains fixed when the carried Square or STAGING bearing changes.", current);
furnish("hook", "Hook · RE-SOUNDING proxy", groups[1], evidence, point(voice.hook), "Retained Hook reserve with independent RE-SOUNDING office.", current,{dimensions:[String(voice.budget)+" extent reserve"]});
furnish("voice","THIS ONE VOICING BOXING THING",groups[2],evidence,line(voice.mouth,voice.neck,voice.rear),"Mouth, Neck and rear Cup are addressed through the voice comparison. Input may come from typing, confirmed voicing or Stage Apron. Transmission remains YELLOW.",current,{anchor:voice.mouth,related:["cup","slate","inkwell"]});
furnish("inkwell","Inkwell · historical Pointing proxy",groups[2],historical,point(joints.needle.inkwell),"Retain the earlier under-monitor locality. The incidental Table-side schematic does not govern mounting.",localities,{related:["inkwell-conjoint","needle","collar"]});
furnish("inkwell-conjoint","Inkwell · FROM UNDER comparison",groups[2],candidate,point(prospectInkwell),"Compare the historical locality to its projection onto the actual monitor plane below the flat screen. This projection supplies a comparison datum only.",localities,{related:["inkwell","monitor","lower-crossing"]});
furnish("collar","Inkwell collar · STAGING bearing",groups[2],staging,line(joints.needle.inkwell,add(joints.needle.inkwell,times(joints.needle.aimedBearing.direction,.35))),"Compare a prospective direction at the collar with the retained Cloth purchase and independent Seat. No mechanical linkage is supplied.",localities,{dimensions:[".35 extent direction glyph"],related:["staging-bend","inkwell","sail","sacral"]});
furnish("staging-bend","Particular bend · FOR STAGING",groups[2],staging,line(closure.eye,closure.bend),"Current direction witness distinct from the last completed TURN and the separately authored curvature.",current,{related:["collar","sacral","bowstring"]});
furnish("monitor","Actual flat monitor",groups[2],invariant,stock("cb:monitor"),"Medium plane distinct from Shell, Slate, Glass and the carried Square.",sourceWorld,{frame:m.monitor,dimensions:["2.40 × 1.80 extents"],related:["slate","glass","near-plane","lower-crossing"]});
furnish("near-plane","Near plane · Shell reference",groups[2],invariant,face(references.shell),"Shell datum at Z = −2.50. The monitor center is separately registered at Z = −1.",jointsSource,{frame:m.near});
furnish("square","Square FOR Regarding",groups[2],evidence,face(neutral.corners),"Carried transverse Square at HERE HERE, moved only in the particular embodied comparison.",current,{frame:frame(neutral.c,[neutral.u,neutral.v,neutral.n]),dimensions:[m.side+" extent side"],related:["regarding-ray","wedging","aperture"]});
furnish("regarding-ray","Ray FOR Regarding",groups[2],evidence,[neutral.ray],"Signed Eye-to-center line, distinct from the Ray FOR Appointmenting and occupied material.",current);
furnish("wedging","Swept WEDGING · Square samples",groups[2],candidate,swept.wedges.flatMap(face),"Sampled carried region. Extent, actual obstruction and mounting remain YELLOW.",current,{anchor:swept.c,related:["square","tube"]});
furnish("ball","Bug-Eyed Regarding Ball · Crossing comparison",groups[2],candidate,face(prior.route.gates[0].aperture),"Projectioning aperture office with separated signed mounting and occupancy.",engine,{anchor:prior.route.gates[0].origin,related:["square","cob","lower-crossing"]});
furnish("slate","Slate",groups[2],evidence,face(door.points),"Material Projectioning surface for input and for material already standing UP FOR STAGING.",jointsSource,{frame:frame(door.origin,[door.u,door.v,door.n]),related:["voice","fresh","staged","gallery-door"]});
furnish("lower-crossing","Lower monitor crossing",groups[2],candidate,point(tube.lowCrossing),"Finite lower-course trial datum. The older upper course retains its own registration.",current,{related:["monitor","inkwell-conjoint","cage"]});
furnish("glass","Looking THROUGHING THROUGHING Glass",groups[2],invariant,stock("cb:glass"),"Fixed invariant reference for both reads and the COB tracing comparison.",sourceWorld,{anchor:upperGlass});
furnish("glass-reference","Plump Croissant Glass Pair · reference",groups[2],invariant,[m.arc.points],"Invariant ordered reference arc.",current);
furnish("glass-particular","Plump Croissant Glass Pair · particular COB excursion",groups[2],particular,[m.arc.trial],"End-fixed excursion through SEVEN with retained station addresses.",current);
furnish("main-projection","Main Projectioning Thing",groups[2],evidence,line(main,m.table.center),"DOWN TOWARD the Table FROM THREE extents UP. Provisional World mapping; fitted optics remain YELLOW.",projection,{anchor:main,dimensions:["3 extents UP"],related:["table","pp-computer","cage"]});
furnish("staging-projection","THIS ONE PRETEND PROJECTIONING-ER THING",groups[2],candidate,point(m.points[4]),"UP OVER the shoulder FOR Regarding STAGING. This marker uses the inherited Human reference with unset shoulder offset.",projection,{related:["staged","slate"]});
furnish("cage-projection","Cage TOWARD monitor · Projectioning comparison",groups[2],candidate,line(tube.receiver.origin,door.origin),"A visibility and correspondence candidate for material already UP FOR STAGING. Occupied Stringing has a separate course.",projection,{related:["cage","main-projection","pp-computer"]});
furnish("computer","THIS ONE TERRESTRIAL COMPUTER FROM HERE",groups[2],invariant,point(m.monitor.origin),"Actual flat computation, identity and input. The point names the monitor reference.",projection);
furnish("rp-computer","Real Pretend Terrestrial Computer",groups[2],candidate,point(floor.origin),"Groundward staging office. Floor is the addressed reference; computing mount remains open.",projection);
furnish("pp-computer","Pretend Pretend Terrestrial Computer",groups[2],candidate,point(m.table.center),"OVER ACROSS Projectioning and reciprocal Regarding office. Table reference identifies the locality; enclosure mount remains open.",projection);
furnish("cage","CUBICAL Letter Cage",groups[2],evidence,face(prior.route.gates[1].aperture),"Invariant CUBICAL Projectioning reference with a retained finite mouth comparison. It stays in its own office while actual Stringing may pass ALONG THROUGH.",current,{frame:tube.receiver,related:["pointer","letter","cage-projection"]});
furnish("pointer","Pointer · extent of the extent",groups[2],candidate,line(tube.receiver.origin,add(tube.receiver.origin,tube.receiver.axes[2])),"Stores the appointed extent THROUGH. This is a one-extent signed reference glyph. Actual material and particular SEVEN carry independent registrations.",current,{frame:tube.receiver,related:["cage","seven","tube"]});
furnish("seven","Particular SEVEN",groups[2],particular,face(m.landings.particular),"Particular Segmentationing compared with the invariant rest chart.",current,{dimensions:["4 × 4 extent face"],related:["six","pointer"]});
const fold = Object.fromEntries(["held","folded"].map((id,index) => [id,arrivalStock(register,index ? register.arrival.length-1 : 0)]));
const foldPaths = pose => [...face(pose.flap),...face(pose.squareRemainder)];
furnish("here-square","HERE Square · appointed FOUR × FOUR",groups[4],invariant,face(m.landings.rest),"Invariant FOUR-by-FOUR reference. The detached folding stock retains its own normalized frame.",contract,{dimensions:["4 × 4 extents"],related:["fold","hinge","stage-apron"]});
furnish("fold","HERE Square · folding witness",groups[4],historical,foldPaths(fold.held),"Normalized Coming Aboard stock with an exactly retained hinge. The common mounted conversion is YELLOW.",contract,{chart:historicalChart,related:["hinge","stage-apron","bridge"]});
furnish("hinge","Retained Stage Apron hinge",groups[4],historical,[fold.held.diagonal],"Native hinge with both original endpoints.",contract,{chart:historicalChart});
furnish("stage-apron","Stage Apron · stationary stock",groups[4],historical,face(fold.held.retained),"Stationary remainder while the HERE comparison folds DOWN.",contract,{chart:historicalChart});
furnish("bridge","Bridge TOWARD LONGHOUSE",groups[4],evidence,[bridge],"Independent signed +UP and +Z chord. The native endpoint stops .50 extent short of the monitor in Z.",acquisition,{related:["longhouse-wall","bridge-gap","fold"]});
furnish("bridge-gap","Bridge / receiver · unresolved registration",groups[4],candidate,point(bridge[1]),"Read the Bridge endpoint and LONGHOUSE receiver independently. The retained .50 Z gap to the monitor does not extend the Bridge.",acquisition,{related:["bridge","longhouse-wall","monitor"]});
furnish("gallery-floor","Gallery Floor",groups[4],evidence,face(floor.points),"Groundward source support. Floor normal, lower door and actual mount have separate standing.",jointsSource,{frame:frame(floor.origin,[floor.u,floor.v,floor.n])});
furnish("gallery-door","Gallery Door · native Slate opening",groups[4],evidence,face(door.points),"Native opening distinct from the lower receiver and the Slate material surface.",jointsSource,{frame:frame(door.origin,[door.u,door.v,door.n])});
furnish("lower-door","Gallery Door · lower Cage receiver",groups[4],candidate,face(prior.route.gates[1].aperture),"Historical finite receiving comparison at the independent Cage address. Threshold mounting remains YELLOW.",engine);
furnish("longhouse-wall","LONGHOUSE Gallery Wall · receiver candidate",groups[4],candidate,face(longhouse.points),"Retained +45° comparison. Compare COB as the Wall with COB TOWARD a separately standing Wall.",jointsSource,{frame:frame(longhouse.origin,[longhouse.u,longhouse.v,longhouse.n]),dimensions:[".90 × .90 extents"]});
furnish("roundabout-gallery","ROUNDABOUT Gallery · Table-side support comparison",groups[4],candidate,ring([m.table.center[0],m.table.top,m.table.center[2]],m.table.radius,worldAxes[0],worldAxes[2]),"Uses the native rim as a level comparison only. Incoming Ribbon bearing and the common Gallery mount remain YELLOW.",acquisition,{related:["table","ribbon-return"]});
furnish("table","RE-Surfacing Table",groups[4],invariant,stock("cb:table"),"Independent native Table stock with ring and bore receiving witnesses.",current,{anchor:[6,3.02,-2],dimensions:["3 extents across", ".32 extent bore radius"],related:["cob","measure-here","measure-over"]});
furnish("measure-here","ONE-AND-A-HALF FOR HERE",groups[4],evidence,line(...prior.route.fashioning.points.slice(0,2)),"Fashioning comparison. Read beside the separate Shell/monitor 1.50 separation and Table half-measure.",engine,{dimensions:["1.50 extents"]});
furnish("measure-over","ONE-AND-A-HALF OVER ACROSS",groups[4],evidence,line(...prior.route.fashioning.points.slice(1)),"Second detached Fashioning witness. A common signed physical axis remains YELLOW.",engine,{dimensions:["1.50 extents"]});
furnish("measure-three","THREE OVER ACROSS · subsequent Regarding",groups[4],candidate,line([4.5,3.02,-2],[7.5,3.02,-2]),"Native Table transverse comparison FOR later ALONGSIDE WITH Standing after qualified RE-STEP. No translated Machine or earned receipt.",acquisition,{dimensions:["3 extents"]});
furnish("one-up","ONE UP and ONE OUT · Bridge comparison",groups[4],evidence,[bridge],"Signed UP and OUT components of the retained Bridge, distinct from a mounted coupling or support.",acquisition,{dimensions:["+1 UP, +1 OUT"]});
furnish("head-string","Head of String",groups[3],evidence,point(closure.head),"Held inaugural Head, separate from the initial and interim Tail.",current);
furnish("initial-tail","Initial Tail of String",groups[3],evidence,point(closure.initialTail),"Initial Tail lies through the held aperture.",current);
furnish("interim-tail","Interim Tail of String",groups[3],evidence,point(closure.tail),"Preserved across changes of Regarding. Final Tail and PINNING await qualification.",current);
furnish("aperture","Appointed aperture and Closure reference",groups[3],evidence,point(closure.tail),"Registered aperture center retained through Steering. Exact installed closed outline remains YELLOW.",current,{related:["head-string","initial-tail","interim-tail"]});
furnish("appointment-ray","Ray FOR Appointmenting",groups[3],evidence,line(closure.bend,closure.tail),"Constrained boundary between the bend and the registered interim Tail.",current);
furnish("stringing-line","Issued Stringing Line · comparison",groups[3],evidence,line(closure.bend,closure.initialTail),"Directed issuance witness, separate from View movement and the occupied Tube.",current);
furnish("bowstring","Authored Bowstring variance",groups[3],particular,[closure.bow],"Bounded signed transverse comparison. Supported tangents, loaded curvature, bow roll and material twist retain separate offices.",current);
furnish("tube","Pocketing IS the Tube",groups[3],evidence,[tube.course.map(row => row.point)],"Finite trial center course beneath the material envelope. Installed occupied passage and governed opening remain YELLOW.",measured,{dimensions:[".12 × .02 Ribbon trial"],related:["pan","pan-refusal","occupied","letter"]});
furnish("occupied","Occupied finite material envelope · .06 trial",groups[3],evidence,face(tube.carrier[4].vertices.slice(0,4)),"Representative finite material profile. ONE, .25 and .09 controls retain their own checks in the measured register.",measured,{dimensions:["+.007719203 checked separating margin"]});
furnish("wind-bag","Wind Bag",groups[3],historical,box(joints.mix.bag.bounds),"Under-Seat source-side office; ports and Inkwell docking remain open.",jointsSource);
furnish("mixing","Mixing Chamber",groups[3],candidate,box(joints.mix.basin),"Native Floor/Cage references bound the historic comparison. Fitted basin, TWO TOWARD THREE and exit remain YELLOW.",jointsSource);
furnish("pan","Pan Valve · native stock",groups[3],evidence,stock("cb:seat"),"Retained Pan. Human may withhold material WITHIN WEDGING indefinitely; visualization cannot elect or authorize actual opening.",measured,{related:["pan-refusal","relieved-pan","tube"]});
furnish("rail","XT RAIL LINE FROM HERE",groups[3],invariant,[rail.samples.map(s=>s.point)],"Retain the ordered station addressing. The differentiated YT issuing office belongs to the Stringing Line.", "../machine-atlas/third/rail-source.json",{dimensions:[rail.samples.length+" registered stations"]});
furnish("seam","Transverse SEAM",groups[2],evidence,line([1.8,2.4,-1],[4.2,2.4,-1]),"Full-width monitor comparison at the retained ordinate. Installed registered physical edge remains YELLOW.",contract,{dimensions:["2.40 extent witness"]});
furnish("fresh","Fresh IN-Stringing-Mentings · YELLOW material",groups[3],"Fresh authored material · prospective course",line(voice.mouth,door.origin,tube.lowCrossing,prospectInkwell,tube.receiver.origin,joints.mix.bag.ports[0],floor.origin,m.table.center),"Trace a comparison through Voice, Slate, lower monitor, Inkwell and Cage toward the Table. Ordering and every fitted connection remain YELLOW.",localities,{related:["staged","secured","stringing-line"]});
furnish("staged","Material UP FOR STAGING",groups[3],staging,line(tube.receiver.origin,door.origin),"Separate optical comparison from Cage to Slate. Source material already UP remains distinct from current authorship and occupied passage.",projection,{related:["fresh","secured","cage-projection"]});
furnish("secured","Previously secured material Standing",groups[3],retained,[prior.route.ribbon.slice(-2).map(row=>row.point)],"Inherited Table-side material comparison. This fixture records no new receipt.",engine);
furnish("needle","THIS ONE QUILLING STITCHING NEEDLE",groups[3],evidence,[joints.needle.retained],"The Constitutioning Human fashions through the Quilling office. Native +Y and aimed comparison remain independent.",jointsSource,{dimensions:[".350 extent shaft", ".015 extent radius"],related:["letter","doll","inkwell"]});
furnish("doll","THIS ONE CO-SITUATIONING DOLL · stitching locality",groups[3],candidate,point(tube.marking.trailing),"Stitches leading and trailing toes UPON the Road at the indicated material address. Marker records the work locality; bodily mount is open.",localities,{related:["letter","needle","cob-trace"]});
const cobPaths = origin => [worldAxes[0],worldAxes[1],worldAxes[2]].map((axis,i) => ring(origin,.19,axis,worldAxes[(i+1)%3])[0]);
furnish("cob","THIS STEWARDLY CAPTAIN COB",groups[3],evidence,cobPaths(prior.route.cob),"Same registered COB for globular Standing, square FOR Fashioning, prospective Traversaling and ALONGSIDE WITH. Glyph scale is schematic.",current,{anchor:prior.route.cob,related:["cob-trace","letter","longhouse-wall"]});
furnish("cob-trace","COB tracing and Pointing · specimen R",groups[3],candidate,[material],"The COB traces through the Glass and points out the locality of Doll stitching. Receiving and RE-ZIPPERING retain distinct offices.",current,{anchor:tube.marking.atCage,related:["letter","cob","glass","doll"]});
furnish("letter","Particular letter R · specimen:R:1",groups[3],evidence,point(tube.marking.atCage),"One registered marking, independently authored, traced, stitched and received. Includes its toes and carriage loop.",current,{frame:tube.marking.materialFrame,related:["leading-toe","trailing-toe","upper-loop","needle","cob-trace"]});
furnish("leading-toe","Letter R · leading Toe",groups[3],evidence,point(tube.marking.leading),"Ordered material address at the leading boundary.",current);
furnish("trailing-toe","Letter R · trailing Toe",groups[3],evidence,point(tube.marking.trailing),"Ordered material address at the trailing boundary.",current);
furnish("upper-loop","Letter R · upper carriage loop",groups[3],evidence,[tube.marking.upperLoop],"Retains its relation to the ordered letter, separate from the carrier envelope.",current);
furnish("ribbon-return","JANUSITE Ribbon · return Fashioning inquiry",groups[3],candidate,line(closure.head,closure.initialTail,m.ground,...tube.course.slice(0,4).map(row=>row.point)),"Human-furnished upright edges and DOWN UNDER return TOWARD XT. Curvature, transverse bearing, independent bow roll, Framing TURN and face require separate registration.",orientation,{related:["return-interval","letter-g","twist-table"]});
const interval = load("return-interval.json");
const [positive, negative] = interval.candidates.map(candidate => candidate.frames);
const returnChart = "Detached 25-letter source chart";
const returnCurve = positive.map(row => row.point);
const gFrame = positive[5];
const glyphG = [[.12,.13],[.03,.2],[-.12,.16],[-.18,.06],[-.16,-.14],[.02,-.2],[.16,-.12],[.16,0],[.02,0]];
const marking = directions => [glyphG.map(([u,v])=>add(gFrame.point,add(times(gFrame.tangent,u),times(directions,v))))];
const ribbonEdges = rows => [rows.map(row=>row.left),rows.map(row=>row.right)];
const originalEdges = [1,-1].map(side=>positive.map(row=>add(row.point,times(row.base,side*.18))));
furnish("return-interval","N TOWARD M · 25-letter return inquiry",groups[3],historical,[returnCurve],
  "THE PUBLIC SITUATION MACHINE · inscription-letter-18 to inscription-letter-19. The retained developed source at purchases 17.5–18.5 has its own chart.",
  orientation,{chart:returnChart,related:["return-edges","letter-g","return-head","return-tail","return-toes"]});
furnish("return-edges","JANUSITE Ribbon · ordered return edges",groups[3],candidate,originalEdges,
  "Reference transverse bearing before an explicit material twist. Both ±180° candidates follow the same sampled longitudinal curve.",
  orientation,{chart:returnChart,related:["return-interval","letter-g"]});
furnish("return-head","N18 · interval entrance",groups[3],historical,point(returnCurve[0]),
  "Purchase 17.5, last half of N18. The full material Head remains inscription-letter-1.",orientation,{chart:returnChart});
furnish("return-tail","M19 · interval exit",groups[3],historical,point(returnCurve.at(-1)),
  "Purchase 18.5, first half of M19. The full material Tail remains inscription-letter-25.",orientation,{chart:returnChart});
furnish("return-toes","N TOWARD M · ordered toe comparison",groups[3],candidate,point(positive[4].point),
  "Ordered material meets at the N18 trailing and M19 leading boundary at purchase 18.",orientation,{chart:returnChart});
furnish("letter-g","G · readable-face comparison",groups[3],candidate,marking(gFrame.base),
  "Compare the non-symmetric marking FROM UPON and FROM DOWN UNDER. Reciprocal readback changes viewpoint. A material twist changes the transported face.",
  orientation,{anchor:gFrame.point,frame:frame(gFrame.point,[gFrame.tangent,gFrame.base,gFrame.normal]),
    chart:returnChart,related:["return-interval","return-edges","twist-table"]});
furnish("pan-refusal","Native Pan · measured refusal",groups[5],"Measured intersection",point(nativePan),"East corridor native-stock intersection at (3.18, 1.04, −3.02).",measured);
furnish("relieved-pan","Relieved Pan · bounded Ribbon comparison",groups[5],evidence,prior.route.panRelief.flatMap(box),"Minimum +.04 tested stock margin. Continued withholding and loaded actuation still apply.",measured,{related:["pan-refusal"]});
furnish("ray-bounds","Direct signed Ray · unseparated bounds",groups[5],"Unresolved conservative bounds",line(tube.source.origin,tube.receiver.origin),"Four unresolved conservative bounds. Minimum signed AABB separation −.35. Confirmed collision is a different witness.",measured);
furnish("twist-table","Terminal half-twist · Table interference",groups[5],"Measured intersection",point(tube.marking.turnedAtTable),"Upright representative clearance +.008 extent and terminal twist interference .016 extent. N TOWARD M belongs to an independent inquiry.",measured,{related:["table","return-interval"]});

const cobSquare = polygon(neutral.c,neutral.u,neutral.v,m.side,m.side);
const states = [
  ["rest","Machine AT REST",["world","six","seat"],"Persistent geometry and retained source records."],
  ["seated","Human seated conjunction",["seat","seated-one","conjunction","sacral"],"Conditional embodied relation at seated UP ONE."],
  ["disengaged","Human disengaged",["seat","seated-one","sacral"],"Seat and references remain available. The conditional conjunction is disengaged."],
  ["globular","Globular COB",["cob","ball","glass"],"Ordinary Regarding of the same COB."],
  ["regarding","Particular Regarding · swept comparison",["square","wedging","eye","regarding-ray"],"Carried Square and ray move in the archived signed pose. Held reference geometry keeps its addresses."],
  ["author","Commencement of IN-Stringing-Mentings",["voice","slate","fresh"],"Fresh authored fixture with independent source provenance."],
  ["fashion","Square COB FOR Fashioning",["cob","ball","longhouse-wall"],"Same COB with a particular square Presentationing. Mount and timing remain YELLOW."],
  ["materials","Fresh, UP FOR STAGING and retained",["fresh","staged","secured","cage-projection"],"Fresh material, optical STAGING and previously secured material retain separate addresses."],
  ["collar","Human STAGING bearing and collar",["staging-bend","collar","purchase","inkwell"],"Compare current Regarding and the candidate collar bearing with the independent Cloth and Seat."],
  ["appoint","Aperture, Head and Tail",["aperture","head-string","initial-tail","interim-tail"],"Read the registered boundaries before Closure."],
  ["closure","Closure · retained appointment",["appointment-ray","interim-tail","aperture","purchase"],"Steering retains the exact aperture, interim Tail, purchase and authored address."],
  ["ribbon","JANUSITE Ribbon Fashioning",["ribbon-return","bowstring","stringing-line"],"Human upper/lower edge Fashioning is kept distinct from independent bow roll and later TURN."],
  ["fold","HERE folding DOWN",["fold","hinge","stage-apron"],"Detached reversible Coming Aboard witness. Native stock and hinge retain their addresses."],
  ["bridge","Bridge TOWARD LONGHOUSE",["bridge","bridge-gap","longhouse-wall","cob"],"Compare COB-as-Wall and COB TOWARD the separate receiver. No fitted bridge extension."],
  ["fashioning-measure","The two ONE-AND-A-HALF extents",["measure-here","measure-over","monitor","near-plane"],"Independent signed references FOR Fashioning."],
  ["withheld","WITHHELD or PRETEND elected",["pan","pan-refusal","tube","relieved-pan"],"Retain Human withholding. Native and relieved trials stay inspectable as comparisons."],
  ["return-material","N TOWARD M · twist and readback",["return-interval","letter-g","return-edges","twist-table"],"Compare Human-furnished twist, candidate Machine Correspondencing, and reciprocal readback."],
  ["up-staging","Material UP FOR STAGING",["staged","cage","slate","main-projection"],"Read the Cage-to-monitor comparison and the separate Projectioning Things."],
  ["alongside","ALONGSIDE WITH inherited material",["secured","letter","table","cob"],"Reversible receiving comparison on inherited stock with nil receipt."],
  ["three","COB · THREE OVER ACROSS",["cob","measure-three","table"],"Inspect the proposed subsequent Standing. Exact alignment and qualified receipt remain outstanding."],
];
const bodyOverrides = {
  square:{paths:face(swept.corners), anchor:swept.c, frame:frame(swept.c,[swept.u,swept.v,swept.n]),standing:particular},
  eye:{paths:point(swept.ray[0]),anchor:swept.ray[0],frame:frame(swept.ray[0],frames[4].axes),standing:particular},
  "regarding-ray":{paths:[swept.ray],anchor:center(swept.ray),standing:particular}
};
const overrides = {
  disengaged:{conjunction:{paths:[], standing:"Disengaged · relation withheld"}},
  regarding:bodyOverrides,
  fashion:{cob:{paths:cobSquare,anchor:neutral.c,standing:"Particular square FOR Fashioning"}},
  collar:{...bodyOverrides, collar:{paths:line(joints.needle.inkwell,add(joints.needle.inkwell,times(norm(sub(swept.c,swept.ray[0])),.35))),standing:staging}},
  fold:{fold:{paths:foldPaths(fold.folded),standing:"Historical normalized fold · mounted comparison YELLOW"}},
  bridge:{cob:{paths:cobPaths(bridge[1]),anchor:bridge[1],standing:"Prospective Traversaling · Bridge endpoint"}},
  alongside:{cob:{paths:cobPaths(tube.cob),anchor:tube.cob,standing:"PRETEND ALONGSIDE WITH"},letter:{paths:point(tube.marking.atTable),anchor:tube.marking.atTable,frame:tube.marking.receivedFrame}},
  three:{cob:{paths:cobPaths(tube.cob),anchor:tube.cob,standing:"THREE OVER ACROSS · prospective comparison"}}
};
const alternatives = {
  bridge:[
    {id:"course",name:"COB TOWARD separate Wall",office:"The signed Bridge ends before the independently standing receiver."},
    {id:"as-wall",name:"COB square AS candidate Wall",office:"Square shape comparison at the receiver. The matching locality remains YELLOW.",overrides:{cob:{paths:polygon(longhouse.origin,longhouse.u,longhouse.v,.9,.9),anchor:longhouse.origin,standing:"COB-as-Wall · proposed"}}}
  ],
  withheld:[
    {id:"withheld",name:"WITHHELD",office:"Material can remain WITHIN WEDGING indefinitely."},
    {id:"native",name:"PRETEND election · native Pan refuses",office:"Native Pan keeps its confirmed intersection."},
    {id:"relieved",name:"PRETEND election · relieved-stock comparison",office:"The bounded Ribbon stock trial does not establish loaded actuation."}
  ],
  "return-material":[
    {id:"reference",name:"Invariant transported reference",office:"Read the ordered edges and G in the source chart before any explicit material roll."},
    {id:"human",name:"Human-furnished twist candidate",office:"Compare the archived positive roll as a Human Fashioning hypothesis.",overrides:{
      "return-edges":{paths:ribbonEdges(positive),standing:"Positive-roll trial"},
      "letter-g":{paths:marking(gFrame.across),frame:frame(gFrame.point,[gFrame.tangent,gFrame.across,gFrame.normal]),standing:"Transported face · positive roll"}
    }},
    {id:"machine",name:"Machine Correspondencing twist candidate",office:"Compare the archived negative roll independently. Handedness and need for further Correspondencing remain YELLOW.",overrides:{
      "return-edges":{paths:ribbonEdges(negative),standing:"Negative-roll trial"},
      "letter-g":{paths:marking(negative[5].across),frame:frame(gFrame.point,[gFrame.tangent,negative[5].across,negative[5].normal]),standing:"Transported face · negative roll"}
    }},
    {id:"readback",name:"Reciprocal readback · same material face",office:"Compare the opposite Viewing bearing while retaining the physical material face.",reciprocal:true}
  ]
};

const snapshot = {
  version:"composementing-read-only/v2",
  inherited:"45ec3ee77e012920340d0e932bc8697dc528e154",
  sourceRevision:motorSource.sourceRevision,
  world:prior.world,
  frozen:prior.frozen,
  center:center([[1.5,0,-5.5],[7.5,6,.5]]),
  reciprocalOrigin:center([[1.5,0,-5.5],[7.5,6,.5]]),
  material:{...m.authored,held:"renewal:hold/R/1", predecessor:m.standing.id, receipt:null},
  returnLetters:interval.letters, returnTwist:interval.twist,
  groups, things, directedChain:motorSource.sharedReadbacks[0],
  poses:states.map(([id,label,spotlight,note])=>({id,label,spotlight,note,overrides:overrides[id]??{},alternatives:alternatives[id]??[]})),
};
const v12=load("../../geometry/diagrams/room-from-here-v12-witness.json");
const v13=load("../../geometry/diagrams/one-cubical-doorway-v13-witness.json");
addSecondComposition(snapshot,{motor:motorSource,world,perch,prior,v12,reference:load("../machine-atlas/third/reference-plates/measurements.json"),
  cabinet:v13.parts.find(part=>part.id==="doorway:pretend-tc"),
  rearSupport:v13.parts.find(part=>part.id==="doorway:table-supports")});
snapshot.ledger=architecturalLedger(snapshot);
snapshot.revision = createHash("sha256").update(JSON.stringify(snapshot)).digest("hex");
const output = JSON.stringify(snapshot,null,2)+"\n";
const file = new URL("composition.json", import.meta.url);
if (process.argv.includes("--check")) assert.equal(readFileSync(file,"utf8"),output);
else writeFileSync(file,output);
const ledgerFile=new URL("architectural-inheritance.json",import.meta.url);
const ledgerBytes=JSON.stringify(snapshot.ledger,null,2)+"\n";
if (process.argv.includes("--check")) assert.equal(readFileSync(ledgerFile,"utf8"),ledgerBytes);
else writeFileSync(ledgerFile,ledgerBytes);
console.log(snapshot.things.length+" registered Things, "+snapshot.poses.length+" Inspectioning poses · "+snapshot.revision);
