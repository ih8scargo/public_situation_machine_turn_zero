import assert from "node:assert/strict";
import {createHash} from "node:crypto";

const url = process.env.PSM_BROWSER_MACHINE_URL;
const build = process.env.EIGHTEENTH_EXPECT_BUILD;
assert.ok(url && build, "Set the private candidate URL and its exact checkpoint.");
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const browser = await chromium.launch({
  executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox", "--enable-unsafe-swiftshader"]
});

const id = (page, name) => page.locator("#" + name);
const click = (page, name) => id(page, name).click();
const ready = page => page.locator(".phx-connected #civic-instrument").waitFor();
const data = async (page, tag, attr) => JSON.parse(await id(page, tag).getAttribute("data-" + attr));
const length = ([a, b]) => Math.hypot(...b.map((coordinate, i) => coordinate - a[i]));

const subtract = (a,b) => a.map((coordinate, i) => coordinate - b[i]);
const near = (a,b) => assert.ok(Math.abs(a - b) < 1e-10, `${a} differs from ${b}`);
const nearPoint = (a,b) => a.forEach((coordinate,i) => near(coordinate,b[i]));
const reciprocalPoint = ([x,y,z]) => [6 + (x-3), 4.02 + (z+1), -2 - (y-2.4)];

function gearing(reading) {
  assert.deepEqual(reading.xt.map(point => point.station), [0,1,4,5]);
  assert.deepEqual(reading.shifts.map(shift => shift.ytStations), [[1],[2,3,4],[5]]);
  assert.deepEqual(reading.yt.map(point => point.sourceExtent), [.5,1,1.5,2,2.5]);
  for (const point of reading.yt) {
    assert.match(point.source, new RegExp(`^/seam/halfSections/${point.index-1}/path/[0-9]+$`));
  }
  for (const index of [1,4,5]) {
    nearPoint(reading.xt.find(point => point.station === index).point, reading.yt[index-1].point);
  }
}

function checkRays(body) {
  assert.equal(body.reReferencedPlane.uprightDegrees, 90);
  assert.ok(body.residual < 1e-10);
  assert.equal(body.quadrangularHeight.sharedEdge.length, 2);
  assert.deepEqual(body.quadrangularHeight.resolution, body.cross);
  for (const [ray, distance] of [[body.eye, body.rayParameters[0]], [body.sacralRay, body.rayParameters[1]]]) {
    assert.ok(distance > 0);
    nearPoint(ray.origin.map((value,i) => value + distance * ray.direction[i]), body.cross);
    assert.notDeepEqual(ray.direction, body.light.direction);
  }
  assert.deepEqual(body.fourTowardFive, [body.cross, body.eye.origin]);
}

function collarRegistration(collar) {
  assert.equal(collar.cupToCollar.purchases.length, 4);
  assert.equal(collar.cupToCollar.transported.length, 4);
  assert.equal(collar.cupToCollar.collarSource, "/piece/fittings/collar/0");
  near(collar.cupToCollar.inverseResidual, 0);
  near(collar.valve.roundTripResidual, 0);
  near(collar.valve.approachIncidence, 0);
  near(collar.pinning.directionResidual, 0);
  for (const line of [collar.xtToXt, collar.xtTowardYt, collar.ytTowardYt, collar.ytToXt]) {
    near(length(line), 6);
  }
  nearPoint(collar.xtToXt[0], collar.xtTowardYt[0]);
  nearPoint(collar.pinning.terminal, collar.ytTowardYt[0]);
  assert.deepEqual(collar.ytToXt, collar.xtTowardYt.toReversed());
  assert.deepEqual(collar.crossing.twoTowardThree, collar.crossing.threeTowardTwo.toReversed());
  collar.cupToCollar.purchases.forEach((point, index) =>
    nearPoint(point, collar.cupToCollar.recovered[index]));
}

function reciprocalCollar(a,b) {
  for (const line of ["xtToXt","xtTowardYt","ytTowardYt","ytToXt"]) {
    a[line].forEach((point, i) => nearPoint(reciprocalPoint(point), b[line][i]));
  }
  a.cupToCollar.transported.forEach((point, i) => nearPoint(reciprocalPoint(point), b.cupToCollar.transported[i]));
  a.valve.section.forEach((point, i) => nearPoint(reciprocalPoint(point), b.valve.section[i]));
}

async function barStation(page, station) {
  await id(page,"transverse-regarding-station").fill(String(station));
  await page.waitForFunction(value =>
    JSON.parse(document.getElementById("transverse-regarding").dataset.registration).position === value,
    station);
  return data(page,"transverse-regarding","registration");
}

async function stageBar(page, station, pointer = false) {
  await barStation(page, station);
  if (pointer) {
    const handle = id(page,"seventh-bar-draw");
    await handle.scrollIntoViewIfNeeded();
    const box = await handle.boundingBox();
    const x = box.x + box.width / 2;
    const y = box.y + box.height / 2;
    await page.mouse.move(x,y);
    await page.mouse.down();
    await page.mouse.move(x,y+36,{steps:4});
    await page.mouse.up();
  } else {
    await click(page,"seventh-stage");
  }
  await page.waitForFunction(value =>
    JSON.parse(document.getElementById("seventh-standing").dataset.stage)?.station === value, station);
  return {
    stage: await data(page,"seventh-standing","stage"),
    reading: await data(page,"seventh-standing","reading")
  };
}

async function cardAttempt(page, params, objection) {
  await page.evaluate(data => {
    const button = document.createElement("button");
    button.setAttribute("phx-click","card-motor");
    for (const [field, value] of Object.entries(data)) button.setAttribute(`phx-value-${field}`,value);
    document.getElementById("shellhouse-seam-control").append(button);
    button.click();
    button.remove();
  },params);
  await page.waitForFunction(message => document.getElementById("seventh-objection")?.textContent.includes(message),objection);
}

async function transverseCourse(page) {
  const center = await barStation(page,0);
  const left = await barStation(page,-2);
  const right = await barStation(page,2);
  assert.deepEqual(await barStation(page,-2),left);
  assert.deepEqual(await barStation(page,2),right);
  assert.deepEqual(await barStation(page,0),center);
  assert.deepEqual(right.lockings,{ACROSS:"free",OUT:"held",UP:"held"});
  assert.deepEqual(left.seam,center.seam);
  assert.deepEqual(right.bar,center.bar);
  assert.deepEqual(right.grip.slice(1),left.grip.slice(1));
  assert.ok(right.grip[0] > center.grip[0] && center.grip[0] > left.grip[0]);
  assert.ok(left.width < center.width && right.width < center.width);
  near(left.foldDegrees,-right.foldDegrees);
  near(left.signedNormal,-right.signedNormal);
  assert.deepEqual(left.order,right.order.toReversed());
  assert.deepEqual(right.weightedSeven,left.weightedSeven);
  assert.equal(center.squares.length,4);
  assert.equal(center.stations.length,6);
  assert.equal(center.seamContacts.distinctContacts,1);
  near(center.seamContacts.closestSubsequentQuarterSegment.residual,.0879427313805128);
  assert.deepEqual(right.seamContacts,center.seamContacts);
  assert.deepEqual(center.seamContacts.contacts.map(reading => reading.address),
    ["/seam/halfSections/0/path/0→1","/bellows/0/comparator"]);
  near(center.valve.nativeNeedle.signedIncidence,1);
  assert.equal(center.valve.nativeNeedle.forwardInsideSection,false);
  assert.equal(right.valve.prospective.forwardInsideSection,false);
  return {center,left,right};
}

async function surfacedAddress(page, address) {
  await page.locator(`#instrumented-surface-reading[data-address="${address}"]`).waitFor();
  return data(page,"instrumented-surface-reading","reading");
}

async function surfaceCourse(page) {
  await id(page,"instrumented-surfacings").locator(":scope > summary").click();
  const canvas = page.locator("#perch-surface-three canvas[data-registered-points]");
  await canvas.waitFor();
  const scene = await data(page,"perch-surface-three","surface");
  const rail = scene.paths.find(path => path.office === "rail-line");
  assert.ok(rail.points.length > 30);
  for (const office of ["bar","receiving","computatorium","ninth-perch"]) {
    assert.ok(scene.paths.some(path => path.office === office));
  }
  assert.equal(await id(page,"instrumented-surface-reading").getAttribute("data-rail-source"),
    "operating-witness.json#/assembly/coil");
  await click(page,"surface-address-ninth-five");
  const perch = await surfacedAddress(page,"ninth-five");
  assert.equal(perch.origin_address,"FurnishingSurface.geometry/1 · aperture");
  const projected = JSON.parse(await canvas.getAttribute("data-registered-points"))
    .find(point => point.id === "computatorium-corner");
  await canvas.click({position:{x:projected.x,y:projected.y}});
  const corner = await surfacedAddress(page,"computatorium-corner");
  assert.equal(corner.address,"card-sources.json#/computatorium/paths/0/2");
  nearPoint(corner.origin,[.5,0,-6.5]);
  nearPoint(corner.point,[.5,8,1.5]);
  near(corner.up.extent,8);
  near(corner.out.extent,8*Math.SQRT2);
  await click(page,"surface-address-ninth-five");
  assert.deepEqual(await surfacedAddress(page,"ninth-five"),perch);
  await click(page,"surface-address-computatorium-corner");
  assert.deepEqual(await surfacedAddress(page,"computatorium-corner"),corner);
  await click(page,"surface-address-harbor-mouthing");
  const harbor = await surfacedAddress(page,"harbor-mouthing");
  assert.equal(harbor.address,"machine-atlas/third/measurements.json#/reinspection/localities/15/point");
  nearPoint(harbor.origin,[3,1.50,-2.48]);
  nearPoint(harbor.point,[3.42,1.55,-2.18]);
  near(harbor.up.extent,.05);
  near(harbor.out.extent,.35/Math.SQRT2);
  await id(page,"instrumented-surfacings").locator(":scope > summary").click();
}

async function alignedTurn(page, turn) {
  await page.locator(`#ordinary-waist-reading[data-turn="${turn}"] #ordinary-return-registration`).waitFor();
  const reading = await data(page, "ordinary-return-registration", "alignment");
  assert.ok(Math.abs(length(reading.xtToXt) - 6) < 1e-10);
  assert.ok(Math.abs(length(reading.xtTowardYt) - 6) < 1e-10);
  assert.ok(Math.abs(length(reading.hereFour.slice(0,2)) - 4) < 1e-10);
  assert.ok(Math.abs(length(reading.framingSix.slice(0,2)) - 6) < 1e-10);
  if (reading.collar) {
    assert.equal(reading.airplane.turn,turn);
    assert.deepEqual(reading.airplane.from,reading.pin);
    assert.deepEqual(reading.airplane.overAcross,reading.xtTowardYt);
    assert.deepEqual(reading.airplane.cages,Array.from({length:25}, (_,i) => `inscription-letter-${i+1}`));
    near(reading.material.standingExtent.levelResidual,0);
  }
  return reading;
}

async function furnishNext(page, text, step = "ordinary-re-step") {
  const digest = createHash("sha256").update(text).digest("hex");
  await id(page, "ordinary-string").fill(text);
  await page.locator(`#ordinary-waist-reading[data-draft-digest="${digest}"]`).waitFor();
  await click(page, "sheet-globe-panel-3");
  await click(page, "ordinary-puff");
  await click(page, step);
  return digest;
}

async function workingStanding(page) {
  const locality = await id(page, "responsive-stage").evaluate(({dataset}) =>
    [dataset.locality, dataset.yaw, dataset.distance, dataset.tableTilt]);
  const table = await id(page, "ordinary-waist-reading").getAttribute("data-table");
  return {locality, table};
}

async function roundaboutFromGlass(page) {
  const aperture = id(page, "civic-glass");
  await aperture.scrollIntoViewIfNeeded();
  const glass = await aperture.boundingBox();
  const x = glass.x + glass.width * .12;
  const y = glass.y + glass.height * .7;
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x + 45, y, {steps:5});
  await page.mouse.up();
  await page.locator('#responsive-stage:not([data-yaw="0"])').waitFor();
}

try {
  for (const [width, height] of [[1180,920], [390,844], [844,390]]) {
    const mobile = width !== 1180;
    const context = await browser.newContext({viewport:{width,height}, isMobile:mobile, hasTouch:mobile});
    try {
      const page = await context.newPage();
      const errors = [];
      page.on("pageerror", error => errors.push(error.message));
      const text = `  Ordinary ${width} × ${height} · Å\nExact authored String.  `;
      const digest = createHash("sha256").update(text).digest("hex");
      assert.equal((await page.goto(url)).status(), 200);
      await ready(page);
      assert.equal(await id(page, "civic-instrument").getAttribute("data-build"), build);
      assert.equal(await id(page, "civic-instrument").getAttribute("data-holding"), null);
      assert.equal(await id(page, "civic-instrument").getAttribute("data-readying"), "READYINGMENTING");
      assert.equal(await id(page, "civic-instrument").getAttribute("data-material-turn"), "0");
      assert.equal(await id(page, "ordinary-string").count(), 0);
      assert.equal(await id(page, "civic-instrument").getAttribute("data-human-standing"), "BEFORE ENTRANCE");
      const opening = id(page,"shellhouse-opening-standing");
      assert.equal(await opening.getAttribute("data-preparation"), "DE-FERING DE-FENCINGING");
      assert.equal(await opening.getAttribute("data-first-turn"), "constitutional preparation");
      assert.equal(await opening.getAttribute("data-receiving"), "half-step");
      assert.equal(await opening.getAttribute("data-determination"), "whole TURN");
      assert.equal(await id(page,"groundward-human-pivot-toward").count(), 0);
      const squares = await page.locator("#constitutional-middle [data-constitutional-control]").evaluateAll(elements =>
        elements.map(el => ({top:el.getBoundingClientRect().top, left:el.getBoundingClientRect().left})));
      assert.equal(squares.length, 4);
      assert.ok(new Set(squares.map(square => square.top)).size > 1);
      assert.equal(await page.locator(".shellhouse-motor-squares").count(), 0);

      if (!mobile) {
        const tab = id(page, "shellhouse-here-tab");
        const ground = await tab.getAttribute("data-ground");
        const bar = await tab.getAttribute("data-bar");
        await tab.press("Enter");
        await page.locator('#shellhouse-here-tab[aria-expanded="true"]').waitFor();
        assert.equal(await tab.getAttribute("data-ground"), ground);
        assert.equal(await tab.getAttribute("data-bar"), bar);
      }
      const glass = id(page, "civic-glass");
      await glass.press("Enter");
      await page.locator("#civic-instrument[data-cob-ready=true][data-human-standing='BEFORE ENTRANCE'][data-material-turn='0']").waitFor();
      assert.equal(await id(page,"civic-instrument").getAttribute("data-holding"), null);
      await glass.press("Enter");
      await page.locator("#civic-instrument[data-human-standing='FROM WITHIN'][data-material-turn='0'] #responsive-stage").waitFor();
      assert.equal(await id(page,"groundward-human-pivot-toward").count(), 0);
      if (!mobile) await roundaboutFromGlass(page);
      const seven = page.locator('#responsive-stage [data-responsive-door="ROOMING/07"]');
      await seven.press("Space");
      await id(page, "centered-door-regarding").waitFor();
      const firstRegarding = await data(page, "centered-door-regarding", "registration");
      await id(page, "responsive-handle").press("ArrowRight");
      await page.waitForFunction(yaw => JSON.parse(document.getElementById("centered-door-regarding").dataset.registration).yaw !== yaw, firstRegarding.yaw);
      const turnedRegarding = await data(page, "centered-door-regarding", "registration");
      assert.equal(turnedRegarding.door, "ROOMING/07");
      gearing(turnedRegarding.gearing);
      assert.deepEqual(turnedRegarding.gearing, firstRegarding.gearing);
      assert.equal(turnedRegarding.wedgings.length, 3);
      assert.deepEqual(turnedRegarding.field, firstRegarding.field);
      assert.notDeepEqual(turnedRegarding.fieldImage, firstRegarding.fieldImage);
      assert.notDeepEqual(turnedRegarding.squares, firstRegarding.squares);
      assert.ok(Math.hypot(turnedRegarding.centered[0] - 300, turnedRegarding.centered[1] - 303) < 1e-10);
      assert.equal(await id(page, "civic-instrument").getAttribute("data-material-turn"), "0");
      const door = page.locator('#responsive-stage [data-responsive-door="ROOMING/01"]');
      if (mobile) await door.tap();
      else await door.click();
      await id(page, "ordinary-string").fill(text);
      const prospective = page.locator(`#ordinary-projection[data-standing="prospective"][data-digest="${digest}"]`);
      await prospective.waitFor();
      const table = await workingStanding(page);
      assert.equal(table.locality[0], "ROOMING/01");
      assert.equal(await data(page,"ordinary-collar-registration","acquired"),null);
      const firstProspective = await data(page,"ordinary-collar-registration","prospective");
      collarRegistration(firstProspective);
      const tableRegistration = JSON.parse(table.table);
      assert.deepEqual(JSON.parse(await id(page,"diorama-table").getAttribute("data-placement")), tableRegistration.table);
      assert.deepEqual(JSON.parse(await id(page,"diorama-table").getAttribute("data-world")), tableRegistration.tablePath);
      assert.equal(await page.locator("#civic-aperture form, #civic-aperture input, #civic-aperture textarea").count(), 0);
      assert.equal(await id(page, "ordinary-waist-reading").getAttribute("data-draft-digest"), digest);

      for (const square of [0,1,2,3]) {
        await click(page, "sheet-globe-panel-" + square);
        await page.locator(`#sheet-globe-panel-${square}[aria-pressed="true"]`).waitFor();
        assert.equal(await id(page, "diorama-stage-apron").getAttribute("data-posture"), "UN-CLASPING");
        assert.equal(await id(page, "ordinary-waist-reading").getAttribute("data-turn"), "0");
      }
      assert.equal(await id(page, "ordinary-re-step").count(), 0);
      await click(page, "ordinary-understage");
      const understage = page.locator(`#ordinary-understage-reading[data-draft-digest="${digest}"][data-turn="0"]`);
      await understage.waitFor();
      assert.equal(await understage.getAttribute("data-table"), table.table);
      const proposedPlane = JSON.parse(await understage.getAttribute("data-plane"));
      assert.ok(proposedPlane.corners.length === 4);
      assert.ok(JSON.parse(await understage.getAttribute("data-pinning")).length > 0);
      assert.ok(await understage.locator("svg polyline").count() > 1);
      const retained = await id(page, "shellhouse-consoling-stand").getAttribute("data-retained-cob");
      assert.ok(retained && JSON.parse(retained).length === 3);
      await click(page, "ordinary-understage-return");
      await understage.waitFor({state:"hidden"});
      assert.deepEqual(await workingStanding(page), table);
      assert.equal(await id(page, "ordinary-string").inputValue(), text);

      await click(page, "ordinary-seat");
      await page.locator("#civic-instrument[data-human-standing='RESTFULLYINGINGLYMENT'][data-material-turn='0']").waitFor();
      const originalPlane = await data(page, "ninth-aperture-standing", "registration");
      const transverse = await transverseCourse(page);
      const framing = await data(page,"closing-framing","witness");
      assert.deepEqual(framing.acquiredCeiling,framing.approachingFloor);
      assert.deepEqual(framing.source.footings.map(footing => footing.station),[12,24]);
      assert.equal(framing.source.next,framing.source.toward);
      assert.equal(framing.source.actualAcquired,false);
      near(framing.residual,0);
      near(length([framing.floor,framing.acquiredCeiling]),6);
      await surfaceCourse(page);
      checkRays(originalPlane.embodied);
      nearPoint(originalPlane.embodied.cross,[3,1.63,-2.2882692307692307]);
      nearPoint(originalPlane.embodied.camera,[6,6,-2]);
      await id(page, "groundward-aperture-plane").selectOption("nearPlane");
      await page.waitForFunction(() => JSON.parse(document.getElementById("ninth-aperture-standing").dataset.registration).datum === "nearPlane");
      const nearPlane = await data(page,"ninth-aperture-standing","registration");
      assert.notEqual(nearPlane.seatedDistance, originalPlane.seatedDistance);
      assert.equal(nearPlane.apertureBearing, originalPlane.apertureBearing);
      assert.deepEqual(nearPlane.seat, originalPlane.seat);
      assert.deepEqual(nearPlane.embodied.cross, originalPlane.embodied.cross);
      assert.notDeepEqual(nearPlane.embodied.reReferencedPlane, originalPlane.embodied.reReferencedPlane);
      await click(page, "ordinary-puff");
      await click(page, "ordinary-re-step");
      const signed = page.locator(`#ordinary-registered[data-turn="1"][data-digest="${digest}"]`);
      await signed.waitFor();
      assert.equal(await id(page, "diorama-stage-apron").getAttribute("data-posture"), "COMMON ONWARD");
      assert.deepEqual(JSON.parse(await signed.getAttribute("data-plane")), proposedPlane);
      assert.equal(await signed.getAttribute("data-table"), table.table);
      assert.equal(await id(page, "ordinary-string").inputValue(), "");
      assert.deepEqual(await workingStanding(page), table);
      await page.locator('#ordinary-projection[data-standing="registered-pretend"][data-turn="1"]').waitFor();
      assert.equal(await id(page, "ordinary-re-step").count(), 0);

      await id(page,"responsive-handle").press("Home");
      await page.locator('#responsive-stage[data-locality="gallery"]').waitFor();
      await page.locator('#responsive-stage [data-responsive-door="ROOMING/01"]').press("Enter");
      await signed.waitFor();
      await page.reload();
      await ready(page);
      await signed.waitFor();
      assert.deepEqual(await workingStanding(page), table);
      await click(page, "diorama-cabinet");
      const file = page.locator('#diorama-cabinet-register details[data-status="verified"][data-turn="1"]');
      await file.waitFor();
      const cabinetReference = await file.getAttribute("data-reference");
      const cabinetDigest = await file.getAttribute("data-digest");
      assert.ok(cabinetReference);
      assert.match(cabinetDigest, /^[0-9a-f]{64}$/);
      assert.equal(await file.locator("pre").textContent(), text);
      const cabinetMaterial = (await file.locator("summary").textContent()).split(" · ")[0];
      assert.equal(await id(page, "diorama-preserve-string").count(), 0);
      await click(page, "diorama-reading-close");
      const first = await alignedTurn(page, 1);
      assert.equal(first.operation,"new-aperture");
      assert.equal(first.material.digest,digest);
      assert.equal(first.material.id,cabinetMaterial);
      await id(page,"observationing-harbor").locator("summary").click();
      const unappointed = await data(page,"observationing-harbor","registration");
      assert.equal(unappointed.appointment,null);
      nearPoint(unappointed.inlet,[3.42,1.55,-2.18]);
      await click(page,"harbor-appoint-material");
      await id(page,"mouthing-appointment").waitFor();
      const appointedMouthing = await data(page,"observationing-harbor","registration");
      await id(page,"tail_degrees").fill("30");
      await click(page,"harbor-tail-appoint");
      await page.waitForFunction(() =>
        JSON.parse(document.getElementById("observationing-harbor").dataset.registration).tailPinning?.degrees === 30);
      const plusTail = await data(page,"observationing-harbor","registration");
      await id(page,"tail_degrees").fill("-30");
      await click(page,"harbor-tail-appoint");
      await page.waitForFunction(() =>
        JSON.parse(document.getElementById("observationing-harbor").dataset.registration).tailPinning?.degrees === -30);
      const mouthing = await data(page,"observationing-harbor","registration");
      assert.deepEqual(mouthing.appointment,appointedMouthing.appointment);
      assert.deepEqual(mouthing.regardedNeedle,appointedMouthing.regardedNeedle);
      assert.deepEqual(mouthing.tailPinning.tail,first.collar.ytTowardYt);
      assert.deepEqual(mouthing.tailPinning.tail,plusTail.tailPinning.tail);
      assert.notDeepEqual(mouthing.tailPinning.appointedDirection,plusTail.tailPinning.appointedDirection);
      assert.equal(mouthing.appointment.office,"FOR CORRESPONDENCING");
      assert.equal(mouthing.appointment.outing,"requires a separate Human election");
      assert.equal(mouthing.appointment.material,first.material.id);
      assert.equal(mouthing.appointment.digest,first.material.digest);
      assert.equal(mouthing.appointment.turn,1);
      assert.equal(mouthing.appointment.receipt,null);
      assert.deepEqual(mouthing.regardedNeedle,{from:first.nativePin,toward:first.terminal});
      assert.deepEqual(mouthing.appointment.file,{reference:cabinetReference,digest:cabinetDigest});
      assert.deepEqual(mouthing.appointment.standingExtent,first.material.standingExtent);
      assert.equal(await id(page,"harbor-appoint-material").count(),0);
      assert.deepEqual(await alignedTurn(page,1),first);
      await id(page,"observationing-harbor").locator("summary").click();
      await id(page,"instrumented-surfacings").locator(":scope > summary").click();
      await click(page,"surface-address-inner-aperture");
      const apertureCenter = await surfacedAddress(page,"inner-aperture");
      const heldScan = await barStation(page,2);
      const apertureRight = await surfacedAddress(page,"inner-aperture");
      assert.notDeepEqual(apertureRight.point,apertureCenter.point);
      assert.notDeepEqual(apertureRight.out.extent,apertureCenter.out.extent);
      assert.deepEqual(await alignedTurn(page,1),first);
      await barStation(page,-2);
      const apertureLeft = await surfacedAddress(page,"inner-aperture");
      assert.notDeepEqual(apertureLeft.point,apertureRight.point);
      assert.deepEqual(await alignedTurn(page,1),first);
      await barStation(page,0);
      assert.deepEqual(await surfacedAddress(page,"inner-aperture"),apertureCenter);
      await id(page,"instrumented-surfacings").locator(":scope > summary").click();
      nearPoint(first.material.standingExtent.normal,[0,1,0]);
      const levelOutline = await id(page,"diorama-table").getAttribute("data-world");
      await id(page,"responsive-handle").press("ArrowDown");
      await page.locator('#responsive-stage[data-table-tilt="45"]').waitFor();
      assert.notEqual(await id(page,"diorama-table").getAttribute("data-world"),levelOutline);
      assert.deepEqual(await alignedTurn(page,1),first);
      await id(page,"responsive-handle").press("ArrowUp");
      await page.locator('#responsive-stage[data-table-tilt="0"]').waitFor();
      gearing(first.gearing);
      assert.equal(first.apertureMotion, null);
      collarRegistration(first.collar);
      assert.equal(first.collar.openedAt,1);
      nearPoint(first.collar.pinning.terminal,first.terminal);
      const {openedAt, ...firstRegistration} = first.collar;
      assert.equal(openedAt,1);
      assert.deepEqual(firstRegistration,firstProspective);
      const acquired = await data(page,"ninth-aperture-standing","registration");
      await click(page, "groundward-human-pivot-toward");
      await page.locator("#groundward-human-pivot-toward:disabled").waitFor();
      const pivot = await data(page,"ninth-aperture-standing","registration");
      checkRays(pivot.embodied);
      assert.equal(pivot.embodied.degrees,90);
      assert.deepEqual(pivot.embodied.sacral, acquired.embodied.sacral);
      assert.notDeepEqual(pivot.embodied.hips, acquired.embodied.hips);
      assert.notDeepEqual(pivot.embodied.cross, acquired.embodied.cross);
      assert.notDeepEqual(pivot.embodied.prospectiveNeedle, acquired.embodied.prospectiveNeedle);
      assert.deepEqual(pivot.embodied.acquiredPin, acquired.embodied.acquiredPin);
      assert.deepEqual(pivot.acquiredAperture, acquired.acquiredAperture);
      assert.equal(pivot.regardingCollar.fromOpening,1);
      assert.deepEqual(pivot.regardingCollar.needle,pivot.embodied.prospectiveNeedle);
      assert.deepEqual(pivot.regardingCollar.retainedTerminal,acquired.regardingCollar.retainedTerminal);
      assert.notDeepEqual(pivot.regardingCollar.approach,acquired.regardingCollar.approach);
      assert.notDeepEqual(pivot.regardingCollar.purchasePoints,acquired.regardingCollar.purchasePoints);
      assert.equal(pivot.apertureBearing, acquired.apertureBearing);
      assert.deepEqual(await workingStanding(page), table);
      assert.deepEqual(await alignedTurn(page,1), first);

      const other = await context.newPage();
      try {
        await other.goto(url + "/tf");
        await ready(other);
        await other.locator('#responsive-stage [data-responsive-door="ROOMING/01"]').press("Enter");
        const reciprocal = await alignedTurn(other, 1);
        assert.equal(reciprocal.face, "B");
        assert.equal(reciprocal.material.id, first.material.id);
        assert.equal(reciprocal.material.digest, first.material.digest);
        assert.equal(reciprocal.material.standingExtent.nativeLevel,first.material.standingExtent.nativeLevel);
        nearPoint(reciprocal.material.standingExtent.normal,[0,0,-1]);
        assert.deepEqual(reciprocal.nativePin, first.nativePin);
        assert.deepEqual(reciprocal.tunnel, first.tunnel);
        gearing(reciprocal.gearing);
        collarRegistration(reciprocal.collar);
        reciprocalCollar(first.collar,reciprocal.collar);
        const oppositeMouthing = await data(other,"observationing-harbor","registration");
        assert.deepEqual(oppositeMouthing.appointment,mouthing.appointment);
        assert.equal(oppositeMouthing.occasion,mouthing.occasion);
        nearPoint(oppositeMouthing.inlet,reciprocalPoint(mouthing.inlet));
        for (const end of ["from","toward"]) {
          nearPoint(oppositeMouthing.regardedNeedle[end],reciprocalPoint(mouthing.regardedNeedle[end]));
        }
        nearPoint(oppositeMouthing.tailPinning.regardedDirection,
          subtract(reciprocalPoint(mouthing.tailPinning.appointedDirection),reciprocalPoint([0,0,0])));
        assert.equal(await id(other,"harbor-tail-form").count(),0);
        assert.equal(await id(other,"harbor-appoint-material").count(),0);
        await id(other,"instrumented-surfacings").locator(":scope > summary").click();
        await click(other,"surface-address-computatorium-corner");
        const reciprocalSurface = await surfacedAddress(other,"computatorium-corner");
        near(reciprocalSurface.up.extent,8);
        near(reciprocalSurface.out.extent,8*Math.SQRT2);
        nearPoint(reciprocalSurface.up.direction,[0,0,-1]);
        await click(other,"surface-address-harbor-mouthing");
        const reciprocalHarbor = await surfacedAddress(other,"harbor-mouthing");
        nearPoint(reciprocalHarbor.point,oppositeMouthing.inlet);
        near(reciprocalHarbor.up.extent,.05);
        near(reciprocalHarbor.out.extent,.35/Math.SQRT2);
        await id(other,"instrumented-surfacings").locator(":scope > summary").click();
        const reciprocalScan = await barStation(other,2);
        assert.deepEqual(reciprocalScan.order,heldScan.order.toReversed());
        near(reciprocalScan.signedNormal,heldScan.signedNormal);
        near(reciprocalScan.width,heldScan.width);
        assert.equal(reciprocalScan.seamContacts.distinctContacts,1);
        heldScan.seamContacts.contacts.forEach((a,i) => {
          const b = reciprocalScan.seamContacts.contacts[i];
          assert.equal(a.address,b.address);
          near(a.parameter,b.parameter);
          for (const name of ["from","toward","point"]) nearPoint(reciprocalPoint(a[name]),b[name]);
        });
        const reciprocalFraming = await data(other,"closing-framing","witness");
        assert.deepEqual(reciprocalFraming.acquiredCeiling,reciprocalFraming.approachingFloor);
        near(reciprocalFraming.residual,0);
        await barStation(other,0);
        assert.notDeepEqual(reciprocal.gearing.yt[0].point, first.gearing.yt[0].point);
        assert.deepEqual(reciprocal.gearing.yt.map(point => point.sourcePoint),
          first.gearing.yt.map(point => point.sourcePoint));
        await click(other, "groundward-human-pivot-toward");
        await other.locator("#groundward-human-pivot-toward:disabled").waitFor();
        const oppositePivot = (await data(other,"ninth-aperture-standing","registration")).embodied;
        checkRays(oppositePivot);
        assert.notDeepEqual(oppositePivot.cross,pivot.embodied.cross);
        near(oppositePivot.rayParameters[0],pivot.embodied.rayParameters[0]);

        const retainedDigest = await furnishNext(page, text + " Through the acquired tunnel.");
        const retained = await alignedTurn(page, 2);
        assert.equal(retained.material.digest, retainedDigest);
        assert.equal(retained.operation, "retained-tunnel");
        assert.deepEqual(retained.tunnel, first.tunnel);
        assert.deepEqual(retained.terminal, first.terminal);
        assert.deepEqual(retained.gearing, first.gearing);
        assert.equal(retained.apertureMotion, null);
        assert.deepEqual(retained.collar,first.collar);
        assert.equal((await alignedTurn(other, 2)).material.id, retained.material.id);
        assert.deepEqual(retained.discreteFraming.acquiredBoundaries, []);
        await click(page,"ordinary-inspect-framing");
        await page.locator('#ordinary-framing-entry[data-stage="ceiling inspected"]').waitFor();
        assert.equal(await id(page,"ordinary-framing-re-step").count(),0);
        await id(page,"responsive-handle").press("Home");
        await page.locator('#responsive-stage[data-locality="gallery"]').waitFor();
        await page.locator('#responsive-stage [data-responsive-door="ROOMING/01"]').press("Enter");
        await page.locator('#ordinary-framing-entry[data-stage="entry eligible"]').waitFor();
        assert.deepEqual(await alignedTurn(page,2),retained);

        await id(page,"responsive-handle").press("ArrowRight");
        await page.waitForFunction(() =>
          JSON.parse(document.getElementById("ordinary-collar-registration").dataset.prospective).apertureBearing !==
          JSON.parse(document.getElementById("ordinary-collar-registration").dataset.acquired).apertureBearing);
        const prospect = await data(page,"ordinary-collar-registration","prospective");
        assert.deepEqual(await data(page,"ordinary-collar-registration","acquired"),retained.collar);
        nearPoint(prospect.xtTowardYt[0],retained.collar.pinning.terminal);
        assert.deepEqual(await alignedTurn(page,2),retained);
        await id(page,"observationing-harbor").locator("summary").click();
        await click(page,"harbor-appoint-material");
        await page.waitForFunction(() =>
          JSON.parse(document.getElementById("observationing-harbor").dataset.registration).appointment?.turn === 2);
        const stagedMouthing = await data(page,"observationing-harbor","registration");
        assert.equal(stagedMouthing.appointment.material,retained.material.id);
        await id(page,"observationing-harbor").locator("summary").click();
        const one = await stageBar(page,1,!mobile);
        const firstStageToken = await id(page,"shellhouse-seam-control").getAttribute("data-stage-token");
        assert.equal(one.stage.standing,"AT REST FOR STAGING");
        assert.equal(one.stage.inherited.material,retained.material.id);
        assert.equal(one.stage.inherited.digest,retained.material.digest);
        assert.equal(one.stage.inherited.mouthingOccasion,stagedMouthing.occasion);
        assert.deepEqual(one.stage.inherited.mouthingFile,stagedMouthing.appointment.file);
        assert.deepEqual(one.stage.inherited.needle,{from:retained.nativePin,toward:retained.terminal,bearing:0});
        near(one.stage.fraction,.2);
        assert.deepEqual(await alignedTurn(page,2),retained);
        assert.equal(await id(page,"ordinary-re-step").count(),0);
        await cardAttempt(page,{operation:"surface_open",token:"insufficient"},"prepared Seat");
        await barStation(page,-3);
        await cardAttempt(page,{operation:"stage_seventh",token:firstStageToken},"current signed Bar election");
        await cardAttempt(other,{operation:"release_seventh",staging:String(one.stage.occasion)},"no registered passage or authority");
        assert.deepEqual(await data(page,"seventh-standing","stage"),one.stage);
        await click(page,"seventh-release");
        await page.locator('#seventh-standing[data-stage="null"]').waitFor();
        assert.deepEqual(await alignedTurn(page,2),retained);

        const two = await stageBar(page,-3);
        near(two.stage.fraction,.6);
        near(two.stage.seven.particular,3*one.stage.seven.particular);
        assert.ok(two.stage.seven.particular > 0);
        assert.ok(one.reading.bar.signedNormal * two.reading.bar.signedNormal < 0);
        assert.deepEqual(two.reading.bar.lockings,{ACROSS:"free",OUT:"held",UP:"held"});
        assert.equal(one.reading.seam.nativeFold.distinctContacts,1);
        assert.equal(two.reading.seam.nativeFold.distinctContacts,1);
        assert.notDeepEqual(one.reading.seam.nativeFold.contacts[0].point,two.reading.seam.nativeFold.contacts[0].point);
        assert.ok(two.reading.seam.prospectiveNearest.residual > 0);
        assert.equal(two.reading.valve.matched,false);
        near(two.reading.valve.nativeThrough.valve.signedIncidence,1);
        near(two.reading.valve.nativeThrough.collarPlane.signedIncidence,0);
        await other.waitForFunction(occasion => {
          const staged = document.querySelector("#seventh-standing")?.dataset.stage;
          return staged && JSON.parse(staged)?.occasion === occasion;
        }, two.stage.occasion);
        const oppositeStage = await data(other,"seventh-standing","stage");
        assert.deepEqual(oppositeStage,two.stage);
        const oppositeSeven = await data(other,"seventh-standing","reading");
        nearPoint(oppositeSeven.bar.grip,reciprocalPoint(two.reading.bar.grip));
        assert.deepEqual(oppositeSeven.bar.order,two.reading.bar.order.toReversed());
        assert.equal(oppositeSeven.valve.matched,two.reading.valve.matched);
        assert.deepEqual(await alignedTurn(page,2),retained);
        const finalText = text + " With the changed Regarding.";
        const newDigest = await furnishNext(page, finalText, "ordinary-framing-re-step");
        const changed = await alignedTurn(page, 3);
        assert.equal(changed.operation, "new-aperture");
        assert.notDeepEqual(changed.tunnel, retained.tunnel);
        assert.deepEqual(changed.pin, retained.terminal);
        assert.equal(changed.material.digest, newDigest);
        assert.ok(Math.abs(changed.purchase.signedDegrees) > 1e-10);
        const opposed = await alignedTurn(other, 3);
        const acquiredSeven = await data(page,"seventh-standing","acquired");
        assert.equal(acquiredSeven.turn,3);
        assert.equal(acquiredSeven.bearing,18);
        assert.equal(await data(page,"seventh-standing","stage"),null);
        assert.deepEqual(await data(page,"seventh-standing","acquired-reading"),two.reading);
        assert.deepEqual(await data(other,"seventh-standing","acquired-reading"),oppositeSeven);
        near(changed.seven.humanFraction,.6);
        assert.equal(opposed.material.id,changed.material.id);
        assert.equal(opposed.material.digest,changed.material.digest);
        assert.equal(opposed.material.standingExtent.nativeLevel,changed.material.standingExtent.nativeLevel);
        assert.deepEqual(opposed.nativePin, changed.nativePin);
        assert.notDeepEqual(opposed.pin, changed.pin);
        assert.ok(Math.abs(opposed.purchase.signedDegrees - changed.purchase.signedDegrees) < 1e-10);
        assert.equal(changed.gearing.standing, "coincident centers");
        near(changed.apertureMotion.centerDistance,0);
        near(changed.apertureMotion.signedDegrees,18);
        const {openedAt:reopened, ...newRegistration} = changed.collar;
        assert.equal(reopened,3);
        assert.deepEqual(newRegistration,prospect);
        collarRegistration(changed.collar);
        reciprocalCollar(changed.collar,opposed.collar);
        near(changed.collar.cupToCollar.signedDegrees-first.collar.cupToCollar.signedDegrees,
          changed.purchase.signedDegrees);
        assert.equal(changed.collar.valve.matchedAttachment,null);
        near(opposed.apertureMotion.signedDegrees,18);
        for (const corner of changed.apertureMotion.cornerDisplacement) {
          assert.ok(Math.hypot(...corner.vector) > 0);
          near(corner.rotationResidual,0);
        }
        assert.notDeepEqual(changed.groundwardValve.section, opposed.groundwardValve.section);
        assert.equal(changed.groundwardValve.receiving.materialTurn,3);
        assert.deepEqual(changed.groundwardValve.receiving.purchase, changed.purchase);
        assert.ok(changed.groundwardValve.receiving.sailcloth.aimDifference > 0);
        assert.equal(changed.groundwardValve.receiving.matchedAttachment,null);
        assert.equal(opposed.groundwardValve.receiving.matchedAttachment,null);
        near(changed.discreteFraming.heightDifference,opposed.discreteFraming.heightDifference);
        const closure = changed.discreteFraming.acquired;
        assert.equal(closure.turn,3);
        assert.equal(closure.revision.turn,2);
        assert.equal(closure.revision.material,retained.material.id);
        assert.equal(closure.revision.digest,retainedDigest);
        assert.deepEqual(closure.footingEvidence.map(item => item.station),[12,24]);
        assert.deepEqual(closure.footingEvidence.map(item => item.ordinaryMaterial),
          [first.material.id,retained.material.id]);
        assert.ok(closure.ceilingOccasion < closure.exitOccasion && closure.exitOccasion < closure.entryOccasion);
        assert.equal(closure.actualAcquired,false);
        assert.equal(closure.receipt,null);
        assert.deepEqual(closure,opposed.discreteFraming.acquired);
        assert.deepEqual(changed.discreteFraming.acquiredBoundaries,[{turn:3,point:[3,6,-2]}]);
        nearPoint(opposed.discreteFraming.acquiredBoundaries[0].point,[6,3.02,-5.6]);
        nearPoint(changed.discreteFraming.approachingFloor,changed.discreteFraming.acquiredBoundaries[0].point);
        nearPoint(opposed.discreteFraming.approachingFloor,opposed.discreteFraming.acquiredBoundaries[0].point);
        const valveThrough = changed.collar.valve.nativeThrough;
        assert.deepEqual(valveThrough.addresses,["/route/ribbon/15","/route/ribbon/16","/route/ribbon/17"]);
        near(valveThrough.valve.parameter,.27);
        near(valveThrough.valve.signedIncidence,1);
        assert.equal(valveThrough.valve.forwardInsideSection,true);
        nearPoint(valveThrough.valve.intersection,[3.18,1.19,-3.02]);
        near(opposed.collar.valve.nativeThrough.valve.parameter,.27);
        nearPoint(opposed.collar.valve.nativeThrough.valve.direction,[0,0,-1]);
        nearPoint(opposed.collar.valve.nativeThrough.valve.intersection,
          reciprocalPoint(valveThrough.valve.intersection));
        near(valveThrough.collarPlane.signedIncidence,0);
        assert.equal(valveThrough.collarPlane.intersection,null);
        await id(page,"responsive-handle").press("Home");
        await page.locator('#responsive-stage[data-locality="gallery"]').waitFor();
        await page.locator('#responsive-stage [data-responsive-door="ROOMING/01"]').press("Enter");
        await alignedTurn(page,3);
        await page.reload();
        await ready(page);
        assert.deepEqual(await alignedTurn(page,3),changed);
        assert.deepEqual(await data(page,"seventh-standing","acquired"),acquiredSeven);
        assert.deepEqual(await data(page,"seventh-standing","acquired-reading"),two.reading);
        assert.deepEqual(await data(page,"observationing-harbor","registration"),stagedMouthing);
        await click(page,"diorama-cabinet");
        const finalFile = page.locator('#diorama-cabinet-register details[data-status="verified"][data-turn="3"]');
        await finalFile.waitFor();
        assert.equal(await finalFile.locator("pre").textContent(),finalText);
        assert.match(await finalFile.locator("summary").textContent(),new RegExp(changed.material.id));
        const outsideReference = await finalFile.getAttribute("data-reference");
        const offered = id(page,`mouthing-file-${cabinetReference}-work`);
        const gaugeA = JSON.parse(await offered.getAttribute("data-gauge"));
        near(gaugeA.horn.developed,first.seven.four.developed);
        near(gaugeA.horn.chord,first.sampledChord);
        near(gaugeA.tongue.developed,2.6513702592);
        near(gaugeA.stationResidual,0);
        near(gaugeA.developedResidual,0);
        near(gaugeA.seatResidual,0);
        near(gaugeA.chartResidual,0);
        near(gaugeA.segmentation.available,gaugeA.tongueStations.developed-gaugeA.tongueStations.chord);
        assert.equal(gaugeA.operativeCoupling,null);
        await click(page,"diorama-reading-close");
        if (!mobile) console.log("Illustrious measured witness " + JSON.stringify({
          first:{chord:first.sampledChord, segments:first.sampledSegments, seven:first.seven},
          changed:{chord:changed.sampledChord, seven:changed.seven, motion:changed.apertureMotion},
          fittings:changed.groundwardValve, ordinaryFraming:changed.discreteFraming,
          collar:{first:first.collar, changed:changed.collar},
          transverse:{center:transverse.center.width,left:transverse.left,right:transverse.right},
          storybookFraming:framing
        }));
        assert.equal(changed.groundwardValve.posture, "CLOSED");
        assert.equal(changed.groundwardValve.upperRouteAvailable, true);
        assert.deepEqual((await data(page,"ninth-aperture-standing","registration")).plane, nearPlane.plane);

        await click(page,"diorama-cabinet");
        await click(page,"diorama-reciprocal-holding");
        await page.locator('#diorama-cabinet-register[data-register="work"]').waitFor();
        assert.equal(await offered.count(),0);
        await page.reload();
        await ready(page);
        await page.locator('#responsive-stage [data-responsive-door="ROOMING/01"]').press("Enter");
        await click(page,"ordinary-seat");
        await page.locator("#civic-instrument[data-human-standing='RESTFULLYINGINGLYMENT'][data-material-turn='0']").waitFor();
        assert.equal(await id(page,"ordinary-fashioning").locator('[name="turn"]').inputValue(),"0");
        await furnishNext(page,"Distinct synthetic receiving Standing.");
        const recipient = await alignedTurn(page,1);
        assert.notEqual(recipient.material.id,first.material.id);
        assert.notEqual(recipient.material.digest,first.material.digest);
        await click(page,"diorama-cabinet");
        assert.equal(await offered.count(),0);
        await click(page,"diorama-consent");
        await offered.waitFor({state:"attached"});
        assert.equal(await offered.getAttribute("data-digest"),cabinetDigest);
        assert.equal(await offered.getAttribute("data-holding"),"personal");
        assert.equal(await offered.getAttribute("data-toward"),"work");
        assert.equal(await offered.locator("pre").textContent(),text);
        assert.equal(await page.locator(`[data-reference="${outsideReference}"]`).count(),0);
        assert.equal(await page.locator('details[data-received-at="work"]').count(),0);
        await click(page,"diorama-reading-close");
        assert.deepEqual(await alignedTurn(page,1),recipient);

        await other.reload();
        await ready(other);
        await other.locator('#responsive-stage [data-responsive-door="ROOMING/01"]').press("Enter");
        const recipientB = await alignedTurn(other,1);
        assert.equal(recipientB.material.id,recipient.material.id);
        assert.deepEqual(recipientB.nativePin,recipient.nativePin);
        await click(other,"diorama-cabinet");
        const offerB = id(other,`mouthing-file-${cabinetReference}-work`);
        const gaugeB = JSON.parse(await offerB.getAttribute("data-gauge"));
        const orientationB = JSON.parse(await offerB.getAttribute("data-orientation"));
        assert.equal(orientationB.face,"B");
        const reciprocalZero = reciprocalPoint([0,0,0]);
        orientationB.nativeBasis.forEach((axis,i) =>
          nearPoint(orientationB.basis[i],subtract(reciprocalPoint(axis),reciprocalZero)));
        assert.equal(await offerB.getAttribute("data-digest"),cabinetDigest);
        nearPoint(gaugeB.mouth,reciprocalPoint(gaugeA.mouth));
        for (const key of ["horn","tongueStations","tongue"]) {
          near(gaugeB[key].developed,gaugeA[key].developed);
          gaugeA[key].path.forEach((p,i)=>nearPoint(gaugeB[key].path[i],reciprocalPoint(p)));
        }
        near(gaugeB.stationResidual,0);
        near(gaugeB.chartResidual,0);
        assert.equal(await other.locator(`[data-reference="${outsideReference}"]`).count(),0);

        await click(other,"diorama-reading-close");
        await click(page,"diorama-cabinet");
        await offered.locator("summary").click();
        await click(page,`regard-horn-${cabinetReference}`);
        await id(page,"horn-tunneling-standing").waitFor();
        await click(page,"diorama-reading-close");
        assert.deepEqual(await alignedTurn(page,1),recipient);
        const acquiredTails = [];

        for (const [station, bearing, index] of [[1,-18,2],[-3,-36,3]]) {
          const inherited = await alignedTurn(page,index-1);
          await id(page,"responsive-handle").press("ArrowLeft");
          await page.waitForFunction(angle =>
            JSON.parse(document.getElementById("ordinary-collar-registration").dataset.prospective).apertureBearing === angle,bearing);
          await click(page,"groundward-human-pivot-toward");
          await page.locator("#groundward-human-pivot-toward:disabled").waitFor();
          assert.deepEqual(await alignedTurn(page,index-1),inherited);
          assert.deepEqual((await data(page,"horn-tunneling-standing","registration")).acquired,acquiredTails);
          await barStation(page,station);
          await click(page,"seventh-stage");
          await page.waitForFunction(() => document.getElementById("seventh-objection")?.textContent.includes("independent Eye ray"));
          assert.equal(await data(page,"seventh-standing","stage"),null);
          await click(page,"groundward-human-pivot-from");
          await page.locator("#groundward-human-pivot-from:disabled").waitFor();
          await stageBar(page,station,!mobile && index === 2);
          const stagedHorn = (await data(page,"horn-tunneling-standing","registration")).staged;
          assert.equal(stagedHorn.source.file.reference,cabinetReference);
          assert.equal(stagedHorn.source.file.material,first.material.id);
          assert.equal(stagedHorn.source.file.digest,cabinetDigest);
          assert.equal(stagedHorn.receiver.holding,"work");
          assert.equal(stagedHorn.receiver.station,Math.abs(station));
          assert.equal(stagedHorn.eye.forwardInsideSection,true);
          assert.equal(stagedHorn.tail.incidence.forwardInsideSection,true);
          assert.equal(stagedHorn.tail.departure.forwardInsideSection,true);
          assert.ok(stagedHorn.tail.neighborDepths[0] < 0 && stagedHorn.tail.neighborDepths[1] > 0);
          assert.notDeepEqual(stagedHorn.eye.intersection,stagedHorn.tail.pin);
          nearPoint(stagedHorn.tail.incidence.intersection,stagedHorn.tail.pin);
          const hornScene = await data(page,"perch-surface-three","surface");
          assert.equal(hornScene.paths.filter(path=>path.office === "horn-section").length,stagedHorn.sections.length);
          for (const office of ["horn-aperture","horn-tunneling","horn-eye","preceding-tail"]) {
            assert.ok(hornScene.paths.some(path=>path.office === office));
          }
          near(stagedHorn.collar.signedDegrees,-18);
          near(stagedHorn.collar.inverseResidual,0);
          near(stagedHorn.collar.receivingResidual,0);
          near(stagedHorn.senderRegarding.roundTripResidual,0);
          assert.equal(stagedHorn.valveCollar.ordered,false);
          assert.deepEqual((await data(page,"horn-tunneling-standing","registration")).acquired,acquiredTails);
          assert.deepEqual(await alignedTurn(page,index-1),inherited);
          if (acquiredTails.length) {
            assert.deepEqual(stagedHorn.predecessor,acquiredTails[0].tail);
            stagedHorn.collar.preceding.forEach((point,i)=>nearPoint(point,acquiredTails[0].collar.prospective[i]));
          }

          const filedDigest = await furnishNext(page,`Receiving Horn TURN ${index}.`);
          const stepped = await alignedTurn(page,index);
          assert.equal(stepped.material.digest,filedDigest);
          assert.equal(stepped.collar.apertureBearing,bearing);
          near(stepped.purchase.signedDegrees,-18);
          const aRead = await data(page,"horn-tunneling-standing","registration");
          assert.equal(aRead.staged,null);
          assert.equal(aRead.acquired.length,index-1);
          const acquired = aRead.acquired.at(-1);
          assert.deepEqual(acquired,{...stagedHorn,turn:index});
          acquiredTails.push(acquired);
          assert.deepEqual(aRead.acquired,acquiredTails);
          await alignedTurn(other,index);
          const bRead = (await data(other,"horn-tunneling-standing","registration")).acquired.at(-1);
          acquired.path.forEach((point,i)=>nearPoint(bRead.path[i],reciprocalPoint(point)));
          nearPoint(bRead.eye.intersection,reciprocalPoint(acquired.eye.intersection));
          nearPoint(bRead.tail.pin,reciprocalPoint(acquired.tail.pin));
          assert.deepEqual(bRead.senderRegarding,acquired.senderRegarding);
        }

        await id(page,"responsive-handle").press("Home");
        await page.locator('#responsive-stage[data-locality="gallery"]').waitFor();
        await page.locator('#responsive-stage [data-responsive-door="ROOMING/01"]').press("Enter");
        await page.reload();
        await ready(page);
        const tunnelReturn = await alignedTurn(page,3);
        assert.deepEqual((await data(page,"horn-tunneling-standing","registration")).acquired,acquiredTails);
        await click(page,"diorama-cabinet");
        const ownFile = page.locator('#diorama-cabinet-register details[data-status="verified"][data-turn="3"]');
        assert.match(await ownFile.locator("summary").textContent(),new RegExp(tunnelReturn.material.id));
        assert.equal(await ownFile.locator("pre").textContent(),"Receiving Horn TURN 3.");
        assert.deepEqual(JSON.parse(await ownFile.getAttribute("data-horn-tail")),acquiredTails[1].tail.address);
        await click(page,"diorama-reciprocal-holding");
        await page.locator('#diorama-cabinet-register[data-register="personal"]').waitFor();
        for (const record of acquiredTails) {
          const returned = id(page,`horn-traversaling-${cabinetReference}-${record.turn}`);
          assert.deepEqual(await data(page,`horn-traversaling-${cabinetReference}-${record.turn}`,"horn-return"),record.senderRegarding);
          assert.equal(await returned.count(),1);
          record.senderRegarding.cobPath.forEach((point,i)=>nearPoint(point,gaugeA.horn.path[i]));
        }
        assert.equal(await offered.getAttribute("data-digest"),cabinetDigest);
        assert.equal(await offered.locator("pre").textContent(),text);
        await click(page,"diorama-reading-close");
        assert.deepEqual(await alignedTurn(page,3),changed);

        const stranger = await browser.newContext({viewport:{width,height}});
        try {
          const outside = await stranger.newPage();
          await outside.goto(url + "/tf");
          await ready(outside);
          assert.equal(await id(outside,"diorama-cabinet").count(),0);
        } finally {
          await stranger.close();
        }
        if (!mobile) console.log("Harbor Gauge witness " + JSON.stringify({
          horn:[gaugeA.horn.chord,gaugeA.horn.developed],
          tongue:[gaugeA.tongue.chord,gaugeA.tongue.developed],
          stations:[gaugeA.tongueStations.chord,gaugeA.tongueStations.developed],
          ratio:gaugeA.chordRatio,seven:gaugeA.segmentation.available,
          residuals:[gaugeA.stationResidual,gaugeA.developedResidual,gaugeA.seatResidual,gaugeB.chartResidual]
        }));
        if (!mobile) console.log("SEVEN staged witness " + JSON.stringify({one,two,acquired:acquiredSeven}));
        if (!mobile) console.log("Horn TUNNELING witness " + JSON.stringify(acquiredTails));
      } finally {
        await other.close();
      }
      assert.deepEqual(errors, []);
      console.log(`Ordinary alignment ${width}×${height} passed · centered Door SEVEN, six extents, retained tunnel, changed Bearing and reciprocal A/B TURNs.`);
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
