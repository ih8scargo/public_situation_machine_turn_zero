import {createFountainGeometry, fountainGaugeGeometry, fountainReadback} from "./fountain-geometry.mjs";

const encoded = JSON.stringify;
const numeric = value => Number(value.toFixed(4));
const coordinates = pixels => pixels.map(pixel => pixel.map(numeric).join(",")).join(" ");
const clamp = (value, min, max) => Math.max(min, Math.min(max, value));
const position = point => point && point.length === 3 && point.every(Number.isFinite);
const truncated = words => Array.from(words ?? "").slice(0, 31).join("");
const held = "bounded signed PRETEND · installed passage and acquisition HELD";

export function mountFountainStage({chart, makeSvg, saveCamera, restoreCamera, overhead}) {
  const panel = document.getElementById("machine-fountain");
  if (!panel) return null;

  const layer = makeSvg("g", {id: "fountain-signed-readback", "aria-label": "Fountain, Back Plane, and authorized Regarding", hidden: ""});
  chart.append(layer);
  const controls = id => panel.querySelector(`#fountain-${id}`);
  let reading = {};
  let material = {};
  let geometry;
  let projection;
  let inspect = false;
  let view = "a";
  let waist = 0;
  let gaze = 0;
  let slice = 0;
  let gauge = fountainGaugeGeometry();
  let transfer = "upright";
  let progress = 0;
  let shapeOverride = null;
  let fashionOpen = false;
  let folderGesture = null;
  let priorCamera = null;
  let hiddenReceipt = null;
  let conducted = null;
  let railPosition = null;
  const receipt = () => reading.alongside?.id === hiddenReceipt ? null : reading.alongside;
  const source = () => reading.fountain?.resource;
  const active = () => inspect || Boolean(receipt() || reading.gauge || material?.a?.draft?.wedging || material?.b?.standing?.wedging);

  function mark(id, point, style, attributes = {}, radius = 6) {
    if (!position(point)) return null;
    const pixel = projection(point);
    const tags = {id, class: style, "data-world": encoded(point), ...attributes};
    const node = pixel ? makeSvg("circle", {...tags, cx: numeric(pixel[0]), cy: numeric(pixel[1]), r: radius})
      : makeSvg("g", {...tags, "data-clipped": "true"});
    layer.append(node);
    return pixel;
  }

  function line(id, points, style, extra = {}, fill = false) {
    if (!points?.length || !points.every(position)) return null;
    const plotted = points.map(projection);
    const tags = {id, class: style, "data-world": encoded(points), ...extra};
    const node = plotted.every(Boolean) ? makeSvg(fill ? "polygon" : "polyline", {...tags, points: coordinates(plotted)})
      : makeSvg("g", {...tags, "data-clipped": "true"});
    layer.append(node);
    return node;
  }

  function label(id, point, words, {dx = 0, dy = 0, className = "", width = 147} = {}) {
    const pixel = position(point) && projection(point);
    if (!pixel) return;
    layer.append(makeSvg("text", {id, class: `fountain-label ${className}`, "data-world": encoded(point),
      x: clamp(pixel[0] + dx, width, 780 - width), y: clamp(pixel[1] + dy, 35, 745),
      "text-anchor": "middle"}, words));
  }

  function showBackPlane() {
    const offices = [
      ["prospective", geometry.backPlane.prospective, "fountain-prospective", "Prospective Back Plane"],
      ["constituted", geometry.backPlane.constituted, "fountain-constituted", "Constituted Back Plane"],
    ];
    for (const [id, plane, style, title] of offices) {
      if (!plane) continue;
      const exact = {"data-source": plane.material.source, "data-term": plane.material.term,
        "data-material": plane.material.material, "data-turn": plane.material.turn,
        "data-origin-seated": encoded(plane.originSeat), "data-appointment": encoded(plane.appointment),
        "data-center": encoded(plane.center), "data-angle": plane.angle, "data-scope": plane.scope};
      line(`fountain-back-plane-${id}`, plane.corners, style, exact, true);
      line(`fountain-back-plane-${id}-route`, plane.route, "fountain-projection", exact);
      label(`fountain-back-plane-${id}-label`, plane.center, title, {dx: 84, dy: id === "prospective" ? 25 : -15});
    }
    if (geometry.backPlane.overAcross) line("fountain-surface-over-across", geometry.backPlane.overAcross,
      "fountain-reciprocal", {"data-term": geometry.B.material.term, "data-scope": "furnished B surface · PRETEND"});
  }

  function showEmbodiment() {
    const {body, A, B, landmarks} = geometry;
    const standing = view === "a" ? A : B;
    for (const [index, path] of body.seatGeometry.entries()) {
      line(`fountain-seat-path-${index}`, path, "fountain-seat-line");
    }
    mark("fountain-seat", body.seat, "fountain-locus");
    mark("fountain-one", body.sacral, "fountain-locus", {"aria-label": "Sacral PINNING across the two HIP Placementings"}, 5);
    mark("fountain-zero", landmarks.ground.zero, "fountain-locus", {"aria-label": "Groundward ZERO"}, 6);
    line("fountain-groundward-bearing", landmarks.ground.fromOneThroughZero, "fountain-projection", {"data-folder": reading.folder?.id ?? ""});
    line("fountain-hip-bearing", [body.hips.left, body.sacral, body.hips.right], "fountain-table");
    mark("fountain-embodied-eye", standing.eye, "fountain-eye", {}, 5);
    line("fountain-pointing-reach", body.reach.ray, "fountain-projection", {"data-extent": body.reach.extent, "data-waist": body.waist});
    line("fountain-pointing-region", body.reach.region, "fountain-projection", {"data-waist": body.waist});
    line("fountain-regarding-ray", body.regarding.ray, "fountain-reciprocal", {"data-angle": body.regarding.yaw});
    line("fountain-optical-bearing-a", A.ray, "fountain-projection", {"data-seat": encoded(A.seat), "data-bearing": encoded(A.bearing)});
    line("fountain-optical-bearing-b", B.ray, "fountain-reciprocal", {"data-seat": encoded(B.seat), "data-bearing": encoded(B.bearing)});
    if (view === "b") line("fountain-reciprocal-path", B.mappedRay, "fountain-reciprocal");
    line("fountain-issuing-course", landmarks.issuing.course, "fountain-projection", {"data-scope": "inherited constitutional issuing · anatomy YELLOW"});
    line("fountain-cob-bearing", body.cob.ray, "fountain-table", {"data-angle": body.cob.angle});
    line("fountain-table-reference", geometry.table.path, "fountain-table", {"data-plane-y": geometry.table.top});
    mark("fountain-table-camera", geometry.table.eye, "fountain-eye", {"data-office": "invariant Table Camera",
      "data-surface-top": geometry.table.top, "data-reference": encoded(geometry.table.center), "data-up-extents": 3});
    const {glass, seam, lowerCrossing} = landmarks.aperture;
    line("fountain-glass", glass.paths[0], "fountain-glass", {"data-source": glass.source, "data-anchor": encoded(glass.anchor)});
    line("fountain-seam-reference", [seam.from, seam.toward], "fountain-table", {"data-width": seam.width});
    line("fountain-lower-crossing", lowerCrossing.paths[0], "fountain-reciprocal", {"data-source": lowerCrossing.source});
    label("fountain-ground-label", landmarks.ground.zero, reading.folder?.label ?? "Groundward ZERO", {dx: -95, dy: 29});
    label("fountain-view-caption", standing.eye,
      view === "a" ? "A · FROM the retained Seat" : "B · Same Seat, reciprocal Bearing", {dx: -102, dy: -35, className: "fountain-caption"});
  }

  function showLockings() {
    const lock = geometry.landmarks.lockings;
    const state = reading.lockings || {};
    const [valve, chamber, door] = [lock.valve, lock.mixing, lock.door].map(thing => thing?.anchor ?? thing?.point ?? thing);
    line("fountain-lockings-signed-route", [valve, chamber, door], "fountain-projection", {"data-mount": "YELLOW"});
    mark("fountain-signed-incoming", valve, "fountain-locus", {"data-open": String(Boolean(state.incoming))});
    mark("fountain-signed-mixing", chamber, "fountain-locus", {"data-observation": state.mixing?.id ?? ""});
    mark("fountain-signed-outgoing", door, "fountain-locus", {"data-open": String(Boolean(state.outgoing))});
    const harbor = geometry.landmarks.harbor.locality;
    mark("fountain-harbor-position", harbor, "fountain-locus", {"data-receipt": receipt()?.id ?? ""});
    label("fountain-harbor-caption", harbor, "Observationing Harbor", {dx: 74, dy: 27});
  }

  function showPassage() {
    const {joint, bellows, landmarks} = geometry;
    const {current, support} = joint;
    const observed = bellows.material;
    const evidence = {"data-source": observed?.resource?.source ?? observed?.source ?? "",
      "data-receipt": observed?.id ?? "", "data-material": observed?.material ?? "",
      "data-output": observed?.output == null ? "" : encoded(observed.output)};
    line("fountain-bellows-plane", bellows.current.corners, "fountain-bellows", {"data-ring": bellows.current.id,
      "data-index": slice, "data-angle": bellows.current.angle, "data-center": encoded(bellows.current.center), ...evidence}, true);
    line("fountain-bellows-material", bellows.current.materialSection, "fountain-prospective", evidence, true);
    if (railPosition && conducted === receipt()?.id) {
      mark("fountain-carried-observation", railPosition.point, "fountain-eye", {...evidence,
        "data-progress": railPosition.progress, "data-phase": railPosition.phase}, 7);
    }
    line("fountain-handoff-ribbon", joint.ribbon, "fountain-table", {"data-terminal-y": support.ribbonLowY});
    line("fountain-handoff-support", support.terminal, "fountain-constituted", {"data-plane-y": support.planeY}, true);
    line("fountain-handoff-approach", joint.approach, "fountain-projection");
    line("fountain-handoff-toes", [current.leading, current.trailing], "fountain-reciprocal", {"data-loop": encoded(current.loop)});
    line("fountain-handoff-loop", current.loop, "fountain-reciprocal");
    mark("fountain-handoff-marking", current.point, "fountain-eye", {"data-progress": current.progress,
      "data-margin": current.margin ?? "", "data-contact": String(current.contact), "data-angle": current.angle,
      "data-actual-receipt": encoded(current.markingReceipt), "data-phase": current.phase}, 6);
    const {five} = landmarks;
    mark("fountain-five-regarding", five.stand.point, "fountain-locus", {"data-office": five.stand.kind});
    line("fountain-five-through-four", [five.stand.point, five.stand.through, five.stand.target], "fountain-reciprocal",
      {"data-offset": encoded(five.upOut)});
    mark("fountain-six-return", five.six.point, "fountain-locus", {"data-source": five.six.reference});
  }

  function showGauge() {
    const {address} = gauge.station;
    const comparison = reading.gauge;
    const basis = {"data-gauge": gauge.id, "data-source": gauge.source, "data-appointment": comparison?.receipt ?? "",
      "data-pivot": gauge.pivot, "data-axis": encoded(gauge.axis), "data-center": encoded(gauge.center),
      "data-reference": comparison?.reference ?? "", "data-current": comparison?.value ?? "",
      "data-successive-delta": comparison?.successiveDelta ?? ""};
    line("fountain-gauge-native-arc", gauge.reference.points, "fountain-gauge-native", basis);
    line("fountain-reference-arc", gauge.reference.pivoted, "fountain-gauge-raised", basis);
    const bearingLine = [gauge.center, gauge.station.readings.at(-1).toward];
    line("fountain-gauge-current-bearing", bearingLine, "fountain-gauge-raised",
      {"data-address": address, "data-angle": numeric(gauge.station.angle), "data-source": gauge.source});
    for (const sample of gauge.samples) {
      if (sample.bearing !== 6) {
        line(`fountain-gauge-${sample.bearing}`, sample.pivoted, "fountain-gauge-native", {"data-source": sample.id});
      }
      const station = gauge.station.readings.find(value => value.bearing === sample.bearing);
      mark(`fountain-gauge-mark-${sample.bearing}`, station.toward, "fountain-eye",
        {"data-delta": numeric(station.delta), "data-address": address, "data-source": sample.id}, 4);
    }
    if (inspect) {
      for (const direction of ["fromThere", "fromTwo"]) {
        const section = gauge.returnInspection[direction];
        const provenance = {"data-stock": gauge.returnInspection.stock.id,
          "data-margin": numeric(section.topGap), "data-scope": "finite Seat-back · return-inspection"};
        line(`fountain-gauge-seat-back-${direction}`, [section.from, section.point], "fountain-projection", provenance);
        mark(`fountain-gauge-seat-back-hit-${direction}`, section.point, "fountain-eye", provenance, 3);
      }
    }
    label("fountain-gauge-caption", gauge.center, gauge.id, {dx: 67, dy: -59, className: "fountain-caption", width: 245});
  }

  function cobShape() {
    if (shapeOverride) return shapeOverride;
    if (fashionOpen || material.a?.draft) return "expanded";
    return material.b?.standing ? "square" : "globular";
  }

  function showCob() {
    const anchor = geometry.body.cob.center;
    const pixel = projection(anchor);
    if (!pixel) return;
    const [rawX, rawY] = pixel;
    const shape = cobShape();
    const received = receipt();
    const size = {globular: 44, expanded: 67, square: 54, compressed: 27}[shape];
    const x = clamp(rawX, size + 25, 755 - size);
    const y = clamp(rawY, size + 25, 755 - size);
    const common = {id: "fountain-cob", class: "fountain-cob", "data-shape": shape,
      "data-world": encoded(anchor), "data-folder": reading.folder?.id ?? "", "data-origin": source()?.id ?? "",
      "data-material": geometry.A.material?.material ?? "", "data-receipt": received?.id ?? ""};
    const node = shape === "square"
      ? makeSvg("rect", {...common, x: x - size, y: y - size, width: size * 2, height: size * 2})
      : makeSvg("circle", {...common, cx: x, cy: y, r: size});
    layer.append(node);
    if (shape !== "compressed") layer.append(makeSvg("text", {id: "fountain-cob-inscription", class: "fountain-coin-text",
      x, y: y + 6, "text-anchor": "middle"}, received?.output?.value != null ? String(received.output.value) : "COB"));
    if (received) label("fountain-alongside-presentation", anchor,
      `ALONGSIDE WITH · ${truncated(received.resource?.label)}`, {dx: 24, dy: 86});
  }

  function syncControls() {
    const inspection = controls("inspection");
    const locate = controls("locate");
    if (inspection && locate) {
      inspection.hidden = !inspect;
      locate.setAttribute("aria-expanded", String(inspect));
      locate.textContent = inspect ? "Close square Inspectioning" : "Locate in the square";
    }
    controls("regard-a")?.setAttribute("aria-pressed", String(view === "a"));
    controls("regard-b")?.setAttribute("aria-pressed", String(view === "b"));
    const tableControl = controls("overhead");
    if (tableControl) {
      tableControl.setAttribute("aria-pressed", String(Boolean(priorCamera)));
      tableControl.textContent = priorCamera ? "Return to the preceding Regarding" : "Regard through the Table Camera";
    }
    const alongside = controls("alongside-visibility");
    if (alongside) {
      alongside.hidden = !reading.alongside;
      alongside.textContent = receipt() ? "Relinquish the alongside Regarding" : "Regard the elected arrival alongside";
    }
    if (controls("cob-size")) controls("cob-size").textContent = cobShape() === "compressed"
      ? "Expand COB FROM retained Standing" : "Compress COB for Navigationing";
    const conduct = controls("conduct");
    if (conduct) conduct.setAttribute("aria-pressed", String(Boolean(conducted && conducted === receipt()?.id)));
    if (!geometry) return;
    const gaugeOutput = controls("gauge-geometry-reading");
    if (gaugeOutput) {
      const {station} = gauge;
      const [four, , eight] = station.readings.map(reading => numeric(reading.delta));
      const words = `Address ${station.address} · ${numeric(station.angle)}° · FOUR ${four} · SIX fixed · EIGHT +${eight} extent · Bellows ${geometry.bellows.current.angle}°`;
      if (gaugeOutput.textContent !== words) gaugeOutput.textContent = words;
    }
    if (controls("bellows")) {
      controls("bellows").max = geometry.bellows.sections.length - 1;
      controls("bellows").value = slice;
    }
    const output = controls("geometry-reading");
    if (output) {
      const exact = fountainReadback(geometry);
      const {table} = exact;
      output.dataset.reading = encoded(exact);
      output.dataset.tableY = table.top;
      output.dataset.upright = table.upright;
      output.dataset.halfTwist = table.halfTwist;
      const status = `${geometry.joint.current.phase} · Table Y ${numeric(table.top)} · upright ${numeric(table.upright)} extent · half-twist ${numeric(table.halfTwist)} extent · ${held}`;
      if (output.textContent !== status) output.textContent = status;
    }
  }

  function paint() {
    syncControls();
    if (!geometry || !projection) return;
    layer.toggleAttribute("hidden", !active());
    layer.replaceChildren();
    if (!active()) {
      delete chart.dataset.fountainInspecting;
      return;
    }
    layer.dataset.view = view;
    layer.dataset.source = source()?.id ?? "";
    layer.dataset.fold = reading.folder?.id ?? "";
    layer.dataset.receipt = receipt()?.id ?? "";
    chart.dataset.fountainInspecting = String(inspect);
    showBackPlane();
    if (inspect || receipt()) {
      if (inspect) showEmbodiment();
      showLockings();
      showPassage();
      showCob();
    }
    if (inspect || reading.gauge) showGauge();
  }

  function recompute() {
    geometry = createFountainGeometry({prospective: material.a?.draft, standing: material.b?.standing,
      observed: receipt(), waist, regarding: {yaw: gaze}, slice, transfer, transferProgress: progress});
    paint();
  }

  function change(event) {
    const id = event.target.id;
    const value = Number(event.target.value);
    if (id === "fountain-waist") waist = value;
    else if (id === "fountain-gaze") gaze = value;
    else if (id === "fountain-bellows") {
      conducted = null;
      railPosition = null;
      slice = value;
    }
    else if (id === "fountain-handoff") progress = value;
    else if (id === "fountain-transfer") transfer = event.target.value;
    else if (id === "fountain-arc") gauge = fountainGaugeGeometry(value, gauge.station.address);
    else if (id === "fountain-gauge-address") gauge = fountainGaugeGeometry(gauge.pivot, value);
    else return;
    recompute();
  }

  function click(event) {
    const id = event.target.closest("button")?.id;
    if (id === "fountain-locate") {
      inspect = !inspect;
      if (inspect) chart.scrollIntoView({block: "nearest"});
      else closeOverhead();
    }
    else if (id === "fountain-regard-a") view = "a";
    else if (id === "fountain-regard-b") view = "b";
    else if (id === "fountain-cob-size") shapeOverride = cobShape() === "compressed" ? "expanded" : "compressed";
    else if (id === "fountain-overhead") {
      if (priorCamera) closeOverhead();
      else {
        priorCamera = saveCamera();
        overhead(geometry.table);
        chart.scrollIntoView({block: "nearest"});
      }
    } else if (id === "fountain-alongside-visibility") hiddenReceipt = receipt()?.id ?? null;
    else if (id === "fountain-conduct") {
      conducted = conducted === receipt()?.id ? null : receipt()?.id;
      railPosition = null;
      if (conducted) {
        const start = document.getElementById("vamp-start");
        if (start && !start.hidden) start.click();
        chart.scrollIntoView({block: "nearest"});
      }
    }
    else return;
    recompute();
  }

  function traverse(sample, motor) {
    if (!conducted || conducted !== receipt()?.id) return;
    if (railPosition?.progress === sample.progress && railPosition?.mode === motor.mode) return;
    railPosition = {...sample, mode: motor.mode};
    const nextSlice = Math.min(geometry.bellows.sections.length - 1,
      Math.floor(sample.progress * geometry.bellows.sections.length));
    if (slice !== nextSlice) {
      slice = nextSlice;
      recompute();
    } else {
      paint();
    }
  }

  function closeOverhead() {
    if (!priorCamera) return;
    const camera = priorCamera;
    priorCamera = null;
    restoreCamera(camera);
  }

  function fashion(open) {
    if (fashionOpen === open) return;
    fashionOpen = open;
    if (open) shapeOverride = null;
    paint();
  }

  function navigateFolder(direction) {
    const gate = direction < 0 ? controls("quick-up") : panel.querySelector("[data-fountain-next-folder]");
    gate?.click();
    if (gate) {
      inspect = true;
      shapeOverride = "compressed";
      paint();
    }
  }

  function gripStart(event) {
    if (event.target.id !== "fountain-folder-grip" || !event.isPrimary || event.button !== 0) return;
    folderGesture = {id: event.pointerId, x: event.clientX, time: event.timeStamp};
    event.target.setPointerCapture(event.pointerId);
  }

  function gripRelease(event) {
    if (folderGesture?.id !== event.pointerId) return;
    const distance = event.clientX - folderGesture.x;
    const elapsed = Math.max(20, event.timeStamp - folderGesture.time);
    folderGesture = null;
    if (Math.abs(distance) < 20) return;
    panel.dataset.folderDisplacement = numeric(distance);
    panel.dataset.folderVelocity = numeric(distance / elapsed * 1000);
    navigateFolder(Math.sign(distance));
  }

  function gripCancel() { folderGesture = null; }

  function gripKey(event) {
    if (event.target.id !== "fountain-folder-grip") return;
    const direction = {ArrowLeft: -1, ArrowRight: 1}[event.key];
    if (!direction) return;
    event.preventDefault();
    navigateFolder(direction);
  }

  panel.addEventListener("pointerdown", gripStart);
  panel.addEventListener("pointerup", gripRelease);
  panel.addEventListener("pointercancel", gripCancel);
  panel.addEventListener("keydown", gripKey);
  panel.addEventListener("click", click);
  panel.addEventListener("input", change);
  return {
    draw(project) { projection = project; paint(); },
    material(authority) { material = authority || {}; recompute(); },
    resource(state) { reading = state || {}; recompute(); },
    fashion,
    traverse,
    reset() { inspect = false; shapeOverride = null; priorCamera = null; conducted = null; railPosition = null; paint(); },
    destroy() {
      panel.removeEventListener("pointerdown", gripStart);
      panel.removeEventListener("pointerup", gripRelease);
      panel.removeEventListener("pointercancel", gripCancel);
      panel.removeEventListener("keydown", gripKey);
      panel.removeEventListener("click", click);
      panel.removeEventListener("input", change);
      layer.remove();
    },
  };
}
