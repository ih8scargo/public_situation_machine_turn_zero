import assert from "node:assert/strict"
import expected from "../../../../../constitutional-invariants/seventh-lanterning-expectations.json" with {type:"json"}

const {chromium}=await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM})
const phoenixMode=process.argv.includes("--phoenix")
const ordinary=process.env.STEERING_URL || "http://127.0.0.1:4216/"
const phoenix=process.env.SEVENTH_PHOENIX_URL || "http://127.0.0.1:4557/workshop/diorama-at-rest"

async function withPage(viewport,hasTouch,operation) {
  const context=await browser.newContext({viewport,hasTouch,isMobile:hasTouch,reducedMotion:"reduce"})
  try {
    const page=await context.newPage()
    const errors=[]
    page.on("pageerror",error=>errors.push(error.message))
    const el=id=>page.locator("#"+id)
    const press=id=>hasTouch ? el(id).tap() : el(id).click()
    await operation(page,el,press)
    assert.deepEqual(errors,[])
  } finally {
    await context.close()
  }
}

const staticMutants=[
  ["inaugural ONE","inaugural","**/lanterning.json",'"inaugural": 2','"inaugural": 1'],
  ["wrong Footholding association","association","**/lanterning.json",expected.inscriptions[1],expected.inscriptions[3]],
  ["a numerical threshold chooses instead of the Human","association","**/seventh-lanterning.mjs",
    "lanterningAppointment(registry,appointment.count)","lanterningAppointment(registry,state.framework.registers.capacity)"],
  ["Lanterning manufactures a Footing","acquisition","**/seventh-lanterning.mjs",
    "apply({...state,embodied:","apply({...state,framework:{...state.framework,footings:[...state.framework.footings,{id:'counterfeit'}]},embodied:"],
  ["Lantern count caps separately qualified Footings","capacity","**/sixth-ordinary.mjs",
    "const station = transition?.footingStations[count]",
    "const station = count < (state.embodied.seventhLanterning ?? 2) ? transition?.footingStations[count] : undefined"],
]

async function alter(page,[,name,url,before,after]) {
  let applied=false
  await page.route(url,async route=>{
    const response=await route.fetch()
    const text=await response.text()
    assert.ok(text.includes(before),"altered served consumer pattern for "+name)
    applied=true
    await route.fulfill({response,body:text.replace(before,after)})
  })
  return ()=>assert.ok(applied,"served alteration applied: "+name)
}

function checkResult(count,text,selected,stage) {
  assert.equal(Number(selected),count,"witness: "+stage)
  assert.equal(text.trim(),count===2 ? expected.inscriptions[count]+" "+expected.mediumShoe : expected.inscriptions[count],
    "witness: "+(stage==="inaugural" ? stage : "association"))
}

async function visitOrdinary(width,height,touch,mutant=null) {
  await withPage({width,height},touch,async (page,el,press)=>{
    const applied=mutant && await alter(page,mutant)
    try {
      await page.goto(ordinary)
      await el("embodied-next").waitFor()
      for (const key of ["Enter","ArrowDown","Enter"]) await el("embodied-next").press(key)
      for (let step=0;step<6;step++) await press("embodied-next")
      await el("geometry").and(page.locator('[data-embodied-phase="table"]')).waitFor()
      await el("ordinary-local-footings").locator("summary").click()
      await el("seventh-lanterning-open").waitFor()
      const read=async()=>JSON.parse(await el("continuity-data").textContent())
      const check=async (count,stage)=>checkResult(count,await el("seventh-footholding").textContent(),
        await el("seventh-lanterning").getAttribute("data-count"),stage)
      await check(expected.inaugural,"inaugural")
      assert.equal(Number(await el("seventh-lanterning").getAttribute("data-footing-lights")),expected.footingLights)
      const initial=await read()
      assert.deepEqual(initial.localSuccessions,[])
      assert.deepEqual(initial.footings,[])
      await press("seventh-lanterning-open")
      await check(2,"inaugural")
      for (const count of [1,3,2,1]) {
        await press("seventh-lanterning-"+count)
        await check(count,"association")
        assert.equal(await el("seventh-lanterning-"+count).getAttribute("aria-pressed"),"true")
        const now=await read()
        assert.deepEqual(now.footings,initial.footings,"witness: acquisition")
        assert.deepEqual(now.localSuccessions,initial.localSuccessions,"witness: acquisition")
        assert.deepEqual(now.historicalTurns,initial.historicalTurns,"witness: acquisition")
        assert.deepEqual(now.references,initial.references,"witness: acquisition")
      }
      await press("depart-standing")
      await page.waitForFunction(()=>!JSON.parse(document.querySelector("#continuity-data").textContent).aboard)
      await press("depart-standing")
      await check(1,"Return")
      await el("embodied-author").fill("ROOM")
      assert.equal(await el("qualify-local-footing").isVisible(),true,"witness: capacity")
      await press("qualify-local-footing")
      await press("seal-particular-term")
      await page.waitForFunction(()=>JSON.parse(document.querySelector("#continuity-data").textContent).localSuccessions.length===1)
      await press("embodied-next")
      await el("mobile-text").fill("SEAM")
      assert.equal(await el("qualify-local-footing").isVisible(),true,"witness: capacity")
      await press("qualify-local-footing")
      await press("seal-particular-term")
      await page.waitForFunction(()=>JSON.parse(document.querySelector("#continuity-data").textContent).localSuccessions.length===2)
      const secured=await read()
      assert.equal(secured.retained.length,2)
      assert.equal(secured.footings.length,0)
      assert.deepEqual(secured.references,initial.references)
      const dimensions=await el("geometry").boundingBox()
      assert.ok(dimensions && Math.abs(dimensions.width-dimensions.height)<=1)
    } finally {
      applied?.()
    }
  })
}

const phoenixMutant=["compiled Diorama inaugural ONE","inaugural",/\/assets\/.*app(?:-[^/]+)?\.js$/,
  "lanterningAppointment(lanterning, lanterning.inaugural)","lanterningAppointment(lanterning, 1)"]
async function visitPhoenix(width,height,touch,mutant=null) {
  await withPage({width,height},touch,async (page,el,press)=>{
    const applied=mutant && await alter(page,mutant)
    try {
      await page.goto(phoenix)
      const host=el("diorama-at-rest")
      await host.and(page.locator("[data-aperture-record]")).waitFor()
      const record=async()=>JSON.parse(await host.getAttribute("data-aperture-record"))
      const check=async (count,stage)=>{
        const {lanterning}=await record()
        assert.equal(lanterning.inscription,expected.inscriptions[count],"witness: "+stage)
        assert.equal(lanterning.footingLights,expected.footingLights)
        checkResult(count,await el("diorama-footholding").textContent(),lanterning.count,stage)
      }
      await check(2,"inaugural")
      await el("diorama-station-card").locator("summary").click()
      await press("diorama-framing")
      const initial=await record()
      await press("diorama-lanterns")
      for (const count of [1,3]) {
        await press("diorama-lanterning-"+count)
        await check(count,"association")
        const current=await record()
        assert.deepEqual(current.framing,initial.framing,"witness: acquisition")
        assert.deepEqual(current.lanterning.Footings,initial.lanterning.Footings,"witness: acquisition")
        assert.deepEqual(current.aperture,initial.aperture,"witness: acquisition")
      }
      await press("diorama-crossing")
      await press("diorama-return")
      await check(3,"Return")
      assert.deepEqual((await record()).framing,initial.framing)
      const aperture=await el("diorama-square").boundingBox()
      assert.ok(aperture && Math.abs(aperture.width-aperture.height)<=1)
    } finally {
      applied?.()
    }
  })
}

try {
  const visit=phoenixMode ? visitPhoenix : visitOrdinary
  const specimen=phoenixMode ? "Phoenix Diorama" : "ordinary Toy Box"
  for (const [width,height,touch] of [[1180,920,false],[390,844,true],[844,390,true]]) {
    await visit(width,height,touch)
    console.log("Seventh Lanterning · "+specimen+" "+width+"×"+height+" · TWO, voluntary appointment, exact Return and independent Footings")
  }
  for (const mutant of phoenixMode ? [phoenixMutant] : staticMutants) {
    await assert.rejects(visit(1180,920,false,mutant),new RegExp("witness: "+mutant[1]),mutant[0])
    console.log("Expected Lanterning refusal · "+mutant[0])
  }
  if (phoenixMode) {
    await withPage({width:1180,height:920},false,async (page,el)=>{
      for (const [path,form] of [["/workshop/string-ribbon","sr-bugs-form"],["/workshop/coming-aboard","ca-config-form"]]) {
        await page.goto(new URL(path,phoenix).href)
        assert.equal(await el(form).locator("select").first().inputValue(),"2")
      }
      console.log("Seventh Lanterning · actual Phoenix Ribbon and Coming Aboard opening values TWO")
    })
  }
} finally {
  await browser.close()
}
