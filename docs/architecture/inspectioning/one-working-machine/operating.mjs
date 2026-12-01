import { add, center, cross, distance, dot, length, norm, sub, times } from "./model.mjs";

const tolerance = 1e-9;
const X = [1, 0, 0], Y = [0, 1, 0], Z = [0, 0, 1];
const planePoint = (p, axis, at) => p.map((x, i) => i === axis ? at : x);
const lerp = (a, b, t) => add(a, times(sub(b, a), t));
const radians = angle => angle * Math.PI / 180;
const degrees = angle => angle * 180 / Math.PI;
const onAxis = (basis, local) => basis.reduce((sum, p, i) => add(sum, times(p, local[i])), [0, 0, 0]);
const affine = (origin, basis, point) => add(origin, onAxis(basis, point));
const invert = (origin, basis, point) => basis.map(axis => dot(axis, sub(point, origin)));

export function rotate(vector, axis, angle) {
  const a = radians(angle);
  return add(add(times(vector, Math.cos(a)), times(cross(axis, vector), Math.sin(a))),
    times(axis, dot(axis, vector) * (1 - Math.cos(a))));
}

function square(origin, u, v, half) {
  return [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([a,b]) =>
    add(origin, add(times(u, a * half), times(v, b * half))));
}

export function boxOf(points) {
  return [0, 1, 2].reduce(([lo, hi], i) => {
    const values = points.map(p => p[i]);
    lo.push(Math.min(...values));
    hi.push(Math.max(...values));
    return [lo, hi];
  }, [[], []]);
}

function section(point, tangent, profile) {
  const normal = norm(tangent);
  const defaultWidth = cross(Y, normal);
  const width = Math.hypot(...defaultWidth) > tolerance ? norm(defaultWidth) : X;
  const up = norm(cross(normal, width));
  const vertices = [[-1,-1],[1,-1],[1,1],[-1,1]].map(([a, b]) =>
    add(point, add(times(width, a * profile.width / 2), times(up, b * profile.thickness / 2))));
  return { point, normal, width, up, vertices };
}

export function sections(nodes, profile) {
  return nodes.map((node, i) => {
    const before = nodes[Math.max(0, i - 1)].point;
    const after = nodes[Math.min(i + 1, nodes.length - 1)].point;
    return { ...node, ...section(node.point, node.axis ?? sub(after, before), profile) };
  });
}

function frame(id, origin, basis, side, predecessor = null) {
  const [u, up, out] = basis;
  const left = sub(origin, times(u,side/2));
  return {
    id, predecessor, origin, basis, xt: [left, add(left, u)], up, out,
    left: times(u, -1), right: u, yt: u,
    // Local Square chart is a transverse face with its lower-left at the inherited origin.
    face: [[0,0,0],[side,0,0],[side,side,0],[0,side,0]].map(p => affine(left, basis, p)),
    groundFace:[[0,0,0],[side,0,0],[side,0,side],[0,0,side]].map(p=>affine(left,basis,p)),
    diagonals: {
      A: [[0,0,0],[side,side,0]].map(p => affine(left, basis, p)),
      B: [[0,side,0],[side,0,0]].map(p => affine(left, basis, p))
    }
  };
}

function inherit(data, register, contact, profile, roll) {
  const coil = data.layer.pieces.find(part => part.id === "snail:coil").paths[0];
  const coilReport = data.coiling.coil;
  const samplesPerTurn = (coil.length - 1) / coilReport.windings;
  const quarter = samplesPerTurn * register.dimensions.framingTurn;
  const eighth = samplesPerTurn * register.dimensions.footingTurn;
  const [zero, foot] = data.world.fixed.zero_one;
  const inPlane = ([x,,z]) => [x, 0, z];
  const chordStart = inPlane(sub(coil[0], foot));
  const chordNext = inPlane(sub(coil[1], foot));
  const sense = Math.sign(dot(cross(chordStart, chordNext), Y));
  const angle = sense * 360 * register.dimensions.framingTurn;
  const footOffset = sub(zero,foot);
  const centerFOUR = center(data.standing.fourTrial);
  const seed = planePoint(add(contact, footOffset), 0, centerFOUR[0]);
  const first = frame("THIS ONE STANDINGING LANDINGING FROM HERE", seed,
    [X,Y,Z], register.dimensions.here);
  const frames = [first], transitions = [];
  const nodes = [{id:"snail:coil/0", station:0, point:first.origin}];
  for (let i = 0; i < 2; i++) {
    const from = frames.at(-1);
    const displacement = add(times(from.up, register.dimensions.up), times(from.out, register.dimensions.out));
    const next = frame("RE-STEPPING Framing " + (i + 2), add(from.origin, displacement),
      from.basis.map(axis => rotate(axis, from.up, angle)), register.dimensions.here, from.id);
    const low = i * quarter, high = low + quarter;
    // Retain native sampled bow offsets while mapping the quarter chord to its signed joint endpoints.
    for (let j = low + 1; j <= high; j++) {
      const t = (j - low) / quarter;
      const inheritedBow = sub(coil[j], lerp(coil[low], coil[high], t));
      nodes.push({id:"snail:coil/" + j, station:j,
        point:add(lerp(from.origin, next.origin, t), rotate(inheritedBow,norm(displacement),roll))});
    }
    transitions.push({ id:"RE-STEP trial " + (i + 1), predecessor:from.id, successor:next.id,
      axis:from.up, angle, displacement, receiver:next.origin, predecessorBasis:from.basis, successorBasis:next.basis,
      inverse:{axis:from.up,angle:-angle,translation:times(displacement,-1)},
      interval:[low, high], footingStations:[low + eighth, high],
      landingings:[
        {office:"THIS HERE APPROACHING LANDINGING", frame:from.id, face:from.face},
        {office:"THIS NEXT APPROACHING LANDINGING FROM HERE", frame:next.id, face:next.face}
      ] });
    frames.push(next);
  }
  const ribbon = sections(nodes, profile);
  const pad = data.joints.axle.cubeAtRise[1][0] - data.joints.axle.cubeAtRise[0][0];
  const footings = transitions.flatMap(transition => transition.footingStations.map((station, i) => {
    const section = ribbon[station];
    const bottom = Math.min(...section.vertices.map(p => p[1]));
    const p = planePoint(section.point, 1, bottom);
    const platform = square(p, X, Z, pad / 2);
    return { id:"Little ROUNDING Footing /" + station, station, parent:transition.predecessor, index:i + 1,
      phase:sense * 360 * register.dimensions.footingTurn, contact:p, platform, section:section.id,
      footprintMargin:Math.min(...section.vertices.flatMap(q => [pad/2 - Math.abs(q[0]-p[0]), pad/2 - Math.abs(q[2]-p[2])])),
      support:"Derived bearing plane through lowest finite vertex. Native floor support still requires a seated mount." };
  }));
  return { frames, transitions, coil, ribbon, footings, capacity:2, sense, eighth, quarter, roll,
    convention:"Positive right-hand about World +Y. Seed Y from seated contact, Z from contact plus World ZERO-to-foot depth offset and X from the retained centered FOUR.",
    map:"Station order unchanged. The native bow relative to each quarter chord is rolled about the successor chord before addition to it. Sections use the unchanged finite R58 gauge. Length is measured anew; no payout.",
    nativePrefixLength:length(coil.slice(0, quarter*2 + 1)), mappedLength:length(nodes.map(node => node.point)) };
}

// Signed monitor articulation is a reference transformation, independent of a material crossing.
function articulation(data, datum, assembly) {
  const monitor = center(data.world.stock["cb:monitor"].bounds);
  const head = data.body.landmarks.head;
  const ninth = data.perch.perchTrial.origin;
  const incoming = norm(sub(monitor, head)), outgoing = norm(sub(ninth, monitor));
  const axis = norm(cross(incoming, outgoing));
  const angle = degrees(Math.acos(Math.max(-1, Math.min(1, dot(incoming, outgoing)))));
  const t = (head[1] - datum.contact[1]) / incoming[1];
  const constitutionalGroundward = sub(head, times(incoming, t));
  const shellZ = data.world.partitions.primary_Z;
  const bands = [[data.world.eight[0][2],shellZ],[shellZ,data.world.eight[1][2]]];
  const map = [0,0,monitor[2] - shellZ];
  const floor = data.joints.exchange.floor.origin;
  const upturned = assembly.frames[0].groundFace.map(p => add(floor, rotate(sub(p, floor), X, -90)));
  return {
    origin:monitor, axis, angle, inverse:{origin:monitor,axis,angle:-angle}, incoming, outgoing,
    forward:[constitutionalGroundward, head, monitor, ninth],
    reciprocal:[ninth,monitor,head,constitutionalGroundward], constitutionalGroundward, bands,
    bandReadback:bands.map(interval => interval.map(z => z + map[2])), sourceToReadback:map,
    readbackToSource:times(map,-1), upturned, upturnedAxis:X, upturnedDegrees:-90
  };
}

function between(a,b,bounds) {
  // Ray slab intersection restricted to the finite segment [0, 1].
  let near = 0, far = 1;
  for (let i=0; i<3; i++) {
    const delta = b[i] - a[i];
    if (Math.abs(delta) < tolerance) {
      if (a[i] < bounds[0][i] - tolerance || a[i] > bounds[1][i] + tolerance) return null;
      continue;
    }
    const params = [bounds[0][i],bounds[1][i]].map(value => (value-a[i])/delta).sort((x,y)=>x-y);
    near = Math.max(near, params[0]);
    far = Math.min(far, params[1]);
    if (near > far + tolerance) return null;
  }
  return lerp(a,b,near);
}

export function clearance(ribbon, stock) {
  const refusals = [], uncertain = [];
  let minimum = Infinity;
  for (let i=1; i<ribbon.length; i++) {
    const a = ribbon[i-1], b = ribbon[i];
    const [lo,hi] = boxOf([...a.vertices,...b.vertices]);
    for (const [solid, [low,high]] of stock) {
      const margin = Math.max(...lo.map((v, j)=>Math.max(low[j]-hi[j], v-high[j])));
      minimum = Math.min(minimum,margin);
      if (margin > tolerance) continue;
      const centerHit = between(a.point,b.point,[low,high]);
      const cornerHit = a.vertices.map((corner,j)=>between(corner,b.vertices[j],[low,high])).find(Boolean);
      const record = { interval:[a.id,b.id], solid, margin, hit:centerHit ?? cornerHit ?? null };
      (record.hit ? refusals : uncertain).push(record);
    }
  }
  return { minimumSeparatingMargin:minimum, refusals, uncertain,
    clear:!(refusals.length || uncertain.length) };
}

function segmentSeparation(a,b,c,d) {
  const u = sub(b,a), v = sub(d,c), w = sub(a,c);
  const [uu,vv,uv] = [dot(u,u),dot(v,v),dot(u,v)];
  const [uw,vw] = [dot(u,w),dot(v,w)];
  const sign = uu*vv-uv*uv;
  const clamp = x => Math.max(0,Math.min(1,x));
  const t = (uv*vw-vv*uw)/sign, r = (uu*vw-uv*uw)/sign;
  if (sign > tolerance && t >= 0 && t <= 1 && r >= 0 && r <= 1) {
    return distance(lerp(a,b,t),lerp(c,d,r));
  }
  return Math.min(...[a,b].map(p=>distance(p,lerp(c,d,clamp(dot(sub(p,c),v)/vv)))),
    ...[c,d].map(p=>distance(p,lerp(a,b,clamp(dot(sub(p,a),u)/uu)))));
}

function hullMargin(a, b) {
  // Include all chord crosses and triangle normals. Any separating projection
  // bounds the convex hull of both endpoint sections, irrespective of triangulation.
  const directions = vertices => vertices.flatMap((p,i)=>vertices.slice(i+1).map(q=>sub(q,p)));
  const axes = (vs, ws) => vs.flatMap(v=>ws.map(w=>cross(v,w)));
  const ha = directions(a), hb = directions(b);
  let margin = -Infinity;
  for (const vector of [...axes(ha,ha),...axes(hb,hb),...axes(ha,hb)]) {
    if (Math.hypot(...vector)<=tolerance) continue;
    const axis = norm(vector);
    const pa = a.map(p=>dot(p,axis)), pb = b.map(p=>dot(p,axis));
    margin = Math.max(margin,Math.min(...pa)-Math.max(...pb),Math.min(...pb)-Math.max(...pa));
  }
  return margin;
}

export function separation(ribbon, profile) {
  const diameter = Math.hypot(profile.width,profile.thickness);
  const examined = [];
  const skipped = [];
  for (let i=1; i<ribbon.length; i++) {
    const [a,b] = ribbon.slice(i-1,i+1);
    let intermediate = 0;
    for (let k=i+2; k<ribbon.length; k++) {
      const [c,d] = ribbon.slice(k-1,k+1);
      intermediate += distance(ribbon[k-2].point,c.point);
      const key = [a.id,b.id,c.id,d.id];
      if (intermediate <= diameter) {
        skipped.push(key);
        continue;
      }
      const capsule=segmentSeparation(a.point,b.point,c.point,d.point)-diameter;
      examined.push({cells:key, margin:capsule>tolerance ? capsule :
        hullMargin([...a.vertices,...b.vertices],[...c.vertices,...d.vertices]),
        method:capsule>tolerance ? "capsule" : "finite section hull"});
    }
  }
  examined.sort((a,b)=>a.margin-b.margin);
  return {nearest:examined[0], conflicts:examined.filter(p=>p.margin<=tolerance), skipped,
    scope:"Capsule and finite-section hull separation for nonlocal pairs. Adjacent and short intermediate cells require a separate bend/radius proof."};
}

function relief(pan, throat) {
  const [a,b] = pan, [lo,hi] = throat;
  // Trial removes only the X/Z rectangle through the retained pan thickness.
  return [
    [[a[0],a[1],a[2]],[lo[0],b[1],b[2]]],
    [[hi[0],a[1],a[2]],[b[0],b[1],b[2]]],
    [[lo[0],a[1],a[2]],[hi[0],b[1],lo[2]]],
    [[lo[0],a[1],hi[2]],[hi[0],b[1],b[2]]]
  ];
}

function gate(id, origin, axis, half, ribbon, symmetric = false) {
  const source = ribbon.find(node => node.id === id);
  const direction = norm(axis);
  const width = source.width, up = source.up;
  const extent = typeof half === "number" ? [half,half] : half;
  const outside = source.vertices.map(p => sub(p, origin));
  const margin = Math.min(...outside.flatMap(p => [extent[0] - Math.abs(dot(p,width)),extent[1] - Math.abs(dot(p,up))]));
  const aperture = [[-1,-1],[1,-1],[1,1],[-1,1]].map(([a,b])=>add(origin,
    add(times(width,a*extent[0]),times(up,b*extent[1]))));
  return {id, origin, axis:direction, width, up, margin, aperture,
    dimensions:extent.map(v=>2*v), symmetric,
    stockVertices:source.vertices, basisError:dot(direction,source.normal)-1 };
}

function passage(data, register, joint, profile, assembly, axisChoice = "corridor") {
  const stock = data.world.stock;
  const mid = joint.origin[2];
  const eye = data.world.eye;
  const out = Z;
  const height = mid - eye[2];
  const aperture = add(eye, add(times(Y,height),times(out,height)));
  const cob = add(aperture, add(times(Y,data.world.eight[1][2]-mid), times(Z,data.world.eight[1][2]-mid)));
  const portal = data.joints.axle.portal, valve = center(portal);
  const valveHalf = (portal[1][0] - portal[0][0])/2;
  const table = data.perch.table;
  const floor = data.joints.exchange.floor.origin, cage = data.joints.mix.course[4];
  const longhouse = data.joints.exchange.longhouse.origin;
  const cageAxis = norm(sub(cage, floor));
  const cageMouth = sub(cage,times(cageAxis,valveHalf));
  const cageExit = add(cage,times(cageAxis,valveHalf));
  const rail = data.rail.samples.slice(0,7);
  const railApproach = sub(rail[0].point,times(norm(rail[0].tangent),valveHalf * (axisChoice === "normal" ? 1 : 2)));
  const lastRail = rail.at(-1);
  const railExit = add(lastRail.point,times(norm(lastRail.tangent),valveHalf));
  const half = register.refinement.crossingHalf;
  const gapX = (stock["cb:monitor"].bounds[1][0]+stock["cb:table"].bounds[0][0])/2;
  const halfReach = register.refinement.through;
  const tableRim = [table.center[0] + table.radius * .6, table.top + profile.thickness / 2, table.center[2]];
  const tableEntry = sub(tableRim, times(X, table.radius * .20));
  const upper = planePoint(aperture,1,Math.max(aperture[1],longhouse[1])+half);
  const exitZ = mid+half;
  const axis = axisChoice === "normal" ? Z : norm(sub([gapX,aperture[1],exitZ],aperture));
  const approach = add(aperture, times(axis,-half));
  const head = add(aperture,times(axis,-halfReach));
  const below = planePoint(valve,1,stock["cb:seat"].bounds[0][1] - profile.width);
  const above = planePoint(valve,1,portal[1][1] + profile.width);
  const node = (id, point, axis) => ({id,point,...(axis ? {axis} : {})});
  const previousFraming = assembly.ribbon.at(-1);
  const incoming = [
    {...previousFraming,id:"Framing to issuing socket",axis:previousFraming.normal},
    node("Framing departure · near side", add(previousFraming.point,times(Z,-half))),
    node("Return to receiving height", [previousFraming.point[0],head[1]+half,previousFraming.point[2]-half]),
    node("Needle lead", add(head,times(axis,-half))),
    node("Issuing Head", head, axis),
    node("Crossing HERE HALF", approach,axis), node("Projectioning Crossing",aperture,axis),
    node("Crossing OVER ACROSS HALF",add(aperture,times(axis,half)),axis),
    node("Above monitor · exit", [gapX,aperture[1],exitZ]),
    node("Gallery descent", [gapX,floor[1],exitZ]),
    node("Gallery Floor approach", [gapX,floor[1],floor[2]]),
    node("Gallery Floor",floor,cageAxis),
    node("Cage mouth",cageMouth,cageAxis),
    node("CUBICAL Letter Cage",cage,cageAxis),
    node("Cage jamb exit",cageExit,cageAxis)
  ];
  const middle = [
    node("Mixing · ONWARD",below,Y), node("Groundward Selectioning Valve",valve,Y),
    node("Mixing · UPSTANDING",above,Y),
    node("RAIL coupling approach",railApproach,rail[0].tangent),
    ...rail.map(sample=>node(sample.id,sample.point,sample.tangent)),
    node("RAIL coupling exit",railExit,lastRail.tangent),
    node("Above native Pan", [gapX,railExit[1],railExit[2]]),
    node("Far approach", [gapX,above[1],mid-half]),
    node("Above Gallery return", [gapX,upper[1],mid-half]),
    node("Above monitor · return", [gapX,upper[1],longhouse[2]]),
    node("LONGHOUSE approach", [longhouse[0],upper[1],longhouse[2]]),
    node("LONGHOUSE receiver",longhouse),
    ...(axisChoice === "normal" ? [] : [node("LONGHOUSE outward separation",planePoint(longhouse,2,exitZ+half))]),
    node("Table approach", [tableEntry[0],upper[1],tableEntry[2]]),
    node("Table support begins",tableEntry,X), node("Tail at Table receiving address",tableRim,X)
  ];
  const ribbon = sections([...incoming,...middle], profile);
  const retained = Object.entries(stock).filter(([id])=>id !== "cb:table").map(([id,s])=>[id,s.bounds]);
  const native = clearance(ribbon,retained);
  const panRelief = relief(stock["cb:seat"].bounds,portal);
  const revised = retained.filter(([id])=>id!=="cb:seat").concat(panRelief.map((b,i)=>["Trial Pan stock /"+i,b]));
  const installed = clearance(ribbon,revised);
  const mouthBelow = aperture[1] - stock["cb:monitor"].bounds[1][1];
  const crossingOpening = [half,mouthBelow/2];
  const gates = [gate("Projectioning Crossing",aperture,axis,crossingOpening,ribbon,true),
    gate("Cage mouth",cageMouth,cageAxis,valveHalf,ribbon),
    gate("CUBICAL Letter Cage",cage,cageAxis,valveHalf,ribbon),
    gate("Cage jamb exit",cageExit,cageAxis,valveHalf,ribbon),
    gate("Groundward Selectioning Valve",valve,Y,valveHalf,ribbon)];
  // Table result checks the horizontal supported segment against the circle and bore.
  const final = ribbon.slice(-2);
  const radial = final.flatMap(s=>s.vertices.map(p=>Math.hypot(p[0]-table.center[0],p[2]-table.center[2])));
  const support = { marginAtRim:table.radius-Math.max(...radial),
    marginFromBore:Math.min(...final.map(s=>s.point[0]-table.center[0]))-table.boreRadius,
    lowest:Math.min(...final.flatMap(s=>s.vertices.map(p=>p[1]))), top:table.top };
  const tableApproach = clearance(ribbon.slice(0,-2), [["cb:table",stock["cb:table"].bounds]]);
  support.precedingLowest = Math.min(...ribbon.at(-3).vertices.map(p=>p[1]));
  const self = separation(ribbon,profile);
  const level = {longhouse:longhouse[1], roundabout:table.top, fromLonghouse:table.top-longhouse[1],
    inverse:longhouse[1]-table.top, resolvedPoint:[longhouse[0],table.top,longhouse[2]],
    correspondence:"Read measured elevation relative to each receiver. This signed chart offset preserves the operative level and leaves native mounts fixed."};
  const targets = [eye,aperture,cob];
  const sightRefusals = retained.flatMap(([id,bounds])=>targets.slice(1).flatMap((p,i)=>{
    const hit=between(targets[i],p,bounds);
    return hit ? [{id,hit}] : [];
  }));
  return {
    aperture, cob, gates, panRelief, native, installed, ribbon, stock, profile, support, targets, sightRefusals,
    tableApproach, self, level, crossingOpening, initialOpeningOverlap:Math.max(0,half-mouthBelow),
    crossingEnvelope:[sub(aperture,[1,1,1]),add(aperture,[1,1,1])],
    railJoin:{first:rail[0].id,last:lastRail.id, approach:railApproach, exit:railExit, nativeRailCount:data.rail.samples.length},
    previewMount:"Cage at inherited Staging Door center, axis from the Floor to that Door. Its collar derives from the earlier detached portal gauge. Crossing opening centered at the verified 45° candidate above the monitor.",
    fashioning:{center:aperture, axis, here:times(axis,-halfReach), overAcross:times(axis,halfReach),
      points:[add(aperture,times(axis,-halfReach)),aperture,add(aperture,times(axis,halfReach))]},
    table, tableRim, cobAtTable:add(tableRim,Y), floor, longhouse, valve, cage, cageMouth, cageExit, middle,
    nativeRoute:data.joints.mix.course,
    developingMaterial: length(ribbon.map(p=>p.point)),
    actualCourseAuthorized:false, receipt:null
  };
}

function bodily(data) {
  const contact = center(Object.values(data.body.contactPatches).flat());
  const landmarks = data.body.landmarks;
  const shoes = ["L","R"].map(side => {
    const [ankle,toe] = [landmarks[side+"ankle"],landmarks[side+"toe"]];
    const heel = planePoint(ankle,1,toe[1]);
    const extent = distance(heel,toe);
    const u = norm(sub(toe,heel));
    const wide = norm(cross(Y,u));
    const pad = [heel, toe].flatMap((p,i) => (i ? [1,-1] : [-1,1]).map(sign=>add(p,times(wide, sign*extent/4))));
    return { side, heel,toe,extent,pad };
  });
  return { contact, seat:data.world.fixed.zero_one[2], worldZero:data.world.fixed.zero_one[0],
    axleFoot:data.world.fixed.zero_one[1], nativeGroundY:data.world.eight[0][1], sacral:landmarks.hip,
    sacralFromContact:sub(landmarks.hip,contact), head:landmarks.head, upHere:null,
    headZero:null, neck:landmarks.neck, ear:[landmarks.Lear,landmarks.Rear], shoes };
}

export function probe(model, u, v) {
  const [first] = model.assembly.frames;
  const side = model.appointments.here;
  const origin = model.probeOrigin;
  const mouth = affine(first.xt[0], first.basis, [u*side,v*side,0]);
  const dir = norm(sub(mouth,origin));
  const reach = distance(origin,first.origin) + side + model.datum.shoes[0].extent;
  const advanced = distance(origin,mouth);
  const hit = u >= 0 && v >= 0 && u+v <= 1+tolerance && advanced <= reach;
  return { origin, mouth, dir, reach, prospective: hit ? "WEDGING @ " + [u,v].map(x=>x.toFixed(2)).join(", ") : null,
    along:advanced, transverse:first.basis[0], local:invert(first.xt[0],first.basis,mouth),
    reference:hit ? "Folder File and appointed File File stay at this addressed locality." : "Refused outside triangular WEDGING or working reach.",
    event:hit ? {conditional:"IF the named WEDGING address is appointed, THEN it may supply a COB Regarding target.",
      authority:null,execution:null,receipt:null} : null };
}

export function poses(assembly, course, clearanceKey = "installed") {
  const first = assembly.frames[0];
  const itinerary = [
    {id:"AT REST", condition:"Inherited reference", frame:first.id, endpoint:first.origin, predecessor:null,
      material:null, operation:"Reference", room:"No newly furnished Standing", cob:first.origin},
    {id:"EIGHT, ZERO", condition:"Optional Quiet Alcove", frame:first.id, endpoint:course.cob, predecessor:"AT REST",
      material:null, observationOnly:true, operation:"Regarding Stand",
      room:"FROM NINTH retained · COB at candidate EIGHT, ZERO", cob:course.cob}
  ];
  let previous = itinerary[0].id;
  for (const transition of assembly.transitions) {
    for (const station of transition.footingStations) {
      const footing = assembly.footings.find(item=>item.station === station);
      const section = assembly.ribbon[station];
      itinerary.push({
        id:footing.id, predecessor:previous, frame:transition.predecessor, transition:transition.id,
        condition:footing.footprintMargin>0 ? "Footing under finite section · trial" : "Footing footprint refuses",
        endpoint:footing.contact, cob:section.point, operation:"WEDGING", material:section.id, room:"Directed trial · no receipt"
      });
      previous = footing.id;
    }
    itinerary.push({id:transition.successor, predecessor:itinerary.at(-1).id, frame:transition.successor,
      condition:"Quarter-TURN receiving frame · trial", endpoint:transition.receiver, transition:transition.id,
      cob:transition.receiver, operation:"RE-STEP trial", material:assembly.ribbon[transition.interval[1]].id,
      room:"Directed trial · no receipt"});
    previous = transition.successor;
  }
  let blocked = false;
  const run = course[clearanceKey];
  const supportsFit = assembly.swept.clear && !course.combined.conflicts.length && course.tableApproach.clear && !course.self.conflicts.length &&
    course.gates.every(g=>g.margin>tolerance) && course.support.marginAtRim>0 &&
    course.support.marginFromBore>0 && course.support.precedingLowest>course.support.top &&
    Math.abs(course.support.lowest-course.support.top)<tolerance;
  for (const [i,section] of course.ribbon.entries()) {
    const prior = course.ribbon[i-1]?.id;
    const last = run.refusals.find(f=>f.interval[0]===prior) ??
      run.uncertain.find(f=>f.interval[0]===prior);
    if (last) blocked = true;
    itinerary.push({
      id:section.id, condition:last ? "REFUSED · " + last.solid :
        blocked ? "Prospective beyond withheld joint" : "Finite trial section",
      predecessor:itinerary.at(-1).id, frame:assembly.frames.at(-1).id, endpoint:section.point,
      cob:section.id==="Tail at Table receiving address" ? course.cobAtTable : section.point,
      material:section.id, operation:section.id==="Tail at Table receiving address" ?
        (blocked || !supportsFit ? "RE-ZIPPERING withheld" : "RE-ZIPPERING trial · securing address") : "JANUSITE Routing",
      room:"Retained trial interval · no consequence", refusal:last ?? null
    });
  }
  if (!blocked && supportsFit) {
    const final = itinerary.at(-1);
    itinerary.push({...final,id:"Securing · trailing toe",predecessor:final.id,
      operation:"COB RE-ZIPPERING trial",condition:"Head and Tail retain ordered supported addresses"});
    itinerary.push({...final,id:"ROUNDABOUT · retained receiving result",predecessor:"Securing · trailing toe",
      operation:"ROUNDABOUT readback",condition:"Finite supported trial · same operative Gallery level"});
  }
  return itinerary.map((pose,index)=>{
    const frame = assembly.frames.find(f=>f.id===pose.frame);
    const from = itinerary.find(prior=>prior.id===pose.predecessor)?.endpoint ?? pose.endpoint;
    const sectionIndex = course.ribbon.findIndex(section => section.id === pose.material);
    const phase = pose.refusal ? "refused" : pose.condition.startsWith("Prospective") ? "prospective" :
      pose.operation==="COB RE-ZIPPERING trial" || pose.operation==="ROUNDABOUT readback" ? "secured trial" :
      sectionIndex>=0 ? "staged trial" : "reference and framing";
    return {...pose,index,receipt:null,from,toward:pose.endpoint,delta:sub(pose.endpoint,from),
      local:invert(frame.origin,frame.basis,pose.endpoint), world:pose.endpoint,
      XT:frame.xt,YT:frame.yt,UP:frame.up,OUT:frame.out,
      materialReadback:{phase,through:sectionIndex>=0 ? [course.ribbon[0].id,course.ribbon[sectionIndex].id] : null,
        support:phase==="secured trial" ? [course.ribbon.at(-2).id,course.ribbon.at(-1).id] : null},
      payout:null, acquired:false};
  });
}

export function operate(data, register, profile) {
  const datum = bodily(data);
  const frameStock = Object.entries(data.world.stock).map(([id,s])=>[id,s.bounds]);
  const tried = [0,-45,-90,-135,180,45,90,135].map(roll=>{
    const candidate = inherit(data,register,datum.contact,profile,roll);
    return {...candidate,swept:clearance(candidate.ribbon,frameStock),self:separation(candidate.ribbon,profile)};
  });
  const assembly = tried.find(option=>option.swept.clear && !option.self.conflicts.length && option.footings.every(f=>f.footprintMargin>tolerance)) ?? tried[0];
  const joint = articulation(data, datum, assembly);
  const normalTrial = passage(data, register, joint, profile, assembly, "normal");
  const route = passage(data, register, joint, profile,assembly);
  const stock = data.standing.outer;
  const ringCenter = center(boxOf(stock));
  const first = assembly.ribbon[0];
  const circularFold = {
    id:"A Segmentationing · circular-fold trial", stand:first.id, origin:first.point,
    source:"standing-witness.json:outer · native Wheel rim contour reused as a trial carrier",
    fold:stock.map(p=>add(first.point,rotate(sub(p,ringCenter),first.width,-90))),
    rim:stock.map(p=>add(first.point,sub(p,ringCenter))),
    angle:-90, axis:first.width, continuity:assembly.frames[0].id
  };
  route.combined = separation([...assembly.ribbon,...route.ribbon.slice(1)],profile);
  const ending = route.ribbon.slice(-2);
  route.securing = {
    leadingToe:ending[0], trailingToe:ending[1],
    Head:route.ribbon.find(s=>s.id==="Issuing Head").id, Tail:ending[1].id,
    spliceAt:route.ribbon[0].id,
    sharedFiniteEnd:route.ribbon[0].vertices.every((p,i)=>distance(p,assembly.ribbon.at(-1).vertices[i])<tolerance),
    releaseAllowed:false
  };
  return {
    baseline:"d0afee3e7fa2fbb596ba38ed7cc7a81410a6d0bd",
    commissionSHA256:"32355469b5547b07651b8f8c97b224da56eab995760afb6ba84648a0c494dbda",
    world:data.world.world,frozen:data.world.frozen,source:"snail:coil / R58 finite gauge / raw RAIL retained separately",
    direction:"FROM HERE TOWARD THERE", xt:"FROM THE LEFT", datum, assembly, joint, route, circularFold,
    alternatives:{coilRolls:tried.map(option=>({roll:option.roll,swept:option.swept,
      self:option.self,footings:option.footings.map(footing=>footing.footprintMargin),
      centerline:option.roll===assembly.roll ? undefined : option.ribbon.map(s=>s.point)})), normalOrdering:{ axis:normalTrial.fashioning.axis, contacts:normalTrial.self.conflicts,
      axisGates:normalTrial.gates.map(g=>g.margin), retainedSolid:normalTrial.native, ribbon:normalTrial.ribbon }},
    appointments:register.dimensions, orderedRelations:register.relations, probeOrigin:data.body.landmarks.Rwrist,
    poses:poses(assembly,route), nativePoses:poses(assembly,route,"native"), custody:{receipt:null,payout:null,acquired:[],released:[]}
  };
}
