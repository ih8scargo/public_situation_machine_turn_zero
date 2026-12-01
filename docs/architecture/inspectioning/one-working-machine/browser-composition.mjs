import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const {chromium}=await import(process.env.ATLAS_PLAYWRIGHT??"playwright");
const atlas=process.env.COMPOSITION_ATLAS??"http://127.0.0.1:4212/docs/architecture/inspectioning/one-working-machine/composition.html";
const app=process.env.COMPOSITION_APP??"http://127.0.0.1:4214";
const snapshot=JSON.parse(readFileSync(new URL("composition.json",import.meta.url)));
const browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH});
const element=(p,id)=>p.locator("#conjoint-"+id);
const geometry=(p,id)=>element(p,"geometry").locator(`[data-thing="${id}"]`);
const inscription=(p,id)=>element(p,"inscriptions").getByRole("button",{name:snapshot.things.find(t=>t.id===id).name,exact:true});
const readback=p=>element(p,"readback");
const view=p=>element(p,"scene").evaluate(node=>({...node.dataset}));
const chosen=p=>element(p,"selected-name").textContent();
const choose=(p,id)=>element(p,"thing").selectOption(id);
const pose=(p,id)=>element(p,"pose").selectOption(id);
const click=(p,id)=>element(p,id).click();

async function load(target, options={}) {
  const page=await browser.newPage({viewport:{width:1440,height:1080},...options});
  const errors=[],writes=[];
  page.on("pageerror",e=>errors.push(e.message));
  page.on("request",r=>{if (!["GET","HEAD"].includes(r.method())) writes.push(r.method()+" "+r.url());});
  assert.equal((await page.goto(target)).status(),200,target);
  await element(page,"scene").waitFor();
  assert.equal((await view(page)).revision,snapshot.revision);
  return {page,errors,writes};
}
async function focusedCup(page) {
  await click(page,"labels-all");
  await choose(page,"cup");
  await click(page,"focus");
  await click(page,"isolate");
  assert.equal(await geometry(page,"cup").count(),1,"registered Cup geometry");
  assert.equal(await inscription(page,"cup").isVisible(),true,"VWR-19 · missing attached Sounding Cup Inscriptioning");
  assert.match(await inscription(page,"cup").textContent(),/Rear Sounding Cup/);
  const attached=await inscription(page,"cup").locator("line").getAttribute("x1");
  assert.ok(Number.isFinite(Number(attached)),"visible leader attached to Cup");
}
async function direct(page) {
  await click(page,"restore");
  await element(page,"surface").selectOption("wire");
  await choose(page,"cup");
  await click(page,"focus");
  await click(page,"labels-off");
  await choose(page,"seat");
  const point=geometry(page,"cup").locator("circle");
  await point.scrollIntoViewIfNeeded();
  const box=await point.boundingBox();
  const x=box.x+box.width/2,y=box.y+box.height/2;
  const target=await page.evaluate(([x,y])=>document.elementFromPoint(x,y)?.closest("[data-thing]")?.dataset.thing,[x,y]);
  assert.equal(target,"cup","direct geometry pointer reaches the Cup");
  await page.mouse.click(x,y);
  assert.equal((await view(page)).selected,"cup","VWR-20 · direct geometry did not select the Cup");
  assert.equal(await chosen(page),"Rear Sounding Cup","VWR-24 · OUT-Reading-Menting does not correspond to the Cup");
  assert.match(await readback(page).textContent(),/atlas:thing\/cup/);
  await click(page,"labels-all");
  assert.equal(await inscription(page,"cup").isVisible(),true,"VWR-19 · missing attached Sounding Cup Inscriptioning");
  assert.ok(await geometry(page,"cup").evaluate(el=>parseFloat(getComputedStyle(el.querySelector("circle")).strokeWidth)>=3));
  const highlight=await inscription(page,"cup").locator("rect").evaluate(el=>getComputedStyle(el).fill);
  assert.equal(highlight,"rgb(249, 230, 141)","visible attached label LIGHTS UP");
  await choose(page,"seat");
  await inscription(page,"cup").press("Enter");
  assert.equal(await chosen(page),"Rear Sounding Cup","keyboard Inscriptioning selects Thing");
}

async function rich(page) {
  await click(page,"return");
  await pose(page,"closure");
  await choose(page,"interim-tail");
  await click(page,"focus");
  const before=await view(page);
  const frozen=await readback(page).textContent();
  await click(page,"approach");
  const closer=await view(page);
  assert.ok(+closer.distance<+before.distance);
  assert.notEqual(closer.eye,before.eye);
  await click(page,"plus");
  const enlarged=await view(page);
  assert.ok(+enlarged.zoom>+closer.zoom);
  assert.equal(enlarged.eye,closer.eye);
  await click(page,"minus");
  assert.ok(+(await view(page)).zoom<+enlarged.zoom);
  await click(page,"withdraw");
  const scene=element(page,"scene");
  await scene.focus();
  let total=0, last=+(await view(page)).yaw;
  for(let i=0;i<38;i++) {
    await scene.press("ArrowRight");
    const yaw=+(await view(page)).yaw;
    total+=((yaw-last+540)%360)-180;
    last=yaw;
  }
  assert.ok(total>360,"full keyboard circuit");
  for(let i=0;i<5;i++) await scene.press("ArrowDown");
  assert.ok(+(await view(page)).pitch>0);
  for(let i=0;i<10;i++) await scene.press("ArrowUp");
  assert.ok(+(await view(page)).pitch<0);
  await scene.press("Shift+ArrowLeft");
  assert.notEqual((await view(page)).pan,before.pan);
  for(const projection of ["plan","section","front","volume"]) await element(page,"projection").selectOption(projection);
  await click(page,"isolate");
  assert.equal(await element(page,"geometry").locator("[data-thing]").count(),1);
  await click(page,"restore");
  assert.ok(await element(page,"geometry").locator("[data-thing]").count()>1);
  await click(page,"home");
  assert.equal((await view(page)).center,snapshot.center.join(","));
  assert.equal(await readback(page).textContent(),frozen,"Viewing preserves pose, identity and signed values");
  await pose(page,"withheld");
  assert.match(await element(page,"pose-note").textContent(),/WITHIN WEDGING/);
  await element(page,"alternative").selectOption("native");
  assert.match(await element(page,"pose-note").textContent(),/intersection/);
  await element(page,"speed").selectOption("slow");
  await click(page,"play");
  await page.waitForFunction(()=>document.getElementById("conjoint-scene")?.dataset.pose==="return-material");
  await click(page,"play");
  const paused=await view(page);
  await click(page,"focus");
  const beforeWheel=await view(page);
  await element(page,"scene").scrollIntoViewIfNeeded();
  const bounds=await scene.boundingBox();
  await page.mouse.move(bounds.x+bounds.width/2,bounds.y+bounds.height/3);
  await page.mouse.wheel(0,-160);
  await page.waitForFunction(distance=>+document.getElementById("conjoint-scene").dataset.distance<distance,+beforeWheel.distance);
  assert.equal((await view(page)).pose,paused.pose);
  assert.equal((await view(page)).selected,paused.selected);
  await click(page,"return");
}
async function coverRegistry(page) {
  const ids=new Set(snapshot.things.map(t=>t.id));
  assert.equal(ids.size,snapshot.things.length);
  assert.equal(await element(page,"thing").locator("option").count(),ids.size);
  assert.equal(await element(page,"pose").locator("option").count(),snapshot.poses.length);
  await click(page,"labels-all");
  for(const item of snapshot.things) {
    await choose(page,item.id);
    await click(page,"focus");
    await click(page,"isolate");
    assert.ok(await geometry(page,item.id).locator("circle, polyline").count(),item.id);
    assert.equal(await inscription(page,item.id).isVisible(),true,item.id+" attached Inscriptioning");
    assert.equal(await chosen(page),item.name);
    assert.match(await readback(page).textContent(),new RegExp("atlas:thing/"+item.id));
    await click(page,"restore");
  }
  await choose(page,"fold");
  await click(page,"focus");
  await click(page,"home");
  assert.equal(await chosen(page),"HERE Square · folding witness");
  assert.equal((await view(page)).center,snapshot.center.join(","));
  assert.equal(await geometry(page,"world").count(),1);
  for(const item of snapshot.poses) {
    await pose(page,item.id);
    assert.equal(await element(page,"pose-heading").textContent(),item.label);
    assert.equal((await view(page)).pose,item.id);
  }
  await click(page,"return");
}
async function touch(target) {
  const {page}=await load(target,{viewport:{width:390,height:844},isMobile:true,hasTouch:true});
  const scene=element(page,"scene");
  await pose(page,"closure");
  await choose(page,"interim-tail");
  await click(page,"focus");
  await scene.scrollIntoViewIfNeeded();
  await click(page,"isolate");
  await click(page,"labels-all");
  await inscription(page,"interim-tail").tap();
  assert.equal(await chosen(page),"Interim Tail of String");
  const before=await view(page);
  const chrome=await page.context().newCDPSession(page);
  const {x,y,width,height}=await scene.boundingBox();
  const a=x+width/2,b=y+height/2;
  const dispatch=(type,points)=>chrome.send("Input.dispatchTouchEvent",{type,touchPoints:points.map(([x,y],id)=>({x,y,id}))});
  await dispatch("touchStart",[[a-20,b],[a+20,b]]);
  await dispatch("touchMove",[[a-57,b],[a+57,b]]);
  await dispatch("touchEnd",[]);
  const closer=await view(page);
  assert.ok(+closer.distance<+before.distance);
  await dispatch("touchStart",[[a-57,b],[a+57,b]]);
  await dispatch("touchMove",[[a-20,b],[a+20,b]]);
  await dispatch("touchEnd",[]);
  assert.ok(+(await view(page)).distance>+closer.distance);
  await dispatch("touchStart",[[a,b]]);
  await dispatch("touchMove",[[a+50,b+22]]);
  await dispatch("touchEnd",[]);
  const after=await view(page);
  assert.notEqual(after.yaw,before.yaw);
  assert.equal(after.pose,before.pose);
  assert.equal(after.selected,before.selected);
  assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));
  await page.close();
}

try {
  const atlasRun=await load(atlas);
  const page=atlasRun.page;
  const baseline=await view(page);
  const initial=await element(page,"geometry").innerHTML();
  await focusedCup(page);
  await direct(page);
  if (!process.argv.includes("--focused-gate")) {
    await rich(page);
    await coverRegistry(page);
    assert.deepEqual(await view(page),baseline);
    assert.equal(await element(page,"geometry").innerHTML(),initial);
    await touch(atlas);
    const pair=await Promise.all(["ft","tf"].map(role=>load(app+"/workshop/conjoint/"+role)));
    for(const {page:live} of pair) {
      await element(live,"authority").filter({hasText:"Shared Repo revision confirmed"}).waitFor();
      await focusedCup(live);
      await direct(live);
      await rich(live);
      await choose(live,"letter");
    }
    const [ft,tf]=pair.map(run=>run.page);
    assert.match(await element(ft,"direction").textContent(),/FT · ZERO TOWARD NINE/);
    assert.match(await element(tf,"direction").textContent(),/TF · NINE TOWARD ZERO/);
    assert.equal(await chosen(ft),await chosen(tf));
    assert.equal(await element(ft,"shared").textContent(),await element(tf,"shared").textContent());
    const coordinates=async p=>JSON.parse(await readback(p).locator("pre").textContent());
    const a=await coordinates(ft), b=await coordinates(tf);
    const origin=snapshot.reciprocalOrigin;
    const reverse=([x,y,z])=>[2*origin[0]-x,y,2*origin[2]-z];
    assert.deepEqual(a.anchor,b.anchor);
    reverse(a.roleAnchor).forEach((value,i)=>assert.ok(Math.abs(value-b.roleAnchor[i])<1e-10));
    assert.deepEqual(a.roleBasis.map(([x,y,z])=>[-x||0,y,-z||0]),b.roleBasis.map(axis=>axis.map(n=>n||0)));
    const untouched=await view(tf);
    await click(ft,"focus");
    await click(ft,"approach");
    assert.deepEqual(await view(tf),untouched);
    await tf.evaluate(()=>window.liveSocket.disconnect());
    await element(tf,"authority").filter({hasText:"Disconnected"}).waitFor();
    await tf.evaluate(()=>window.liveSocket.connect());
    await element(tf,"authority").filter({hasText:"Shared Repo revision confirmed"}).waitFor();
    await tf.reload();
    await element(tf,"authority").filter({hasText:"Shared Repo revision confirmed"}).waitFor();
    await choose(tf,"letter");
    assert.equal(await chosen(ft),await chosen(tf));
    assert.equal((await view(tf)).revision,(await view(ft)).revision);
    for (const run of pair) {
      assert.deepEqual(run.errors,[]);
      assert.deepEqual(run.writes,[]);
    }
    await Promise.all(["ft","tf"].map(role=>touch(app+"/workshop/conjoint/"+role)));
    console.log("Atlas registry and all poses, FT/TF shared snapshot, reciprocal chart, reconnect/reselect, frozen touch and exact Return passed.");
  } else {
    console.log("Visible Inscriptioning, geometry selection, LIGHTING UP and corresponding readback gate passed.");
  }
  assert.deepEqual(atlasRun.errors,[]);
  assert.deepEqual(atlasRun.writes,[]);
} finally { await browser.close(); }
