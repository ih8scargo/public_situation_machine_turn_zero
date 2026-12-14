import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"
const {chromium}=await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const target=process.env.EARLINE_ORIGIN||"http://127.0.0.1:15732"
assert.match(target,/^http:\/\/127\.0\.0\.1:\d+$/)
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM||"/usr/bin/chromium",args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
try {
 const page=await browser.newPage({viewport:{width:1280,height:920},reducedMotion:"reduce"})
 const wasm=[]
 page.on("response",r=>{if(r.url().endsWith(".wasm"))wasm.push({status:r.status(),asset:new URL(r.url()).pathname})})
 assert.equal((await page.goto(target+"/machine/at-rest")).status(),200)
 await page.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
 const hook=page.locator("#at-rest-hook")
 const result=await hook.evaluate(async el=>{
   const app=window.liveSocket.owner(el).getHook(el).appliance
   await new Promise(resolve=>app.select("ninth-perch",false,resolve))
   const values=[]
   for(const phase of ["first","repeat"]) {
     const start=performance.now()
     await app.inspectPerch()
     const out=app.element("ninth-report")
     values.push({phase,elapsedMs:performance.now()-start,disposition:out.dataset.mount,message:out.textContent})
   }
   return {values,build:app.root.dataset.build,turn:app.context.standing.turn,
      selected:app.selected,canvasCount:document.querySelectorAll("#at-rest-canvas").length}
 })
 assert.equal(result.build,"60d3d13a1cc4c29c2e8e7605cb8a57dcff49e706")
 assert.equal(result.turn,0)
 assert.equal(result.canvasCount,1)
 await writeFile("/tmp/earline-manifold.json",JSON.stringify({...result,wasm},null,2)+"\n")
 console.log(JSON.stringify({...result,wasm}))
} finally {await browser.close()}
