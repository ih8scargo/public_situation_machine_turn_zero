(() => {
  const {plates, evidence, build} = globalThis.AtlasRegister;
  const {native, shapes} = globalThis.AtlasGeometry;
  const $ = id => document.getElementById(id);
  const defaults = {plate: "a", owner: "a", chart: "a", mode: "pretend", up: "up",
    direction: "forward", view: "front", stage: "24", record: "current",
    layer: "sources", card: "0", roles: "ab", turn: "a0"};
  const allowed = {
    owner: ["a", "b"], chart: ["a", "b"], mode: ["pretend", "real"], up: ["up", "down"],
    direction: ["forward", "reverse"], record: ["current", "prior"], view: ["front", "across", "overhead"], stage: ["24", "25", "26"],
    layer: ["sources", "manifold", "framing", "turns", "needles"], card: Array.from({length: 10}, (_, i) => String(i)),
    roles: ["ab", "ba"], turn: ["a0", "a1", "a2", "b0", "b1", "b2"]
  };
  const colors = {teal: "#83d7c4", amber: "#f3cd80", rose: "#f6a19e", grey: "#6a9186"};
  const statusClass = value => ({
    "BANKED": "banked", "YELLOW": "yellow", "ADVERSE / REFUSED": "adverse",
    "PROSPECTIVE — NOT QUALIFIED": "prospective"
  })[value];
  const closed = face => [...face, face[0]];
  const decimal = (value, places = 3) => value.toFixed(places).replace(/^-/, "−");

  function signed(point, chart) {
    if (chart === "a") return point;
    const {native: origin, table, basis} = native.chart;
    return table.map((coordinate, j) =>
      coordinate + basis.reduce((sum, axis, i) => sum + (point[i] - origin[i]) * axis[j], 0)
    );
  }

  function drawingPoint(point, state) {
    const [x, y, z] = signed(point, state.chart);
    const height = state.chart === "a" ? y : -z;
    const depth = state.chart === "a" ? z : y;
    if (state.view === "overhead") return [x, depth];
    const oblique = state.plate === "b" ? 0 : 0.36;
    if (state.view === "across") return [-x + oblique * depth, height - oblique * depth];
    return [x + oblique * depth, height + oblique * depth];
  }

  function draw(canvas, plate, state) {
    const g = canvas.getContext("2d");
    const {width, height} = canvas;
    const path = (points, color = "teal", dash = [], opacity = 1) => ({points, color, dash, opacity});
    const base = plate.paths.flatMap(id => shapes[id].paths.map(points => {
      const selected = state.focus === id;
      return path(points, selected ? "amber" : id === "world" || id === "monitor" ? "grey" : "teal",
        [], selected ? 1 : state.focus ? .32 : id === "world" ? .38 : .74);
    }));
    let active = base;
    let frame = base;
    let labels = [];
    let markers = [];
    if (state.layer === "needles") {
      const profile = native.needle_profiles[state.chart.toUpperCase()][Number(state.card)];
      const [selected, other] = profile.faces;
      const [from, toward] = profile.line.native;
      const comparison = state.direction === "forward" ? [from, toward] : [toward, from];
      const nativePoint = signedPoint => {
        const {native: origin, table, basis} = native.chart;
        return state.chart === "a" ? signedPoint : basis.map((axis, i) =>
          origin[i] + axis.reduce((sum, component, j) => sum + component * (signedPoint[j] - table[j]), 0));
      };
      const endpoints = profile.finite_pair?.contacts || [];
      active = [path(closed(selected.native_corners), "teal"), path(closed(other.native_corners), "amber", [6, 5]),
        path(comparison, "grey", [5, 5])];
      frame = active;
      markers = endpoints.map(hit => ({point: nativePoint(hit.forward.point), color: "teal"}));
      labels = [
        {point: selected.native_corners[0], text: selected.office.toUpperCase() + " · selected", color: "teal", offset: -16},
        {point: other.native_corners[0], text: other.office.toUpperCase() + " · counterpart", color: "amber", offset: 23},
        {point: nativePoint(profile.center), text: "Common profile center", color: "teal", offset: 8}
      ];
    } else if (state.layer === "manifold") {
      const line = native.manifold[state.chart.toUpperCase()][Number(state.card)];
      const [from, toward] = state.direction === "forward" ? line.native_points : [...line.native_points].reverse();
      active = [path([from, toward]), path([line.native_points[0], line.native_points[1]], "amber", [8, 5], .75)];
      frame = [...active, path([line.native_points[0], line.native_points[0].map((coordinate, i) => coordinate + (i === 1 ? 1 : 0))])];
      markers = [{point: from, color: "teal"}, {point: toward, color: "amber"}];
      labels = [
        {point: from, text: state.direction === "forward" ? "Source depth" : "Comparative depth", color: "teal"},
        {point: toward, text: state.direction === "forward" ? "Comparative depth" : "Source depth", color: "amber", offset: 21}
      ];
    } else if (state.layer === "framing") {
      const framing = native.framing[state.chart.toUpperCase()];
      const points = framing.points.map(point => point.native);
      active = [path(points.slice(0, 4)), path(points.slice(3), "amber", [7, 5])];
      frame = active;
      markers = framing.points.map(point => ({point: point.native, color: point.address === 28 ? "amber" : "teal"}));
      labels = framing.points.map((point, i) => ({
        point: point.native, text: String(point.address), color: point.address === 28 ? "amber" : "teal",
        offset: i % 2 ? 20 : -15
      }));
    } else if (plate.id === "b") {
      const optical = native.optical;
      const [previous, next] = native.stages.slice(Number(state.stage) - 24, Number(state.stage) - 22);
      const ray = path([optical.origin, optical.target], "teal", [], .85);
      const cuts = optical.cuts;
      const pretendFace = path(closed(cuts.projected.face), "amber", [9, 5], .84);
      const realFaces = ["reliable", "near", "far"].map(key => path(closed(cuts[key].face), "rose", [3, 6], key === "reliable" ? 1 : .55));
      const allStages = native.stages.map(stage => path(closed(stage.face), "amber", [7, 5], .26));
      frame = [...base, ray, pretendFace, ...realFaces, ...allStages, path(native.tail)];
      active = [...base, ray];
      if (state.mode === "real") {
        active.push(...realFaces);
        markers = [{point: cuts.reliable.incidence.point, color: "rose"}];
        labels = [{point: cuts.reliable.incidence.point, text: "Outside finite Monitor", color: "rose"}];
      } else {
        active.push(pretendFace, ...allStages, path(closed(previous.face), "amber", [2, 6], .62),
          path(closed(next.face), "amber", [9, 5]), path(native.tail, "teal"));
        const start = state.direction === "forward" ? previous.face[2] : next.face[2];
        const end = state.direction === "forward" ? next.face[2] : previous.face[2];
        markers = [{point: end, color: "amber"}, {point: cuts.projected.incidence.point, color: "teal"}];
        active.push(path([start, end], "amber"));
        labels = [
          {point: end, text: `${state.stage} · ${decimal((state.direction === "forward" ? next : previous).referenceHeight, 2)}`, color: "amber", offset: -24},
          {point: native.tail[0], text: "Retained Tail", color: "teal"},
          {point: cuts.projected.incidence.point, text: "Projected FOUR · inside", color: "teal"}
        ];
      }
      labels.push({point: optical.origin, text: "NINTH Eye", color: "teal", offset: 16},
        {point: optical.target, text: "EIGHTH", color: "teal"});
    } else if (plate.id === "a") {
      labels = [
        {point: shapes["groundward-zero"].paths[0][0], text: "Groundward ZERO", color: "teal", offset: 20},
        {point: shapes["here-square"].paths[0][0], text: "HERE Square", color: "teal"},
        {point: shapes["monitor"].paths[0][0], text: "Monitor stock", color: "teal", offset: -17},
        {point: shapes["seam"].paths[0][0], text: "S-E-A-M", color: "teal", offset: -24}
      ];
    } else if (plate.id === "d") {
      const fixed = shapes["glass-reference"].paths[0];
      const particular = shapes["glass-particular"].paths[0];
      active = [...base, path(fixed, "teal"), path(particular, "amber", [7, 5])];
      labels = [{point: fixed[2], text: "Fixed Reference", color: "teal"},
        {point: particular[2], text: "Particular comparison", color: "amber", offset: 21}];
    } else {
      labels = plate.paths.slice(0, 3).map((id, i) => ({
        point: shapes[id].paths[0][0], text: id.replaceAll("-", " "), color: "teal", offset: (i - 1) * 20
      }));
    }

    if (state.focus && state.layer === "sources") frame = shapes[state.focus].paths.map(points => path(points));
    const reference = frame.flatMap(item => item.points.map(p => drawingPoint(p, state)));
    const xs = reference.map(p => p[0]), ys = reference.map(p => p[1]);
    const minX = Math.min(...xs), maxX = Math.max(...xs), minY = Math.min(...ys), maxY = Math.max(...ys);
    const fit = points => {
      const x = points.map(p => p[0]), y = points.map(p => p[1]);
      return Math.min((width - 230) / Math.max(Math.max(...x) - Math.min(...x), 1),
        (height - 126) / Math.max(Math.max(...y) - Math.min(...y), 1));
    };
    const scale = plate.id === "c" && state.layer === "sources" ? Math.min(...allowed.view.flatMap(view =>
      allowed.chart.map(chart => fit(frame.flatMap(item =>
        item.points.map(p => drawingPoint(p, {...state, view, chart}))))))) : fit(reference);
    const pixel = point => {
      const [x, y] = drawingPoint(point, state);
      return [width / 2 + (x - (minX + maxX) / 2) * scale, height / 2 - (y - (minY + maxY) / 2) * scale];
    };

    g.fillStyle = "#0d1715";
    g.fillRect(0, 0, width, height);
    g.lineWidth = 1;
    g.strokeStyle = "#1d2e29";
    g.beginPath();
    for (let x = 20; x < width; x += 24) { g.moveTo(x, 22); g.lineTo(x, height - 24); }
    for (let y = 22; y < height; y += 24) { g.moveTo(20, y); g.lineTo(width - 20, y); }
    g.stroke();
    g.strokeStyle = "#36514a";
    g.strokeRect(20, 22, width - 40, height - 46);
    for (const item of active) {
      if (!item.points.length) continue;
      g.beginPath();
      g.strokeStyle = colors[item.color];
      g.lineWidth = item.opacity < .45 ? 1 : 2;
      g.globalAlpha = item.opacity;
      g.setLineDash(item.dash);
      const [first, ...following] = item.points.map(pixel);
      g.moveTo(...first);
      for (const point of following) g.lineTo(...point);
      g.stroke();
    }
    g.globalAlpha = 1;
    g.setLineDash([]);
    for (const marker of markers) {
      g.beginPath();
      g.fillStyle = colors[marker.color];
      g.arc(...pixel(marker.point), 4, 0, 2 * Math.PI);
      g.fill();
    }
    g.font = "13px monospace";
    for (const label of labels) {
      const [x, y] = pixel(label.point);
      g.fillStyle = colors[label.color];
      g.fillText(label.text, Math.max(34, Math.min(x + 10, width - g.measureText(label.text).width - 36)), y + (label.offset ?? -8));
    }
    const label = {manifold: "NATIVE DEPTH LINE", framing: "24–28 · NATIVE RING", needles: "TWO FILED NEEDLE PROFILES", turns: "THREE-TURN REFERENCE"}[state.layer]
      || (state.plate === "b" ? state.mode.toUpperCase() : "PUBLIC REFERENCE");
    const caption = `${plate.id.toUpperCase()} / CHART ${state.chart.toUpperCase()} · ${label}`;
    g.fillStyle = "#b1c2bb";
    g.fillText(caption, 34, 42);
    g.strokeStyle = "#9eb5ac";
    g.lineWidth = 1;
    g.strokeRect(36, height - 47, scale, 2);
    g.fillText("1 EX-TENT", 42 + scale, height - 41);
    if (state.layer === "manifold") {
      const [x, y] = native.manifold[state.chart.toUpperCase()][Number(state.card)].projected[0];
      g.strokeStyle = "#36514a";
      g.strokeRect(width - 280, 65, 240, 76);
      g.fillStyle = colors.teal;
      g.fillText("COMMON PROJECTED POINT", width - 261, 88);
      g.fillText(`(${decimal(x)}, ${decimal(y)}) px`, width - 261, 115);
    }
    if (plate.id === "c" && state.layer === "sources") {
      const theta = Math.acos(0.6294999596038312);
      const shift = {front: 0, across: -theta, overhead: -theta / 2}[state.view];
      const x = width - 146, y = height - 104, radius = 42;
      g.strokeStyle = "#36514a";
      g.strokeRect(x - 71, y - 61, 159, 113);
      g.fillStyle = "#b1c2bb";
      g.fillText("Unit normal inset", x - 60, y - 43);
      for (const [angle, color] of [[shift, colors.teal], [shift + theta, colors.rose]]) {
        g.beginPath();
        g.strokeStyle = color;
        g.moveTo(x, y);
        g.lineTo(x + radius * Math.cos(angle), y - radius * Math.sin(angle));
        g.stroke();
      }
      g.fillStyle = colors.rose;
      g.fillText("Dot +.629500", x - 60, y + 38);
    }
    canvas.dataset.projected = String(active.length);
    canvas.dataset.scale = String(scale);
  }

  for (const canvas of document.querySelectorAll("[data-static-plate]")) {
    const plate = plates.find(item => item.id === canvas.dataset.staticPlate);
    draw(canvas, plate, {...defaults, plate: plate.id});
  }
  if (!$("diagram")) return;

  const controls = Object.keys(allowed).filter(key => key !== "stage" && key !== "turn");
  for (const card of allowed.card) $("card").append(new Option(card.padStart(2, "0"), card));
  let currentUrl;
  let previousUrl = history.state?.atlasPrevious;
  function read() {
    const input = new URLSearchParams(location.hash.slice(1));
    const state = {...defaults};
    state.plate = plates.some(plate => plate.id === input.get("plate")) ? input.get("plate") : defaults.plate;
    for (const [key, values] of Object.entries(allowed)) {
      if (values.includes(input.get(key))) state[key] = input.get(key);
    }
    const plate = plates.find(item => item.id === state.plate);
    state.joint = plate.joints.some(item => item.id === input.get("joint")) ? input.get("joint") : plate.joints[0].id;
    if (plate.paths.includes(input.get("focus"))) state.focus = input.get("focus");
    return {state, plate, joint: plate.joints.find(item => item.id === state.joint)};
  }

  function url(state) {
    return "#" + new URLSearchParams(Object.entries(state).filter(([key, value]) => value !== undefined && (key === "plate" || value !== defaults[key])));
  }

  function make(tag, text, className) {
    const node = document.createElement(tag);
    if (text) node.textContent = text;
    if (className) node.className = className;
    return node;
  }

  function link(label, href, className) {
    const node = make("a", label, className);
    node.href = href;
    return node;
  }

  function measures(state) {
    const i = Number(state.stage) - 24;
    const forward = state.direction === "forward";
    const [a, b] = native.stages.slice(i, i + 2);
    const fromDown = state.up === "down";
    const angle = forward !== fromDown ? native.optical.angle : native.optical.angle - 180;
    const signed = forward === !fromDown ? 1 : -1;
    const values = [
      [`${state.up === "up" ? "UP" : "DOWN UNDER"} signed advance`, `${signed > 0 ? "+" : "−"}.13 EX-TENT`],
      ["Course total", ".39 EX-TENT"],
      ["Signed UP axis", state.chart === "a" ? "A +Y" : "B −Z"],
      ["Ordered PRETEND heights", `${decimal((forward ? a : b).referenceHeight, 2)} → ${decimal((forward ? b : a).referenceHeight, 2)}`],
      ["Historical from-reference angle", `${decimal(angle, 9)}°`],
      [state.mode === "real" ? "Real near/far" : "Projected FOUR", state.mode === "real" ? "Both outside stock" : "Inside · t = 4/9"]
    ];
    const data = make("dl");
    for (const [name, value] of values) {
      const group = make("div");
      group.append(make("dt", name), make("dd", value));
      data.append(group);
    }
    $("measurements").replaceChildren(data, make("p",
      "Historical Eye ray and inherited PRETEND heights. Current elected UPPOINTING, fitted PINNING and actual .13 travel remain YELLOW."));
  }


  function drawLayerValues(state) {
    const output = $("layer-values");
    const scope = $("layer-scope");
    output.hidden = scope.hidden = state.layer === "sources";
    output.replaceChildren();
    if (scope.hidden) return;
    const chart = state.chart.toUpperCase();

    if (state.layer === "manifold") {
      const line = native.manifold[chart][Number(state.card)];
      const reversed = state.direction === "reverse";
      scope.textContent = `Motor Card ${state.card.padStart(2, "0")} · ${line.source} · Native ordered depth comparison, chart ${chart}.`;
      const values = [
        ["Native source", line.native_points[0].map(value => decimal(value, 6)).join(", ")],
        ["Constructed depth", line.native_points[1].map(value => decimal(value, 6)).join(", ")],
        ["Separation", `${decimal(line.separation, 6)} EX-TENT`],
        ["Signed UP / OUT", `${decimal(reversed ? line.return_up : line.up, 6)} / ${decimal(reversed ? line.return_out : line.out, 6)}`],
        ["Projected residual", `${line.projection_residual.toExponential(2)} px`],
        ["Inverse residual", `${line.inverse_residual.toExponential(2)} EX-TENT`],
        ["Finite Monitor", line.monitor_comparison?.segment_interior ? "Prepared segment interior" : "No finite segment-interior hit"]
      ];
      output.append(valueList(values), make("p", "The second point is a constructed source-depth comparison in the same affine Card view. Actual COB matched source, fitted projection and physical elevation remain YELLOW."));
    } else if (state.layer === "needles") {
      const profile = native.needle_profiles[chart][Number(state.card)];
      const selected = profile.faces[0], counterpart = profile.faces[1];
      const cuts = profile.finite_pair?.contacts || [];
      const order = state.direction === "forward" ? cuts.map(hit => hit.face) : profile.finite_pair?.return_order || [];
      scope.textContent = `Motor Card ${state.card.padStart(2, "0")} · chart ${chart} · two filed Needle profiles, constructed line.`;
      output.append(valueList([
        ["Selected face", selected.office.toUpperCase()],
        ["Counterpart", counterpart.office.toUpperCase()],
        ["Selected / counterpart depth", `${decimal(selected.normal_offset, 6)} / ${decimal(counterpart.normal_offset, 6)} EX-TENT`],
        ["Normal separation", `${decimal(profile.separation, 6)} EX-TENT`],
        ["Finite comparison", profile.finite_pair ? `${decimal(profile.finite_pair.travel, 9)} EX-TENT along line` : "Paired cut unavailable"]
      ]));
      const orders = order.map(id => profile.faces.find(item => item.id === id).office.toUpperCase());
      output.append(make("p", orders.length ? `Conditional order ${orders.join(" → ")}.` : "No distinct finite pair under this comparison."),
        make("p", "Grounding EN-Standing-Menting Folder and the E-MERGING-MENTING Line keep their own source and phase. Actual Pointer angles, ordered Toes and directed E, authorized material and actual Needle Purchasings remain YELLOW."));
      output.append(link("Human addendum ↗", evidence.needle));
    } else if (state.layer === "framing") {
      const framing = native.framing[chart];
      const points = state.direction === "reverse" ? [...framing.points].reverse() : framing.points;
      scope.textContent = `Native 24–28 framing · ${framing.source} · chart ${chart} · owner scope ${state.owner.toUpperCase()}.`;
      const list = make("ol", "", "frame-stations");
      for (const point of points) {
        const item = make("li");
        item.append(make("strong", String(point.address)), make("span", point.office),
          make("small", point.point.map(value => decimal(value, 6)).join(", ")));
        list.append(item);
      }
      output.append(list, valueList([
        ["Interpolationing", "THREE · appointed"], ["Projectioning", "ONE reserve · appointed"],
        ["Endpoint chord", `${decimal(framing.chord, 9)} EX-TENT`],
        ["Sum of four chords", `${decimal(framing.chord_sum, 9)} EX-TENT`],
        ["Native UP rise", `${decimal(framing.up_rise, 2)} EX-TENT`]
      ]), make("p", "Four native ring intervals are distinct from the three .13 PRETEND rises. Station 28 is the Crossing and RE-CLASPING reference. Exact owner-local ordered corner, allocation binding and lawful RE-CLASPING remain held."));
    } else {
      scope.textContent = "Three-TURN readiness · public directed PRETEND fixture · independent owner scopes.";
      const grid = make("div", "", "turn-grid");
      let chosen;
      for (const owner of ["a", "b"]) {
        const role = owner === state.roles[0] ? "furnishing" : "receiving";
        const row = make("div", "", "turn-row");
        row.append(make("h3", `Owner ${owner.toUpperCase()} · ${role}`));
        for (const turn of native.readiness[role]) {
          const id = owner + turn.index;
          const cell = link("", url({...state, turn: id}), "turn-cell");
          cell.append(make("strong", `TURN ${turn.index}`), make("span", turn.standing));
          if (state.turn === id) {
            cell.setAttribute("aria-current", "true");
            chosen = {owner, role, ...turn};
          }
          row.append(cell);
        }
        grid.append(row);
      }
      const text = {
        "current": "Current TURN in the scoped authenticated fixture. The disclosed TURN index carries here.",
        "prepared": "Prepared next receiving course in the authorized CENTER study. No acquired TURN 1 is implied.",
        "unavailable": "No applicable TURN source is available in this public fixture read. An actual retained, prepared or subsequent course needs its own source and phase."
      };
      output.append(grid, make("p", `Owner ${chosen.owner.toUpperCase()} · ${chosen.role} · TURN ${chosen.index}. ${text[chosen.standing]}`));
      const related = make("nav", "", "shape-list");
      related.setAttribute("aria-label", "Platings by readiness");
      for (const plate of plates) related.append(link(plate.id.toUpperCase() + " · " + plate.short,
        url({...state, plate: plate.id, joint: plate.joints[0].id}), "shape-link"));
      output.append(related);
    }
  }

  function valueList(values) {
    const list = make("dl", "", "measurements");
    for (const [label, value] of values) {
      const item = make("div");
      item.append(make("dt", label), make("dd", value));
      list.append(item);
    }
    return list;
  }

  function render() {
    const {state, plate, joint} = read();
    const next = url(state);
    if (currentUrl !== next) {
      const recorded = history.state?.atlasPrevious;
      if (recorded) {
        previousUrl = recorded;
      } else if (currentUrl) {
        previousUrl = currentUrl;
        history.replaceState({...history.state, atlasPrevious: previousUrl}, "");
      }
      currentUrl = next;
    }
    $("prior-regard").href = previousUrl || "#plate=a";
    $("prior-regard").textContent = previousUrl ? "Return to prior Regard" : "Return to orienting A";
    drawLayerValues(state);
    $("plate-index").textContent = `PLATING ${plate.id.toUpperCase()} / ${joint.id.toUpperCase()}`;
    $("plate-title").textContent = plate.title;
    $("plate-deck").textContent = plate.deck;
    $("print-plate").href = `plates/${plate.id}.html`;
    $("plates").replaceChildren(...plates.map(item => {
      const node = link("", url({...state, plate: item.id, joint: item.joints[0].id}), "plate-link");
      node.append(make("span", item.id.toUpperCase()), make("span", item.short));
      if (item === plate) node.setAttribute("aria-current", "page");
      return node;
    }));
    $("joint-list").replaceChildren(...plate.joints.map(item => {
      const node = link("", url({...state, joint: item.id}), "joint-link");
      node.append(make("span", item.label), make("span", item.status, `status ${statusClass(item.status)}`));
      if (item === joint) node.setAttribute("aria-current", "true");
      return node;
    }));
    const sources = make("ul");
    for (const [label, href] of joint.links) {
      const entry = make("li");
      entry.append(link(label, href));
      sources.append(entry);
    }
    const shapeIds = make("div", "", "shape-list");
    for (const id of plate.paths) {
      const next = {...state, focus: state.focus === id ? undefined : id};
      const address = link(id, url(next), "shape-link");
      if (state.focus === id) address.setAttribute("aria-current", "true");
      shapeIds.append(address);
    }
    const record = state.record === "prior"
      ? make("p", "Prior evidence view · File provenance and earlier source linked below. The current qualification remains separately recorded.")
      : make("p", `Current qualification · Owner ${state.owner.toUpperCase()} retains its own HERE, COB and HALF Lines. No owner-private geometry is supplied.`);
    const detail = $("joint-detail");
    sources.append(make("li"));
    sources.lastElementChild.append(link("XXVI detached Plating ↗", plate.detached));
    detail.replaceChildren(make("span", joint.id.toUpperCase(), "joint-id"),
      make("h3", joint.label), make("p", joint.status, `status ${statusClass(joint.status)}`),
      record, make("p", joint.scope), make("p", joint.witness), make("h4", "Next witness"), make("p", joint.next),
      make("p", `CR-233 rows ${joint.rows} · reference ${build.slice(0, 8)}`), make("h4", "Native figure addresses"),
      shapeIds, make("h4", "Sources and Returns"), sources);
    $("plate-b").hidden = plate.id !== "b" || state.layer !== "sources";
    const scope = $("plate-scope");
    scope.hidden = !["a", "e"].includes(plate.id) || state.layer !== "sources";
    scope.replaceChildren();
    const scopes = plate.id === "a" ? [
      ["Tuple Ship A", "Own HERE, Horse Stanchion, Seat, Door and COB. HALF FOR HERE / HALF FOR OVER ACROSS FROM HERE."],
      ["Tuple Ship B", "Own independent HERE, Horse Stanchion, Seat, Door and COB. HALF FOR HERE / HALF FOR OVER ACROSS FROM HERE."]
    ] : [
      ["Furnishing BEFORE · banked", "Prepared View A, current Cross LOCK, pending election and PINNING, Horn and Cupping. Released false; outgoing read empty."],
      ["Receiving BEFORE · banked", "Own NINTH held Purchasing and local FIVE. Hailing preview, acceptance and CENTER study retain distinct evidence."],
      ["Receiving AFTER · prospective", "The elected furnishing Screen upon own FIVE, exact source and authorized extent, attributable to the ordinary selection. Held pending actual witness."]
    ];
    if (!scope.hidden) {
      for (const [title, body] of scopes) {
        const region = make("div");
        region.append(make("strong", title), make("p", body));
        scope.append(region);
      }
    }
    $("view-wrap").hidden = plate.id !== "c" || state.layer !== "sources";
    $("mode-wrap").hidden = $("up-wrap").hidden = plate.id !== "b" || state.layer !== "sources";
    $("direction-wrap").hidden = (plate.id !== "b" || state.layer !== "sources") && !["manifold", "framing", "needles"].includes(state.layer);
    $("card-wrap").hidden = !["manifold", "needles"].includes(state.layer);
    $("roles-wrap").hidden = state.layer !== "turns";
    for (const key of controls) $(key).value = state[key];
    if (plate.id === "b") {
      const order = state.direction === "reverse" ? [...native.locations].reverse() : native.locations;
      $("stages").replaceChildren(...order.map(item => {
        const i = item.address - 24;
        const [first, second] = native.stages.slice(i, i + 2).map(stage => decimal(stage.referenceHeight, 2));
        const node = link("", url({...state, stage: String(item.address)}), "stage");
        if (state.stage === String(item.address)) node.setAttribute("aria-current", "step");
        node.append(make("strong", `${item.address} · ${item.fourLetter} · .13`),
          make("small", state.direction === "forward" ? `${first} → ${second}` : `${second} → ${first}`));
        return node;
      }));
      measures(state);
    }
    const canvas = $("diagram");
    canvas.setAttribute("aria-label", `${plate.title}. ${plate.frame}. Owner ${state.owner.toUpperCase()} reference, chart ${state.chart.toUpperCase()}.`);
    const figureState = state.layer === "framing" ? {...state, view: "overhead"} :
      plate.id === "c" && state.layer === "sources" ? state : {...state, view: "front"};
    draw(canvas, plate, figureState);
    $("diagram-caption").textContent =
      `${plate.frame} · Owner ${state.owner.toUpperCase()} scope · chart ${state.chart.toUpperCase()} · ${state.focus ? "Magnified source " + state.focus : "inherited public geometry"}. Owner scope carries no additional surveyed placement.`;
    document.title = `${plate.id.toUpperCase()} · ${plate.title} · Fourth Machine Atlas`;
  }

  for (const key of controls) {
    $(key).addEventListener("change", event => {
      const {state} = read();
      location.hash = url({...state, [key]: event.target.value});
    });
  }
  document.addEventListener("click", event => {
    const target = event.target.closest("a");
    if (!target || !target.hash || target.pathname !== location.pathname || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
    const region = target.closest("#plates, #joint-list, #stages, #layer-values, .shape-list");
    if (!region) return;
    const selector = region.id ? `#${region.id}` : ".shape-list";
    const returnFocus = () => {
      const active = document.querySelector(`${selector} [aria-current]`);
      (active || document.querySelector(`${selector} a`))?.focus();
    };
    if (target.hash === location.hash) returnFocus();
    else window.addEventListener("hashchange", returnFocus, {once: true});
  });
  $("bank-link").href = evidence.bank;
  $("appointment-link").href = evidence.continuation;
  $("motor-evidence").href = evidence.engineering;
  window.addEventListener("hashchange", render);
  render();
})();
