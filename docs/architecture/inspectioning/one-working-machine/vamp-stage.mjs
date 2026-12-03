import {add, sub, times} from "./model.mjs";
import {createVampGeometry, sampleVamp, vampWedging} from "./vamp-geometry.mjs";
import {holdVamp, measureVampGrip, readyVamp, setVampRate, setVampTarget, tickVamp} from "./vamp-motor.mjs";

const number = value => Number(value.toFixed(4));
const coordinates = points => points.map(point => point.map(number).join(",")).join(" ");
const midpoint = (a, b) => times(add(a, b), .5);
const boxEdges = ([low, high]) => {
  const [a, b, c] = low;
  const [x, y, z] = high;
  const face = depth => [[a,b,depth],[x,b,depth],[x,y,depth],[a,y,depth],[a,b,depth]];
  const front = face(c);
  const back = face(z);
  return [front, back, ...front.slice(0, 4).map((point, index) => [point, back[index]])];
};
const world = value => JSON.stringify(value);
const bound = (value, minimum, maximum) => Math.max(minimum, Math.min(maximum, value));
const short = (value, limit = 55) => Array.from(value ?? "").length > limit
  ? Array.from(value).slice(0, limit - 1).join("") + "…" : value ?? "";
const visibleAnchor = point => point && point.every(value => value >= 12 && value <= 768);

const words = {
  a: "A · STAGING FOR Standing", through: "ALONGSIDE WITH · THROUGH THREE", b: "B · Standing TOWARD HERE",
};

const shortContact = "PRETEND Bellows Camera witness · actual passage, roof Standing and acquisition HELD.";

export function mountVampStage({root, chart, viewport, snapshot, saveCamera, restoreCamera, alignCamera, motionReading, element, makeSvg}) {
  const records = new Map(snapshot.things.map(record => [record.id, record]));
  const nativeWorld = records.get("world");
  const scope = element("section", {class: "vamp-controls", "aria-label": "COB passage"});
  const entry = element("div", {class: "vamp-entry"});
  const controls = element("div", {id: "vamp-controls", class: "vamp-operating", hidden: ""});
  const group = (className, label) => element("div", {class: className, role: "group", "aria-label": label});
  const bearings = group("vamp-bearings", "Signed Regardings");
  const movement = group("vamp-movement", "PRETEND motion");
  const timeline = group("vamp-timeline", "Motion rate and progress");
  const theButton = (id, text, attributes = {}) => element("button", {id: "vamp-" + id, type: "button", ...attributes}, text);
  const start = theButton("start", "Inspect the signed passage", {"aria-controls": controls.id, "aria-expanded": "false"});
  const fromCross = theButton("from-cross", "Regard WEDGING", {class: "vamp-cross-handle", hidden: "",
    "aria-controls": controls.id});
  const viewA = theButton("view-a", "View A · HERE");
  const viewThrough = theButton("view-through", "Through THREE");
  const viewB = theButton("view-b", "View B · OVER ACROSS");
  const fashion = theButton("fashion", "Fashion in A");
  const elect = theButton("elect", "Regard Native World EIGHT", {"aria-pressed": "true"});
  const play = theButton("play", "Play");
  const hold = theButton("hold", "Hold");
  const reverse = theButton("reverse", "Reverse");
  const footing = theButton("footing", "Stop on the Footing");
  const dismiss = theButton("dismiss", "Dismiss and Return");
  const grip = theButton("grip", "Grip and draw along the rail", {"aria-describedby": "vamp-grip-help"});
  const gripHelp = element("span", {id: "vamp-grip-help", class: "vamp-visually-hidden"},
    "Drag either way and release to park. Arrow keys move along the rail. Press to play or hold.");
  const status = element("output", {id: "vamp-status", class: "vamp-status", "aria-live": "polite"});
  const hand = element("output", {id: "vamp-hand", hidden: "", class: "vamp-visually-hidden", "aria-live": "off"});
  const rate = element("input", {id: "vamp-rate", type: "range", min: .25, max: 2.5, step: .05, value: 1});
  const rateOutput = element("output", {id: "vamp-rate-reading", for: rate.id}, "1×");
  const progress = element("input", {id: "vamp-progress", type: "range", min: 0, max: 1, step: .001, value: 0});
  const progressLabel = element("label", {for: progress.id}, "Rail position");
  const rateLabel = element("label", {for: rate.id}, "Rate ");
  progressLabel.append(progress);
  rateLabel.append(rateOutput, rate);
  bearings.append(viewA, viewThrough, viewB, fashion, elect);
  movement.append(play, hold, reverse, footing, dismiss);
  timeline.append(progressLabel, rateLabel);
  controls.append(bearings, movement, grip, timeline, status, gripHelp, hand);
  entry.append(start);
  scope.append(entry, controls);
  const layer = makeSvg("g", {id: "vamp-presentation", "aria-label": "COB · continuing PRETEND passage", hidden: ""});
  const ground = makeSvg("g", {id: "vamp-registered-rail"});
  const garment = makeSvg("g", {id: "vamp-moving-presentation"});
  layer.append(ground, garment);
  chart.append(layer);
  viewport.append(fromCross);

  let authority = null;
  let textPreview = "";
  let geometry = null;
  let geometryA = null;
  let geometryB = null;
  let project;
  let active = false;
  let staticDirty = true;
  let motor = readyVamp();
  let view = "a";
  let traceOffice = "a";
  let particular = nativeWorld;
  let election = true;
  let frame;
  let clock;
  let gesture;
  let direction = 1;
  let usingBefore = null;
  let visualAnchor = null;
  let previousCamera = null;
  let returnBinding = null;
  const bearingsUsed = new Map();
  const A = () => authority?.a.draft ?? authority?.a.standing;
  const B = () => authority?.b.standing;
  const proposal = () => authority?.b.prospective;
  const inheritedB = () => B() ?? proposal();
  const selectedMaterial = () => returnBinding ? returnBinding.material : traceOffice === "b" ? inheritedB() : A();
  const asFlag = flag => String(Boolean(flag));

  function line(parent, id, points, className, attrs = {}, close = false) {
    if (!points?.length) return null;
    const plotted = points.map(project);
    const properties = {id, class: className, "data-world": world(points), ...attrs};
    const node = plotted.every(Boolean)
      ? makeSvg(close ? "polygon" : "polyline", {...properties, points: coordinates(plotted)})
      : makeSvg("g", {...properties, "data-clipped": "true"});
    parent.append(node);
    return node;
  }

  function label(parent, id, anchor, value, className = "vamp-label", dx = 0, dy = 0) {
    const point = project(anchor);
    if (!visibleAnchor(point)) return null;
    const x = bound(point[0] + dx, 104, 676);
    const y = bound(point[1] + dy, 25, 751);
    const node = makeSvg("text", {id, class: className, x: number(x), y: number(y),
      "text-anchor": "middle", "data-world": world(anchor)}, value);
    parent.append(node);
    return node;
  }

  function mark(parent, id, point, className, radius = 6, attrs = {}) {
    const pixel = project(point);
    if (!visibleAnchor(pixel)) return null;
    const node = makeSvg("circle", {id, class: className, cx: number(pixel[0]), cy: number(pixel[1]),
      r: radius, "data-world": world(point), ...attrs});
    parent.append(node);
    return node;
  }

  function bindMaterial(node, material, office) {
    if (!node) return;
    node.dataset.office = office;
    if (!material) return;
    node.dataset.term = material.term;
    node.dataset.turn = material.turn;
    node.dataset.material = material.material;
    node.dataset.source = typeof material.source === "string" ? material.source : world(material.source);
    node.dataset.authoredWords = material.text;
    node.append(makeSvg("title", {}, material.term + " · TURN " + material.turn + " · " + material.text));
  }

  function surface(side, stand, title, material, office) {
    const group = makeSvg("g", {id: "vamp-surface-" + side.toLowerCase(), "data-bearing": world(stand.bearing),
      "data-normal": world(stand.aperture.normal), "data-source": stand.id});
    bindMaterial(group, material, office);
    const suffix = side.toLowerCase();
    mark(group, `vamp-seat-${suffix}`, stand.seat, "vamp-signed-seat", 7);
    mark(group, `vamp-eye-${suffix}`, stand.eye, "vamp-signed-eye", 5);
    line(group, `vamp-eye-bearing-${suffix}`, [stand.eye, stand.point], "vamp-view-bearing");
    mark(group, `vamp-material-anchor-${suffix}`, stand.point, "vamp-material-anchor", 8);
    line(group, "vamp-aperture-" + side.toLowerCase(), stand.aperture.corners, "vamp-face",
      {"data-world-center": world(stand.aperture.center)}, true);
    line(group, "vamp-cross-" + side.toLowerCase(), stand.cross.corners, "vamp-plane-cross",
      {"data-world-center": world(stand.cross.center)}, true);
    if (stand.crossing) line(group, "vamp-crossing-a", stand.crossing.corners, "vamp-plane-cross",
      {"data-world-center": world(stand.crossing.center), "data-scope": "distinct registered FOUR Crossing"}, true);
    for (const [index, corner] of stand.cross.corners.entries()) {
      const next = stand.cross.corners[(index + 1) % stand.cross.corners.length];
      line(group, "vamp-" + side.toLowerCase() + "-joint-" + index, [midpoint(corner, next), stand.cross.center], "vamp-joint");
    }
    const pin = project(stand.aperture.center);
    const labelX = side === "A" ? 28 : 752;
    const align = side === "A" ? "start" : "end";
    if (visibleAnchor(pin)) group.append(makeSvg("line", {class: "vamp-surface-leader",
      x1: side === "A" ? 110 : 670, y1: 78, x2: pin[0], y2: pin[1]}));
    group.append(makeSvg("text", {id: "vamp-signed-" + suffix, class: "vamp-label vamp-surface-label",
      x: labelX, y: 49, "text-anchor": align, "data-world": world(stand.aperture.center)}, title));
    const caption = material
      ? side === "B" && !B() ? "Prospective · " + short(material.text, 17) : short(material.text, 24)
      : side === "B" ? "Awaiting qualified Standing" : "Ready FOR Fashioning";
    group.append(makeSvg("text", {id: "vamp-standing-" + suffix, class: "vamp-label vamp-material-label",
      x: labelX, y: 76, "text-anchor": align, "data-world": world(stand.point)}, caption));
    ground.append(group);
  }

  function drawRegistered() {
    ground.replaceChildren();
    const {seam, strings, coil, footings, bellows, ceiling} = geometry;
    surface("A", geometryA.A, "4 · RIGHT HERE", A(), A() === authority?.a.draft ? "prospective" : "A readback");
    surface("B", geometryB.B, "4 · PROJECTED TOWARD HERE", inheritedB(),
      B() ? "qualified inheritance" : proposal() ? "prospective inheritance · PRETEND" : "awaiting A");
    line(ground, "vamp-seam", seam.line, "vamp-seam", {"data-center": world(seam.center), "data-scope": "PRETEND THREE"});
    label(ground, "vamp-seam-caption", seam.center, "PRETEND SEAM · THREE", "vamp-label vamp-seam-caption", 0, -23);
    for (const [index, string] of strings.entries()) {
      const side = index === 0 ? "here" : "across";
      const node = line(ground, "vamp-string-" + side, string.points, "vamp-string vamp-string-" + side,
        {"data-source": string.id});
      bindMaterial(node, selectedMaterial(), index === 0 ? "A to THREE" : "THREE to B");
    }
    line(ground, "vamp-coil", coil.points, "vamp-coil", {"data-source": coil.sourceId});
    for (const [index, footing] of footings.entries()) {
      const anchor = footing?.point;
      const point = anchor && project(anchor);
      if (!visibleAnchor(point)) continue;
      line(ground, "vamp-footing-platform-" + index, footing.platform, "vamp-footing-platform",
        {"data-station": footing.station}, true);
      mark(ground, "vamp-rounded-footing-" + index, anchor, "vamp-rounded-footing", 8, {"data-station": footing.station,
        "data-progress": footing.progress, "data-turn": footing.turn});
      if (index === 0) label(ground, "vamp-footing-caption-" + index, anchor,
        "Little ROUNDING Footing", "vamp-label vamp-joint-label", 104, 25);
    }
    if (bellows?.sections) {
      const group = makeSvg("g", {id: "vamp-bellows", "data-center": world(bellows.center)});
      bellows.sections.forEach((section, index) => line(group, "vamp-bellows-section-" + index,
        section.corners ?? section, "vamp-bellows-section", {}, true));
      ground.append(group);
      label(ground, "vamp-bellows-caption", bellows.center, "Bellows Camera", "vamp-label vamp-joint-label", 0, 31);
    }
    const ceilingPoint = ceiling?.crossing?.point ?? (Array.isArray(ceiling?.crossing) ? ceiling.crossing : null);
    if (ceilingPoint) {
      label(ground, "vamp-ceiling", ceilingPoint, "Ceiling witness · roof HELD", "vamp-label vamp-joint-label", 0, -18);
    }
    staticDirty = false;
  }

  function cloth(sample, body, color) {
    const standing = vampWedging(geometry, motor.progress);
    const attributes = {"data-bearing": world(sample.tangent), "data-phase": sample.phase,
      "data-continuation": world(sample.point), "data-source": standing.head.id};
    line(body, "vamp-wedging", standing.head.corners, "vamp-wedging-face " + color, attributes, true);
    line(body, "vamp-wedging-fore", standing.tail.corners, "vamp-wedging-face " + color, attributes, true);
    for (const [index, edge] of standing.lines.slice(2).entries()) {
      line(body, "vamp-wedging-edge-" + index, edge, "vamp-wedging-edge");
    }
  }

  function projectedPaths(paths, anchor, center, radius) {
    const source = project(anchor);
    if (!source) return null;
    const edges = paths.map(path => path.map(project));
    const extent = Math.max(1, ...edges.flat().filter(Boolean).map(point => Math.hypot(...sub(point, source))));
    const scale = radius / extent;
    const mapped = edges.map(path => path.every(Boolean) ? path.map(point => add(center, times(sub(point, source), scale))) : null);
    return {mapped, scale};
  }

  function putInCircle(cob, circle, radius) {
    if (!election || !particular) return;
    const halves = particular === nativeWorld ? [geometry.regions.here, geometry.regions.projected] : [];
    const bounded = halves.flatMap(half => boxEdges(half.bounds));
    const edges = particular.paths.filter(path => path.length > 1);
    const plotted = projectedPaths([...edges, ...bounded], particular.anchor, circle, radius * .64);
    if (!plotted) return;
    const copy = makeSvg("g", {id: "vamp-world-copy", "data-source": particular.id,
      "data-source-world": world(particular.anchor), "data-destination": world(circle),
      "data-presentation-scale": plotted.scale, "data-scope": "optical enlargement; native Thing remains registered"});
    plotted.mapped.slice(0, edges.length).forEach((path, index) => {
      if (path) copy.append(makeSvg("polyline", {id: "vamp-world-edge-" + index, points: coordinates(path)}));
    });
    for (const [index, half] of halves.entries()) {
      const region = makeSvg("g", {id: index === 0 ? "vamp-half-here" : "vamp-half-projected",
        "data-depth": half.depth, "data-world": world(half.bounds), "aria-label": half.office,
        "data-scope": "PRETEND common frame · installed partition YELLOW"});
      plotted.mapped.slice(edges.length + index * 6, edges.length + (index + 1) * 6).forEach(path => {
        if (path) region.append(makeSvg("polyline", {points: coordinates(path)}));
      });
      copy.append(region);
    }
    cob.append(copy);
  }

  function putCrossInCircle(cob, center, radius) {
    const face = (traceOffice === "b" ? geometry.B : geometry.A).cross;
    const corners = face.corners;
    const edges = corners.map((corner, index) => midpoint(corner, corners[(index + 1) % corners.length]));
    const spokes = [[edges[0], edges[2]], [edges[1], edges[3]]];
    const projected = projectedPaths(spokes, face.center, center, radius * .64);
    if (!projected) return;
    for (const [index, path] of projected.mapped.entries()) {
      if (!path) continue;
      cob.append(makeSvg("polyline", {class: "vamp-inside-cross", points: coordinates(path),
        "data-world": world(spokes[index]), "data-source": face.id}));
    }
  }

  function putWedgeInCircle(cob, center, radius, sample) {
    const standing = vampWedging(geometry, motor.progress);
    const plotted = projectedPaths(standing.lines, sample.point, center, radius * .64);
    if (!plotted) return;
    const fitted = makeSvg("g", {id: "vamp-body-wedging", "data-world": world(standing.lines),
      "data-anchor": world(sample.point), "data-source": standing.head.id});
    for (const [index, path] of plotted.mapped.entries()) {
      if (!path) continue;
      fitted.append(makeSvg("polyline", {points: coordinates(path),
        class: index < 2 ? "vamp-wedge-clothing-face" : "vamp-wedge-clothing-edge"}));
    }
    cob.append(fitted);
  }

  function arced(id, center, radius) {
    const [x, y] = center;
    return makeSvg("path", {id, d: `M ${x-radius} ${y} A ${radius} ${radius} 0 0 1 ${x+radius} ${y}`});
  }

  function drawCourseWords() {
    let nearest = geometry.inscriptions[0];
    const distance = reading => Math.abs(reading.progress - motor.progress);
    geometry.inscriptions.forEach((inscription, index) => {
      if (distance(inscription) < distance(nearest)) nearest = inscription;
      const sample = sampleVamp(geometry, inscription.progress);
      const node = label(garment, `vamp-course-word-${index}`, sample.point, inscription.text,
        "vamp-label vamp-course-word", 0, index % 2 ? -34 : 33);
      if (node) node.dataset.progress = inscription.progress;
    });
    return nearest.text;
  }

  function drawMoving(sample) {
    garment.replaceChildren();
    const dot = project(sample.point);
    if (!dot) return;
    const phase = String(sample.phase?.id ?? sample.phase);
    const isFooting = sample.station !== null && geometry.footings.some(footing => Math.abs(footing.station - sample.station) < 1.25);
    const texture = motor.progress === 0 && view === "a" && !election ? "fashion"
      : isFooting ? "joint" : view === "b" || phase === "receiving" ? "reciprocal" : "transit";
    layer.dataset.wardrobe = texture;
    const bodies = makeSvg("g", {id: "vamp-wedging-clothes", "data-wardrobe": texture});
    garment.append(bodies);
    cloth(sample, bodies, texture);
    const material = selectedMaterial();
    const labelWords = traceOffice === "b" ? material?.text : textPreview || material?.text;
    const lineOnBody = drawCourseWords();
    if (!visibleAnchor(dot)) return;
    // The rim is a local optical framing. The anchored stem remains on the signed rail.
    const radius = 133 + (election ? 44 : 0) + (texture === "joint" ? 9 : 0);
    const center = dot.map(value => number(bound(value, radius + 38, 780 - radius - 38)));
    const [x, y] = center;
    const cob = makeSvg("g", {id: "vamp-cob", "data-anchor": world(sample.point), "data-bearing": world(sample.tangent),
      "data-circumference": number(radius * Math.PI * 2), "data-wardrobe": texture});
    bindMaterial(cob, material, traceOffice === "b" ? B() ? "retained B" : "prospective B" : "particular A readback");
    cob.append(makeSvg("line", {class: "vamp-cob-stem", x1: dot[0], y1: dot[1], x2: x, y2: y}),
      makeSvg("circle", {class: "vamp-cob-locator", cx: dot[0], cy: dot[1], r: 8}),
      makeSvg("circle", {id: "vamp-circle", class: "vamp-circle", cx: x, cy: y, r: radius}),
      makeSvg("circle", {class: "vamp-circle-inner", cx: x, cy: y, r: radius-14}),
      makeSvg("circle", {class: "vamp-circle-sections", cx: x, cy: y, r: radius-7,
        "stroke-dashoffset": number(-motor.progress * 66)}));
    putInCircle(cob, center, radius);
    if (!election) {
      if (texture === "fashion") putCrossInCircle(cob, center, radius);
      else putWedgeInCircle(cob, center, radius, sample);
    }
    const track = arced("vamp-inscription-track", center, radius-28);
    const radial = makeSvg("text", {id: "vamp-inscriptions", class: "vamp-ring-inscription", "text-anchor": "middle"});
    radial.append(makeSvg("textPath", {href: "#" + track.id, startOffset: "50%"}, lineOnBody));
    cob.append(makeSvg("defs", {}), radial);
    cob.querySelector("defs").append(track);
    cob.append(makeSvg("text", {id: "vamp-world-title", class: "vamp-label vamp-circle-title", x, y: y+radius-48,
      "text-anchor": "middle"}, election && particular ? (particular === nativeWorld ? "NATIVE WORLD EIGHT" : short(particular.name, 23)) : texture === "fashion" ? "THE COB BECOMES THE CROSS" : "WEDGING ALONG THROUGH"));
    if (labelWords) cob.append(makeSvg("text", {id: "vamp-authored-in-circle", class: "vamp-label vamp-circle-material", x,
      y: y+radius-24, "text-anchor": "middle", "data-authored-words": labelWords}, short(labelWords, election ? 30 : 21)));
    garment.append(cob);
  }

  function updateControls() {
    fromCross.hidden = active || !A()?.wedging || !visibleAnchor(visualAnchor);
    if (!fromCross.hidden) {
      const aperture = chart.getBoundingClientRect();
      const holder = viewport.getBoundingClientRect();
      fromCross.style.left = aperture.left - holder.left + chart.clientWidth * bound(visualAnchor[0], 110, 670) / 780 + "px";
      fromCross.style.top = aperture.top - holder.top + chart.clientHeight * bound(visualAnchor[1] + 28, 42, 730) / 780 + "px";
    }
    controls.hidden = !active;
    start.hidden = active;
    start.setAttribute("aria-expanded", asFlag(active));
    play.disabled = !active || motor.mode === "returning";
    hold.disabled = !active || motor.mode === "returning" || motor.mode === "held";
    reverse.disabled = !active || motor.mode === "returning" || (motor.progress === 0 && motor.target === 0);
    footing.disabled = dismiss.disabled = !active || motor.mode === "returning";
    progress.disabled = rate.disabled = grip.disabled = !active || motor.mode === "returning";
    for (const reflector of [viewA, viewThrough, viewB, elect, fashion]) reflector.disabled = motor.mode === "returning";
    elect.setAttribute("aria-pressed", asFlag(election && particular === nativeWorld));
    for (const [key, control] of [["a", viewA], ["through", viewThrough], ["b", viewB]]) {
      control.setAttribute("aria-pressed", asFlag(view === key));
    }
    progress.value = motor.progress;
    rateOutput.textContent = number(motor.rate) + "×";
  }

  function paint() {
    updateControls();
    if (!active || !project || !geometry) return;
    const sample = sampleVamp(geometry, motor.progress);
    const phase = String(sample.phase?.id ?? sample.phase);
    layer.dataset.progress = number(motor.progress);
    layer.dataset.velocity = number(motor.velocity);
    layer.dataset.phase = phase;
    layer.dataset.view = view;
    layer.dataset.mode = motor.mode;
    layer.dataset.traceOffice = traceOffice;
    layer.dataset.traceTerm = selectedMaterial()?.term ?? "";
    layer.dataset.traceMaterial = selectedMaterial()?.material ?? "";
    layer.dataset.direction = (motor.velocity !== 0 ? motor.velocity : direction) < 0 ? "back" : "along";
    layer.dataset.station = sample.station === null ? "" : number(sample.station);
    layer.dataset.ceilingContact = asFlag(sample.ceilingContact);
    layer.dataset.roofStanding = asFlag(sample.roofStanding);
    layer.dataset.world = world(sample.point);
    layer.dataset.scope = "Regard-only · PRETEND";
    if (staticDirty) drawRegistered();
    drawMoving(sample);
    motionReading?.(sample, motor);
    const aText = A() ? "A " + A().term + "." : "A can Fashion.";
    const bText = B() ? "B retains " + B().term + "." : proposal() ? "B is prospective." : "B awaits qualified inheritance.";
    const phaseLabel = geometry.phases.find(item => item.id === phase)?.label;
    const contact = sample.ceilingContact ? "Ceiling contact · roof Standing HELD." : shortContact;
    const refusal = geometry.nativeRefusal;
    const pan = sample.station !== null && Math.abs(sample.station - refusal.panStation) < 1.3
      ? `Native Seat Pan · station ${refusal.panStation} · refusal ${String(refusal.panMargin).replace("-", "−")} extent.` : "";
    const content = [words[view], phaseLabel, motor.mode, aText, bText, contact, pan].filter(Boolean).join(" · ");
    if (status.textContent !== content) status.textContent = content;
  }

  function draw(projector) {
    project = projector;
    visualAnchor = A()?.wedging?.anchor && project(A().wedging.anchor);
    staticDirty = true;
    paint();
  }

  function fromMaterial(material) {
    return createVampGeometry({stagingPoint: material?.wedging?.anchor,
      crossingPoint: material?.wedging?.crossing?.anchor, sourceRevision: material?.wedging?.cross?.revision});
  }

  function useTrace() {
    geometry = returnBinding?.geometry ?? (traceOffice === "b" ? geometryB : geometryA);
    staticDirty = true;
  }

  function readMaterial(next) {
    authority = next;
    geometryA = fromMaterial(A());
    geometryB = fromMaterial(inheritedB());
    useTrace();
    visualAnchor = A()?.wedging?.anchor && project?.(A().wedging.anchor);
    paint();
  }

  function chooseView(next) {
    if (next !== "through") traceOffice = next;
    useTrace();
    if (next === view) {
      paint();
      return;
    }
    if (view === "through" || layer.dataset.aligned === view) bearingsUsed.set(view, saveCamera());
    view = next;
    layer.dataset.aligned = next;
    staticDirty = true;
    if (bearingsUsed.has(next)) restoreCamera(bearingsUsed.get(next));
    else if (next === "through") restoreCamera(previousCamera);
    else alignCamera(next === "b" ? geometryB.B : geometryA.A);
    paint();
  }

  function activate(trigger, chosen = null) {
    if (active) return;
    usingBefore = trigger;
    previousCamera = saveCamera();
    bearingsUsed.clear();
    delete layer.dataset.aligned;
    delete layer.dataset.lastReturn;
    active = true;
    motor = readyVamp();
    direction = 1;
    view = chosen ?? (B() ? "through" : "a");
    traceOffice = "a";
    useTrace();
    election = !A();
    particular = nativeWorld;
    if (!geometry) readMaterial(authority);
    layer.removeAttribute("hidden");
    chart.dataset.vampActive = "true";
    paint();
    (election ? footing : viewA).focus({preventScroll: true});
  }

  function reset(restoreFocus = false) {
    cancelAnimationFrame(frame);
    frame = undefined;
    clock = undefined;
    gesture = undefined;
    active = false;
    returnBinding = null;
    motor = readyVamp();
    layer.setAttribute("hidden", "");
    layer.dataset.mode = "ready";
    layer.dataset.progress = "0";
    layer.dataset.velocity = "0";
    delete chart.dataset.vampActive;
    updateControls();
    if (restoreFocus) {
      restoreCamera(previousCamera);
      (usingBefore?.hidden ? start : usingBefore)?.focus({preventScroll: true});
    }
  }

  function animate(time) {
    frame = undefined;
    motor = tickVamp(motor, clock === undefined ? 0 : (time - clock) / 1000);
    clock = time;
    paint();
    if (motor.mode === "parked") {
      clock = undefined;
      if (motor.progress === 0 && layer.dataset.returning === "true") {
        layer.dataset.lastReturn = "same-trail";
        delete layer.dataset.returning;
        reset(true);
      }
      return;
    }
    frame = requestAnimationFrame(animate);
  }

  function travel(target, mode = "playing") {
    cancelAnimationFrame(frame);
    clock = undefined;
    motor = setVampTarget(motor, target, mode);
    if (mode === "returning") layer.dataset.returning = "true";
    if (motor.mode === "parked") {
      if (mode === "returning") {
        delete layer.dataset.returning;
        reset(true);
      } else paint();
      return;
    }
    frame = requestAnimationFrame(animate);
    paint();
  }

  function park(position = motor.progress, mode = "parked") {
    cancelAnimationFrame(frame);
    frame = clock = undefined;
    motor = holdVamp(motor, position, mode);
    paint();
  }

  function becomeCross(trigger) {
    if (!active) activate(trigger, "a");
    else chooseView("a");
    election = false;
    park(0, "ready");
  }

  function regardWorld(trigger) {
    if (!active) activate(trigger);
    election = true;
    particular = nativeWorld;
    paint();
  }

  function relinquish() {
    if (active && motor.mode !== "returning") {
      returnBinding = {geometry, material: selectedMaterial()};
      direction = -1;
      travel(0, "returning");
    }
  }

  function run() {
    const target = motor.progress === 1 ? 0 : motor.progress === 0 ? 1 : direction > 0 ? 1 : 0;
    direction = target > motor.progress ? 1 : -1;
    travel(target);
  }

  start.addEventListener("click", () => activate(start));
  fromCross.addEventListener("click", () => activate(fromCross, "a"));
  viewA.addEventListener("click", () => chooseView("a"));
  viewThrough.addEventListener("click", () => chooseView("through"));
  viewB.addEventListener("click", () => chooseView("b"));
  fashion.addEventListener("click", () => {
    becomeCross(fashion);
    chart.dispatchEvent(new CustomEvent("machine:open-fashion", {bubbles: true}));
  });
  elect.addEventListener("click", () => {
    election = particular !== nativeWorld || !election;
    particular = nativeWorld;
    paint();
  });
  play.addEventListener("click", run);
  hold.addEventListener("click", () => park(motor.progress, "held"));
  reverse.addEventListener("click", () => {
    direction = motor.progress === 1 ? -1 : motor.progress === 0 ? 1 : -direction;
    travel(direction > 0 ? 1 : 0);
  });
  footing.addEventListener("click", () => {
    const target = geometry.footings[0].progress;
    direction = target > motor.progress ? 1 : -1;
    travel(target, "branching");
  });
  dismiss.addEventListener("click", relinquish);
  rate.addEventListener("input", () => { motor = setVampRate(motor, Number(rate.value)); paint(); });
  progress.addEventListener("input", () => park(Number(progress.value), "held"));
  grip.addEventListener("pointerdown", event => {
    if (!event.isPrimary || event.button !== 0) return;
    park(motor.progress, "gripped");
    gesture = {id: event.pointerId, x: event.clientX, time: event.timeStamp, span: grip.getBoundingClientRect().width * .74};
    grip.setPointerCapture(event.pointerId);
  });
  grip.addEventListener("pointermove", event => {
    if (gesture?.id !== event.pointerId) return;
    const next = {x: event.clientX, time: event.timeStamp};
    const pull = measureVampGrip(gesture, next, gesture.span);
    gesture = {...gesture, ...next};
    if (Math.abs(pull.displacement) < .001) return;
    direction = Math.sign(pull.displacement);
    hand.dataset.displacement = number(pull.displacement);
    hand.dataset.duration = number(pull.elapsed);
    hand.dataset.velocity = number(pull.velocity);
    hand.dataset.pressure = event.pointerType === "pen" && event.pressure > 0 ? number(event.pressure) : "unmeasured";
    const applied = event.pointerType === "pen" && event.pressure > 0 ? 1 + event.pressure * .12 : 1;
    motor = setVampRate(motor, .25 + Math.abs(pull.velocity) * applied * .7);
    rate.value = motor.rate;
    park(motor.progress + pull.displacement, "tracking");
  });
  function release(event) {
    if (gesture?.id !== event.pointerId) return;
    gesture = undefined;
    park();
  }
  grip.addEventListener("pointerup", release);
  grip.addEventListener("pointercancel", release);
  grip.addEventListener("lostpointercapture", release);
  grip.addEventListener("keydown", event => {
    const change = {ArrowRight: .025, ArrowLeft: -.025, Home: -1, End: 1}[event.key];
    if (!change) return;
    event.preventDefault();
    direction = Math.sign(change);
    park(motor.progress + change);
  });
  grip.addEventListener("click", event => {
    if (event.detail !== 0) return;
    if (frame !== undefined) park(motor.progress, "held");
    else run();
  });
  const regardThing = event => {
    const record = records.get(event.detail?.thing);
    if (!active || !record || record.chart) return;
    particular = record;
    election = true;
    paint();
  };
  root.addEventListener("human-machine-regard", regardThing);
  return {controls: scope, readMaterial, draw, reset, regardWorld, becomeCross, relinquish,
    hold() { if (active && frame !== undefined) park(motor.progress, "held"); }, previewWords(value) {
    textPreview = String(value ?? "");
    paint();
  }, destroy() {
    reset();
    root.removeEventListener("human-machine-regard", regardThing);
  }};
}
