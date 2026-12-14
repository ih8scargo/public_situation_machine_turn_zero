import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"
const {chromium}=await import(process.env.STEERING_PLAYWRIGHT||"playwright")
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM||"/usr/bin/chromium",args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const target = process.env.EARLINE_ORIGIN || "http://127.0.0.1:15732"
assert.match(target, /^http:\/\/127\.0\.0\.1:\d+$/)
const readings=[]
try {
 for (const [width,height,touch] of [[1280,920,false],[390,844,true],[844,390,true]]) {
  const page=await browser.newPage({viewport:{width,height},hasTouch:touch,reducedMotion:"reduce"})
  await page.goto(target+"/machine/at-rest")
  await page.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"),"60d3d13a1cc4c29c2e8e7605cb8a57dcff49e706")
  await page.locator("#at-rest-canvas").scrollIntoViewIfNeeded()
  await page.evaluate(()=>new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve))))
  const hook=page.locator("#at-rest-hook"), seam="working-seam"
  const probes=await hook.evaluate((el,id)=>{
    const app=window.liveSocket.owner(el).getHook(el).appliance
    const box=app.canvas.getBoundingClientRect()
    const thing=app.things.get(id)
    const start=app.camera.position.clone().fromArray(thing.registration.from)
    const toward=app.camera.position.clone().fromArray(thing.registration.toward)
    return [.55,.7,.4,.8,.28,.16].map(t=>{
      const p=start.clone().lerp(toward,t).project(app.camera)
      const x=Math.round(box.x+box.width*(1+p.x)/2), y=Math.round(box.y+box.height*(1-p.y)/2)
      const targets=[[0,0],[-8,0],[8,0],[0,-8],[0,8]].map(([dx,dy])=>document.elementFromPoint(x+dx,y+dy))
      return {x,y,clear:targets.every(n=>n===app.canvas),
        target:targets[0]?.id||targets[0]?.tagName||null, nativeHit:app.hitIds({clientX:x,clientY:y},true).includes(id)}
    })
  },seam)
  const p=probes.find(x=>x.clear&&x.nativeHit)
  let picked=false
  if(p) {
    if(touch) await page.touchscreen.tap(p.x,p.y)
    else await page.mouse.click(p.x,p.y)
    const selected=page.locator('#at-rest-aperture[data-selected="working-seam"]')
    const choice=page.locator('#at-rest-hit-choices [data-thing="working-seam"]')
    await choice.or(selected).first().waitFor({timeout:5000})
    if(await choice.isVisible()) await (touch?choice.tap():choice.press("Enter"))
    await selected.waitFor({timeout:5000})
    picked=true
  }
  const before=await hook.evaluate(el=>window.liveSocket.owner(el).getHook(el).appliance.context.standing.turn)
  assert.equal(before,0)
  readings.push({viewport:[width,height],input:touch?"native touch":"native pointer",thing:seam,picked,turn:before,probes})
  await page.close()
 }
 await writeFile("/tmp/earline-native-pick.json",JSON.stringify(readings,null,2)+"\n")
 console.log(JSON.stringify(readings.map(({viewport,picked})=>({viewport,picked}))))
} finally {await browser.close()}
