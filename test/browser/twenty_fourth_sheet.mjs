import assert from "node:assert/strict";
import {randomUUID} from "node:crypto";
import {readFile, writeFile} from "node:fs/promises";

const url = process.env.PSM_BROWSER_MACHINE_URL;
const witness = process.env.PSM_CABINET_WITNESS_DIR;
const phase = process.argv[2];
assert.equal(url, "http://127.0.0.1:4340/machine");
assert.ok(["continue", "verify"].includes(phase));
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--enable-unsafe-swiftshader"]
});

async function open(page, id) {
  const section = page.locator("#" + id);
  if (!await section.evaluate(el => el.open)) await section.locator(":scope > summary").click();
}

async function turn(page, n) {
  await page.locator('#continuing-theatre[data-turn="' + n + '"]').waitFor();
}

async function click(page, id) { await page.locator("#" + id).click(); }

async function wall(page, u, v) {
  await open(page, "theatre-wall");
  const f = page.locator("#theatre-wall-form");
  await f.locator("#wall_u").fill(String(u));
  await f.locator("#wall_v").fill(String(v));
  await f.getByRole("button").click();
  await page.locator('#theatre-wall-election[data-address="' + JSON.stringify([u,v]) + '"]').waitFor();
}

async function rule(page, condition) {
  await page.locator("#logic_condition").selectOption(condition);
  await page.locator("#theatre-logic-form").getByRole("button").click();
}

async function cabinet(page) {
  await click(page, "diorama-cabinet");
  const panel = page.locator("#diorama-cabinet-register");
  await panel.waitFor();
  if (await panel.getAttribute("data-register") === "work") await click(page, "diorama-reciprocal-holding");
  await page.locator('#diorama-cabinet-register[data-register="personal"]').waitFor();
  return panel;
}

try {
  for (const [width,height] of [[1180,920],[390,844],[844,390]]) {
    const name = width+"x"+height;
    const context = await browser.newContext({
      viewport:{width,height}, isMobile:width !== 1180, hasTouch:width !== 1180,
      ...(phase === "continue" ? {storageState:witness+"/developed-"+name+".session.json"} : {})
    });
    if (width === 390) {
      await context.addInitScript(() => {
        const getContext = HTMLCanvasElement.prototype.getContext;
        HTMLCanvasElement.prototype.getContext = function(type, ...args) {
          return type === "webgl2" ? null : getContext.call(this,type,...args);
        };
      });
    }
    try {
      const page = await context.newPage();
      const errors = [];
      page.on("pageerror", error => errors.push(error.message));
      assert.equal((await page.goto(url)).status(), 200);
      await page.locator(".phx-connected #civic-instrument").waitFor();
      if (phase === "continue") await page.locator("#diorama-developed-standing").waitFor();
      else {
        const account = JSON.parse(await readFile(witness+"/sheet-"+name+".record.json","utf8"));
        await open(page,"steward-profile");
        await page.locator("#profile_name").fill(account.name);
        await page.locator("#profile_password").fill(account.passphrase);
        await page.getByRole("button",{name:"Authenticate and Return", exact:true}).click();
        await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"});
        assert.equal(await page.locator("#civic-aperture").getAttribute("data-seat-taken"), "false");
      }
      assert.equal(await page.locator("#civic-instrument").getAttribute("data-build"), process.env.EIGHTEENTH_EXPECT_BUILD);
      const retained = JSON.parse(await readFile(witness+"/theatre-"+name+".record.json", "utf8")).retained.personal;
      const snapshot = panel => panel.locator('details[data-status="verified"]').evaluateAll(items =>
        items.map(({dataset:d}) => ({reference:d.reference,digest:d.digest,turn:d.turn})));
      if (phase === "continue") {
        await click(page,"diorama-theatre");
        const theatre = page.locator("#continuing-theatre");
        await theatre.waitFor();
        const recovering = process.env.PSM_RESUME_SHEET === "1" && await theatre.getAttribute("data-turn") === "11";
        if (!recovering) {
          await turn(page,9);
          await wall(page,0.08,-0.04);
          await open(page,"theatre-en-voluming");
          await click(page,"sheet-appoint");
          await page.locator("#sheet-appointed").waitFor();
          await click(page,"sheet-globe-panel-1");
          await page.locator('#sheet-panel-office[data-panel="1"]').waitFor();
          await page.locator("#sheet_width").fill("0.9");
          await page.locator("#sheet_out").fill("0.12");
          await page.locator("#sheet_up").fill("0.23");
          await page.locator("#sheet-fashioning").getByRole("button").click();
          await page.locator("#sheet-reading").waitFor();
          const expectedRendering = width === 390 ? "WebGL 2 unavailable" : "local WebGL 2 view";
          await page.locator("#sheet-three-preview [role=status]").getByText(expectedRendering, {exact:false}).waitFor();
          await click(page,"sheet-exchange");
          await page.locator("#sheet-exchange-result").waitFor();
          await turn(page,9);
          await click(page,"sheet-offer");
          await page.locator('#sheet-reading[data-standing="OFFERED TO THE MOTOR"]').waitFor();
          await open(page,"theatre-wall");
          await click(page,"theatre-re-step");
          await page.locator("#theatre-objection").getByText(/Lanterning Bugs/).waitFor();
          await click(page,"theatre-puff");
          await rule(page,"seated");
          await page.locator('#theatre-rule[data-ready="true"]').waitFor();
          await click(page,"theatre-re-step");
          await turn(page,10);
          await wall(page,-0.06,0.08);
          await rule(page,"purchase");
          await page.locator('#theatre-rule[data-ready="false"]').waitFor();
          await click(page,"theatre-receive");
          await click(page,"theatre-puff");
          await page.locator('#theatre-rule[data-ready="true"]').waitFor();
          await click(page,"theatre-re-step");
          await turn(page,11);
        }
        await open(page,"theatre-en-voluming");
        const retainedSheet = page.locator('#sheet-reading[data-standing="RE-ZIPPERED"]');
        await retainedSheet.waitFor();
        const id = await retainedSheet.getAttribute("data-sheet");
        await click(page,"diorama-reading-close");
        const panel = await cabinet(page);
        await click(page,"diorama-preserve-string");
        await panel.locator('details[data-status="verified"]').nth(retained.length).waitFor();
        const after = await snapshot(panel);
        assert.deepEqual(after.slice(0,-1),retained);
        const account = {name: "sheet-"+randomUUID().slice(0,16), passphrase: randomUUID()+randomUUID()};
        await click(page,"diorama-reading-close");
        await open(page,"steward-profile");
        await page.locator("#profile_name").fill(account.name);
        await page.locator("#profile_password").fill(account.passphrase);
        await page.getByRole("button",{name:"Appoint profile for this Holding",exact:true}).click();
        await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"});
        assert.equal(await page.locator("#civic-aperture").getAttribute("data-seat-taken"), "false");
        await open(page,"steward-profile");
        await page.getByRole("button",{name:"Relinquish this session",exact:true}).click();
        await page.locator(".phx-connected #steward-credentials").waitFor({state:"attached"});
        await writeFile(witness+"/sheet-"+name+".record.json",JSON.stringify({id,after,...account}),{mode:0o600});
      } else {
        const record = JSON.parse(await readFile(witness+"/sheet-"+name+".record.json","utf8"));
        assert.deepEqual(await snapshot(await cabinet(page)),record.after);
        await click(page,"diorama-theatre");
        await turn(page,11);
        await open(page,"theatre-en-voluming");
        const sheet = page.locator('#sheet-reading[data-standing="RE-ZIPPERED"]');
        assert.equal(await sheet.getAttribute("data-sheet"),record.id);
        await page.locator("#sheet-exchange-result").waitFor();
      }
      assert.deepEqual(errors, []);
      console.log("Twenty-Fourth Sheet "+phase+" "+name+" passed.");
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
