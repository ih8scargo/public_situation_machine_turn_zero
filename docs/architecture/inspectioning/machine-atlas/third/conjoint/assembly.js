export const sources = {
  world: "../../source-world.json", joints: "../joints-witness.json", standing: "../standing-witness.json",
  continuity: "../../continuity.json", perch: "../perch-plates/measurements.json",
  coil: "../continuing-plates/measurements.json", measurements: "../measurements.json",
  rail: "../rail-source.json", layer: "./layering-zero.json", exchange: "../exchange-plates/measurements.json",
}

export const midpoint = (a, b) => a.map((v, i) => (v + b[i]) / 2)
export const distance = (a, b) => Math.hypot(...a.map((v, i) => v - b[i]))
const shifted = (a, x, y, z) => a.map((v,i) => v + [x,y,z][i])
const span = (a, b) => [a, b]
const lowerEdge = points => points.slice(0, 2)

export function box([a, b]) {
  const [x,y,z]=a, [X,Y,Z]=b
  const end = v => [[v,y,z],[v,Y,z],[v,Y,Z],[v,y,Z]]
  const lo=end(x), hi=end(X)
  return [[...lo,lo[0]],[...hi,hi[0]],...lo.map((v,i)=>[v,hi[i]])]
}

const closed = points => [...points, points[0]]
const centerOfBox = bounds => midpoint(...bounds)
const circle = (origin, radius, orientation = "xz") => Array.from({length:65}, (_, i) => {
  const a = i * Math.PI / 32, u = radius * Math.cos(a), v = radius * Math.sin(a)
  return orientation === "xz" ? shifted(origin,u,0,v) : shifted(origin,u,v,0)
})

export const scenes = {
  all: {label:"Common assembly", center:[4.45,3.25,-2.5], scale:48, yaw:-.55, pitch:.27},
  coil: {label:"Footings & SEAM", center:[3.30,1.0,-2.70], scale:90, yaw:-.42, pitch:.35},
  ninth: {label:"NINTH & Projectioning", center:[4.2,4.4,-1.4], scale:67, yaw:-1.27, pitch:.10},
  valve: {label:"Valve & Exchange", center:[3.45,.80,-2.9], scale:205, yaw:-.62, pitch:.29},
  course: {label:"Mixing → LONGHOUSE", center:[3.60,1.38,-2.08], scale:114, yaw:-.72, pitch:.15},
  table: {label:"Table & Harbor", center:[5.1,2.5,-1.91], scale:112, yaw:-.35, pitch:.38},
}

export function valveSection(fraction, width = .30, cube = .25) {
  const end = width * Math.max(0, Math.min(1, fraction))
  const left = (width - cube) / 2
  const right = width - left
  return {end, width, left, right, travelFraction: fraction, margin: Math.min(left, end - right)}
}

export function assemble(d) {
  const {world:w, joints:j, standing:s, continuity, perch:p, coil, measurements:m, layer, rail, exchange:e} = d
  const items = []
  const pieces = new Map(layer.pieces.map(piece => [piece.id, piece]))
  const record = (id, label, status, views, anchor, paths, source, office, next = "", detail = "") =>
    items.push({id,label,status,views:views.split(" "),anchor,paths,source,office,next,detail})
  const native = (id, label, views, anchor, paths, source, office, detail) =>
    record(id,label,"INHERITED",views,anchor,paths,source,office,"",detail)
  const developed = (id,label,views,anchor,paths,source,office,next,detail) =>
    record(id,label,"DEVELOPED",views,anchor,paths,source,office,next,detail)
  const gap = (id,label,views,a,b,source,office,next) =>
    record(id,label,"YELLOW",views,midpoint(a,b),[span(a,b)],source,office,next,
      "Endpoint separation " + distance(a,b).toFixed(4) + " extents. The span identifies the join under Inspectioning.")
  const layerPaths = id => {
    const piece=pieces.get(id)
    return [...piece.paths,...piece.faces.map(closed)]
  }
  const join = j.exchange, route = j.mix.course, axle = j.axle, n = j.needle
  const stage = m.reinspection.staging
  const glass = centerOfBox(j.stock["cb:glass"])
  const displaySeam = lowerEdge(join.door.points)
  const coilPoints = pieces.get("snail:coil").paths[0]
  const placed = ([x,y,z]) => [3+x*1.5/.85,y+.55,-3+z*1.5/.85]
  const footingPoints = continuity.footings.map(f => placed(f.point))
  const phases = [24,36,48].map(i => coilPoints[i])
  const up = p.bearings.lowerUpOut
  const orderedBridge = e.poses.find(pose => pose.label === "HERE bridge")
  const table = p.table.center
  const receiver = p.materialWitnesses.receiverTrial
  const camera = p.invariantCamera.provisionalWorldMapping

  native("world","EIGHT CUBICAL","all ninth", [4.5,4,-2.5],box(w.eight),sources.world,"Native World envelope and fixed coordinate chart.", w.world)
  native("six","Rigid SIXTH","all coil ninth",[1.5,6,-5.5],box(w.six),sources.world,"Rigid common reference for View A, independent of the particular SEVENTH.")
  native("seventh","SEVENTH · View B","all coil course",j.seventh[0].points[1],j.seventh.map(part=>part.points),sources.joints,
    "Native SEVENTH holds the site for particular DEFORMATIONING. The source and a particularized View B retain distinct addresses.")
  developed("four","FOUR CUBICAL","all coil table",s.fourTrial[1],box(s.fourTrial),sources.standing,
    "FOUR × FOUR × FOUR capacity and invariant reference. This is the earlier centered placement trial.","Register the ordered FOUR mount.")
  native("post","Central post & ZERO TO ONE","all coil valve",j.post[1],[j.post,...layerPaths("xt:zero-one")],sources.world,
    "Post THROUGH the Traversaling Seat. Groundward ZERO → axle foot → Seat ONE retains ONE −Z then ONE +Y.")
  developed("wheel","Hamster Wheel","all coil",[3,1.67,-2.36],[s.outer,s.ring,[s.wheel,[3,1.5,-2.36]]],sources.standing,
    "Inherited Wheel office and retained hub/cap comparison. The post is separate stock. Wheel UP and the discrete helical TURNs have different witnesses.",
    "Register the Wheel’s rim and post mounting. The cap contour supplies a local gauge.","Hub (3,1.50,−2.48). Outer cap radius .17.")
  native("road","Continuing JANUSITE road","all coil",coilPoints[0],[coilPoints],sources.layer,
    "Layering ZERO’s 145 ordered samples. Preserve the native profile, current/return split and local TURN history.",
    "14.216522 developed extents analytically. 14.214013 extents across the sampled chords. This profile’s Ground datum does not install the elevated Framing on Ground.")
  developed("footing-one","Little ROUNDING Footing 1","all coil",footingPoints[0],layerPaths("footing:first"),sources.layer,
    "First finite cut comparison plus the first bounded furnished Footing readback.","Verify actual receiving cut and common signed mounting.",
    continuity.footings[0].id + " · developed " + continuity.footings[0].address.toFixed(6))
  developed("footing-two","Little ROUNDING Footing 2","all coil",footingPoints[1],layerPaths("footing:alongside"),sources.layer,
    "Alongside finite cut comparison plus the second bounded furnished Footing readback. Count the two source records separately from framing capacity.",
    "Register the second actual friction-free receiving support.",
    continuity.footings[1].id + " · developed " + continuity.footings[1].address.toFixed(6))
  developed("wedging","Intervening WEDGING","all coil",phases[1],[coilPoints.slice(24,49),...layerPaths("cb:wedge-A"),...layerPaths("cb:wedge-B")],sources.continuity,
    "Furnished Footings bound an inspectable interval. Coil phases 24 → 36 → 48 show ⅛ TURN increments and a ¼ TURN total in this recorded winding. This is a phase comparison in the inherited coil.",
    "Find finite insertion and secure support WITHIN the WEDGING. Shared World axis and handedness remain open.",
    "Two actual bounded Footing records · initial capacity FOR TWO is separate. Lanterning never counts Footings.")
  developed("framing","RE-STEPPING AND MAY BE RE-STOMPING CONTRAPTION","all coil ninth",up.toward,
    [[up.from,up.toward], ...layerPaths("footing:halfway-bearing"), ...layerPaths("footing:upright")],sources.perch,
    "UP ONE THROUGHBY OUT ONE, shown with the inherited lower bearing and retained upper/footing comparisons. Framing stands above Ground.",
    "Determine the signed mount to the coil, closure and successor. Neither the phase indexing nor NINTH adds a TURN.")
  gap("wheel-joint","Wheel bearing to Framing","coil ninth",s.wheel,up.from,sources.standing,
    "Retain the Wheel’s hub and the independent lower UP/OUT start. Both inform NINTH’s Looking DOWN without a common imposed pivot.",
    "Survey the housed Wheel, suspended Framing and an actual Shoulder/Eye ray in the same pose.")
  gap("coil-joint","Coiling SEAM registration","all coil",phases[1],midpoint(...displaySeam),sources.coil,
    "The inherited Framing SEAM and conditional near-aperture SEAM share a registration inquiry.",
    "Bring the actual signed Framing cut and the TOWARD aperture into one measured section.")
  record("footing-refused","Original solid-strip Footing comparison","REFUSED","coil",up.from,
    layerPaths("footing:blocked"),sources.layer,
    "The original unshifted Foundation cut remains available as the solid-strip comparison. See the documented refusal and separate alongside/stacked alternatives.")
  gap("footing-joint","Footing insertion","all coil",footingPoints[0],footingPoints[1],sources.continuity,
    "Two actual bounded Footing records with a common source and a possible further insertion between them.",
    "Inspect the finite WEDGING and independent predecessor/successor supports.")

  developed("ninth","NINTH · −45° Regarding","all ninth",p.perchTrial.origin,[span(p.perchTrial.origin,p.perchTrial.opening)],sources.perch,
    "Human-appointed corner Regarding, shown on the retained trial ray. NINTH has no further COB Traversaling extent.",
    "Survey the actual upper opening center and the Human’s Eye from the perch.")
  developed("wheel-top","Wheel-top PRETEND Regarding","ninth coil",[3,1.67,-2.36],[],sources.standing,
    "The Human may PRETEND Regarding FROM the Wheel top TOWARD the SEAM. This address is the top of the retained cap contour.",
    "Register a Wheel-top Eye and the NINTH frame without imposing a common pivot on the material course.")
  record("slate-negative","Old Slate center substitution","REFUSED","ninth",p.perchTrial.forcedSlateRearIntersection,
    [[p.perchTrial.forcedSlateRearIntersection,join.door.origin]],sources.perch,
    "Holding the tested −45° direction and y=8 while forcing the old Slate center crosses the rear wall below y=8.")
  native("monitor","Native monitor stock","all ninth",centerOfBox(j.stock["cb:monitor"]),box(j.stock["cb:monitor"]),sources.joints,
    "Finite opaque stock and retained plane/axle comparator. The former monitor-bottom dividing-line interpretation is SUPERSEDED.")
  developed("seam","SEAM · near-aperture lower edge","all coil ninth course table",midpoint(...displaySeam),[displaySeam],sources.joints,
    "Human-appointed horizontal HERE / OVER ACROSS boundary at the bottom of the near aperture displaying TOWARD, where it meets the LONGHOUSE bridge. Here the finite Slate chart furnishes a proxy edge.",
    "Confirm the actual TOWARD aperture edge and common display/bridge mount.","Trial y=1.65, z=−1.035. Physical monitor bottom y=1.50 remains stock only.")
  native("here","HERE Square & Terrestrial Computering","all ninth course",j.eye,layerPaths("cb:HERE"),sources.layer,
    "Retain the embodied HERE and the three Terrestrial Computer offices: Groundward Flat selection, LONGHOUSE fashioning, and Bug-Eyed Regarding.")
  developed("main-projectioning","Main Projectioning Thing","all ninth table",camera,[],sources.perch,
    "Invariant locality THREE extents UP FROM the Table within the Contraption. Retain the Table datum and fixed location as the Eye Regards.",
    "Survey the fitted mount, optical orientation and actual Eye/Glass registration.")
  developed("glass","Looking THROUGHING THROUGHING Glass","all ninth table",glass,box(j.stock["cb:glass"]),sources.joints,
    "Invariant pane UP OVER ACROSS FROM HERE. Its center is the appointed Crossing address when Regarding FROM HERE OVER ACROSS TOWARD THERE.",
    "Register ray origin, Glass center and reciprocal readback in one fitted chart.")
  gap("crossing-joint","Projectioning Crossing · center registration","ninth table",j.eye,glass,sources.joints,
    "Witness to the signed center relation. The centre tie has its own office alongside the native Eye-to-Slate ray and the invariant projector.",
    "Measure the actual FROM pose and the oriented center of the Glass. Establish the continued directional registration.")
  developed("pretend-projectioning","THIS ONE PRETEND PROJECTIONING-ER THING","all ninth table",j.eye,[], "../conjoint-inspectioning.md#regarding-and-weather",
    "UP OVER the Human’s shoulder FOR Regarding STAGING FOR STANDING, ROUNDABOUT and prospective NAV-STEPPING Regardings. Pin identifies the Human reference only.",
    "Register the shoulder offset and furnished ROUNDABOUT Regardable Stands.")
  developed("outward","45° OUTWARD · material Upstaging","all ninth course",p.bearings.priorBridge.toward,
    [[p.bearings.priorBridge.from,orderedBridge.center]],sources.exchange,
    "The earlier reversible +Y/+Z bridge comparison supplies the equal-component form. It stops .50 in Z before the native monitor plane.",
    "Measure actual staged material approach, finite aperture and LONGHOUSE receiver independently of NINTH’s −45° Eye ray.")

  native("pan","Traversaling Seat · native pan","all valve course",centerOfBox(j.stock["cb:seat"]),box(j.stock["cb:seat"]),sources.joints,
    "Native solid support. Preserve stock and the specific overlap as the foremost CLOSED negative.")
  developed("cushion","Seat Cushion and Mixing Region","all valve course",centerOfBox(axle.cushion),[...box(axle.cushion),...box(j.mix.basin)],sources.joints,
    "Groundward material stands within the Cushion and Mixing Region before rail registration. The surveyed basin envelope has zero R58 triangle contacts.",
    "Trace the ordered input, ONWARD turn and actual UPSTANDING support through the pan/axle relation.")
  native("axle","Square axle · finite edge","all valve course",axle.route[1],[...box(j.stock["cb:square-axle"]),axle.edge],sources.joints,
    "The candidate bearing reaches the actual finite upper rear edge at (3,.94,−3.06). An intended incidence does not alone furnish occupied passage.")
  record("plane-miss","R58 plane-only miss","REFUSED","valve course",axle.crossing,[j.mix.shared],sources.joints,
    "The earlier /62 bearing reaches z=−3.06 at x=3.679524, outside the finite axle x=2.94…3.06.")
  record("pan-refusal","Native pan overlap","REFUSED","all valve course",centerOfBox(axle.panOverlap),box(axle.panOverlap),sources.joints,
    "The .25 CUBICAL onset overlaps the solid pan by .025 in Y. The isolated OPEN gauge leaves this negative intact.")
  developed("portal","Valve · detached reservation portal","all valve course",centerOfBox(axle.portal),box(axle.portal),sources.joints,
    "OPEN comparison of the .30 square portal with the .25 CUBICAL, +.025 each side. Candidate sliding Valve; no mounted leaf, travel axis or seal was recovered.",
    "Compare a finite shutter section with existing String through it and carry its occupied envelope into the actual pan and jamb.")
  gap("valve-joint","Valve mount · pan to portal","all valve course",axle.route[1],centerOfBox(axle.portal),sources.joints,
    "The candidate placement is distinct from the finite edge and the native solid onset.",
    "Measure the slide axis and supported throat, and show what happens to a String already across the opening.")
  developed("membrane","Corresponding Exchange Membrane","all valve course",join.floor.origin,[], "../interim-constitutional-analysis.md",
    "Fresh IN-Stringing and retained Groundward material may be afforded through separately qualified receipts. The Floor pin indexes the related Exchange office.",
    "Recover the signed membrane faces, authorized input/return and independent continuing custody.")
  native("needle","Needle & Inkwell","all valve course",n.inkwell,[n.retained,n.aimed],sources.joints,
    "Retain the .350 Needle rooted at (2.30,1.20,−1.40) and the equal-length signed aim TOWARD the Inkwell. The Inkwell retains Baptisming.",
    "Vertical source plus alternative (-.534522,+.801784,-.267261) unit bearing.")
  gap("needle-joint","Needle support and Inkwell receiver","valve course",n.aimed[1],n.inkwell,sources.joints,
    "An aimed bearing and a supported Needle/Inkwell fit are separate tests.",
    "Check both supports and the finite inlet before admitting a joined bore.")
  developed("globular","Globular letters · two Strings","valve course",n.inkwell,
    [circle(n.inkwell,.075),circle(n.inkwell,.075,"xy"),
      ...[-.10,.10].map(y=>[shifted(n.inkwell,-.14,y,0),shifted(n.inkwell,.14,y,0)])],
    "../joints.js","Earlier detached Inkwell scale specimen of globular form and two independent String sides. Rail registration follows entrance through the Cage.",
    "Recover the supported letter cross section and both String exits at the actual Valve and Cage.")
  native("r58","R58 · ordered material","course valve",join.gauge.source_section.center,
    [j.mix.sectionFrames.map(frame=>frame.center),...j.mix.sectionFrames.map(frame=>closed(frame.vertices))],sources.joints,
    "Inherited .12 × .02 ribbon, signed sections /55–/88. The retained R58 path and separate bend comparison preserve original addresses.")
  developed("bends","TWO TOWARD THREE · ONWARD and UPSTANDING","all course valve",route[2],
    [route.slice(0,3),route.slice(3,5),route.slice(5,7)],sources.joints,
    "Separate centerline comparison. The two under-Seat turns and the Floor-side UPSTANDING bend retain their antecedents.",
    "Survey the mounted incoming and outgoing faces. Section lengths and angles do not establish a continuous occupied join.",
    "Inherited detached full trace 8.272019 developed extents; turns 77.747°, 78.939°, 134.624°.")
  gap("r58-floor","R58 departure to Floor Gauge","all valve course",join.gauge.source_section.center,join.rim,sources.joints,
    "The ordered /63 section clears the detached .60 Gauge centrally by .240. +.250 displacement refuses by .010.",
    "Measure the physical transfer across the finite gap using the same section order.")
  gap("onward-joint","ONWARD bend to Floor","course",route[2],route[3],sources.joints,
    "The inherited detached bend and Floor witnesses stand at either end. The finite support between them remains open.",
    "Inspect the occupied turn and the matching Floor receiver with the retained section.")
  gap("upstanding-joint","UPSTANDING join beyond lower threshold","course",route[4],route[5],sources.joints,
    "Retains both witnessed endpoints between the lower threshold and the detached receiving course.",
    "Measure the supported bend at the selected Valve disposition.")
  record("gauge-refusal","Floor Gauge · +.250 width refusal","REFUSED","valve course",join.rim,
    [closed(join.gauge.floor_chart_corners.map(v=>shifted(v,.25,0,0)))],sources.joints,
    "The ordered .12 × .02 material clears the .60 Gauge by .240 when centred. Displacing it +.250 along width refuses by .010.")
  native("floor","Gallery Floor","all valve course",join.floor.origin,[closed(join.floor.points),...layerPaths("gallery-door:1:ground")],sources.joints,
    "Groundward Floor reference and retained Folder File FROM. Distinguish the finite Floor chart from the native Door jamb.")
  native("door","Gallery Door · Floor-side threshold","all valve course",route[4],layerPaths("gallery-door:1:principal"),sources.layer,
    "Native lower Gallery Door. The .64 vertical gap from Floor y=−.32 to jamb y=.32 is a historical comparator.")
  gap("door-joint","Floor and lower Door .64 datum","valve course",[4.34,-.32,-3],[4.34,.32,-3],sources.layer,
    "Vertical difference at the registered jamb coordinates. The Valve’s identity with this gap remains YELLOW.",
    "Measure the true joint and stock at both ends before assigning shutter travel.")
  native("slate","Near aperture · Slate Door","ninth course",join.door.origin,[closed(join.door.points)],sources.joints,
    "Finite signed Slate chart retained as its own address. It supplies the comparison edge for the corrected horizontal SEAM.")
  developed("longhouse","LONGHOUSE Gallery","all course table",join.longhouse.origin,[closed(join.longhouse.points)],sources.joints,
    "Separate +45° entrance chart. LONGHOUSE Wall affords fashioning and STAGING FOR STANDING.",
    "Survey the actual bridge, Staging Door and receiving support.")
  developed("staging-door","Situationing Staging Door · entrance","all course table",join.longhouse.origin,[],sources.joints,
    "Human-appointed entrance to LONGHOUSE. The marker indexes the inherited Longhouse reference and grants no mounted Door profile.",
    "Register the actual entrance jamb and Cage there.")
  developed("cage-office","CUBICAL Letter Cage at the Staging Door","all course",join.longhouse.origin,
    [],"../conjoint-inspectioning.md#valve-and-material-succession",
    "Human appoints the Cage at the entrance to LONGHOUSE. Letters enter with one String on each side and gain the XT TOWARD XT registration here.",
    "The pin indexes the appointed entrance. The existing finite Cage geometry remains at the separate source trial until a signed entrance mount is established.")
  developed("cage","Earlier CUBICAL Letter Cage · finite stock trial","course valve",route[4],
    box(stage.cageToes.map((v,i)=>shifted(v,0,(i ? 1 : -1)*stage.cageSide/2,(i ? 1 : -1)*stage.cageSide/2))),
    sources.measurements,"The displayed .25 CUBICAL and two toe locations are the earlier finite trial at the lower comparison. The office is now at the LONGHOUSE entrance, indexed by the Staging Door.",
    "Register the earlier section at the actual entrance without moving the inherited witness. Confirm both String exits and transfer to XT TOWARD XT.")
  gap("cage-joint","Cage trial → appointed entrance","all course",route[4],join.longhouse.origin,sources.measurements,
    "The Cage stands constitutionally at the Staging Door; the old coordinates remain inspectable separately.",
    "Furnish the first signed finite receiving frame for the Cage, both String sides and the rail start.")
  native("rail","XT TOWARD XT · rail comparisons","all course table",rail.samples[40].point,
    [rail.samples.map(v=>v.point),stage.cageToes],sources.rail,
    "The old RAIL trace and the two historical toe points retain separate addresses. Letters emerge globular with a String on each side, then gain rail registration THROUGH the Cage at LONGHOUSE. The Doll stitches the Leading and Trailing Toes UPON the Road.")
  gap("rail-joint","LONGHOUSE entrance to rail registration","course table",join.longhouse.origin,rail.samples[0].point,sources.rail,
    "The display keeps the existing rail start as a locator, with the particular receiving XT still open.",
    "Name the actual first rail address and verify the Doll’s two stitching contacts and separate COB securing.")
  native("roundabout","ROUNDABOUT Gallery","all coil table",coilPoints[72],
    [...layerPaths("cob:roundabout"),...layerPaths("cob:return")],sources.layer,
    "Inherited ROUNDABOUT route and continuing return comparison. JANUSITE inscriptionings and Lanterning Bug Appointmentings make subsequent Traversaling EN-Vizionizing-Menting-able without allocating Footings.")
  developed("weather","Situationing Weather · Oscillationing Airiness Gauge","coil table",[3.179592,1.711633,-3.40],[[[3.179592,1.711633,-3.40],[3.152653,1.699388,-3.34]]],
    "../conjoint-inspectioning.md#regarding-and-weather",
    "Retained Seat-back hit pair for the return Gauge. The newly appointed subsequent Regarding office stands through Lanterning and ROUNDABOUT.",
    "Appoint what the Gauge measures in that later Traversaling. Sensor and mechanical form remain open.")
  native("table","RE-Surfacing Table","all course table",table,layerPaths("cb:table"),sources.layer,
    "Native annulus. ONE-AND-A-HALF FOR HERE and ONE-AND-A-HALF OVER ACROSS retain independent signed receiving/Regarding offices.")
  developed("receiver","Reciprocal footprint and Regardings","all table",receiver.frame.origin.map((v,i)=>v+(i===0 ? .75 : 0)),
    receiver.separateReciprocalEyes.map(eye=>[eye.origin,[6.75,3.02,-2]]),sources.perch,
    "Existing held footprint and reciprocal bearings. Rim margin .616117, bore margin .305 for the .25 footprint.",
    "Appoint the actual signed side, then demonstrate occupied receiving before claiming acquired Standing.")
  gap("table-joint","LONGHOUSE to reciprocal Table","all course table",join.longhouse.origin,[6.75,3.02,-2],sources.perch,
    "Candidate exit and receiving footprint are separate end witnesses.",
    "Recover an ordered occupied interval, finite clearance and explicit acquiring receipt.")
  native("cloth","Sail Cloth · acquired readback","all table course",midpoint(s.poses[0].cloth[0],s.poses[0].cloth[2]),[closed(s.poses[0].cloth)],sources.standing,
    "Acquired material’s readback remains distinct from staged material and held aperture.")
  developed("collar","JANUSITE Collar · STAGING","all table course",stage.collarSection.center,[closed(stage.collarSection.vertices)],sources.measurements,
    "Holds STAGING FOR STANDING in the retained R58 section. The held aperture and separate acquired Cloth persist.",
    "Register finite reception, handoff and actual qualifying support.")
  native("accounts","Stringing and Chaining · two operations","course table",j.seat,[j.seam.string],sources.joints,
    "Existing Pocketing: COB pins the new YT TOWARD YT to the prior line. New Pocketing: Little Pocket POOFING Needle THROUGH the COB selects new WEDGING; qualified RE-STEP precedes fashioning.",
    "Initial numerical Stringing and Chaining balances remain YELLOW. Regarding posts no withdrawal, acquisition or debit.")
  native("harbor","Observationing Harbor","all course table",s.harbor,[],sources.standing,
    "Recovered locality (3.42,1.55,−2.18). Compare prospective results offered for Regarding, distinct from securing fashioned material.",
    "Retain the same Harbor in all Regards. Successful prospective output supplies no acquisition receipt.")
  gap("harbor-joint","Harbor results and retained material","all table",s.harbor,table,sources.standing,
    "The Observationing Harbor may furnish an addressed results readback alongside LONGHOUSE fashioning and Table reception.",
    "Appoint one actual result returned to the retained Harbor under the same File File. Keep the Table’s securing receipt independent.")
  return {items, footingPoints, phases, displaySeam, valve:{cube:stage.cageSide,width:stage.reservationPortalWidth},
    frozen:w.frozen, world:w.world, portal:axle.portal}
}
