import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { join } from "node:path";

const { chromium } = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,args:["--no-sandbox"]});
const fixture = JSON.parse(await readFile(join(process.env.PSM_OUTING_WITNESS_DIR,"synthetic-outing.json"),"utf8"));

try {
  const page=await browser.newPage({viewport:{width:1180,height:920}});
  const id=name=>page.locator("#"+name);
  const ready=()=>page.locator(`.phx-connected #civic-instrument[data-build="${process.env.EIGHTEENTH_EXPECT_BUILD}"]`).waitFor();

  await page.goto(process.env.PSM_BROWSER_MACHINE_URL);
  await ready();
  await id("groundward-return").click();
  await id("profile_name").fill(fixture.name);
  await id("profile_password").fill(fixture.password);
  await Promise.all([page.waitForNavigation(),page.getByRole("button",{name:"Authenticate and Return",exact:true}).click()]);
  await ready();
  await id("diorama-cabinet").click();
  const cabinet = page.locator('#diorama-cabinet-register[data-register="work"]');
  await cabinet.waitFor();
  const offer=cabinet.locator(`details[data-reference="${fixture.reference}"][data-toward="work"]`);
  await offer.locator("summary").click();
  await offer.getByRole("button",{name:"Regard the registered section"}).click();
  const reading=id("outing-projection-reading");
  await reading.waitFor();
  const first=JSON.parse(await reading.getAttribute("data-reading"));
  await reading.getByRole("button",{name:"Regard toward YT"}).click();
  await page.waitForFunction(basis=>JSON.stringify(JSON.parse(
    document.querySelector("#outing-projection-reading").dataset.reading).receiverFrame.basis)!==basis,
    JSON.stringify(first.receiverFrame.basis));
  const next=JSON.parse(await reading.getAttribute("data-reading"));
  assert.equal(first.revision,fixture.revision);
  assert.equal(first.file.turn,1);
  assert.equal(first.file.holding,"personal");
  assert.equal(next.receiver,"work");
  assert.equal(first.receipt,null);
  assert.equal(next.receipt,null);
  assert.deepEqual(first.identity,next.identity);
  assert.deepEqual(first.points.map(p=>p.origin),next.points.map(p=>p.origin));
  assert.notDeepEqual(first.points.map(p=>p.projection),next.points.map(p=>p.projection));
  if(process.env.PSM_FIFTH_WITNESS === "true") {
    await id("outing-visible-cap").waitFor();
    await id("outing-oriented-mark").waitFor();
    assert.equal(first.mark.letter,"G");
    assert.deepEqual(first.mark.points,next.mark.points);
    assert.notDeepEqual(first.mark.readback.map(p=>p.projection),next.mark.readback.map(p=>p.projection));
    assert.ok(first.mark.readback.concat(next.mark.readback).every(p=>p.inverseResidual<1e-9));
    if (process.env.PSM_INAUGURAL_VISUALS) {
      await reading.locator("svg").screenshot({path:join(process.env.PSM_INAUGURAL_VISUALS,"outgoing-cap-and-g.png")});
    }
  }
  assert.ok(first.points.concat(next.points).every(p=>p.inverseResidual<1e-9));
  console.log("The ordinary receiver changed its own Bearing and projected the exact originating section with a signed inverse.");
} finally {
  await browser.close();
}
