import assert from "node:assert/strict";
import {createHash, randomBytes} from "node:crypto";
import {readFile, writeFile} from "node:fs/promises";

const phase = process.argv[2];
assert.ok(["prepare", "recover"].includes(phase));
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT);
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,args:["--no-sandbox"]});
const mobile = phase === "recover";
const page = await browser.newPage({
  viewport: mobile ? {width: 390, height: 844} : {width: 1180, height: 920},
  isMobile: mobile,
  hasTouch: mobile,
});
const path = process.env.PSM_CABINET_WITNESS_DIR + "/road-profile-witness.json";
const base = process.env.PSM_BROWSER_MACHINE_URL;
const id = name => page.locator("#" + name);
const ready = () => page.locator(".phx-connected #civic-instrument").waitFor();
const turn = index => page.locator(`#civic-instrument[data-material-turn="${index}"]`).waitFor();
const read = async () => JSON.parse(await id("ordinary-reciprocal").getAttribute("data-reading"));
const aperture = async () => JSON.parse(await id("ordinary-aligning").getAttribute("data-road-aperture"));
const electAperture = async election => {
  const details = id("ordinary-inscription-resolution");
  if (!await details.evaluate(element => element.open)) await details.locator("summary").click();
  await id("ordinary-road-aperture-" + election).click();
  await page.locator(`#ordinary-road-aperture-${election}[aria-pressed="true"]`).waitFor();
};
const acquired = async () => (await read()).acquired.reciprocalSuccession;
const screenshot = async name => {
  if (process.env.PSM_ALIGNING_VISUALS) await id("situationing-staging").screenshot({
    path: `${process.env.PSM_ALIGNING_VISUALS}/${name}.png`, animations: "disabled",
  });
};
const getCabinet = async () => {
  await id("diorama-cabinet").click();
  const cabinet = page.locator('#diorama-cabinet-register[data-register="personal"]');
  await cabinet.waitFor();
  const entries = await cabinet.locator('details[data-status="verified"]').evaluateAll(
    items => items.map(item => ({
      reference:item.dataset.reference,digest:item.dataset.digest,turn:item.dataset.turn,
      text:item.querySelector("pre")?.textContent
    }))
  );
  await id("diorama-reading-close").click();
  return entries;
};
const enter = async ({name, passphrase}, button) => {
  await id("groundward-return").click();
  await id("profile_name").fill(name);
  await id("profile_password").fill(passphrase);
  await Promise.all([page.waitForNavigation(), page.getByRole("button",{name:button,exact:true}).click()]);
  await ready();
};

try {
  await page.goto(base);
  await ready();
  assert.equal(await id("civic-instrument").getAttribute("data-build"),process.env.EIGHTEENTH_EXPECT_BUILD);
  if (phase === "prepare") {
    const account = {name:"Synthetic26-" + randomBytes(4).toString("hex"),
      passphrase:randomBytes(24).toString("hex")};
    const text = "Synthetic Twenty-Sixth ordinary authored material.";
    const digest = createHash("sha256").update(text).digest("hex");
    await id("computatorium-aboard").click();
    await id("ordinary-string").fill(text);
    await page.locator(`#ordinary-waist-reading[data-draft-digest="${digest}"]`).waitFor();
    await id("ordinary-address-cross").click();
    await id("ordinary-light-ray").waitFor();
    await id("ordinary-inscription-resolution").locator("summary").click();
    await id("ordinary-interpolate-2").click();
    await page.locator('#ordinary-interpolate-2[aria-pressed="true"]').waitFor();
    await id("constitutional-cross").locator("circle").click();
    await id("ordinary-re-step").click();
    await turn(1);
    const candidate = await read();
    assert.equal(candidate.acquired.reciprocalSuccession.road.addresses.length, 25);
    assert.equal(candidate.acquired.reciprocalSuccession.road.projection.seven.humanFraction, 0.5);
    assert.equal(candidate.acquired.reciprocalSuccession.conJointing.weave[1].chart.disposition,
      "qualified computational CON-Jointing-Menting");
    assert.equal((await aperture()).extent, 4);
    await electAperture("footing");
    assert.equal((await aperture()).extent, 3);
    assert.deepEqual(await acquired(), candidate.acquired.reciprocalSuccession);
    await screenshot("1180x920-footing");
    const file = await getCabinet();
    assert.ok(file.some(entry => entry.text === text && entry.turn === "1" && /^[0-9a-f]{64}$/.test(entry.digest)));
    await enter(account,"Appoint profile for this Holding");
    await page.locator("#groundward-recovered").waitFor();
    await id("groundward-return").click();
    await Promise.all([page.waitForNavigation(),page.getByRole("button",{name:"Relinquish this session"}).click()]);
    await ready();
    assert.equal(await id("civic-instrument").getAttribute("data-holding"),null);
    await writeFile(path,JSON.stringify({account,file,candidate,text}),{mode:0o600});
    console.log("Appointed and relinquished a signed synthetic profile after qualifying ordinary TURN 1.");
  } else {
    const record = JSON.parse(await readFile(path,"utf8"));
    assert.equal(await id("civic-instrument").getAttribute("data-holding"),null);
    await enter(record.account,"Authenticate and Return");
    await page.locator("#groundward-recovered").waitFor();
    await turn(1);
    assert.equal(await id("civic-aperture").getAttribute("data-seat-taken"),"false");
    await page.locator("#constitutional-flat #ordinary-seat").waitFor();
    assert.deepEqual((await read()).acquired,record.candidate.acquired);
    assert.equal((await id("flat-ninth-string").textContent()).trim(),record.text);
    const road = record.candidate.acquired.reciprocalSuccession.road;
    assert.equal((await aperture()).extent, 4);
    assert.deepEqual(JSON.parse(await id("ordinary-aligning").getAttribute("data-acquired-road")), road);
    const whole = await id("ordinary-road-window").locator("polygon").getAttribute("points");
    await screenshot("390x844-return-whole");
    await electAperture("footing");
    assert.equal((await aperture()).extent, 3);
    assert.notEqual(await id("ordinary-road-window").locator("polygon").getAttribute("points"), whole);
    assert.deepEqual(await acquired(), record.candidate.acquired.reciprocalSuccession);
    assert.deepEqual(await getCabinet(),record.file);
    console.log("Fresh portrait authentication after Phoenix restart recovered the exact TURN, signed Road, String and Cabinet through FOUR and THREE. Seat available.");
  }
} finally {
  await browser.close();
}
