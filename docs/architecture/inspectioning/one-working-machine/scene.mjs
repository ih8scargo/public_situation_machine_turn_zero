import { add, arcPair, arrivalStock, box, center, chart, dot, planes, pitch, sub, times, yaw } from "./model.mjs";

import { gallery, issuing, resolution } from "./refinement.mjs";

const SVG = "http://www.w3.org/2000/svg";
function element(tag, attrs, text) {
  const node = document.createElementNS(SVG, tag);
  for (const [name, value] of Object.entries(attrs)) node.setAttribute(name, value);
  if (text) node.textContent = text;
  return node;
}
export function canvas(container, point, active) {
  const layer = document.createDocumentFragment();
  const css = (style, id) => id && active === id ? style + " active" : style;
  const at = p => point(p)?.map(x => x.toFixed(2)).join(",");
  function trace(points, style, id, closed = false) {
    const projected=points.map(at);
    const attributes={class:css(style,id),...(id ? {"data-thing":id} : {})};
    if (projected.every(Boolean)) {
      layer.append(element(closed ? "polygon" : "polyline",{...attributes,points:projected.join(" ")}));
    } else if (point.clip) {
      const ends=closed ? [...points,points[0]] : points;
      ends.slice(1).forEach((p,i)=>{
        const segment=point.clip(ends[i],p);
        if (segment) layer.append(element("polyline",{...attributes,points:segment.map(at).join(" ")}));
      });
    }
  }
  function label(p, text, style = "caption") {
    const coords=point(p);
    if (!coords) return;
    const [x,y]=coords;
    layer.append(element("text", {x, y, class: style}, text));
  }
  function mark(p, id, size = 4, style = "landmark") {
    const coords=point(p);
    if (!coords) return;
    const [cx,cy]=coords;
    layer.append(element("circle", {cx, cy, r: size, class: css(style, id), "data-thing": id}));
  }
  return { trace, label, mark, show: () => container.replaceChildren(layer) };
}

function camera(state, data, body) {
  const focus = {
    common: [center(data.world.eight), 32],
    embodied: [add(body.seat, [0, .3, .4]), 128],
    material: [center([body.seat, data.reference.tableTHREE]), 94],
    particular: [center(data.world.seventh[0].points), 145],
    resolution: [center([resolution(data).ground, resolution(data).ninth]), 43]
  };
  const [origin, scale] = focus[state.lens];
  const angle = {around: [state.yaw, -17], front: [0, 0], side: [90, 0], plan: [0, -90]}[state.bearing];
  return p => {
    const [x, y] = pitch(yaw(sub(p, origin), angle[0]), angle[1]);
    return [390 + x * scale, 250 - y * scale];
  };
}

export function worldScene(container, data, register, state, body, station) {
  if (state.thing === "squares") {
    dimensionScene(container, chart(register, data.world));
    return;
  }
  if (state.lens === "joints") {
    jointScene(container, data, register, state);
    return;
  }
  const d = canvas(container, camera(state, data, body), state.thing);
  const refs = planes(data);
  const drawBox = (bounds, style, id) => box(bounds).forEach(path => d.trace(path, style, id));
  const show = name => state.plane === "all" || state.plane === name;
  if (show("ground")) d.trace(refs.ground, "plane", "eight", true);
  if (show("shell")) d.trace(refs.shell, "partition", "six", true);
  if (show("monitor")) d.trace(refs.monitor, "plane", "monitor", true);
  if (state.lens === "common") {
    drawBox(data.world.eight, "enclosure", "eight");
    drawBox(data.world.six, "enclosure", "six");
    d.label(data.world.eight[1], "EIGHT");
    d.label(data.world.six[1], "SIXTH");
    d.trace(data.world.fixed.post, "stock", "seat");
  }
  const world = data.world;
  if (state.plane === "back" || (state.plane === "all" && state.lens === "embodied")) {
    drawBox(world.stock["cb:seat-back"].bounds, "partition", "seat");
  }
  if (state.lens !== "particular") {
    for (const [key, id] of [["cb:seat", "seat"], ["cb:table", "table"], ["cb:glass", "monitor"]]) {
      drawBox(world.stock[key].bounds, "stock", id);
    }
    d.trace(data.joints.exchange.door.points, "tentative", "monitor", true);
    d.mark(body.contact, "seat");
    if (state.lens === "common") {
      d.label(add(body.contact, [-.35, -.4, 0]), "Seat · synthetic contact");
      d.label(add(data.reference.tableTHREE, [0, -.27, 0]), "Table");
    }
  }
  if (["embodied", "material", "resolution"].includes(state.lens)) {
    // The carried Regard and the material sections derive from independent records.
    for (const [, from, to] of data.body.segments) {
      d.trace([body.landmarks[from], body.landmarks[to]], "body", "head");
    }
    d.trace([body.landmarks.Lear, body.landmarks.Rear], "body", "head");
    d.trace([body.landmarks.eye, center(body.carried)], "tentative", "head");
    d.trace(body.carried, "tentative", "head", true);
    d.mark(body.landmarks.head, "head");
    d.label(add(body.landmarks.head, [-.42, .30, 0]), state.lens === "resolution" ? "Steerable Ray" : "Archived Head point");
    if (state.lens === "embodied") d.label(add(body.landmarks.head, [-.42, .52, 0]), "UP HERE and Head ZERO · survey open", "chart-note");
    if (state.lens !== "resolution") d.label(add(body.contact, [-.2, -.24, 0]), "HERE HERE · contact");
    if (state.lens !== "resolution") d.label(add(center(body.carried), [.12, .4, 0]), "Carried Square · glyph");
  }
  if (state.lens === "material" || state.lens === "common") {
    d.trace(data.joints.mix.sectionFrames.map(p => p.center), "witness", "ribbon");
    if (state.lens === "material") {
      if (state.course === "rail") d.trace(data.rail.samples.map(s => s.point), "particular", "ribbon");
      if (station.vertices) d.trace(station.vertices, "refusal", "ribbon", true);
      for (const axis of [station.width, station.up, station.normal]) {
        d.trace([station.center, add(station.center, times(axis, .24))], "tentative", "ribbon");
      }
      d.mark(station.center, "ribbon", 5, "witness");
      d.label(add(station.center, [.05, .14, 0]), station.id);
      // Label the registered offset as a comparison, independently of the swept stock.
      const table = data.reference.tableTHREE;
      const cob = add(table, times(register.axes.ground, register.dimensions.cobAboveTable));
      d.trace([table, cob], "tentative", "table");
      d.label(cob, "COB · offset comparison");
    }
  }
  if (state.lens === "particular") {
    const pair = arcPair(data, register);
    d.trace(pair.points, "witness", "arcs");
    d.trace(pair.trial, "particular", "arcs");
    d.mark(pair.points[0], "arcs");
    d.mark(pair.points.at(-1), "arcs");
    d.label(add(pair.points[0], [-.08, .13, 0]), String(pair.stations[0] ?? pair.id));
    d.label(add(pair.points.at(-1), [-.06, .15, 0]), String(pair.stations.at(-1) ?? pair.id));
  }
  if (state.lens === "resolution") {
    const r = resolution(data);
    d.trace([r.ninth, r.head, r.ground], "tentative", "resolution");
    for (const [p, name, offset] of [[r.ninth, "NINTH trial", [-.1,.18,0]],
      [r.head, "Neutral Head proxy", [-.35,-.58,0]], [r.ground, "Ground intercept · trial", [-.35,-.30,0]],
      [r.onMonitor, "Extended monitor plane", [-.35,.20,0]]]) {
      d.mark(p, "resolution");
      d.label(add(p, offset), name);
    }
  }
  if (state.thing === "stock-refusal") {
    drawBox(data.joints.axle.panOverlap, "refusal", "stock-refusal");
    d.trace(data.joints.seam.string, "refusal", "stock-refusal");
    d.mark(data.joints.seam.monitorHit, "stock-refusal", 5, "refusal");
  }
  d.show();
}

function dimensionScene(container, measure) {
  const d = canvas(container, point => point, "squares");
  const rect = (x, y, side) => [[x, y], [x + side, y], [x + side, y + side], [x, y + side]];
  const left = [109, 105], right = [476, 147], displayUnit = 42;
  const outer = measure.six * displayUnit;
  const span = measure.here * displayUnit;
  const band = measure.margin * displayUnit;
  d.trace(rect(...left, outer), "stock", "six", true);
  d.trace(rect(left[0] + band, left[1] + band, span), "plane", "squares", true);
  d.trace(rect(...right, measure.toward * displayUnit), "plane", "squares", true);
  const places = [[left[0] + band, left[1] + band], right];
  for (const [x, y] of places) {
    for (const [pair, style] of [[measure.A, "witness"], [measure.B, "particular"]]) {
      d.trace(pair.map(([u, v]) => [x + u * displayUnit, y + span - v * displayUnit]), style, "squares");
    }
    d.mark([x + span / 2, y + span / 2], "squares");
  }
  d.label([109, 86], "SIXTH · centered HERE");
  d.label([476, 128], "TOWARD · separate chart");
  d.label([109, 409], "A · lower left TO upper right");
  d.label([109, 437], "B · upper left TO lower right");
  d.label([109, 465], "Equal local scale · ordered centers and edges · World transform unset", "chart-note");
  d.show();
}

export function ninthScene(container, register, state) {
  const d = canvas(container, point => point, state.thing);
  const stage = state.divisionPreview && state.entrance === "yt" ? 4 : state.stage;
  const stock = arrivalStock(register, stage);
  const r = (x, y, w, h) => [[x, y], [x + w, y], [x + w, y + h], [x, y + h]];
  d.trace(r(70, 45, 640, 410), "stock", "monitor", true);
  const size = register.dimensions.crossing * 52;
  const inset = r(390 - size / 2, 90, size, size);
  d.trace(inset, "tentative", "squares", true);
  d.label([390 - size / 2 + 10, 113], "TWO Crossing", "chart-note");
  d.label([100, 82], "Bug-Eyed Regarding");
  d.label([100, 134], state.face === "concave" ? "Concave · fashioning" : "Convex · Confirmationing");
  d.label([507, 135], "Camera  (" + register.ninthAddresses.camera + ")", "chart-note");
  d.label([507, 165], "Human  (" + register.ninthAddresses.human + ")", "chart-note");
  d.trace([[635, 169], [635, 215]], "plane", "postures");
  d.mark([635, 204], "postures");
  if (state.posture === "clasping") d.trace([[614, 204], [635, 204]], "witness", "postures");
  if (state.posture === "unclasping") d.trace([[614, 183], [560, 177]], "tentative", "postures");
  if (state.face === "convex") d.label([484, 217], "Table · THREE OVER ACROSS", "chart-note");
  d.trace([[70, 230], [710, 230]], "witness", "monitor");
  d.label([99, 222], "Transverse SEAM");
  d.label([98, 274], "Stage Apron  (" + register.ninthAddresses.apron + ")");
  const show = points => points.map(([x, y, z]) => [195 + 115 * x + 46 * z, 412 - 115 * y - 27 * z]);
  d.trace(show(stock.squareRemainder), "plane", "squares", true);
  d.trace(show(stock.retained), "stock", "monitor", true);
  d.trace(show(stock.flap), "tentative", "monitor", true);
  d.trace(show(stock.diagonal), "particular", "monitor");
  d.trace(show(stock.line), "witness", "ribbon");
  d.trace(show(stock.hold), "stock", "monitor");
  d.trace([[475, 292], [677, 292], [677, 336], [475, 336]], "tentative", "divisioning", true);
  d.label([485, 320], state.entrance === "xt" ? "XT · " + state.room : "YT · open entrance", "chart-note");
  d.label([482, 356], state.posture === "clasping" ? "CLASPING · retained chart" :
    state.posture === "unclasping" ? "UN-CLASPING · released Regard" : "COMMON ONWARD · inquiry", "chart-note");
  d.label([483, 385], state.stage >= 5 ? "Quiet Alcove · prospective" : "Slit and approach rehearsal", "chart-note");
  d.label([98, 441], "Symbolic SEAM ordinate · actual flat monitor", "chart-note");
  d.show();
}

function jointScene(container, data, register, state) {
  const d = canvas(container, point => point, state.thing);
  const v = gallery(data, register, state.throughAxis, state.opening / 12);
  const marker = (x, y, name, thing) => {
    d.mark([x, y], thing);
    d.label([x + 8, y - 9], name, "chart-note");
  };
  const top = text => d.label([34, 45], text);
  const note = (y, text) => d.label([34, y], text, "chart-note");
  if (state.joint === "gallery") {
    top("One operative Gallery level · mounting YELLOW");
    d.trace([[60, 152], [692, 152]], "tentative", "gallery");
    d.label([75, 137], "LONGHOUSE · fashioning");
    d.label([437, 137], "ROUNDABOUT · whole Table");
    d.trace([[351, 165], [351, 215]], "plane", "gallery");
    note(190, state.disposition === "ground" ?
      "Groundward Selectioning · bridge TOWARD HERE · 1.50 fashioning office" :
      "Confirmationing comparison · Human FROM Ground · material THREE OVER ACROSS");
    d.trace([[134, 354], [213, 275]], "witness", "gallery");
    d.trace([[134, 354], [213, 354], [213, 275]], "enclosure", "gallery");
    d.label([142, 371], "45° UP OVER");
    const quarterArc = Array.from({length: 13}, (_, i) => {
      const a = i * (v.quarterDegrees * Math.PI / 180) / 12;
      return [485 + 88 * Math.cos(a), 357 - 88 * Math.sin(a)];
    });
    d.trace(quarterArc, "particular", "gallery");
    marker(573, 357, "Prior", "gallery");
    marker(485, 269, "Next · phase only", "gallery");
    note(400, "Framing offset " + v.quarterDegrees + "° · Footing offset " + v.footingDegrees + "° · axis unregistered");
    note(428, "Native Table held. Next Landinging, common level datum and THREE endpoints require a survey.");
  } else if (state.joint === "cage") {
    top("Reciprocal section FROM the Table toward the Cage");
    d.trace([[130, 325], [342, 113]], "tentative", "cage");
    d.trace([[130, 325], [342, 325], [342, 113]], "plane", "cage");
    d.mark([342, 113], "table");
    d.label([320, 92], "Native Table center", "chart-note");
    marker(130, 325, "Derived departure · mount YELLOW", "cage");
    d.label([132, 369], "1.50 THROUGH +" + state.throughAxis);
    d.label([352, 221], "1.50 UP · 45°");
    d.label([132, 402], "Straight chord ≈ " + v.straight.chord.toFixed(6));
    const index = state.throughAxis === "X" ? 0 : 2;
    const axisMin = Math.min(v.straight.from[index], ...Object.values(v.compared).map(p => p[index]));
    const signed = p => [496 + 55 * (p[index] - axisMin), 343 - 55 * p[1]];
    d.trace([[484, 343], [722, 343], [722, 82], [484, 82]], "enclosure", "cage", true);
    d.trace([signed(v.straight.from), signed(v.table)], "tentative", "cage");
    d.mark(signed(v.table), "table");
    d.mark(signed(v.straight.from), "cage");
    for (const [i, p] of Object.values(v.compared).entries()) {
      const [x, y] = signed(p);
      d.mark([x, y], "cage", 3, "witness");
      d.label([x + 7, y - 7], String(i + 1), "chart-note");
    }
    d.label([494, 103], "Native points · Y and " + state.throughAxis, "chart-note");
    d.label([490, 371], "1 Staging  ·  2 Slate Door", "chart-note");
    d.label([490, 398], "3 LONGHOUSE  ·  4 Bridge", "chart-note");
    note(449, "Section projection keeps off-plane separation. Compare the full distances in OUT-Reading-Menting.");
  } else if (state.joint === "half") {
    top("Crossing local section · axis YELLOW");
    d.trace([[200, 136], [580, 136]], "tentative", "cage");
    marker(200, 136, "Material −½", "cage");
    marker(390, 136, "Center", "cage");
    marker(580, 136, "Material +½", "cage");
    d.label([34, 232], "Separate World +Z axial comparison");
    const points = [v.seat[2], ...v.zEdges, v.bridge.toward[2], v.monitorZ];
    const xmin = Math.min(...points);
    const x = z => 88 + (z - xmin) * 275;
    d.trace([[x(xmin), 320], [x(v.monitorZ), 320]], "witness", "valve");
    for (const [z, y] of [[v.seat[2], 320], [v.zEdges[1], 320], [v.bridge.toward[2], 320], [v.monitorZ, 320]]) {
      d.mark([x(z), y], "valve");
    }
    d.label([68, 292], "Seat " + v.seat[2], "chart-note");
    d.label([x(v.zEdges[1]) + 6, 352], "Valve edge " + v.zEdges[1], "chart-note");
    d.label([x(v.bridge.toward[2]) - 50, 294], "Bridge " + v.bridge.toward[2], "chart-note");
    d.label([x(v.monitorZ) - 54, 352], "Monitor " + v.monitorZ, "chart-note");
    note(404, v.residual.toFixed(2) + " = " + v.bridgeFromSeat.toFixed(2) + " + " +
      v.valveOffset.toFixed(2) + " − " + v.halfPortal.toFixed(2) + " · axial residual");
    note(434, "The 0.50 bridge/monitor gap matches a length. Its center and signed axis must be demonstrated.");
  } else {
    top("Valve · preserve the native pan refusal");
    const x = extent => 107 + extent * 1500;
    d.trace([[x(0), 151], [x(v.portal.width), 151], [x(v.portal.width), 270], [x(0), 270]], "plane", "valve", true);
    d.trace([[x(v.portal.end), 151], [x(v.portal.width), 151], [x(v.portal.width), 270], [x(v.portal.end), 270]], "refusal", "valve", true);
    d.trace([[x(v.portal.left), 181], [x(v.portal.right), 181], [x(v.portal.right), 243], [x(v.portal.left), 243]], "tentative", "valve", true);
    note(308, "Centered portal only · slide " + state.opening + "/12 · margin " + v.portal.margin.toFixed(4));
    note(354, state.disposition === "ground" ?
      "Groundward Selectioning · bridge TOWARD HERE" : "Confirmationing comparison · FROM Ground, THREE OVER ACROSS");
    note(388, "Basin, curved bottom Door and YT TOWARD YT require a common occupied section.");
    note(420, "Piece of Time " + state.piece + " · appointmenting witness · no inferred wake count or charge");
  }
  d.show();
}

export function issueScene(container, data, register, state) {
  const sample = issuing(data, register), across = state.issueView === "line";
  const scale = 1900, at = [390, 135];
  const d = canvas(container, ([x, y]) => [at[0] + x * scale, at[1] - y * scale], state.thing);
  const screen = p => {
    const offset = sub(p, sample.point);
    return [dot(offset, across ? sample.width : sample.normal), dot(offset, sample.up)];
  };
  d.trace(sample.vertices.map(screen), "tentative", "issuing", true);
  if (across) d.trace(sample.line.map(screen), "witness", "issuing");
  d.mark([0, 0], "issuing", 5, "landmark");
  d.show();
  // Use a second drawing scale for explanatory lettering.
  const textLayer = element("g", {});
  const text = canvas(textLayer, p => p, state.thing);
  text.label([40, 42], across ? "UN-VANISHING LINE · transverse" : "UN-VANISHING POINT · end-on along width");
  text.label([40, 211], sample.id + " · one retained finite address · same geometry in both directions", "chart-note");
  text.label([40, 245], "The stock retains thickness. The mounted issuance TOWARD the Cage remains YELLOW.", "chart-note");
  text.show();
  container.append(textLayer);
}
