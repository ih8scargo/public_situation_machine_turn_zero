import assert from "node:assert/strict"
import {mkdir, writeFile} from "node:fs/promises"
import {join} from "node:path"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const route = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const output = process.env.FIRST_TURN_EVIDENCE
assert.match(route ?? "", /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest(?:\?regard=flat)?$/)
assert.match(build ?? "", /^[a-f\d]{40}$/)
assert.ok(output)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

async function test(viewport, input) {
  const touch = input === "touch"
  const page = await browser.newPage({viewport, hasTouch:touch, reducedMotion:"reduce"})
  const requests = [], replies = new Map()
  page.on("websocket", socket => {
    socket.on("framesent", ({payload}) => {
      const [, ref, , type, body] = JSON.parse(payload.toString())
      if (type === "event" && body.event === "at-rest-rehearsal") {
        const {step, action, samples, door, address} = body.value
        requests.push({ref, step, action, samples, door, address})
      }
    })
    socket.on("framereceived", ({payload}) => {
      const [, ref, , type, body] = JSON.parse(payload.toString())
      if (type === "phx_reply" && ref) replies.set(ref, body.response.diff?.r ?? body.response.reply ?? body.response)
    })
  })
  const main = page.locator("#at-rest")
  const canvas = page.locator("#at-rest-canvas")
  const rehearsal = page.locator("#at-rest-coming-aboard")
  const status = page.locator("#at-rest-rehearsal-status")
  const button = action => rehearsal.locator(`[data-rehearsal="${action}"]`)
  const phase = () => rehearsal.getAttribute("data-phase")
  const waitPhase = name => page.locator(`#at-rest-coming-aboard[data-phase="${name}"]`).waitFor()

  async function lastRequest(action, from) {
    // A separate phase/readout wait would miss an acknowledged but unrendered refusal.
    for (let attempt = 0; attempt < 80; attempt++) {
      const record = requests.slice(from).find(r => r.action === action && replies.has(r.ref))
      if (record) {
        const value = replies.get(record.ref)
        return {...record, reply: {phase: value.rehearsal?.phase, step: value.rehearsal?.step,
          refusal: value.refusal, reading: value.rehearsal?.reading}}
      }
      await new Promise(resolve => setTimeout(resolve, 50))
    }
    return null
  }

  async function circuit(arc, cancel) {
    await canvas.scrollIntoViewIfNeeded()
    const rect = await canvas.boundingBox()
    const points = Array.from({length:25}, (_, i) => {
      const a = arc * i / 24
      return {x:rect.x+rect.width*(.5+.2*Math.cos(a)), y:rect.y+rect.height*(.5+.2*Math.sin(a))}
    })
    const hit = await canvas.evaluate((el, point) => document.elementFromPoint(point.x,point.y) === el, points[0])
    if (touch) {
      const cdp = await page.context().newCDPSession(page)
      await cdp.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[points[0]]})
      for (const point of points.slice(1)) await cdp.send("Input.dispatchTouchEvent",{type:"touchMove",touchPoints:[point]})
      await cdp.send("Input.dispatchTouchEvent",{type:cancel ? "touchCancel" : "touchEnd",touchPoints:[]})
      await cdp.detach()
    } else {
      await page.mouse.move(points[0].x,points[0].y)
      await page.mouse.down()
      for (const point of points.slice(1)) await page.mouse.move(point.x,point.y)
      if (cancel) await canvas.press("Escape")
      await page.mouse.up()
    }
    const pointer = await page.evaluate(() => window.firstTurnPointer.splice(0))
    return {arc, cancel, hitCanvas:hit, canvas:{width:rect.width,height:rect.height},
      pointer}
  }

  try {
    await page.goto(route)
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation]").waitFor()
    assert.equal(await main.getAttribute("data-build"),build)
    const standing = await main.getAttribute("data-standing")
    await page.evaluate(() => {
      window.firstTurnPointer = []
      for (const type of ["pointerdown","pointerup","pointercancel","gotpointercapture","lostpointercapture"]) {
        document.addEventListener(type, e => {
          window.firstTurnPointer.push({type, target:e.target.id, kind:e.pointerType})
        }, true)
      }
    })
    await rehearsal.locator("summary").press("Enter")
    await button("touch").press("Enter")
    await waitPhase("seated")
    let index = requests.length
    const cancelled = await circuit(Math.PI,true)
    assert.equal(requests.length,index, "A cancelled circuit submitted a rehearsal event")
    assert.equal(await phase(),"seated")

    index = requests.length
    const shortInput = await circuit(Math.PI,false)
    const short = await lastRequest("swirl",index)
    const shortState = {phase:await phase(), readout:await status.textContent()}
    assert.equal(shortState.phase,"seated")
    if (short) assert.match(short.reply.refusal ?? shortState.readout, /stopped short/)

    index = requests.length
    const longInput = await circuit(1.7*Math.PI,false)
    const long = await lastRequest("swirl",index)
    let progression = "physical swirled"
    if (await phase() !== "within") {
      await button("swirl").press("Enter")
      await waitPhase("within")
      progression = "accessible independent Swirl replay"
    }
    await button("door").and(page.locator('[data-door="ROOMING/02"]')).press("Enter")
    await page.getByText("This surveyed Door has no signed Pocketing in the inaugural rehearsal.",{exact:true}).waitFor()
    await button("door").and(page.locator('[data-door="ROOMING/01"]')).press("Enter")
    await page.getByText(/Surveyed Door 1/).waitFor()
    await button("lock").press("Enter")
    await page.getByText("Rehearsal LOCK · ROOMING 1 · Pocketing 1",{exact:true}).waitFor()
    await button("confirm").press("Enter")
    await waitPhase("confirmed")
    assert.match(await status.textContent(), /rooming:pretend\/01\/pocketing\/01/)
    await page.screenshot({path:join(output,`connected-${input}.png`), animations:"disabled"})
    await button("reset").press("Enter")
    await waitPhase("rest")
    assert.equal(await main.getAttribute("data-standing"),standing)
    await page.reload()
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation]").waitFor()
    assert.equal(await status.textContent(),"Read-only rehearsal · AT REST")
    assert.equal(await main.getAttribute("data-standing"),standing)
    return {viewport,input,build,cancelled,shortInput,short,shortState,longInput,long,progression,
      events:requests.map(record => ({action:record.action, step:record.step, door:record.door,
        reply:replies.get(record.ref)?.rehearsal?.phase, refusal:replies.get(record.ref)?.refusal})),
      confirmedPocket:"rooming:pretend/01/pocketing/01", standingUnchanged:true, resetAfterReload:true}
  } finally {
    await page.close()
  }
}

try {
  await mkdir(output,{recursive:true})
  const cases = []
  for (const [viewport,input] of [[{width:1180,height:920},"pointer"],[{width:390,height:844},"touch"]]) {
    cases.push(await test(viewport,input))
    await writeFile(join(output,"connected.json"),JSON.stringify(cases,null,2)+"\n")
  }
} finally {
  await browser.close()
}
