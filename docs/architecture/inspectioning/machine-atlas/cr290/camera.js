"use strict";

const data = JSON.parse(document.getElementById("camera-evidence").textContent);
const byId = id => document.getElementById(id);
const add = (a, b) => a.map((x, i) => x + b[i]);
const sub = (a, b) => a.map((x, i) => x - b[i]);
const scale = (a, factor) => a.map(x => x * factor);
const dot = (a, b) => a.reduce((sum, x, i) => sum + x * b[i], 0);
const norm = a => Math.hypot(...a);
const unit = a => norm(a) > 1e-9 ? scale(a, 1 / norm(a)) : null;
const signPoint = (p, chart) => chart === "B" ? [p[0] + 3, p[2] + 5.02, .4 - p[1]] : p;
const nativePoint = (p, chart) => chart === "B" ? [p[0] - 3, .4 - p[2], p[1] - 5.02] : p;
const signDirection = (v, chart) => chart === "B" ? [v[0], v[2], -v[1]] : v;
const epsilon = 1e-9;
const fixed = data.optics;
const eye = data.signed.A.eye;
const light = data.signed.A.light;
const returning = data.ninth.reciprocal;
const into = (name, origin, toward, office, basis) => ({
  name, origin, forward: unit(sub(toward, origin)), office, basis
});

const cameras = {
  table: into("Invariant TABLE Camera", fixed.invariant_camera, fixed.structural_table,
    "Registered public datum · Computatorium.registration/0", "A +X and −Z in the TABLE plane; normal +Y"),
  eye: into("Seated Eye", eye, data.ninth.opening,
    "Prepared body ray · EmbodiedRegarding.read/4 and NinthPerch.read/0", "A +Y is body UP"),
  light: into("Aimed Light (projection)", light, data.ninth.opening,
    "Prepared independent projection ray · NinthPerch.read/0", "A +Y is body UP"),
  ninth: into("NINTH reciprocal", returning.from, returning.toward,
    "Prepared reciprocal optical ray · NinthPerch.read/0", "Registered Perch rectangle"),
  upper: into("NINTH upper approach", data.ninth.origin, data.ninth.opening,
    "Prepared Perch-to-Opening comparison · NinthPerch.read/0", "Registered Perch rectangle"),
  ...Object.fromEntries(data.corners.A.entrances.map(row => [
    row.corner, into("FOUR · " + row.corner, row.from, data.corners.A.regard.target,
      "Prepared corner view · ProjectioningManifold.corner_regard/3", "Historical HERE ordered FOUR")
  ])),
  snail: {name:"Snail House Camera", office:"Live rendered basis · snail_body.js", basis:"Owner-local mount unmeasured"},
  string: {name:"String issuance", office:"TwoZeroLocalities issuing comparison", basis:"Actual pupil and issue basis unbound"},
  mounted: {name:"Camera WITH Eye", office:"Owner and occasion required", basis:"Mount, pupil and receiver unbound"},
  monitor: {name:"Fixed Monitor presentation", office:"Monitor-local flat view · snail_body.js", basis:"Presentation plane; no measured eye"},
  virtual: {name:"Virtual TABLE / workshop orbit", office:"Presentation positions and lens · workshop and survey controls", basis:"Depends on live orbit, tilt, chart and viewport"},
  ordinary: {name:"Ordinary Orbit / Side / Target", office:"at-rest-aperture.js perspective renderer", basis:"Current virtual pose and selection required"}
};

const average = points => scale(points.reduce(add, [0, 0, 0]), 1 / points.length);
const targets = {
  "table-center": ["Finished TABLE center (bore)", fixed.finished_table],
  "table-edge": ["Finished TABLE rim (+X)", add(fixed.finished_table, [1.5, 0, 0])],
  "table-face": ["Finished TABLE annulus", add(fixed.finished_table, [.75, 0, 0])],
  "crossing": ["Historical FOUR center", data.corners.A.regard.target],
  "ninth": ["NINTH opening reference", data.ninth.opening],
  "ninth-near": ["NINTH near opening center", average(data.ninth.through[0])],
  "ninth-edge": ["NINTH near opening lower edge", data.ninth.through[0][0]],
  "ninth-far": ["NINTH far opening center", average(data.ninth.through[1])],
  "seam-here": ["S-E-A-M, HERE side", sub(average(data.seam), [0, 0, .01])],
  "seam-there": ["S-E-A-M, THERE side", add(average(data.seam), [0, 0, .01])],
  "bunting": ["Bunting U13 · prepared sample 72", data.u13.prepared_next.point],
  "five": ["Structural FIVE reference", data.five.point],
  ...Object.fromEntries(data.stations.flatMap(([station, division, , , fixedPoint, trial]) => [
    ["s"+station, ["Station "+station+" · A04 "+division, fixedPoint]],
    ["s"+station+"-trial", ["Station "+station+" · prepared rise", trial]]
  ])),
  ...Object.fromEntries(data.gauge.A.comparisons.flatMap(row => [
    ["g"+row.station, ["Raised Gauge "+row.address, row.raised_gauge]],
    ["g"+row.station+"-trial", ["Raised 1.30 path "+row.address, row.raised_traversal]]
  ])),
  ...Object.fromEntries(data.doors.flatMap((door, i) => [
    ["d"+(i+1), [door.id+" face center", average(door.corners)]],
    ["d"+(i+1)+"-edge", [door.id+" face edge", door.corners[0]]],
    ...door.pockets.flatMap(p => [
      ["d"+(i+1)+"p"+p.ordinal, [door.id+" · Pocketing "+p.ordinal+" CENTER", p.center]],
      ["d"+(i+1)+"p"+p.ordinal+"-edge", [door.id+" · Pocketing "+p.ordinal+" edge", p.footprint[0]]]
    ])
  ]))
};

function cutBox(from, toward, bounds) {
  const dir = sub(toward, from);
  let enter = 0;
  let leave = 1;
  for (let i = 0; i < 3; i++) {
    const [low, high] = bounds.map(point => point[i]);
    if (Math.abs(dir[i]) < epsilon) {
      if (from[i] < low - epsilon || from[i] > high + epsilon) return null;
      continue;
    }
    const t = [low, high].map(edge => (edge - from[i]) / dir[i]).sort((a, b) => a - b);
    enter = Math.max(enter, t[0]);
    leave = Math.min(leave, t[1]);
    if (enter > leave + epsilon) return null;
  }
  return enter < 1 - epsilon && leave > epsilon ? {parameter: enter, point: add(from, scale(dir, enter))} : null;
}

function check(camera, target, chart, side) {
  if (!camera.origin) return {state:"Unmeasured", reason:"Qualified origin or live view is absent"};
  const from = side === "reverse" ? target : camera.origin;
  const toward = side === "reverse" ? camera.origin : target;
  const length = norm(sub(toward, from));
  const depth = dot(sub(target, camera.origin), camera.forward);
  const signedFrom = signPoint(from, chart);
  const signedToward = signPoint(toward, chart);
  const returned = sub(signedToward, sub(signedToward, signedFrom));
  const inverse = norm(sub(nativePoint(returned, chart), from));
  const cuts = [["Glass", "cb:glass"], ["Opaque Monitor", "cb:monitor"]]
    .map(([name, id]) => ({name, hit:cutBox(from, toward, data.boxes[id])}))
    .filter(entry => entry.hit)
    .sort((a, b) => a.hit.parameter - b.hit.parameter);
  const opaque = cuts.find(entry => entry.name === "Opaque Monitor");
  const visibleAxis = depth > epsilon &&
    norm(sub(sub(target, camera.origin), scale(camera.forward, depth))) < epsilon;
  const ownChannel = camera === cameras.table &&
    target[1] === fixed.finished_table[1];
  const onBore = ownChannel && norm(sub(target, fixed.finished_table)) < .32;
  const state = length < epsilon ? "Unmeasured" : opaque ? "Occluded" :
    depth < -epsilon ? "Behind" : onBore ? "Outside" : visibleAxis ? "Visible on axis" :
      cuts.length ? "Partial" : "Unmeasured";
  const reason = opaque ? "Filed stock cut at "+ (opaque.hit.parameter * length).toFixed(6)+" EX-TENT" :
    length < epsilon ? "Source and target coincide" :
    onBore ? "The axial point falls inside the TABLE bore, outside the annular finish" :
    visibleAxis ? "Clear measured central ray against the registered Glass/Monitor pair" :
    depth < -epsilon ? "Target is behind the filed forward axis" :
      cuts.length ? "Finite Glass cut; full optical field is unmeasured" :
        "Clear diagnostic segment against this stock pair; optical field is unmeasured";
  return {state, reason, depth, length, inverse, signedFrom, signedToward, cuts, from};
}

const selectors = ["camera","target","chart","side","magnification"];
const defaults = {camera:"eye", target:"d2p1", chart:"A", side:"forward", magnification:"1"};
const values = Object.fromEntries(selectors.map(id => [id, byId(id)]));
const option = (parent, value, name) => {
  const item = document.createElement("option");
  item.value = value;
  item.textContent = name;
  parent.append(item);
};
Object.entries(cameras).forEach(([id,camera]) => option(values.camera,id,camera.name));
Object.entries(targets).forEach(([id,[name]]) => option(values.target,id,name));

function saved() {
  try { return JSON.parse(sessionStorage.getItem("cr290-camera-reading") || "{}"); }
  catch { return {}; }
}

function persist(focus) {
  const state = Object.fromEntries(selectors.map(id => [id, values[id].value]));
  if (focus) state.focus = focus;
  try { sessionStorage.setItem("cr290-camera-reading", JSON.stringify(state)); } catch {}
}

function restore() {
  const state = saved();
  for (const [id, control] of Object.entries(values)) {
    control.value = state[id] || defaults[id];
    if (!control.value) control.value = defaults[id];
  }
  if (state.focus && values[state.focus]) values[state.focus].focus({preventScroll:true});
  render();
}

function plot(result, chart, zoom) {
  const drawing = byId("reading-plot");
  drawing.toggleAttribute("hidden", !result.signedFrom);
  if (!result.signedFrom) return;
  const a = result.signedFrom;
  const b = result.signedToward;
  const axis = p => chart === "A" ? p[1] : -p[2];
  const span = Math.max(Math.abs(b[0]-a[0])/545, Math.abs(axis(b)-axis(a))/145, .007);
  const view = p => [360+(p[0]-(a[0]+b[0])/2)/span * zoom,
    105-(axis(p)-(axis(a)+axis(b))/2)/span * zoom];
  const [x1,y1] = view(a);
  const [x2,y2] = view(b);
  const set = (id, attrs) => Object.entries(attrs).forEach(([key,value]) => byId(id).setAttribute(key,value));
  set("reading-ray",{x1,y1,x2,y2});
  set("reading-origin",{cx:x1,cy:y1});
  set("reading-target",{cx:x2,cy:y2});
  set("reading-from",{x:x1+9,y:y1-7});
  set("reading-to",{x:x2+9,y:y2-7});
  const cut = result.cuts[0];
  if (cut) {
    const [cx,cy] = view(signPoint(cut.hit.point, chart));
    set("reading-cut",{cx,cy,visibility:"visible"});
  } else set("reading-cut",{visibility:"hidden"});
}

const num = v => v === undefined ? "—" : Math.abs(v) < 1e-9 ? "0" : v.toFixed(6);
const point = p => p ? "(" + p.map(num).join(", ") + ")" : "—";
function render() {
  const camera = cameras[values.camera.value];
  const chart = values.chart.value;
  const side = values.side.value;
  const [targetName,target] = targets[values.target.value];
  const result = check(camera,target,chart,side);
  const status = camera.name+" → "+targetName+" · "+chart+" · "+result.state+".";
  if (byId("camera-status").textContent !== status) byId("camera-status").textContent = status;
  const scope = result.signedFrom ? result.cuts.map(x =>
    x.name+" "+point(signPoint(x.hit.point,chart))+" at "+num(x.hit.parameter*result.length)+" EX-TENT").join(" → ") : "";
  const door = values.target.value.match(/^d([1-8])p([12])$/);
  const evidence = door ? data.doors[Number(door[1])-1].pockets[Number(door[2])-1].rays[chart] : null;
  const items = [["Office",camera.office],["Parent frame",camera.basis],["Origin → target",point(result.signedFrom)+" → "+point(result.signedToward)],
    ["Filed forward",camera.forward ? point(signDirection(camera.forward,chart)) : "Unmeasured"],
    ["Range and depth",num(result.length)+" / "+num(result.depth)+" EX-TENT"],["Finite cuts",scope || result.reason],
    ["Inverse",result.inverse === undefined ? "Unmeasured" : point(result.signedFrom)+" · residual "+num(result.inverse)+" EX-TENT"]];
  if (evidence) items.push(["Native Door reading",(evidence[0]?"Directed prepared pair":"Directed prepared refusal")+
    " · Eye "+num(evidence[2])+" · Light "+num(evidence[3])+" · Monitor-through "+evidence[1]]);
  const detail = byId("camera-detail");
  detail.replaceChildren(...items.flatMap(([label,value]) => {
    const key=document.createElement("dt"), entry=document.createElement("dd");
    key.textContent=label;
    entry.textContent=value;
    return [key,entry];
  }));
  const matrix = document.createDocumentFragment();
  for (const [name,p] of Object.values(targets)) {
    const row = document.createElement("tr");
    const read = check(camera,p,chart,side);
    const cells = [name,read.state+" · "+read.reason,num(read.length),num(read.depth),num(read.inverse)];
    cells.forEach((value,i) => {
      const cell=document.createElement(i===0?"th":"td");
      if (i===0) cell.scope="row";
      cell.textContent=value;
      row.append(cell);
    });
    matrix.append(row);
  }
  byId("camera-matrix").replaceChildren(matrix);
  plot(result,chart,Number(values.magnification.value));
}

for (const [id, control] of Object.entries(values)) {
  control.addEventListener("change", () => { persist(id); render(); });
}
for (const anchor of document.querySelectorAll(".camera-header a,.camera-nav a")) {
  anchor.addEventListener("click", () => { persist(saved().focus); });
}
window.addEventListener("pageshow", restore);
