import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const {chromium}=await import(process.env.ATLAS_PLAYWRIGHT??"playwright");
const atlas=process.env.COMPOSITION_ATLAS??"http://127.0.0.1:4212/docs/architecture/inspectioning/one-working-machine/composition.html";
const app=process.env.COMPOSITION_APP??"http://127.0.0.1:4214";
const snapshot=JSON.parse(readFileSync(new URL("composition.json",import.meta.url)));
const browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH});
const get=(page,id)=>page.locator("#conjoint-"+id);
const click=(page,id)=>get(page,id).click();
const shape=(page,id)=>get(page,"geometry").locator(`[data-thing="${id}"]`);
const label=(page,id)=>get(page,"inscriptions").locator(`[data-thing="${id}"]`);
const selected=(page,id)=>get(page,"thing").selectOption(id);
const view=(page)=>get(page,"scene").evaluate(el=>({...el.dataset}));
const exact=async page=>JSON.parse(await get(page,"readback").locator("pre").textContent());
const choosePose=(page,id)=>get(page,"pose").selectOption(id);
const near=(actual,expected,tolerance=1e-8)=>actual.every((n,i)=>Math.abs(n-expected[i])<tolerance);

async function open(url,options={}) {
  const page=await browser.newPage({viewport:{width:1440,height:1100},...options});
  const errors=[], writes=[];
  page.on("pageerror",error=>errors.push(error.message));
  page.on("request",req=>{if (!["GET","HEAD"].includes(req.method())) writes.push(req.method()+" "+req.url());});
  assert.equal((await page.goto(url)).status(),200,url);
  await get(page,"scene").waitFor();
  assert.equal((await view(page)).revision,snapshot.revision);
  return {page,errors,writes};
}

async function pointOnCup(page) {
  const cup=shape(page,"cup").locator("circle");
  await cup.scrollIntoViewIfNeeded();
  const {x,y,width,height}=await cup.boundingBox();
  const targets=[[0,0],[-.2,0],[.2,0],[0,.2],[0,-.2]].map(([u,v])=>
    [x+(.5+u)*width,y+(.5+v)*height]);
  const found=await page.evaluate(points=>points.find(([x,y])=>
    document.elementFromPoint(x,y)?.closest("[data-thing]")?.dataset.thing==="cup"),targets);
  assert.ok(found,"Cup is directly pointer-addressable");
  return found;
}

async function inscriptions(page) {
  await click(page,"return");
  assert.equal(await get(page,"labels-hover").getAttribute("aria-pressed"),"true");
  await get(page,"surface").selectOption("wire");
  await selected(page,"cup");
  await click(page,"focus");
  await click(page,"isolate");
  await click(page,"labels-all");
  assert.ok(await label(page,"cup").isVisible());
  await click(page,"labels-off");
  assert.equal(await get(page,"inscriptions").locator("[data-thing]").count(),0,"VWR-25 OFF clears all overlaid Inscriptionings");
  assert.ok(await shape(page,"cup").locator("circle").isVisible(),"VWR-25 OFF preserves underlying geometry");
  await click(page,"restore");
  await selected(page,"seat");
  const [x,y]=await pointOnCup(page);
  await page.mouse.click(x,y);
  assert.equal((await view(page)).selected,"cup","VWR-25 geometry selection works without labels");
  await click(page,"labels-hover");
  const [hx,hy]=await pointOnCup(page);
  await page.mouse.move(hx,hy);
  assert.ok(await label(page,"cup").isVisible(),"VWR-26 hover reveals attached Inscriptioning");
  assert.ok(await shape(page,"cup").evaluate(node=>node.classList.contains("is-regarded")),"VWR-26 hover lights geometry");
  await page.mouse.move(1,1);
  assert.equal(await label(page,"cup").count(),0,"VWR-26 pointer departure withdraws temporary label");
  await click(page,"labels-preview");
  assert.ok(await label(page,"cup").isVisible());
  await click(page,"labels-retain");
  await selected(page,"neck");
  await click(page,"labels-retain");
  assert.ok(await label(page,"cup").isVisible()&&await label(page,"neck").isVisible(),"VWR-27 comparative retention");
  await selected(page,"cup");
  await get(page,"retained").getByRole("button",{name:"Dismiss Rear Sounding Cup"}).click();
  assert.equal((await view(page)).selected,"cup","VWR-27 dismiss keeps Thing identity");
  assert.equal(await label(page,"cup").count(),0);
  await click(page,"approach");
  await click(page,"withdraw");
  await click(page,"plus");
  await get(page,"scene").press("Shift+ArrowRight");
  assert.equal(await get(page,"labels-hover").getAttribute("aria-pressed"),"true");
  assert.ok(await get(page,"retained").getByRole("button",{name:/Dismiss Neck/}).isVisible(),"retained Thing survives geometry redraw");
  await selected(page,"neck");
  await click(page,"focus");
  assert.ok(await label(page,"neck").isVisible(),"retained label recovers on returning to its geometry");
  await selected(page,"cup");
  await click(page,"focus");
  await click(page,"labels-all");
  assert.ok(await label(page,"cup").isVisible());
  await choosePose(page,"withheld");
  await click(page,"labels-off");
  await click(page,"play");
  await page.waitForFunction(()=>document.getElementById("conjoint-scene")?.dataset.pose==="return-material");
  await click(page,"play");
  await get(page,"scene").press("ArrowRight");
  assert.equal(await get(page,"labels-off").getAttribute("aria-pressed"),"true");
  assert.equal(await get(page,"inscriptions").locator("[data-thing]").count(),0);
  assert.equal((await view(page)).pose,"return-material");
  await click(page,"return");
}

async function architecture(page) {
  await click(page,"principal");
  for (const id of ["pp-computer","quadrangling"]) {
    assert.equal(await shape(page,id).locator("polygon").count(),6,id+" rendered six finite faces");
    assert.ok(await shape(page,id).evaluate(el=>Number(getComputedStyle(el.querySelector("polygon")).fillOpacity)>0));
  }
  assert.equal(await shape(page,"table").locator("polygon").count(),128,"Table finite annulus and bore surfaces");
  assert.equal(await shape(page,"table-supports").locator("circle").count(),4,"Four independently inspectable support markers");
  assert.equal(await shape(page,"table-camera").count(),1);
  await get(page,"surface").selectOption("wire");
  assert.equal(await shape(page,"quadrangling").locator("polygon").count(),0);
  assert.equal(await shape(page,"quadrangling").locator("polyline").count(),6);
  await click(page,"ledger-open");
  const ledger=get(page,"ledger");
  assert.ok(await ledger.isVisible());
  await ledger.getByRole("combobox",{name:"Architectural standing"}).selectOption("Missing");
  assert.match(await ledger.textContent(),/Four surveyed Table footings/);
  await ledger.getByRole("combobox",{name:"Architectural standing"}).selectOption("Furnished");
  await ledger.getByRole("searchbox").fill("AI:pp-computer");
  await ledger.locator('[id="ledger-AI:pp-computer"] summary').click();
  await ledger.getByRole("button",{name:"Regard this Thing"}).click();
  assert.equal((await view(page)).selected,"pp-computer","Ledger navigates to rendered geometry");
  await click(page,"ledger-current");
  assert.ok(await ledger.locator('[id="ledger-AI:pp-computer"]').evaluate(el=>el.open));
  await ledger.getByRole("combobox",{name:"Ledger record type"}).selectOption("relations");
  await ledger.getByRole("searchbox").fill("AR-10");
  await ledger.locator("#ledger-AR-10 summary").click();
  await ledger.getByRole("button",{name:"Inspect Relationing"}).click();
  assert.equal(await get(page,"relation").locator("polyline").count(),4,"Rendered directed corner-to-circle relation");
  assert.match(await get(page,"readback").textContent(),/AR-10/);
  await click(page,"return");
}

async function optics(page) {
  await click(page,"postures");
  await selected(page,"human-bearing");
  const first=await exact(page);
  await get(page,"scene").press("ArrowRight");
  await selected(page,"human-bearing");
  const after=await exact(page);
  assert.deepEqual(after.details.origin,first.details.origin,"VWR-29 bearing origin independent of external Viewer");
  assert.deepEqual(after.details.direction,first.details.direction,"VWR-29 bearing direction independent of external Viewer");
  assert.ok(await shape(page,"human-bearing").locator("polyline").count()>1,"visible arrowhead");
  const guards=[];
  for (const id of ["clasping","un-clasping","common-onward"]) {
    await choosePose(page,id);
    await selected(page,"table-camera");
    guards.push((await exact(page)).anchor);
    await selected(page,"human-bearing");
    assert.ok((await exact(page)).details.posture);
  }
  assert.ok(guards.every(anchor=>near(anchor,[6,6,-2])),"VWR-30 Camera invariant through embodied Regarding");
  await choosePose(page,"un-clasping");
  await selected(page,"human-bearing");
  assert.notDeepEqual((await exact(page)).details.direction,first.details.direction,"Embodied PIVOTING changes the bearing");
  await click(page,"human-bearing-toggle");
  assert.equal(await shape(page,"human-bearing").count(),0);
  await click(page,"human-bearing-toggle");
  await choosePose(page,"clasping");
  await selected(page,"regarding-ray");
  const ray=await exact(page);
  await selected(page,"illumination-ray");
  const light=await exact(page);
  assert.notDeepEqual(light.details.origin,ray.details.origin,"VWR-31 independent illumination origin");
  assert.notDeepEqual(light.details.direction,ray.details.direction,"VWR-31 independent illuminating bearing");
  const witness=get(page,"readback").locator("dt").filter({hasText:"beyond-native-monitor"}).locator("xpath=following-sibling::dd[1]");
  assert.match(await witness.textContent(),/Occluded FROM Eye · Eye cb:glass/,"VWR-32 known obstruction must refuse geometric visibility");
  assert.match(await get(page,"readback").textContent(),/Illuminated · unavailable FROM Eye/);
  await get(page,"alternative").selectOption("oblique");
  assert.notEqual((await exact(page)).details.raySeparation,light.details.raySeparation);
  assert.equal((await view(page)).material,snapshot.material.id,"VWR-18 redraw preserves held material");
  await click(page,"return");
}

async function corners(page) {
  await click(page,"corners");
  await click(page,"labels-off");
  await selected(page,"corner-reference");
  const reference=await exact(page);
  assert.match(await get(page,"readback").textContent(),/0.62132/);
  await click(page,"corner-reference");
  assert.equal(await shape(page,"corner-reference").count(),0);
  assert.equal(await shape(page,"corner-particular").count(),1);
  await click(page,"corner-reference");
  await click(page,"corner-particular");
  assert.equal(await shape(page,"corner-particular").count(),0);
  await click(page,"corner-particular");
  await click(page,"corner-measures");
  assert.equal(await shape(page,"corner-radial").locator("polyline").count(),4);
  await selected(page,"corner-particular");
  const rigid=await exact(page);
  await get(page,"scene").press("ArrowLeft");
  await selected(page,"corner-particular");
  assert.deepEqual((await exact(page)).paths,rigid.paths,"VWR-34 external Viewing cannot substitute for particular geometry");
  await get(page,"alternative").selectOption("transverse");
  assert.notDeepEqual((await exact(page)).paths,rigid.paths);
  await selected(page,"corner-reference");
  assert.deepEqual((await exact(page)).paths,reference.paths);
  await click(page,"overhead");
  assert.equal(+(await view(page)).distance,3);
  await click(page,"plus");
  const magnification=(await view(page)).zoom;
  for (const height of ["1","2","3","4"]) {
    await get(page,"height").selectOption(height);
    const data=await view(page);
    assert.equal(+data.distance,+height);
    assert.equal(data.zoom,magnification,"height has independent magnification");
  }
  await selected(page,"table-camera");
  assert.ok(near((await exact(page)).anchor,[6,6,-2]),"height comparison leaves fixed THREE reference");
  assert.equal(await get(page,"inscriptions").locator("[data-thing]").count(),0);
}

async function grounds(page) {
  await click(page,"groundward");
  assert.equal(await shape(page,"landinging").locator("polyline").count(),8,"Eight rendered Groundward rim sectors");
  assert.equal(await shape(page,"table").locator("polygon").count(),128,"Separate circular Table at its own datum");
  await selected(page,"landinging");
  const ground=(await exact(page)).anchor;
  await selected(page,"table");
  assert.notDeepEqual((await exact(page)).anchor,ground);
  await selected(page,"table-six-wedging");
  assert.match(await get(page,"readback").textContent(),/1.5 extent to each side/);
  await selected(page,"standing-sector-8");
  assert.equal(await shape(page,"standing-sector-8").locator("polyline").count(),1);
  await click(page,"return");
}
const tests={inscriptions,architecture,optics,corners,grounds};
try {
  const focus=process.argv[2];
  const first=await open(atlas);
  if (focus) await tests[focus](first.page);
  else {
    for(const test of Object.values(tests)) await test(first.page);
    const pair=await Promise.all(["ft","tf"].map(role=>open(app+"/workshop/conjoint/"+role)));
    for(const run of pair) {
      await get(run.page,"authority").filter({hasText:"Shared Repo revision confirmed"}).waitFor();
      for(const test of Object.values(tests)) await test(run.page);
      assert.deepEqual(run.errors,[]);
      assert.deepEqual(run.writes,[]);
    }
    assert.equal((await view(pair[0].page)).revision,(await view(pair[1].page)).revision);
    assert.equal(await get(pair[0].page,"shared").textContent(),await get(pair[1].page,"shared").textContent());
    const independent=await view(pair[1].page);
    await click(pair[0].page,"approach");
    assert.deepEqual(await view(pair[1].page),independent);
    const mobile=await open(atlas+"?inspection=posture",{viewport:{width:390,height:844},isMobile:true,hasTouch:true});
    await click(mobile.page,"labels-off");
    await selected(mobile.page,"cup");
    await click(mobile.page,"focus");
    await click(mobile.page,"isolate");
    await shape(mobile.page,"cup").locator("circle").tap();
    assert.equal((await view(mobile.page)).selected,"cup");
    await click(mobile.page,"labels-hover");
    await click(mobile.page,"labels-preview");
    assert.ok(await label(mobile.page,"cup").isVisible());
    assert.ok(await mobile.page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));
  }
  assert.deepEqual(first.errors,[]);
  assert.deepEqual(first.writes,[]);
  console.log(focus ? "Focused second-composition browser gate passed · "+focus :
    "Actual Atlas, FT and TF passed visible architecture, Ledger, labels OFF/HOVER/ALL, optics, addendum, 390px touch and unchanged shared readback.");
} finally { await browser.close(); }
