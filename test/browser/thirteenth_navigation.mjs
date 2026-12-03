import assert from "node:assert/strict";
import {createHash} from "node:crypto";
import {readFile} from "node:fs/promises";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const entrance = new URL(process.env.THIRTEENTH_MACHINE_URL || "http://127.0.0.1:4310/machine");
assert.equal(entrance.hostname, "127.0.0.1");
assert.equal(entrance.pathname, "/machine");

const snapshot = JSON.parse(await readFile(new URL(
  "../../docs/architecture/inspectioning/one-working-machine/composition.json", import.meta.url
), "utf8"));
const witness = JSON.parse(await readFile(new URL(
  "../../docs/architecture/constitutional-invariants/ninth-geometry-witness.json", import.meta.url
), "utf8"));
const things = new Map(snapshot.things.map(thing => [thing.id, thing]));
const sources = new Map(snapshot.ledger.things.map(entry => [entry.thing, entry.source]));
const nativeMonitor = things.get("monitor");
const face = nativeMonitor.paths.flat();
const monitorCorners = [[Math.min, Math.min], [Math.max, Math.min], [Math.max, Math.max], [Math.min, Math.max]]
  .map(([x, y]) => [x(...face.map(point => point[0])), y(...face.map(point => point[1])), nativeMonitor.frame.origin[2]]);
const monitorPlane = [...monitorCorners, monitorCorners[0]];
const {from, toward, midpoint} = witness.optics.seam;
for (const record of [
  {id: "transverse-bar", name: "Transverse bar", paths: [things.get("seam").paths[0]],
    source: "composition.json#/things/id=seam", related: ["ninth", "constitutional-seam", "seat"]},
  {id: "constitutional-seam", name: "Constitutional FOUR SEAM", paths: [[from, toward]],
    source: "ninth-geometry-witness.json#/optics/seam", related: ["transverse-bar", "ninth"]},
  {id: "ninth", name: "NINTH Segmentationing", paths: [monitorPlane],
    source: "composition.json#/things/id=monitor", related: ["transverse-bar", "groundward-file", "lower-crossing", "table"]},
]) things.set(record.id, {...record, anchor: midpoint});
const subjects = ["seat", "gallery-floor", "quadrangling", "table", "transverse-bar", "constitutional-seam", "ninth", "groundward-file"];
const note = await readFile(new URL("../../priv/grounding/garden-notes.txt", import.meta.url));
const modes = [
  {width: 1180, height: 920, touch: false},
  {width: 390, height: 844, touch: true},
  {width: 844, height: 390, touch: true},
];
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM});
const panel = "#machine-material-state";
const scene = "#conjoint-scene";
const reading = "#cob-native-reading";
const hit = id => "#cob-native-hit-" + id;
const grounded = page => page.locator("#machine-fountain").getAttribute("data-fountain-reading").then(JSON.parse);
const custody = page => page.locator(panel).getAttribute("data-state").then(JSON.parse);
const camera = page => page.locator(scene).evaluate(node => ({
  eye: node.dataset.eye,
  yaw: node.dataset.yaw,
  zoom: node.dataset.zoom,
  pose: node.dataset.pose,
  selected: node.dataset.selected,
  material: node.dataset.material,
  revision: node.dataset.revision,
  projection: [...node.querySelectorAll("[data-native-hit]")].map(marker =>
    [marker.dataset.thing, marker.getAttribute("cx"), marker.getAttribute("cy")]),
}));
const exactReading = (page, id, phase) => page.locator(`${reading}[data-thing="${id}"][data-phase="${phase}"]`);

function controls(page, touch) {
  return selector => touch ? page.locator(selector).tap() : page.locator(selector).click();
}

async function verifyBar(page, defect) {
  const forms = await page.locator(scene).evaluate((square, defect) => {
    const bar = square.querySelector("#appliance-transverse-bar");
    const four = square.querySelector("#appliance-seam");
    const parent = bar?.parentNode;
    const next = bar?.nextSibling;
    const appointed = bar?.dataset.world;
    const bounds = square.getBoundingClientRect();
    const inspect = line => {
      if (!line) return null;
      const style = getComputedStyle(line);
      const matrix = line.getScreenCTM();
      const span = line.getTotalLength() * Math.hypot(matrix.a, matrix.b);
      const midpoint = line.getPointAtLength(line.getTotalLength() / 2).matrixTransform(matrix);
      return {
        points: JSON.parse(line.dataset.world),
        span,
        visible: style.stroke !== "none" && style.display !== "none" && Number(style.opacity) > 0
          && midpoint.x >= bounds.left && midpoint.x <= bounds.right
          && midpoint.y >= bounds.top && midpoint.y <= bounds.bottom,
      };
    };
    try {
      if (defect === "absent") bar?.remove();
      if (defect === "substituted" && bar && four) bar.dataset.world = four.dataset.world;
      return [inspect(square.querySelector("#appliance-transverse-bar")), inspect(four)];
    } finally {
      if (defect === "absent" && parent) parent.insertBefore(bar, next);
      if (defect === "substituted" && bar) bar.dataset.world = appointed;
    }
  }, defect);
  assert.ok(forms[0]?.visible && forms[0].span >= 6, "the transverse bar remains visibly available within the actual aperture");
  assert.deepEqual(forms[0].points, things.get("seam").paths[0], "the bar retains its own signed source");
  assert.deepEqual(forms[1]?.points, [witness.optics.seam.from, witness.optics.seam.toward], "the FOUR SEAM retains its independent source");
}

async function qualifyMaterial(page, press) {
  await press("#machine-equivalent-controls");
  await page.locator("#machine-region").selectOption("toward");
  await page.locator("#machine-wedging").selectOption("below");
  await page.locator("#machine-field-name").fill("Chair for the native Return witness");
  await page.locator("#machine-here-here").fill("From the registered Seat");
  await page.locator("#machine-words").fill("  Exact retained TERM  ");
  await press("#machine-prepare");
  await page.locator(`${panel}[data-phase="staging"]`).waitFor({state: "attached"});
  await press("#machine-qualify");
  await page.locator(`${panel}[data-phase="qualified"]`).waitFor({state: "attached"});
  const qualified = await custody(page);
  assert.equal(qualified.standing.text, "  Exact retained TERM  ");
  assert.equal(qualified.standing.actualAcquisitionDelta, 0);
  await press("#machine-equivalent-controls");
  assert.equal(await page.locator("#machine-equivalent-controls").getAttribute("aria-expanded"), "false");
  return qualified;
}

async function appointGroundward(page, press) {
  await press(hit("groundward-file"));
  await exactReading(page, "groundward-file", "pittoning").waitFor();
  await press("#cob-native-reach-source");
  await page.locator('#machine-fountain-pathway[data-appliance-open="true"]').waitFor();
  await page.locator("#fountain-scope").selectOption("personal");
  await press("#fountain-ground");
  await press("#fountain-poof");
  await page.locator("#fountain-poof-standing").waitFor();
  if (await page.locator("#fountain-room").getAttribute("open") === null)
    await press("#fountain-room > summary");
  await press("#fountain-folder-garden");
  await page.locator("#fountain-source").selectOption("garden-notes");
  await page.locator("#fountain-name").fill("Native Gardener’s Notes");
  await page.locator("#fountain-toward").fill("The ordinary navigation witness");
  await page.locator("#fountain-bearing").selectOption("ALONG THROUGH");
  await page.locator("#fountain-what-for").fill("Inspect the registered Groundward source");
  await press("#fountain-appoint");
  await page.locator('#fountain-appointed-from[data-resource="garden-notes"]').waitFor();

  const resource = (await grounded(page)).fountain.resource;
  assert.equal(resource.id, "garden-notes");
  assert.equal(resource.source, "priv/grounding/garden-notes.txt");
  assert.equal(resource.revision, "sha256:" + createHash("sha256").update(note).digest("hex"));
  await press("#cob-native-return");
  await page.locator(reading).waitFor({state: "hidden"});
  return resource;
}

async function recordApproach(page) {
  await page.evaluate(() => {
    window.navigationSample?.observer.disconnect();
    const values = [];
    const viewport = document.getElementById("conjoint-scene").closest(".conjoint-viewport");
    const observer = new MutationObserver(() => {
      const observed = document.getElementById("cob-native-reading");
      const marker = document.getElementById("cob-native-pittoning");
      const bar = viewport.querySelector("#appliance-transverse-bar");
      if (!observed.hidden && marker) values.push({
        thing: observed.dataset.thing,
        phase: observed.dataset.phase,
        progress: Number(observed.dataset.progress),
        projected: [marker.getAttribute("cx"), marker.getAttribute("cy")],
        bar: bar?.dataset.world,
        span: bar?.getAttribute("points"),
      });
    });
    observer.observe(viewport, {subtree: true, childList: true, attributes: true,
      attributeFilter: ["data-progress", "data-phase"]});
    window.navigationSample = {observer, values};
  });
}

async function assertApproached(page, thing, sameLocality = false) {
  await exactReading(page, thing, "pittoning").waitFor({state: "attached"});
  const samples = await page.evaluate(() => {
    window.navigationSample.observer.disconnect();
    return window.navigationSample.values;
  });
  const approach = samples.filter(sample => sample.thing === thing &&
    sample.phase === "approaching" && sample.progress > 0 && sample.progress < 1);
  assert.ok(approach.length >= 2, `${thing} moves through multiple actual intermediate Regarding positions`);
  assert.ok(approach.at(-1).progress > approach[0].progress, `${thing} continuously approaches its PITTONING`);
  if (!sameLocality)
    assert.ok(new Set(approach.map(sample => sample.projected.join(","))).size >= 2,
      `${thing} changes the projected locality during movement`);
  assert.ok(approach.every(sample => sample.bar === JSON.stringify(things.get("seam").paths[0]) && sample.span?.length),
    "the signed transverse bar continues to be painted throughout approach");
  const string = JSON.parse(await page.locator("#cob-native-extent").getAttribute("data-world"));
  assert.ok(Number.isFinite(string.length) && (sameLocality || string.length > 0),
    "the actual optical String has a measured extent");
  assert.equal(string.length, Math.hypot(...string.from.map((value, axis) => string.toward[axis] - value)));
}

async function regardFromNewBearing(context, page, touch) {
  const target = page.locator(scene);
  await target.scrollIntoViewIfNeeded();
  const before = await camera(page);
  const square = await target.boundingBox();
  const x = square.x + square.width * .4;
  const y = square.y + Math.min(square.height * .2, 64);
  if (touch) {
    const input = await context.newCDPSession(page);
    try {
      await input.send("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [{x, y}]});
      await input.send("Input.dispatchTouchEvent", {type: "touchMove", touchPoints: [{x: x + 14, y: y + 7}]});
      await input.send("Input.dispatchTouchEvent", {type: "touchMove", touchPoints: [{x: x + 27, y: y + 16}]});
      await input.send("Input.dispatchTouchEvent", {type: "touchEnd", touchPoints: []});
    } finally {
      await input.detach();
    }
  } else {
    await page.mouse.move(x, y);
    await page.mouse.down();
    await page.mouse.move(x + 27, y + 16, {steps: 4});
    await page.mouse.up();
  }
  assert.notDeepEqual((await camera(page)).projection, before.projection, "the receiving Human can Regard from a different bearing");
  assert.equal(await page.locator(reading).isVisible(), false);
}

async function identify(page, thing, touch, resource) {
  const target = page.locator(hit(thing.id));
  await target.waitFor();
  assert.equal(await target.getAttribute("data-thing"), thing.id);
  assert.deepEqual(JSON.parse(await target.getAttribute("data-world")), thing.anchor);
  if (resource) assert.equal(await target.getAttribute("data-resource"), resource.id);

  if (!touch) {
    await target.hover();
    const hover = page.locator(`#cob-native-hover[data-thing="${thing.id}"]`);
    await hover.waitFor();
    assert.ok((await hover.textContent()).includes(resource?.label || thing.name),
      `hover identifies the actual ${thing.id}`);
    assert.deepEqual(JSON.parse(await hover.getAttribute("data-world")), thing.anchor);
    assert.equal(await page.locator(reading).isVisible(), false, "hover is identification before election");
  }
}

async function checkInscriptioning(page, thing, resource, defect) {
  const layout = await page.locator(scene).evaluate((node, defect) => {
    const surface = node.querySelector("#cob-native-surface-lettering");
    const title = surface?.querySelector("#cob-native-title");
    const parent = surface?.parentNode;
    const next = surface?.nextSibling;
    const text = title?.innerHTML;
    try {
      if (defect === "detached" && surface) document.body.append(surface);
      if (defect === "substituted" && title) title.textContent = "NATIVE WORLD EIGHT";
      const native = node.querySelector("#cob-native-surface-lettering");
      const headline = native?.querySelector("#cob-native-title");
      const subordinate = native?.querySelector("#cob-native-standing");
      if (!headline || !subordinate) return null;
      const font = inscription => Number.parseFloat(getComputedStyle(inscription).fontSize);
      const square = node.getBoundingClientRect();
      const marker = node.querySelector("#cob-native-pittoning").getBoundingClientRect();
      const bounds = headline.getBoundingClientRect();
      const details = subordinate.getBoundingClientRect();
      const projection = headline.getScreenCTM();
      const scale = Math.hypot(projection.a, projection.b);
      const visibleInside = bounds => bounds.width > 0 && bounds.height > 0 && bounds.left >= square.left - 2 &&
        bounds.right <= square.right + 2 && bounds.top >= square.top - 2 && bounds.bottom <= square.bottom + 2;
      return {
        namespace: headline.namespaceURI,
        title: [...headline.querySelectorAll("tspan")].map(fragment => fragment.textContent).join(" ") || headline.textContent,
        subordinate: subordinate.textContent,
        thing: native.dataset.thing,
        resource: native.dataset.resource,
        local: JSON.parse(native.dataset.world),
        baseline: JSON.parse(native.dataset.baseline),
        origin: JSON.parse(native.dataset.origin),
        source: native.dataset.inscriptionSource,
        tether: JSON.parse(native.querySelector("#cob-native-lettering-purchase").dataset.world),
        painted: visibleInside(bounds) && visibleInside(details),
        margins: [bounds, details].map(part => [part.left - square.left, square.right - part.right,
          part.top - square.top, square.bottom - part.bottom].map(Math.round)),
        sizes: [font(headline) * scale, font(subordinate) * scale],
        distance: Math.hypot((marker.left + marker.right - bounds.left - bounds.right) / 2,
          (marker.top + marker.bottom - bounds.top - bounds.bottom) / 2) / square.width,
      };
    } finally {
      if (defect === "detached" && parent) parent.insertBefore(surface, next);
      if (defect === "substituted" && title) title.innerHTML = text;
    }
  }, defect);
  assert.equal(layout?.namespace, "http://www.w3.org/2000/svg",
    `${thing.id}'s ordinary inscription is painted through the native aperture`);
  assert.equal(layout.thing, thing.id);
  assert.deepEqual(layout.origin.pittoning, thing.anchor, "originating Placementing retains the registered PITTONING");
  if (resource) {
    assert.equal(layout.resource, resource.id);
    assert.equal(layout.origin.thing, thing.id);
    assert.equal(layout.origin.source, thing.source);
    assert.deepEqual(layout.origin.material, {id: resource.id, source: resource.source, revision: resource.revision},
      "the actual Groundward material retains its source and exact revision at its independently registered native locality");
  }
  assert.deepEqual(layout.local, layout.origin.anchor, "the lettering is attached to the appointed signed surface or line");
  assert.deepEqual(layout.tether, layout.local, "the rendered connection retains the exact appointed signed lettering anchor");
  assert.deepEqual(layout.baseline, layout.origin.path, "the appointed lettering line remains in the received reading");
  assert.equal(layout.source, resource?.source || thing.source);
  assertOriginatingSurface(thing, layout.origin);
  assert.ok(layout.title.replace(/\s+/g, " ").includes(resource?.label || thing.name), "the selected Thing supplies the ordinary headline");
  assert.ok(layout.subordinate.trim().length > 12, "ordinary reading retains substantive subordinate Inscriptioning");
  assert.ok(layout.sizes[0] >= 18 && layout.sizes[1] >= 11 && layout.sizes[0] >= layout.sizes[1] * 1.2,
    "the registered headline and subordinate lettering remain legible at the actual receiving scale");
  assert.ok(layout.painted && layout.distance < .38,
    `all lettering stands within the aperture near ${thing.id}'s projected PITTONING (${JSON.stringify({margins: layout.margins, distance: layout.distance})})`);
  assert.deepEqual(JSON.parse(await page.locator("#cob-native-pittoning").getAttribute("data-world")),
    thing.anchor, `${thing.id} retains the exact registered World locality`);
}

function assertOriginatingSurface(thing, origin) {
  if (thing.id === "seat") {
    const back = thing.paths.slice(6).flat();
    const plane = Math.max(...back.map(point => point[2]));
    assert.ok(origin.surface.slice(0, -1).every(point => back.some(sample => JSON.stringify(sample) === JSON.stringify(point))));
    assert.ok(origin.path.concat(origin.detailPath).every(point => point[2] === plane),
      "both Seat texts stand along the appointed native front of the Seat-back");
  } else if (thing.id === "gallery-floor") {
    assert.deepEqual(origin.surface, thing.paths[0], "Floor lettering retains the exact Floor plane");
  } else if (thing.id === "table") {
    assert.deepEqual(origin.surface, witness.platform.path, "Table lettering retains its appointed adjoining native surface");
  } else if (thing.id === "transverse-bar" || thing.id === "constitutional-seam") {
    assert.deepEqual(origin.path, thing.paths[0], "transverse lettering stands along its own appointed signed line");
  } else if (thing.id === "ninth") {
    assert.deepEqual(origin.surface, monitorPlane, "NINTH lettering retains the actual Monitor plane");
  } else if (thing.id === "groundward-file") {
    assert.deepEqual(origin.path, [thing.anchor], "the actual Groundward material retains its precise native address");
  } else {
    assert.ok(origin.surface?.every(point => point.length === 3) || origin.path?.every(point => point.length === 3),
      "the registered inscription retains signed source geometry");
  }
}

function exactRelations(thing) {
  const related = new Set(thing.related);
  for (const row of Object.values(snapshot.architectureRelations)) {
    if (row.from === thing.id) related.add(row.to);
    if (row.to === thing.id) related.add(row.from);
  }
  if (thing.id === "gallery-floor") related.add("groundward-file");
  if (thing.id === "groundward-file") related.add("gallery-floor");
  return related;
}

async function followRelation(page, press, thing, resource, retained) {
  await press("#cob-native-source > summary");
  const disclosed = page.locator("#cob-native-source-reading");
  await disclosed.waitFor();
  assert.equal(await disclosed.getAttribute("data-source"), resource?.source || thing.source);
  assert.equal(await disclosed.getAttribute("data-revision"), resource?.revision || sources.get(thing.id)?.revision || snapshot.inherited);
  assert.deepEqual(JSON.parse(await disclosed.getAttribute("data-world")), thing.anchor);
  await press("#cob-native-source > summary");

  await press("#cob-native-relations > summary");
  const related = page.locator(`${reading} button[data-related-thing]`).first();
  await related.waitFor();
  const next = await related.getAttribute("data-related-thing");
  assert.ok(exactRelations(thing).has(next), "continued Navigationing follows a registered Relationing");
  await recordApproach(page);
  await press(`${reading} button[data-related-thing="${next}"]`);
  await assertApproached(page, next, JSON.stringify(thing.anchor) === JSON.stringify(things.get(next)?.anchor));
  assert.deepEqual(await custody(page), retained);

  await press("#cob-native-return");
  await exactReading(page, thing.id, "pittoning").waitFor({state: "attached"});
  assert.deepEqual(JSON.parse(await page.locator("#cob-native-pittoning").getAttribute("data-world")), thing.anchor);
  assert.deepEqual(await custody(page), retained);
}

async function throughNinth(page, press, thing, retained) {
  const previous = await camera(page);
  await recordApproach(page);
  await press("#cob-native-ninth");
  await assertApproached(page, thing.id);
  const copy = page.locator(`${scene} #cob-native-ninth-copy[data-thing="${thing.id}"]`);
  await copy.waitFor();
  assert.equal(await copy.getAttribute("data-source"), thing.source);
  assert.deepEqual(JSON.parse(await copy.getAttribute("data-source-world")), thing.anchor);
  const monitor = JSON.parse(await copy.getAttribute("data-monitor"));
  assert.deepEqual(monitor, monitorPlane);
  assert.ok(await copy.locator("polyline[points], circle[cx]").count(), "the NINTH affords an actual optical readback of the selected Thing");
  assert.deepEqual(await custody(page), retained);
  await press("#cob-native-return");
  await copy.waitFor({state: "detached"});
  await exactReading(page, thing.id, "pittoning").waitFor();
  assert.deepEqual(await camera(page), previous, "Return from NINTH recovers the selected Thing's exact Regarding");
  assert.deepEqual(await custody(page), retained);
}

async function use({width, height, touch}) {
  const context = await browser.newContext({
    viewport: {width, height}, hasTouch: touch, isMobile: touch, reducedMotion: "no-preference"
  });
  try {
    const page = await context.newPage();
    page.setDefaultTimeout(10_000);
    await page.route("**/phoenix/live_reload/**", route => route.abort());
    const errors = [];
    page.on("pageerror", error => errors.push(error.message));
    const press = controls(page, touch);
    await page.goto(entrance.href);
    await page.locator(`.phx-connected ${panel}`).waitFor({state: "attached"});
    if (process.env.THIRTEENTH_EXPECT_BUILD)
      assert.equal(await page.locator("#human-machine").getAttribute("data-build"), process.env.THIRTEENTH_EXPECT_BUILD);
    const originalSource = await page.locator("#machine-viewer").getAttribute("data-snapshot");
    await verifyBar(page);
    const retained = await qualifyMaterial(page, press);
    await verifyBar(page);
    const groundward = await appointGroundward(page, press);
    assert.deepEqual(await custody(page), retained, "Groundward appointment and inspection keep the native TERM untouched");
    await regardFromNewBearing(context, page, touch);
    await verifyBar(page);

    for (const id of subjects) {
      const thing = things.get(id);
      const resource = id === "groundward-file" ? groundward : null;
      const before = await camera(page);
      await identify(page, thing, touch, resource);
      await recordApproach(page);
      await press(hit(id));
      await assertApproached(page, id);
      assert.notDeepEqual(await camera(page), before, "electing a Thing changes the actual Regarding position");
      await checkInscriptioning(page, thing, resource);
      await verifyBar(page);
      if (id === "seat") {
        if (!touch) {
          await assert.rejects(checkInscriptioning(page, thing, resource, "detached"), /native aperture/);
          await assert.rejects(checkInscriptioning(page, thing, resource, "substituted"), /selected Thing/);
          await assert.rejects(verifyBar(page, "absent"), /transverse bar remains visibly available/);
          await assert.rejects(verifyBar(page, "substituted"), /bar retains its own signed source/);
        }
        await throughNinth(page, press, thing, retained);
      }
      if (id === "ninth") {
        await press("#cob-native-reach-source");
        await page.locator('#machine-fountain-pathway[data-appliance-open="true"] #fountain-room[open]').waitFor();
        await page.locator('#fountain-appointed-from[data-resource="garden-notes"]').waitFor();
      }
      if (id === "table") {
        await press("#cob-native-reach-gallery");
        await page.locator('#machine-gallery-pathway[data-appliance-open="true"] #machine-gallery').waitFor();
      }
      assert.deepEqual(await custody(page), retained);
      await followRelation(page, press, thing, resource, retained);
      await press("#cob-native-return");
      await page.locator(reading).waitFor({state: "hidden"});
      assert.deepEqual(await camera(page), before, "exact Return recovers the native aperture position");
      await verifyBar(page);
      assert.deepEqual(await custody(page), retained);
      assert.equal(await page.locator("#machine-viewer").getAttribute("data-snapshot"), originalSource);
      assert.equal(new URL(page.url()).pathname, entrance.pathname, "continuing Navigationing stays in the ordinary private appliance");
    }
    assert.deepEqual(errors, []);
    console.log(`Thirteenth native Navigationing ${width}×${height} · Seat, Floor, FOUR, Table, transverse bar, NINTH Monitor and Groundward source · continuous approach, geometrically situated lettering, signed bar, Relationings and exact Return passed.`);
  } finally {
    await context.close();
  }
}

try {
  for (const mode of modes) await use(mode);
} finally {
  await browser.close();
}
