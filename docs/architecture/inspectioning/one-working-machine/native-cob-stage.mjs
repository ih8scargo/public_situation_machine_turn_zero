import {inscriptionPlacement, resolveInscriptionPlacement} from "./inscription-placement.mjs";
import {apertureRegistration, pocketingGeometry} from "./inhabiting-stage.mjs";
import {captureThingReturn, planThingApproach, resourceNavigationThing, sampleThingApproach} from "./thing-navigation.mjs";

const nativeTargets = new Set(["seat", "quadrangling", "table", "gallery-floor", "transverse-bar", "constitutional-seam", "ninth", "groundward-file"]);
const json = JSON.stringify;
const position = value => value?.map(number => Number(number.toFixed(6))).join(", ");
const middle = (first, last) => first.map((value, index) => (value + last[index]) / 2);
const wordsIn = (text, width, measure) => text.split(/\s+/).reduce((lines, word) => {
  const last = lines.at(-1);
  if (last && measure(`${last} ${word}`) <= width) lines[lines.length - 1] += ` ${word}`;
  else lines.push(word);
  return lines;
}, []);

export function mountNativeCobStage({chart, viewport, snapshot, registration, element, makeSvg, registered, sourceURL,
    save, restore, setCamera, planOptions, select, clearPocket}) {
  const typography = document.createElement("canvas").getContext("2d");
  const registeredAperture = apertureRegistration(snapshot, registration);
  const ninthCenter = registeredAperture?.ninth[0].map((value, axis) =>
    (value + registeredAperture.ninth[2][axis]) / 2);
  const glyphs = makeSvg("g", {id: "cob-native-pickables"});
  const thread = makeSvg("g", {id: "cob-native-stringing", "aria-hidden": "true"});
  chart.append(glyphs, thread);
  const hover = element("div", {id: "cob-native-hover", hidden: "", role: "status"});
  const dock = element("article", {id: "cob-native-reading", hidden: "", "aria-labelledby": "cob-native-title"});
  const otherActions = element("div", {class: "cob-native-actions"});
  const extra = element("div", {class: "cob-native-options"});
  const relation = element("details", {id: "cob-native-relations"});
  const relationships = element("ul", {id: "cob-native-relation-reading"});
  relation.append(element("summary", {}, "Exact Relationings"), relationships);
  const source = element("details", {id: "cob-native-source"});
  const provenance = element("div", {id: "cob-native-source-reading"});
  source.append(element("summary", {}, "Source"), provenance);
  const ninth = element("button", {id: "cob-native-ninth", type: "button", "aria-pressed": "false"}, "THROUGH NINTH");
  const back = element("button", {id: "cob-native-return", type: "button"}, "Return");
  extra.append(relation, source, ninth, back);
  dock.append(extra, otherActions);
  viewport.append(hover, dock);

  let current = null;
  let history = [];
  let course;
  let frame;
  let projection;
  let present = [];
  let here;
  let resourceReading;
  let authored;
  let authorshipRole;
  let hovered = null;
  const documentary = new Map((snapshot.ledger?.things ?? []).map(item => [item.thing, item]));
  const sourceRelations = Object.entries(snapshot.architectureRelations || {});

  function subject(record) {
    const resource = resourceReading?.fountain?.resource;
    if (record?.id !== "groundward-file" || !resource) return record;
    const related = resourceNavigationThing(resource, {resource: resource.id, source: resource.source,
      revision: resource.revision, registration: record, support: registered("gallery-floor")});
    return related?.ok === false || !related ? record : {...record, ...related,
      id: record.id, registeredId: related.id, anchor: related.anchor ?? record.anchor, name: resource.label,
      source: resource.source, sourceRevision: resource.revision,
      standing: `${resource.kind} · ${resource.authority} · appointed FROM ${resourceReading.fountain.name}`,
      office: `Furnish ${resourceReading.fountain.bearing} TOWARD ${resourceReading.fountain.toward}`,
      resource};
  }

  function place(node, projected, offset, lower = 0) {
    if (!projected) return;
    const scale = chart.clientWidth / 780;
    const radius = Math.min(node.offsetWidth / 2 + 7, chart.clientWidth / 2);
    const x = Math.max(radius, Math.min(chart.clientWidth - radius, projected[0] * scale));
    const y = Math.min(chart.clientHeight - lower, Math.max(13, projected[1] * scale + offset));
    const aperture = chart.getBoundingClientRect();
    const holder = viewport.getBoundingClientRect();
    node.style.left = `${aperture.left - holder.left + x}px`;
    node.style.top = `${aperture.top - holder.top + y}px`;
    return y;
  }

  function presentHover() {
    const object = hovered && subject(registered(hovered));
    hover.hidden = !object || current?.object.id === object.id;
    if (hover.hidden) return;
    const point = projection?.(object.anchor);
    if (!point) { hover.hidden = true; return; }
    hover.dataset.thing = object.id;
    hover.dataset.world = json(object.anchor);
    hover.textContent = object.name;
    place(hover, point, -23);
  }

  function presentContext() {
    const object = current?.object;
    history.length ? back.removeAttribute("disabled") : back.setAttribute("disabled", "");
    dock.hidden = !object;
    chart.classList.toggle("cob-native-active", Boolean(object));
    chart.classList.toggle("cob-native-through-ninth", Boolean(current?.ninth));
    ninth.disabled = !ninthCenter || !object || Boolean(object?.chart);
    if (!object) return;
    dock.setAttribute("aria-label", object.name);
    dock.dataset.thing = object.id;
    dock.dataset.resource = object.resource?.id ?? "";
    dock.dataset.world = json(object.anchor);
    dock.dataset.phase = current.phase;
    dock.dataset.progress = current.progress;
    dock.dataset.ninth = String(current.ninth);
    ninth.textContent = current.ninth ? "Return FROM NINTH" : "THROUGH NINTH";
    ninth.setAttribute("aria-pressed", String(current.ninth));
    relation.open = false;
    source.open = false;
    const neighbors = new Map((object.related || []).map(id => [id, null]));
    if (object.id === "gallery-floor" || object.id === "groundward-file") {
      neighbors.set(object.id === "gallery-floor" ? "groundward-file" : "gallery-floor", {
        id: "signed-shared-groundward-address", directed: "The Floor and Groundward FROM retain the same signed locality."});
    }
    if (object.id === "transverse-bar") neighbors.set("ninth", {
      id: "native-bar-to-ninth", directed: "The finite transverse bar stands at the registered NINTH ordinate. The FOUR SEAM retains its own endpoints."});
    for (const [id, row] of sourceRelations) {
      const target = row.from === object.id ? row.to : row.to === object.id ? row.from : null;
      if (target && registered(target)) neighbors.set(target, {id, ...row});
    }
    relationships.replaceChildren(...[...neighbors].map(([id, row]) => {
      const other = subject(registered(id));
      if (!other) return null;
      const item = element("li", {"data-relation": row?.id ?? ""});
      const advance = element("button", {type: "button", "data-related-thing": id}, other.name);
      advance.addEventListener("click", () => start(id));
      item.append(advance);
      if (row?.directed) item.append(element("p", {}, row.directed));
      return item;
    }).filter(Boolean));
    if (!relationships.childElementCount) relationships.append(element("li", {}, "This source has no separately registered adjacent Relationing."));
    const exact = documentary.get(object.id);
    const revision = object.sourceRevision ?? exact?.source?.revision ?? snapshot.inherited;
    provenance.dataset.source = object.source;
    provenance.dataset.revision = revision;
    provenance.dataset.world = json(object.anchor);
    provenance.replaceChildren(element("p", {}, object.source), element("p", {}, revision),
      element("p", {}, "Signed locality " + position(object.anchor)));
    if (object.resource) {
      provenance.append(element("p", {}, object.resource.audience));
    } else {
      const path = object.id === "constitutional-seam" ? "../../constitutional-invariants/" + object.source : object.source;
      provenance.append(element("a", {href: sourceURL(path, revision), target: "_blank", rel: "noopener"}, "Open the exact repository source ↗"));
    }
    otherActions.replaceChildren();
    if (object.id === "seat") {
      const stageSeat = element("button", {id: "cob-native-staging", type: "button"}, "STAGING FOR STANDING");
      stageSeat.addEventListener("click", () => chart.dispatchEvent(new CustomEvent("machine:stage-native-thing",
        {bubbles: true, detail: {thing: "seat"}})));
      otherActions.append(stageSeat);
    }
    if (["table", "gallery-floor", "transverse-bar", "constitutional-seam", "ninth", "roundabout-gallery"].includes(object.id)) {
      otherActions.append(contextual("gallery", "ROUNDABOUT Gallery", "gallery"));
    }
    if (["groundward-file", "rp-computer", "ordinary-folder", "ninth"].includes(object.id)) {
      otherActions.append(contextual("source", "Groundward resources", "fountain", true));
    }
    if (["seat", "table", "ninth"].includes(object.id)) {
      otherActions.append(contextual("story", "Continuing Storybooking", "story"));
      const rest = contextual("rest", "Machine AT REST", "at-rest");
      rest.addEventListener("click", () => document.getElementById("conjoint-return")?.click());
      otherActions.append(rest);
    }
  }

  function contextual(id, label, office, room = false) {
    const action = element("button", {id: `cob-native-reach-${id}`, type: "button"}, label);
    action.addEventListener("click", () => action.dispatchEvent(new CustomEvent("machine:open-native-office",
      {bubbles: true, detail: {office, room}})));
    return action;
  }

  function draw(project, available = present) {
    projection = project;
    present = available;
    glyphs.replaceChildren();
    const hitSites = available.filter(record => nativeTargets.has(record.id)).map(record => {
      const object = subject(record);
      const hit = object.id === "gallery-floor" ? middle(record.paths[0][0], record.paths[0][1])
        : object.id === "ninth" ? middle(record.paths[0][2], record.paths[0][3])
        : object.id === "constitutional-seam" ? record.paths[0][1]
        : object.anchor;
      return {object, hit, pixel: project(hit)};
    }).filter(site => site.pixel?.every(value => value > 6 && value < 774));
    const floor = hitSites.find(site => site.object.id === "gallery-floor");
    if (floor) {
      const outline = floor.object.paths[0];
      const edges = outline.slice(0, -1).map((from, index) => middle(from, outline[index + 1]));
      const candidates = [...outline.slice(0, -1), ...edges].map(hit => ({hit, pixel: project(hit)}))
        .filter(site => site.pixel?.every(value => value > 12 && value < 768));
      const room = candidate => Math.min(...hitSites.filter(site => site !== floor)
        .map(site => Math.hypot(site.pixel[0] - candidate.pixel[0], site.pixel[1] - candidate.pixel[1])));
      candidates.sort((a, b) => room(b) - room(a));
      if (candidates[0]) Object.assign(floor, candidates[0]);
    }
    for (const site of hitSites) {
      const {object, hit, pixel} = site;
      const neighbor = Math.min(...hitSites.filter(other => other !== site)
        .map(other => Math.hypot(other.pixel[0] - pixel[0], other.pixel[1] - pixel[1])));
      // Keep each signed pick centre independently reachable when aperture depth
      // brings unlike subjects close on screen. Their actual meshes also remain pickable.
      const radius = Math.max(3, Math.min(27, neighbor * .46));
      const common = {cx: pixel[0], cy: pixel[1], "data-thing": object.id, "data-world": json(object.anchor),
        "data-resource": object.resource?.id ?? "", "data-hit-world": json(hit), "aria-label": object.name};
      glyphs.append(makeSvg("circle", {...common, id: `cob-native-hit-${object.id}`, r: radius,
        tabindex: "0", role: "button", class: "cob-native-hit", "data-native-hit": "true"}),
      makeSvg("circle", {...common, r: Math.min(radius, 5), class: "cob-native-locality", "aria-hidden": "true"}));
    }
    thread.replaceChildren();
    presentHover();
    if (!current) return;
    const home = project(current.ninth ? ninthCenter : current.object.anchor);
    if (!home) return;
    const [x, y] = home;
    const lettering = renderInscription(home, project);
    const offset = lettering > 0 ? lettering : Math.min(60, 33 + chart.clientWidth * .03);
    const downstage = place(dock, home, offset, 49);
    dock.style.maxHeight = `${Math.max(44, chart.clientHeight - downstage - 4)}px`;
    const tail = projectedStart();
    const extent = {id: "cob-native-extent", "data-world": json(course?.string ?? null)};
    thread.append(tail ? makeSvg("line", {...extent, x1: tail[0], y1: tail[1], x2: x, y2: y}) :
      makeSvg("g", {...extent, "data-clipped": "true"}));
    const sourceAnchor = project(current.object.anchor);
    const exact = {id: "cob-native-pittoning", "data-world": json(current.object.anchor), "data-thing": current.object.id,
      "data-resource": current.object.resource?.id ?? ""};
    thread.append(sourceAnchor ? makeSvg("circle", {...exact, cx: sourceAnchor[0], cy: sourceAnchor[1],
      r: current.phase === "pittoning" ? 9 : 5}) : makeSvg("g", {...exact, "data-clipped": "true"}));
    if (current.ninth) projectThroughNinth(project);
    const fraction = current.progress;
    if (tail) thread.append(makeSvg("circle", {id: "cob-native-moving", cx: tail[0] + (x - tail[0]) * fraction,
      cy: tail[1] + (y - tail[1]) * fraction, r: 5}));
  }

  function renderInscription(fallback, project) {
    const subject = current.object;
    const states = authorshipRole === "tf" ? [authored?.b?.standing, authored?.b?.prospective]
      : [authored?.a?.draft, authored?.a?.standing];
    const appointment = states.find(record => record?.placementing?.thing === subject.id);
    const originatingThing = subject.resource ? {...subject, id: subject.registeredId} : subject;
    const placement = inscriptionPlacement(originatingThing, {snapshot, appointment,
      appointedResource: resourceReading?.fountain?.resource});
    if (!placement.ok) return 0;
    const eye = chart.dataset.eye?.split(",").map(Number);
    const bearing = eye?.length === 3 ? placement.origin.anchor.map((value, axis) => value - eye[axis]) : null;
    const resolved = resolveInscriptionPlacement(placement, {project, bearing, resolution: {width: 780, height: 780},
      netting: {thing: originatingThing.id, source: originatingThing.source}});
    const projected = current.ninth ? fallback : resolved.baseline?.length > 1
      ? middle(resolved.baseline[0], resolved.baseline.at(-1)) : resolved?.anchor ?? fallback;
    const [x, y] = projected;
    const ratio = chart.clientWidth / 780;
    const sizes = course?.lettering ?? resolved?.lettering;
    const headingSize = Math.max(19 / ratio, sizes?.headline ?? 30);
    const detailSize = Math.max(12 / ratio, sizes?.detail ?? 21);
    const headline = placement.headline || subject.name;
    const body = [placement.standing, placement.detail];
    if (appointment?.text && appointment.text.trim() !== headline) body.push(appointment.text);
    const detail = body.filter(Boolean).join(" · ");
    const available = 681;
    typography.font = `650 ${headingSize}px Georgia, serif`;
    const headings = wordsIn(headline, available, line => typography.measureText(line).width);
    const widestHeading = Math.max(...headings.map(line => typography.measureText(line).width));
    typography.font = `540 ${detailSize}px system-ui, sans-serif`;
    const details = wordsIn(detail, available, line => typography.measureText(line).width);
    const widestDetail = Math.max(...details.map(line => typography.measureText(line).width));
    const total = (headings.length - 1) * headingSize * 1.06 + (details.length + 1) * detailSize * 1.12;
    const top = Math.max(headingSize, Math.min(750 - total - 48, y));
    const halfSpan = Math.min(375, Math.max(widestHeading, widestDetail) / 2 + 13);
    const textX = Math.max(halfSpan, Math.min(780 - halfSpan, x));
    const site = placement.origin.anchor;
    const annotations = makeSvg("g", {id: "cob-native-surface-lettering", "data-thing": subject.id,
      "data-world": json(site), "data-inscription-source": typeof placement.source === "string" ? placement.source : json(placement.source),
      "data-origin": json(placement.origin),
      "data-ninth": String(current.ninth), "data-resolution": chart.clientWidth,
      "data-bearing": json(resolved.bearing), "data-netting": json(resolved.netting),
      "data-pittoning": json(placement.origin.pittoning), "data-baseline": json(placement.origin.path),
      "data-resource": subject.resource?.id ?? "",
      "data-term": placement.material?.term ?? "", "data-material": placement.material?.material ?? "",
      "data-state": placement.material?.phase ?? "reference", "data-placementing": json(placement.placementing)});
    const tether = {id: "cob-native-lettering-purchase", x1: x, y1: y, x2: textX, y2: top,
      "data-world": json(site), "data-placed": typeof placement.placementing === "string" ? placement.placementing : json(placement.placementing)};
    annotations.append(makeSvg("line", tether));
    const render = (id, rows, startY, size, gap, all) => {
      const node = makeSvg("text", {id, x: textX, y: startY, "text-anchor": "middle", "font-size": size,
        "data-world": json(site), "aria-label": all});
      rows.forEach((line, index) => node.append(makeSvg("tspan", {x: textX, dy: index === 0 ? 0 : gap},
        line + (index < rows.length - 1 ? " " : ""))));
      annotations.append(node);
    };
    render("cob-native-title", headings, top, headingSize, headingSize * 1.06, headline);
    render("cob-native-standing", details, top + total - (details.length - 1) * detailSize * 1.12,
      detailSize, detailSize * 1.12, detail);
    thread.append(annotations);
    return (top + total - fallback[1]) * ratio + 14;
  }

  function projectThroughNinth(project) {
    const selected = current.object;
    const copy = pocketingGeometry(selected, ninthCenter, registeredAperture.width * .64);
    if (!copy) return;
    const reading = makeSvg("g", {id: "cob-native-ninth-copy", "data-thing": selected.id,
      "data-source": selected.source, "data-source-world": json(selected.anchor), "data-world": json(ninthCenter),
      "data-monitor": json(registeredAperture.ninth), "data-scope": "selected optical readback through the NINTH Flat Witness"});
    for (const path of copy.paths) {
      const projected = path.map(project);
      if (!projected.length || !projected.every(Boolean)) continue;
      if (projected.length === 1) reading.append(makeSvg("circle", {cx: projected[0][0], cy: projected[0][1], r: 7,
        "data-world": json(path[0])}));
      else reading.append(makeSvg("polyline", {points: projected.map(point => point.join(",")).join(" "),
        "data-world": json(path)}));
    }
    thread.append(reading);
  }

  function projectedStart() {
    if (!course?.ok) return null;
    for (let address = 0; address <= 1; address += 1 / 16) {
      const actual = projection(sampleThingApproach(course, address).eye);
      if (actual?.every(value => value > 18 && value < 762)) return actual;
    }
    return null;
  }

  function paint() {
    if (projection) draw(projection);
  }

  function move(time) {
    if (!current) return;
    here ??= time;
    const duration = matchMedia("(prefers-reduced-motion: reduce)").matches ? 70 : 520;
    const elapsed = (time - here) / duration;
    const progress = Math.min(1, elapsed);
    const drawing = sampleThingApproach(course, progress);
    current.progress = progress;
    current.phase = progress >= 1 ? "pittoning" : "approaching";
    dock.dataset.progress = progress;
    dock.dataset.phase = current.phase;
    setCamera(drawing.camera ?? drawing);
    if (progress < 1) frame = requestAnimationFrame(move);
    else frame = undefined;
  }

  function start(id) {
    const target = id === "seam" ? "transverse-bar" : id === "monitor" ? "ninth" : id;
    const object = subject(registered(target));
    if (!object) return false;
    id = target;
    if (current?.object.id === id && current.object.resource?.id === object.resource?.id) return true;
    const locality = save();
    const context = registeredAperture ? {...object, context: {
      paths: [...(object.context?.paths ?? []), registeredAperture.monitorBar, registeredAperture.fullWidth],
    }} : object;
    const next = planThingApproach(context, planOptions(locality.offset));
    cancelAnimationFrame(frame);
    history.push({locality: captureThingReturn(locality), current, course});
    current = {object, phase: next.ok ? "approaching" : "refused", progress: 0, ninth: false};
    course = next;
    here = undefined;
    select(id);
    presentContext();
    if (next.ok) {
      dock.dataset.extent = next.string?.length ?? next.extent;
      dock.dataset.range = next.camera.distance;
      frame = requestAnimationFrame(move);
    } else {
      dock.dataset.extent = "";
      dock.dataset.refusal = next.reason;
    }
    paint();
    return true;
  }

  function previous() {
    if (current?.ninth) {
      returnFromNinth();
      return;
    }
    const entry = history.pop();
    if (!entry) return;
    cancelAnimationFrame(frame);
    current = entry.current;
    course = entry.course;
    if (current) {
      current = {...current, phase: current.phase === "approaching" ? "held" : current.phase};
      select(current.object.id);
    } else {
      clearPocket();
    }
    restore(entry.locality);
    chart.dispatchEvent(new CustomEvent("machine:native-return", {bubbles: true}));
    presentContext();
    paint();
  }

  function reset() {
    cancelAnimationFrame(frame);
    frame = undefined;
    current = null;
    course = null;
    history = [];
    hovered = null;
    presentContext();
    paint();
  }

  function throughNinth() {
    if (!current || !ninthCenter) return;
    if (current.ninth) {
      returnFromNinth();
      return;
    }
    const locality = save();
    const next = planThingApproach({id: "ninth", anchor: ninthCenter, source: registeredAperture.monitorSource,
      paths: [registeredAperture.ninth]}, planOptions(locality.offset));
    if (!next.ok) return;
    cancelAnimationFrame(frame);
    current.ninthReturn = {offset: locality.offset, course};
    current.ninth = true;
    current.progress = 0;
    current.phase = "approaching";
    course = next;
    here = undefined;
    presentContext();
    paint();
    frame = requestAnimationFrame(move);
  }

  function returnFromNinth() {
    cancelAnimationFrame(frame);
    const {offset, course: previousCourse} = current.ninthReturn;
    course = previousCourse;
    current.ninth = false;
    current.progress = 1;
    current.phase = "pittoning";
    current.ninthReturn = null;
    setCamera(offset);
    presentContext();
    paint();
  }

  back.addEventListener("click", previous);
  ninth.addEventListener("click", throughNinth);
  return {draw, start, reset, subjectId() { return current?.object.id; }, hover(id) { hovered = id; presentHover(); }, material(authority, role) {
    authored = authority;
    authorshipRole = role;
    paint();
  }, resource(reading) {
    resourceReading = reading;
    paint();
  }, interrupt() {
    if (frame == null || !current) return;
    cancelAnimationFrame(frame);
    frame = undefined;
    current.phase = "held";
    dock.dataset.phase = "held";
    paint();
  }};
}
