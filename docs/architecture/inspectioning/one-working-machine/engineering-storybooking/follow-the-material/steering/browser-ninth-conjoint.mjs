import assert from "node:assert/strict"
import {spawn} from "node:child_process"
import {once} from "node:events"
import {readFile} from "node:fs/promises"
import {createInterface} from "node:readline"
import {fileURLToPath} from "node:url"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const geometry = JSON.parse(await readFile(new URL("../../../../../constitutional-invariants/ninth-geometry-witness.json",import.meta.url)))
const phoenix = new URL(process.env.NINTH_CONJOINT_URL ?? "http://127.0.0.1:4559")
assert.equal(phoenix.hostname,"127.0.0.1","use the private disposable Phoenix endpoint")
const serverPath = fileURLToPath(new URL("./serve.py",import.meta.url))
const panel = "#ninth-conjoint-standing"
const scene = "#conjoint-scene"
const state = page => page.locator(panel).getAttribute("data-state").then(JSON.parse)
const phase = (page,name) => page.locator(panel+'[data-phase="'+name+'"]').waitFor()
const connected = page => page.locator(panel+'[data-connected="true"]').waitFor()
const notice = (page,pattern) => page.waitForFunction(regex=>
  new RegExp(regex).test(document.querySelector("#ninth-conjoint-notice")?.textContent ?? ""),pattern.source)
const posture = page => page.locator(scene).evaluate(el=>({yaw:el.dataset.yaw,zoom:el.dataset.zoom,eye:el.dataset.eye}))

async function ordinaryURL() {
  if (process.env.NINTH_ORDINARY_URL) return {url:process.env.NINTH_ORDINARY_URL}
  const server = spawn("python3",[serverPath,"--port","0"],{stdio:["ignore","pipe","inherit"]})
  const stdout = createInterface({input:server.stdout})
  const [line] = await Promise.race([
    once(stdout,"line"),
    once(server,"exit").then(([status])=>{throw Error("ordinary loopback server exited "+status)}),
  ])
  return {url:line.split(" at ").at(-1),server}
}

function route(role,pretend=true) {
  return new URL("/workshop/conjoint/"+role+(pretend ? "?pretend=1" : ""),phoenix).href
}

function press(page,touch,selector) {
  return touch ? page.locator(selector).tap() : page.locator(selector).click()
}

async function authoredTransport(page,touch,ordinary) {
  await page.goto(ordinary)
  const next = page.locator("#embodied-next")
  for (const input of ["Enter","ArrowDown","Enter"]) await next.press(input)
  for (const expected of ["theatre-puffed","interior","door-puffed","grounded","pocket-poofed","table"]) {
    await press(page,touch,"#embodied-next")
    assert.equal(await page.locator("#geometry").getAttribute("data-embodied-phase"),expected)
  }
  await press(page,touch,"#eighth-netting > summary")
  const source = page.locator("#geometry [data-eighth-purchase]")
  if (touch && (await page.viewportSize()).width === 844) await source.press("Enter")
  else await press(page,touch,"#geometry [data-eighth-purchase]")
  await page.locator("#eighth-region").selectOption("0.5,0")
  await page.locator("#eighth-name").fill("Chair in the doorway")
  await page.locator("#eighth-here").fill("The nearer edge")
  await page.locator("#eighth-words").fill("R beside the Door")
  await press(page,touch,"#eighth-confirm")
  const [download] = await Promise.all([
    page.waitForEvent("download"),
    press(page,touch,"#ninth-carry-fieldside"),
  ])
  const bytes = await readFile(await download.path())
  const envelope = JSON.parse(bytes)
  const ordinaryData = JSON.parse(await page.locator("#eighth-data").textContent())
  assert.deepEqual(envelope,ordinaryData.transfer,"R actually originates in the ordinary Fieldside encounter")
  assert.equal(ordinaryData.settled ?? null,null,"ordinary draft has not been qualified")
  assert.equal(ordinaryData.held,null,"transport cannot create a second held authority")
  assert.equal(envelope.text,"R beside the Door")
  assert.equal(envelope.fieldside.observation,"chair")
  assert.equal(envelope.fieldside.hereHere,"The nearer edge")
  assert.deepEqual(envelope.road.index,[0,1])
  assert.ok(Math.abs(envelope.road.length-4*Math.SQRT2)<1e-8)
  return {bytes,envelope}
}

async function carry(page,bytes) {
  await page.locator("#ninth-conjoint-file").setInputFiles({
    name:"ninth-fieldside-term.json",mimeType:"application/json",buffer:bytes,
  })
}

function send(page,attributes) {
  return page.locator(panel).evaluate((node,values)=>{
    const button = document.createElement("button")
    button.setAttribute("phx-click","ninth_command")
    for (const [key,value] of Object.entries(values)) button.setAttribute("phx-value-"+key,value)
    node.append(button)
    button.click()
    button.remove()
  },attributes)
}

async function mountedGeometry(page,envelope,reverse) {
  for (const [name,world] of [["road",[envelope.road.from,envelope.road.toward]],["string",envelope.placement.path]]) {
    const line = page.locator(scene+' [data-ninth-projection="'+name+'"]')
    await line.waitFor()
    assert.equal(await line.getAttribute("data-direction"),reverse ? "tail-to-head" : "head-to-tail")
    assert.equal(await line.getAttribute("data-material"),envelope.material)
    assert.equal(await line.getAttribute("data-term"),envelope.term)
    assert.equal(Number(await line.getAttribute("data-authored-revision")),envelope.revision)
    assert.deepEqual(JSON.parse(await line.getAttribute("data-world")),world,"the inherited square uses the exact World path")
    assert.equal((await line.getAttribute("points")).split(" ").length,world.length)
  }
}

async function run(browser,ordinary,{width,height,touch}) {
  const context = await browser.newContext({viewport:{width,height},hasTouch:touch,isMobile:touch,
    acceptDownloads:true,reducedMotion:"reduce"})
  try {
    const ft = await context.newPage()
    const tf = await context.newPage()
    const ball = await context.newPage()
    const errors = []
    for (const page of [ft,tf,ball]) page.on("pageerror",error=>errors.push(error.message))
    await ft.goto(route("ft"))
    await connected(ft)
    await tf.goto(route("tf"))
    await connected(tf)
    await phase(ft,"available")
    await phase(tf,"available")
    assert.deepEqual(await state(ft),await state(tf))
    for (const page of [ft,tf]) {
      for (const [office,world] of [["table_to_tube",geometry.handoff.path],["platform",geometry.platform.path]]) {
        const line = page.locator(scene+' [data-ninth-handoff="'+office+'"]')
        assert.deepEqual(JSON.parse(await line.getAttribute("data-world")),world)
      }
    }
    const initialFT = await posture(ft), initialTF = await posture(tf)
    await ft.locator(scene).press("ArrowRight")
    assert.notEqual((await posture(ft)).yaw,initialFT.yaw)
    assert.deepEqual(await posture(tf),initialTF,"FT's orbit is presentation-local")
    const heldFT = await posture(ft)
    await press(tf,touch,"#conjoint-plus")
    assert.ok(Number((await posture(tf)).zoom)>Number(initialTF.zoom))
    assert.deepEqual(await posture(ft),heldFT,"TF's zoom is presentation-local")
    const heldTF = await posture(tf)

    const {bytes,envelope} = await authoredTransport(ball,touch,ordinary)
    const substitution = structuredClone(envelope)
    substitution.placement.path[4][0] += 0.1
    await carry(ft,Buffer.from(JSON.stringify(substitution)))
    await notice(ft,/Refused unrelated source/)
    assert.equal((await state(ft)).revision,0,"the same endpoints and chord cannot authorize a substituted interior of the chart")
    await carry(ft,bytes)
    await phase(ft,"staging")
    await phase(tf,"staging")
    const staging = await state(ft)
    assert.deepEqual(staging,await state(tf))
    assert.deepEqual(staging.draft,envelope)
    assert.equal(staging.standing,null)
    assert.match(await tf.locator("#ninth-conjoint-phase").textContent(),/Prospective Regarding/)
    assert.equal(await tf.locator("#ninth-conjoint-file").count(),0)
    assert.equal(await tf.locator("#ninth-conjoint-qualify").count(),0)
    await mountedGeometry(ft,envelope,false)
    await mountedGeometry(tf,envelope,false)

    const payload = {term:envelope.term,material:envelope.material}
    await send(tf,{...payload,action:"cancel",expected:staging.revision})
    await notice(tf,/outside the FT authoring office/)
    await send(ft,{...payload,action:"qualify",expected:0})
    await notice(ft,/stale authoritative revision/)
    await send(ft,{...payload,material:"another-author-material",action:"confirm",expected:staging.revision})
    await notice(ft,/unrelated TERM or material identity/)
    assert.deepEqual(await state(ft),staging)
    assert.deepEqual(await state(tf),staging)

    await press(ft,touch,"#ninth-conjoint-cancel")
    await phase(ft,"cancelled")
    await phase(tf,"cancelled")
    const withdrawn = await state(ft)
    assert.ok(withdrawn.revision>staging.revision)
    assert.equal(withdrawn.draft,null)
    assert.equal(withdrawn.standing,null)
    assert.deepEqual(withdrawn,await state(tf))

    await carry(ft,bytes)
    await phase(ft,"staging")
    await phase(tf,"staging")
    await press(ft,touch,"#ninth-conjoint-confirm")
    await phase(ft,"confirmed")
    await phase(tf,"confirmed")
    const confirmed = await state(ft)
    assert.ok(confirmed.revision>withdrawn.revision)
    assert.deepEqual(confirmed.draft,envelope)
    assert.deepEqual(confirmed,await state(tf))
    assert.equal(confirmed.standing,null,"Confirmationing cannot confer Standing")
    assert.deepEqual(await posture(ft),heldFT)
    assert.deepEqual(await posture(tf),heldTF)

    await press(ft,touch,"#ninth-conjoint-qualify")
    await phase(ft,"qualified")
    await phase(tf,"qualified")
    const qualified = await state(ft)
    assert.equal(qualified.revision,confirmed.revision+1)
    assert.deepEqual(qualified,await state(tf))
    assert.equal(qualified.draft,null)
    const {standing} = qualified
    assert.equal(standing.term,envelope.term)
    assert.equal(standing.material,envelope.material)
    assert.equal(standing.revision,envelope.revision)
    assert.equal(standing.turn,envelope.turn)
    assert.deepEqual(standing.road,envelope.road)
    assert.deepEqual(standing.placement,envelope.placement)
    assert.deepEqual(standing.sixth,envelope.sixth)
    assert.deepEqual(standing.seventh,envelope.seventh)
    assert.equal(standing.rezippered,true)
    assert.equal(standing.receipt,null)
    assert.equal(standing.actualAcquisitionDelta,0)
    assert.deepEqual(standing.physicalPassage,{station:24,margin:-.15,obstacle:"cb:seat"})
    assert.match(await tf.locator("#ninth-conjoint-phase").textContent(),/FIVE · Reciprocal Regarding/)
    await mountedGeometry(ft,envelope,false)
    await mountedGeometry(tf,envelope,true)

    await send(ft,{...payload,action:"qualify",expected:confirmed.revision})
    await notice(ft,/stale authoritative revision/)
    await send(ft,{...payload,action:"qualify",expected:qualified.revision})
    await notice(ft,/outside the appointed phase/)
    assert.deepEqual(await state(ft),qualified)
    assert.deepEqual(await state(tf),qualified)

    await tf.evaluate(()=>window.liveSocket.disconnect())
    await tf.waitForFunction(()=>!window.liveSocket.isConnected())
    const socket = tf.waitForEvent("websocket")
    await tf.evaluate(()=>window.liveSocket.connect())
    await socket
    await connected(tf)
    assert.deepEqual(await state(tf),qualified,"reconnect recovers authorized Standing without another TERM")
    await tf.reload()
    await connected(tf)
    assert.deepEqual(await state(tf),qualified)
    await mountedGeometry(tf,envelope,true)

    const original = await context.newPage()
    await original.goto(route("ft",false))
    assert.equal(await original.locator(panel).count(),0,"the exact read-only entrance remains")
    const outsider = await browser.newContext({viewport:{width,height}})
    try {
      const unauthorized = await outsider.newPage()
      await unauthorized.goto(route("tf"))
      await connected(unauthorized)
      assert.equal((await state(unauthorized)).standing,null,"another signed browser session cannot read this Standing")
    } finally {
      await outsider.close()
    }
    assert.deepEqual(errors,[])
    console.log(`Ninth conjoint ${width}×${height} · ordinary TERM, one Repo revision, reciprocal PRETEND, separate orbit/zoom, cancellation, refusals and reconnect passed.`)
  } finally {
    await context.close()
  }
}

const {url,server} = await ordinaryURL()
let browser
try {
  browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM})
  for (const [width,height,touch] of [[1180,920,false],[390,844,true],[844,390,true]])
    await run(browser,url,{width,height,touch})
} finally {
  await browser?.close()
  server?.kill()
}
