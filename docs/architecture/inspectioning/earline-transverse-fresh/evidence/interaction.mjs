import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const entry = "http://127.0.0.1:4398/machine/at-rest"
const build = process.env.THIRTIETH_EXPECT_BUILD
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const samples = []

async function regard(width,height,touch) {
  const ctx = await browser.newContext({viewport:{width,height},hasTouch:touch})
  const refused = [], events = [], errors = []
  let holdReply = false, heldFrame, releaseReply
  const sameHost = url => new URL(url).host === "127.0.0.1:4398"
  await ctx.route("**/*", route => {
    if (sameHost(route.request().url()) && ["GET","HEAD"].includes(route.request().method())) return route.continue()
    refused.push(route.request().method())
    return route.abort()
  })
  await ctx.routeWebSocket("**/live/websocket*", ws => {
    const server = ws.connectToServer()
    const circuit = new Set()
    ws.onMessage(message => {
      const row=JSON.parse(String(message))
      if (row[3]==="event") {
        if (row[4]?.event!=="at-rest-circuit-read") {
          refused.push(row[4]?.event)
          return
        }
        circuit.add(row[1])
        const {id,office,chart}=row[4].value
        events.push({id,office,chart})
      }
      server.send(message)
    })
    server.onMessage(message => {
      const row=JSON.parse(String(message))
      if (holdReply && circuit.has(row[1])) {
        assert.equal(heldFrame,undefined)
        heldFrame=()=>ws.send(message)
        releaseReply()
      } else ws.send(message)
    })
  })
  try {
    const page=await ctx.newPage()
    page.on("pageerror", error=>errors.push(error.name))
    const shell=page.locator("#shell-aperture")
    const button=id=>page.locator("#shell-"+id)
    const snap=async()=>JSON.parse(await shell.getAttribute("data-witness"))
    const act=async id=>touch ? button(id).tap() : button(id).click()
    const waitForCircuit=id=>page.waitForFunction(id=>{
      const s=JSON.parse(document.querySelector("#shell-aperture").dataset.witness)
      return s.circuit?.id===id
    },id)
    await page.goto(entry)
    assert.equal(await page.locator("#appliance-shell").getAttribute("data-build"),build)
    await page.waitForFunction(()=>window.liveSocket?.isConnected()&&document.querySelector("#shell-aperture")?.dataset.witness)
    const ground=await page.locator("#appliance-shell").getAttribute("data-standing")
    const start=await snap()
    const point=await button("theatre").evaluate(canvas=>{
      const root=canvas.closest("#shell-aperture")
      const hook=window.liveSocket.owner(root).getHook(root)
      const r=canvas.getBoundingClientRect()
      const [x,y]=hook.theatre.projectLocal(hook.packet.things.seat.origin)
      // Small radial sample around the actual projected Seat. Never click a higher stock hit.
      for (const radius of [0,4,8,12,18,24,30,36]) for (const i of [0,1,2,3,4,5,6,7]) {
        const px=r.left+x+radius*Math.cos(i*Math.PI/4)
        const py=r.top+y+radius*Math.sin(i*Math.PI/4)
        const event={clientX:px,clientY:py,pointerType:window.matchMedia("(pointer: coarse)").matches?"touch":"mouse"}
        if (document.elementFromPoint(px,py)===canvas&&hook.theatre.pick(event)?.thing==="seat"&&!hook.theatre.purchaseAt(event)) {
          return {x:px,y:py,radius}
        }
      }
      return null
    })
    if (point) {
      if (touch) await page.touchscreen.tap(point.x,point.y)
      else await page.mouse.click(point.x,point.y)
    } else await act("traversaling-seat")
    await waitForCircuit("seat")
    assert.equal(events.length,1)
    assert.deepEqual((await snap()).view,start.view)
    const sign=await page.evaluate(()=>{
      const sign=document.querySelector("#shell-circuit-sign").getBoundingClientRect()
      const canvas=document.querySelector("#shell-theatre").getBoundingClientRect()
      const focus=document.activeElement.id
      const exterior=document.querySelector("#shell-exterior")
      const hits=[...document.querySelectorAll("[data-wedge]")].map(node=>{
        const r=node.getBoundingClientRect(), x=r.left+r.width/2, y=r.top+r.height/2
        const winner=document.elementFromPoint(x,y)
        return [node.id,winner?.closest("[id]")?.id??null]
      })
      return {gap:Math.max(sign.left-canvas.right,sign.top-canvas.bottom),
        aspect:canvas.width/canvas.height,exteriorScroll:exterior.scrollTop,
        active:focus,viewportScroll:window.scrollY,wedgeHits:hits}
    })
    assert.ok(sign.gap>=0)
    await act("shake-off")
    assert.deepEqual(await snap(),start)
    const returnedFocus=await page.evaluate(()=>document.activeElement.id)

    // Hold one real read reply in this expendable context, then Return before releasing it.
    await button("traversaling-seat").focus()
    holdReply=true
    const pending=new Promise(resolve=>{releaseReply=resolve})
    await page.keyboard.press("Enter")
    await pending
    await page.keyboard.press("Escape")
    holdReply=false
    heldFrame()
    await page.evaluate(()=>new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve))))
    assert.deepEqual(await snap(),start)
    assert.equal(await page.locator("#appliance-shell").getAttribute("data-standing"),ground)
    assert.deepEqual(refused,[])
    assert.deepEqual(errors,[])
    return {size:[width,height],touch,nativeSeat:Boolean(point),seatSearchRadius:point?.radius??null,
      sign,returnedFocus,exactReturn:true,lateReplyIgnored:true,events,refused}
  } finally { await ctx.close() }
}
try {
  for (const dimensions of [[1280,900,false],[390,844,true],[844,390,true]]) samples.push(await regard(...dimensions))
  await writeFile(process.argv[2],JSON.stringify({build,entry,samples},null,2)+"\n")
} finally { await browser.close() }
