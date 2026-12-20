// Run only with Rod and matching isolated thirtieth build, fresh synthetic fixtures.
// Mode wall uses gobbs_here_engaging_fixture.exs (second, saved TWO).
// Mode pair uses gobbs_paired_bar_fixture.exs. No sweep or acquisition.
import {readFileSync} from "node:fs"
import {spawnSync} from "node:child_process"
const mode=process.argv[2]
if(!["wall","pair"].includes(mode))throw Error("Choose wall or pair")
const wall=mode==="wall"
let program=readFileSync("test/browser/"+(wall?"gobbs_seated_wall_facing":"gobbs_paired_bar")+".mjs","utf8")
function after(key,body){
  if(program.split(key).length!==2)throw Error("Unexpected checkpoint: "+key)
  program=program.replace(key,key+"\n"+body)
}
const observer=`
  await page.evaluate(()=>{
    const output=document.querySelector("#at-rest-detent")
    if(!output || output.textContent.trim())throw Error("unexpected startup indication")
    window.headClicks=0
    new MutationObserver(rows=>{for(const row of rows)window.headClicks+=row.addedNodes.length})
      .observe(output,{childList:true})
  })`
if(!wall){
  after("const prior=await snapshot()",observer+`
    assert.ok(await el("on-on-reciprocal").isDisabled())`)
  after("await waitPair(l,r)",`
    assert.ok(await el("on-on-reciprocal").isDisabled())
    assert.equal((await read()).pair.side,"A")`)
  after("assert.equal((await read()).readback.station,1)",`
    const signed=async side=>{
      await el("on-on-reciprocal").press("Enter")
      await page.waitForFunction(side=>JSON.parse(document.querySelector("#at-rest-aperture").dataset.architectureReading).readback?.side===side,side)
      const step=(await read()).readback
      assert.equal(step.station,1)
      assert.equal(step.fold,9)
    }
    await signed("B")
    await signed("A")`)
  after('await el("on-on-sound").and(page.locator(":disabled")).waitFor()',`
    assert.equal(await page.evaluate(()=>window.headClicks),0)
    assert.ok(await el("on-on-reciprocal").isDisabled())`)
}else{
  program=program.replace("fixture.visitor","fixture.second")
  const stop=program.indexOf("  const harbor = page.locator")
  if(stop<0)throw Error("unexpected course")
  program=program.slice(0,stop)
  after("const unelected = await local(\"A\")",observer)
  program+=`
  console.log("Saved FOUR, foreign and order refusals, A/B/A, held passage and nil Gauge arrival passed",layout)
  const architecture=page.locator("#at-rest-architecture")
  const arch=(key,v)=>architecture.locator('[data-architecture="'+key+'"]'+(v?'[data-value="'+v+'"]':'')).filter({visible:true})
  const use=(key,v)=>press(arch(key,v))
  const aperture=page.locator("#at-rest-aperture")
  const read=async()=>JSON.parse(await aperture.getAttribute("data-architecture-reading"))
  const gauge=async()=>JSON.parse(await aperture.getAttribute("data-furnishing-reading"))
  const held=await view()
  await open(architecture)
  await use("open","framing")
  await use("furnishing-open","gauge")
  await page.waitForFunction(()=>JSON.parse(document.querySelector("#at-rest-aperture").dataset.furnishingReading||"null")?.mode==="gauge")
  const start=await gauge()
  await use("furnishing-gauge","down")
  assert.equal((await gauge()).controls.address,11)
  await use("furnishing-gauge","up")
  assert.deepEqual(await gauge(),start)
  await use("furnishing-gauge","roof")
  assert.match((await gauge()).status,/Finite Wall miss/)
  await use("furnishing-gauge","roof-return")
  assert.deepEqual(await gauge(),start)
  await use("furnishing-return")
  console.log("Gauge address, roof miss and Return passed",layout)
  await use("framing-panel","diorama")
  const atlas=async()=> (await read()).atlas
  const entering=await view()
  await use("atlas-focus","fold")
  await use("atlas-motion","wall")
  const initial=await atlas()
  assert.equal(initial.count,25)
  let unique=new Set()
  for(let i=0;i<25;i++){
    const m=await atlas()
    assert.equal(m.index,i)
    const hit=m.note.match(/L\\/R (-?\\d+) \\/ (-?\\d+)/)
    assert.ok(hit)
    unique.add(hit[0])
    if(build.startsWith("08ccc453")){
      const l=Number(hit[1]),r=Number(hit[2])
      const station=Math.max(Math.abs(l),Math.abs(r))
      assert.ok(m.note.includes(station>3?"MISS beyond Bar":station===3?"Bar end":"inside Bar"))
      assert.ok(m.note.includes(l===r?"H → S reversed face":"rectangular test withheld"))
      assert.match(m.note,/WIDTH unelected.*A04.*0.816326531.*Road arrival unbound/)
      assert.ok(m.note.includes("Projected span 4.000 → "+(4+.4*(r-l)).toFixed(3)))
    }
    if(i===4||i===22){
      await use("side")
      assert.notEqual((await atlas()).chart,m.chart)
      assert.equal((await atlas()).index,i)
      await use("side")
      assert.deepEqual(await atlas(),m)
    }
    await use("atlas-step","1")
  }
  assert.deepEqual(await atlas(),initial)
  console.log("Wall stops and distinct L/R pairs",25,unique.size,layout)
  await use("atlas-return")
  assert.deepEqual(await view(),entering)
  if(layout==="pointer"){
    await use("atlas-focus","pairs")
    const zero=await atlas()
    assert.match(zero.note,/Upper 0 .*MISS.*Lower 96 .*HIT.*0.201520913.*0.224334601.*0.775665399.*0.798479087/)
    await use("side")
    assert.notEqual((await atlas()).chart,zero.chart)
    await use("side")
    assert.deepEqual(await atlas(),zero)
    await use("atlas-return")
    assert.deepEqual(await view(),entering)
    console.log("96 and control 0, reverse and return")
    await use("framing-seat")
    const seat=(await read()).seat
    await use("seat-receiver","0")
    await page.waitForFunction(()=>JSON.parse(document.querySelector("#at-rest-aperture").dataset.architectureReading).seat?.reference)
    const wallPanel2=page.locator("#at-rest-wall-panel")
    await open(wallPanel2)
    const out=wallPanel2.locator("#at-rest-wall-result")
    await use("wall-read")
    assert.match(await out.textContent(),/Reliable Wall interior/)
    await wallPanel2.locator('[data-wall="u"]').fill("0")
    await wallPanel2.locator('[data-wall="v"]').fill("4")
    await use("wall-read")
    assert.match(await out.textContent(),/Reliable Wall boundary/)
    await use("side")
    assert.match(await out.textContent(),/B target/)
    await use("side")
    const saved=await aperture.getAttribute("data-view")
    await use("wall-frame")
    await page.waitForFunction(()=>document.querySelector("#at-rest-wall-locator").textContent.startsWith("Target in frame"))
    await use("wall-frame")
    await page.waitForFunction(v=>document.querySelector("#at-rest-aperture").dataset.view===v,saved)
    await use("wall-clear")
    await use("seat-return")
    assert.deepEqual((await read()).seat,seat)
    console.log("Wall interior, boundary, B target, camera and Seat restored")
  }
  await use("return")
  assert.deepEqual(await view(),held)
  assert.equal(await page.evaluate(()=>window.headClicks),0)
  assert.deepEqual(errors,[])
  console.log("Holding, receiver, camera returned, silent",layout)
} finally {await browser.close()}`
}
const run=spawnSync(process.execPath,["--input-type=module"],{input:program,stdio:["pipe","inherit","inherit"],env:{...process.env,PSM_SEATED_FIXTURE:process.env.PSM_HERE_FIXTURE}})
process.exitCode=run.status??1
