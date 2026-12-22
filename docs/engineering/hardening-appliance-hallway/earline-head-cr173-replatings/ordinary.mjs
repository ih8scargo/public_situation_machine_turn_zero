import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"
const {chromium}=await import(process.env.STEERING_PLAYWRIGHT)
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const results=[]
try {
  for (const [width,height,input] of [[1040,840,"keyboard"],[390,844,"touch"],[844,390,"touch"]]) {
    const ctx=await browser.newContext({viewport:{width,height},hasTouch:input==="touch",reducedMotion:"reduce"})
    const page=await ctx.newPage()
    page.setDefaultTimeout(8500)
    const errors=[]
    page.on("pageerror",e=>errors.push(e.message))
    try {
      const act=elm=>input==="touch"?elm.tap():elm.press("Enter")
      const open=async elm=>{
        if(await elm.getAttribute("open")===null) await act(elm.locator(":scope > summary"))
      }
      const el=id=>page.locator("#at-rest-"+id)
      const arch=(name,value)=>el("architecture").locator(`[data-architecture="${name}"][data-value="${value}"]`).filter({visible:true})
      await page.goto(process.env.STEERING_URL ?? "http://127.0.0.1:4173/machine/at-rest")
      await page.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
      assert.equal(await page.locator("#at-rest").getAttribute("data-build"),"f7d7c5c5f5f10435bc5cc5517b46c80d0cd1f261")
      await open(el("things"))
      await act(el("choice-ninth-perch"))
      await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
      const state=()=>el("hook").evaluate(async node=>{
        await new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)))
        const app=window.liveSocket.owner(node).getHook(node).appliance
        return {view:app.aperture.dataset.view,selected:app.selected,reference:app.context.receiver_revision,
          currentFile:app.context.standing.file??null,
          turn:app.context.standing.turn,acquired:app.context.restep.acquired??null}
      })
      const bounds=()=>el("aperture").evaluate(node=>{
        const root=document.documentElement
        const rect=el=>{const r=el?.getBoundingClientRect();return r&&[r.x,r.y,r.width,r.height]}
        const summary=document.querySelector("#at-rest-understage > summary")
        const canvas=document.querySelector("#at-rest-canvas")
        const controls=[...document.querySelectorAll(".at-rest-tools button")].filter(b=>b.getClientRects().length)
        return {viewport:[innerWidth,innerHeight],aperture:rect(node),canvas:rect(canvas),
          apertureAspect:canvas.getBoundingClientRect().width/canvas.getBoundingClientRect().height,
          controls:controls.map(b=>({id:b.id,rect:rect(b)})),
          pageWidth:root.scrollWidth,understage:rect(summary),
          canvasVisibleHeight:Math.max(0,Math.min(innerHeight,canvas.getBoundingClientRect().bottom)-
            Math.max(0,canvas.getBoundingClientRect().top))}
      })
      const before=await state()
      const enteredBounds=await bounds()
      assert.ok(Math.abs(enteredBounds.apertureAspect-1)<1e-10)
      await open(el("architecture"))
      await act(arch("open","framing"))
      await act(arch("framing-panel","diorama"))
      const enteredAtlas=await state()
      await act(arch("atlas-focus","macaroni"))
      const read=()=>el("atlas-note").textContent()
      const first=await read()
      const startStation=await el("aperture").evaluate(node=>{
        const reading=JSON.parse(node.dataset.architectureReading)
        return {face:reading.atlas.face,index:reading.atlas.index,note:reading.atlas.note}
      })
      assert.match(first,/Observationary Netting/)
      await act(arch("atlas-step","1"))
      const next=await read()
      const readState=await state()
      assert.equal(readState.turn,before.turn)
      assert.deepEqual(readState.reference,before.reference)
      assert.equal(readState.acquired,before.acquired)
      const nextStation=await el("aperture").evaluate(node=>{
        const reading=JSON.parse(node.dataset.architectureReading)
        return {face:reading.atlas.face,index:reading.atlas.index,note:reading.atlas.note}
      })
      assert.notEqual(next,first)
      await act(arch("atlas-step","-1"))
      assert.equal(await read(),first)
      await act(el("architecture").locator('[data-architecture="atlas-return"]').filter({visible:true}))
      const restoredAtlas=await state()
      assert.deepEqual(restoredAtlas,enteredAtlas)
      await act(el("architecture").locator(":scope > summary"))
      const returned=await state()
      assert.deepEqual(returned,before)
      assert.deepEqual(errors,[])
      results.push({input,width,height,enteredBounds,first,next,startStation,nextStation,
        enteredAtlas,restoredAtlas,before,readState,returned})
    } finally { await ctx.close() }
  }
} finally {
  await browser.close()
  await writeFile(process.argv[2],JSON.stringify(results,null,2)+"\n")
}
