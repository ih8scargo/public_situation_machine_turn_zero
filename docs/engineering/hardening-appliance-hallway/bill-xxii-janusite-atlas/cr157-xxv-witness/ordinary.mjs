/** Independent ordinary browser read. Run with the repo's two synthetic CR-094 profiles. */
import assert from "node:assert/strict";
import {readFile, writeFile} from "node:fs/promises";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const {teacher, pupil} = JSON.parse(await readFile(process.env.PSM_CR094_FIXTURE_FILE,"utf8"));
const origin = process.env.PSM_BROWSER_MACHINE_URL;
const build = process.env.THIRTIETH_EXPECT_BUILD;
const output = process.argv[2];
const viewport = {A:{width:1280,height:920},B:{width:390,height:844}};
const authoredSource = read => read.string?.authored_fashioning?.file
  ?? read.cage?.authored?.file ?? read.ordinary?.prepared?.documented_source?.descriptor ?? null;
assert.notEqual(teacher,pupil);
assert.match(origin,/^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/);
assert.match(build,/^[0-9a-f]{40}$/);
assert.ok(output,"Provide a witness JSON output path");

const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]});
const results=[];
const authoring = {};

async function witness(name, entered) {
  const context = await browser.newContext({viewport:viewport[entered],hasTouch:entered==="B",reducedMotion:"reduce"});
  const page = await context.newPage();
  page.setDefaultTimeout(35000);
  const errors=[];
  page.on("pageerror",error=>errors.push(error.message));
  const button = locator=>entered==="B"?locator.tap():locator.click();
  const open = async details=>{
    if (await details.getAttribute("open")===null) await button(details.locator(":scope > summary"));
  };
  const connected=()=>page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"});
  const canvas=()=>page.locator('#at-rest-aperture[data-renderer="three"]').waitFor();
  const panel=page.locator("#at-rest-conjoint");
  const action=key=>panel.locator(`[data-conjoint-action="${key}"]`);
  const view=()=>page.locator("#at-rest-aperture").getAttribute("data-view");
  const chart=key=>panel.and(page.locator(`[data-chart="${key}"]`)).waitFor();
  const snapshot=()=>page.locator("#at-rest-hook").evaluate(el=>{
    const app=window.liveSocket.owner(el).getHook(el).appliance;
    const m=app.conjointRegard.measurement;
    return {
      ordinary:app.context.restep,
      zero:m?.conjoint_zero,
      cage:m?.caging_passage,
      string:m?.string_regarding,
      stage:m?.tuple_ship_readiness ?? m?.tupleship_readiness ?? m?.tupleship_regarding ?? m?.readiness_regarding,
      keys:m?Object.keys(m):[]
    };
  });
  const noDetent=async()=>{
    assert.equal(await page.locator("#at-rest-detent").textContent(),"");
    const read=await snapshot();
    assert.equal(read.ordinary.acquired,null);
    assert.equal(read.ordinary.elected_line,null);
    return read.ordinary;
  };

  try {
    assert.equal((await page.goto(origin)).status(),200);
    const profile=page.locator(".phx-connected #steward-profile");
    await open(profile);
    const form=page.locator("#steward-credentials");
    await form.locator("#profile_name").fill(name);
    await form.locator("#profile_password").fill("synthetic-private-passphrase");
    await Promise.all([page.waitForNavigation({waitUntil:"domcontentloaded"}),
      button(form.locator('[name="profile[action]"][value="return"]'))]);
    await connected();
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build);
    await open(page.locator("#at-rest-things"));
    await button(page.locator("#at-rest-choice-ninth-perch"));
    await canvas();
    const original=await view();
    const standing=await noDetent();

    const basis=page.locator("#at-rest-native-basis");
    await open(basis);
    await basis.locator("[data-basis]").waitFor({state:"attached"});
    const helicalMotion=name=>basis.locator(`[data-helical="${name}"]`);
    const station=page.locator("#at-rest-helical-station");
    await button(helicalMotion("previous"));
    await station.getByText("The signed station interval ends here.").waitFor();
    await button(helicalMotion("next"));
    await station.getByText(/^Station 1/).waitFor();
    await button(helicalMotion("previous"));
    await station.getByText(/^Station 0/).waitFor();
    await button(helicalMotion("return"));
    await station.getByText("Returned to the entering Regard.").waitFor();
    await button(basis.locator(":scope > summary"));
    assert.deepEqual(await noDetent(),standing);

    await open(panel);
    await chart("A");
    if (entered==="B") {
      await button(action("B"));
      await chart("B");
    }
    const first=await snapshot();
    const localOrigin = authoredSource(first);
    authoring[entered]=localOrigin;
    assert.notDeepEqual(first.zero.lower.native_mouth,first.zero.upper.native_eye);
    assert.deepEqual(first.ordinary,standing);
    const filed = await view();
    await page.locator("#at-rest-canvas").press("ArrowRight");
    await page.waitForFunction(before=>document.querySelector("#at-rest-aperture").dataset.view!==before,filed);
    const edited = await view();
    assert.deepEqual(await noDetent(),standing);

    const opposite=entered==="A"?"B":"A";
    await button(action(opposite));
    await chart(opposite);
    const across=await snapshot();
    assert.notDeepEqual(across.zero.lower.native_mouth,first.zero.lower.native_mouth);
    assert.deepEqual(across.ordinary,standing);

    await button(action(entered));
    await chart(entered);
    const back=await snapshot();
    assert.deepEqual(back.zero,first.zero);
    assert.deepEqual(back.cage,first.cage);
    assert.deepEqual(back.ordinary,standing);
    const reentry=await view();
    await button(action("return"));
    await page.waitForFunction(before=>document.querySelector("#at-rest-aperture").dataset.view===before,original);
    assert.deepEqual(await noDetent(),standing);

    await page.reload({waitUntil:"domcontentloaded"});
    await connected();
    await canvas();
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build);
    await noDetent();
    const reloadedAtNinth=await page.locator("#at-rest-aperture").getAttribute("data-selected")==="ninth-perch";
    if (!reloadedAtNinth) {
      await open(page.locator("#at-rest-things"));
      await button(page.locator("#at-rest-choice-ninth-perch"));
      await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor();
    }
    await open(panel);
    await chart("A");
    if (entered==="B") {
      await button(action("B"));
      await chart("B");
    }
    const reloaded=await snapshot();
    assert.deepEqual(reloaded.zero.lower,first.zero.lower);
    assert.deepEqual(reloaded.cage.authored,first.cage.authored);
    assert.deepEqual(authoredSource(reloaded),localOrigin);
    assert.deepEqual(errors,[]);
    return {chart_start:entered,input:entered==="A"?"pointer":"touch",returned_chart:entered,
      measured_edited_yaw:JSON.parse(edited).yaw, measured_reentry_yaw:JSON.parse(reentry).yaw,
      settled_view:true, held_owner_state:true, reloaded_lower_zero:true, reloaded_authored_readback_equal:true, reloaded_at_ninth:reloadedAtNinth,
      detents:0, native_station_preview_returned:true, authored_source_present:localOrigin!==null, candidate_packet_present:!!first.stage,
      acquired_material:false, elected_line:false};
  } finally {
    await context.close();
  }
}

try {
  results.push(await witness(teacher,"A"),await witness(pupil,"B"));
  await writeFile(output,JSON.stringify({build,synthetic:true,two_profiles:true,
    distinct_loaded_authored_source:!!authoring.A&&!!authoring.B&&JSON.stringify(authoring.A)!==JSON.stringify(authoring.B),
    sessions:results},null,2)+"\n");
  console.log(`Verified both independent owner-local chart cycles, settled Return and reload · ${build}`);
} finally {
  await browser.close();
}
