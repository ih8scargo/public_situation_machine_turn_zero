import { add, arcPair, arrivalStock, box, center, chart, planes, pitch, sub, times, yaw } from "./model.mjs";

const SVG = "http://www.w3.org/2000/svg";
function element(tag, attrs, text) {
  const node = document.createElementNS(SVG, tag);
  for (const [name, value] of Object.entries(attrs)) node.setAttribute(name, value);
  if (text) node.textContent = text;
  return node;
}
function canvas(container, point, active) {
  const layer = document.createDocumentFragment();
  const css = (style, id) => id && active === id ? style + " active" : style;
  const at = p => point(p).map(x => x.toFixed(2)).join(",");
  function trace(points, style, id, closed = false) {
    layer.append(element(closed ? "polygon" : "polyline", {
      points: points.map(at).join(" "), class: css(style, id), ...(id ? {"data-thing": id} : {})
    }));
  }
  function label(p, text, style = "caption") {
    const [x, y] = point(p);
    layer.append(element("text", {x, y, class: style}, text));
  }
  function mark(p, id, size = 4, style = "landmark") {
    const [cx, cy] = point(p);
    layer.append(element("circle", {cx, cy, r: size, class: css(style, id), "data-thing": id}));
  }
  return { trace, label, mark, show: () => container.replaceChildren(layer) };
}

function camera(state, data, body) {
  const focus = {
    common: [center(data.world.eight), 32],
    embodied: [add(body.seat, [0, .3, .4]), 128],
    material: [center([body.seat, data.reference.tableTHREE]), 94],
    particular: [center(data.world.seventh[0].points), 145]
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
  if (state.lens === "embodied" || state.lens === "material") {
    // The carried Regard and the material sections derive from independent records.
    for (const [, from, to] of data.body.segments) {
      d.trace([body.landmarks[from], body.landmarks[to]], "body", "head");
    }
    d.trace([body.landmarks.Lear, body.landmarks.Rear], "body", "head");
    d.trace([body.landmarks.eye, center(body.carried)], "tentative", "head");
    d.trace(body.carried, "tentative", "head", true);
    d.mark(body.landmarks.head, "head");
    d.label(add(body.landmarks.head, [-.42, .30, 0]), "Archived Head point");
    if (state.lens === "embodied") d.label(add(body.landmarks.head, [-.42, .52, 0]), "UP HERE and Head ZERO · survey open", "chart-note");
    d.label(add(body.contact, [-.2, -.24, 0]), "HERE HERE · contact");
    d.label(add(center(body.carried), [.12, .4, 0]), "Carried Square · glyph");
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
    d.label(add(pair.points[0], [-.08, .13, 0]), "/"+pair.stations[0]);
    d.label(add(pair.points.at(-1), [-.06, .15, 0]), "/"+pair.stations[1]);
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
  const stock = arrivalStock(register, state.stage);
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
  if (state.face === "convex") d.label([507, 197], "Table · THREE OVER ACROSS", "chart-note");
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
  d.label([482, 356], "Inherited normalized fold", "chart-note");
  d.label([483, 385], state.stage >= 5 ? "Quiet Alcove · prospective" : "Slit and approach rehearsal", "chart-note");
  d.label([98, 441], "Symbolic SEAM ordinate · actual flat monitor", "chart-note");
  d.show();
}
