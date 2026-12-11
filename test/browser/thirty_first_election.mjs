import assert from "node:assert/strict"
const {chromium}=await import(process.env.STEERING_PLAYWRIGHT)
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const results=[]
try {
 for (const [width,height] of [[1180,920],[390,844]]) {
  const touch=width===390
  const page=await browser.newPage({viewport:{width,height},hasTouch:touch})
  const aperture=page.locator("#at-rest-aperture")
  const selected=id=>aperture.and(page.locator(`[data-selected="${id}"]`)).waitFor()
  await page.goto(process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4351/machine")
  await aperture.and(page.locator("[data-context-generation][data-renderer=three]")).waitFor()
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"),process.env.THIRTIETH_EXPECT_BUILD)
  const initial=await page.locator("#at-rest").getAttribute("data-standing")
  await page.locator("#at-rest-things > summary").press("Enter")
  await page.locator("#at-rest-choice-working-seam").press("Enter")
  await selected("working-seam")
  const relation=page.locator("#at-rest-follow")
  if (!await relation.isVisible()) await page.locator("#at-rest-center").press("Enter")
  await relation.press("Enter")
  await selected("transverse-bar")
  const hit=await page.locator("#at-rest-hook").evaluate(el=>{
   const app=window.liveSocket.owner(el).getHook(el).appliance
   const rect=app.canvas.getBoundingClientRect()
   for (let y=rect.height*0.15;y<rect.height*0.85;y+=2) for (let x=rect.width*0.15;x<rect.width*0.85;x+=2) {
    const clientX=Math.round(rect.left+x),clientY=Math.round(rect.top+y)
    if (document.elementFromPoint(clientX,clientY)!==app.canvas) continue
    const visible=app.hitIds({clientX,clientY})
    const all=app.hitIds({clientX,clientY},true)
    if (all.includes("seat") && !visible.includes("seat")) return {x:clientX,y:clientY,visible,all}
   }
   return null
  })
  assert.ok(hit,"A foreground-obscured Seat is reachable through the same contextual hit list")
  if (touch) await page.touchscreen.tap(hit.x,hit.y); else await page.mouse.click(hit.x,hit.y)
  const choice=page.locator("#at-rest-hit-choices button[data-thing=seat]")
  await choice.waitFor({timeout:6500})
  await selected("transverse-bar")
  assert.match(await choice.textContent(),/behind foreground/)
  if (touch) await choice.tap(); else await choice.click()
  await selected("seat")
  assert.equal(await page.locator("#at-rest").getAttribute("data-standing"),initial)
  results.push({viewport:[width,height],followed:"transverse-bar",elected:"seat",hit,standing:JSON.parse(initial)})
  await page.close()
 }
} finally { await browser.close() }
console.log(JSON.stringify({build:process.env.THIRTIETH_EXPECT_BUILD,results},null,2))
