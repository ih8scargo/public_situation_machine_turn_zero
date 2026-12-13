import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const executable = "46ba59f27e7cbfa360e59f9bb7956e0459abe55d"
const current = new URL(process.env.EARLINE_CURRENT ?? "http://127.0.0.1:4402")
const history = new URL(process.env.EARLINE_HISTORY ?? "http://127.0.0.1:4467")
assert.equal(current.hostname, "127.0.0.1")
assert.equal(history.hostname, "127.0.0.1")
assert.notEqual(history.port, "4402")
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const layouts = [[1280,920,false], [390,844,true], [844,390,true]]
const live = []
const historical = []

try {
  for (const [width,height,hasTouch] of layouts) {
    const context = await browser.newContext({viewport:{width,height},hasTouch,reducedMotion:"reduce"})
    const forwarded = new Set()
    const blocked = []
    await context.route("**/*", route => {
      if (new URL(route.request().url()).origin === current.origin &&
          ["GET","HEAD"].includes(route.request().method())) return route.continue()
      blocked.push(route.request().method())
      return route.abort()
    })
    await context.routeWebSocket("**/live/websocket*", socket => {
      const server = socket.connectToServer()
      socket.onMessage(payload => {
        const row = JSON.parse(String(payload))
        if (row[3] === "event") {
          const {event} = row[4]
          if (!["at-rest-context","at-rest-encompassing-read"].includes(event)) {
            blocked.push(event)
            return
          }
          forwarded.add(event)
        }
        server.send(payload)
      })
      server.onMessage(payload => socket.send(payload))
    })
    try {
      const page = await context.newPage()
      page.setDefaultTimeout(9000)
      const errors = []
      page.on("pageerror", error => errors.push(error.name))
      assert.equal((await page.goto(new URL("/machine/at-rest", current).href)).status(),200)
      const main = page.locator(".phx-connected #at-rest")
      const view = main.locator("#at-rest-aperture[data-context-generation][data-renderer=three]")
      await view.waitFor()
      assert.equal(await main.getAttribute("data-build"),executable)
      const state = async () => ({
        standing: await main.getAttribute("data-standing"),
        pose: await view.getAttribute("data-view"),
        receiver: await main.getAttribute("data-encompassing-context"),
        canvas: await main.locator("canvas").count()
      })
      const before = await state()
      const button = name => page.locator("#ninth-course-" + name)
      const read = () => page.locator("[data-ninth-course]").getAttribute("data-reading").then(JSON.parse)
      const wait = (ordinal,chart) => page.waitForFunction(([ordinal,chart]) => {
        const panel = document.querySelector("[data-ninth-course]")
        const r = JSON.parse(panel.dataset.reading || "null")
        return r?.ordinal === ordinal && r?.chart === chart
      },[ordinal,chart])
      const act = name => hasTouch ? button(name).tap() : button(name).click()
      await act("open")
      const rows = []
      for (let ordinal = 0; ordinal < 10; ordinal++) {
        await wait(ordinal,"A")
        const a = await read()
        await act("under")
        assert.ok(await button("story").isVisible())
        await act("reciprocal")
        await wait(ordinal,"B")
        const b = await read()
        assert.equal(a.native_return_to,b.card)
        assert.equal(b.native_return_to,a.card)
        assert.equal(a.story_digest,b.story_digest)
        assert.notDeepEqual(a.direction,b.direction)
        await act("reciprocal")
        await wait(ordinal,"A")
        assert.deepEqual(await read(),a)
        rows.push({ordinal,a:a.card,b:b.card,thing:a.thing,story:a.story_digest})
        if (ordinal < 9) await act("next")
      }
      await act("return")
      assert.deepEqual(await state(),before)
      assert.equal(before.canvas,1)
      const query = data => page.locator("#at-rest-hook").evaluate((el,data) => {
        const hook = window.liveSocket.owner(el).getHook(el)
        return new Promise(resolve => hook.pushEvent("at-rest-encompassing-read", {
          ...JSON.parse(el.closest("main").dataset.encompassingContext),
          ordinal:0, chart:"A", mode:"thing", source:"eighteenth:configuration/here/0",
          elected:true, ...data
        },resolve))
      },data)
      const controls = [
        [{revision:"old"},"stale_revision"],
        [{geometry_revision:"old"},"stale_geometry_revision"],
        [{scope:"foreign"},"foreign_receiver"],
        [{owner_scope:"foreign"},"foreign_owner"],
        [{turn:-1},"stale_turn"],
        [{draft_digest:"old"},"stale_draft"],
        [{source:"other"},"wrong_source"],
        [{elected:false},"missing_election"]
      ]
      for (const [data,refusal] of controls) assert.deepEqual(await query(data),{refusal})
      assert.deepEqual(await state(),before)
      assert.deepEqual(errors,[])
      assert.deepEqual(blocked,[])
      const iaStatus = (await page.request.get(new URL("/machine/inaugural-inspectioning",current).href)).status()
      const workshopStatus = (await page.request.get(new URL("/workshop/diorama-at-rest",current).href)).status()
      assert.equal(iaStatus,404)
      assert.equal(workshopStatus,404)
      live.push({viewport:[width,height],hasTouch,rows,exactReturn:true,canvas:1,forwarded:[...forwarded],
        iaStatus,workshopStatus,refusals:controls.map(([,r])=>r)})
    } finally { await context.close() }
  }

  for (const [width,height,hasTouch] of layouts) {
    const context = await browser.newContext({viewport:{width,height},hasTouch})
    try {
      const page = await context.newPage()
      page.setDefaultTimeout(9000)
      const path = new URL("/machine/inaugural-inspectioning", history).href
      const connect = async tab => {
        assert.equal((await tab.goto(path)).status(),200)
        await tab.locator(".phx-connected #inspection-witness").waitFor()
      }
      await connect(page)
      const act = name => hasTouch ? page.locator("#inspection-"+name).tap() : page.locator("#inspection-"+name).click()
      const decision = (standing,inspection) => page.locator(
        '#inspection-decision[data-standing="'+standing+'"][data-inspection="'+inspection+'"]'
      ).waitFor()
      await act("request-incoming")
      await decision("objection","incomplete")
      assert.match(await page.locator("#inspection-decision").textContent(),/IA-03/)
      const stale = await context.newPage()
      await connect(stale)
      await act("fixture-override")
      await decision("available","incomplete")
      await stale.locator("#inspection-execute-morphology").click()
      await stale.locator("#inspection-notice").filter({hasText:"revision changed"}).waitFor()
      await stale.close()
      await page.reload()
      await decision("available","incomplete")
      await act("inscription-1 summary")
      assert.match(await page.locator("#inspection-inscription-1").textContent(),/IA-02.*IA-03|IA-03.*IA-02/s)
      await act("request-commission")
      await decision("objection","incomplete")
      assert.match(await page.locator("#inspection-decision").textContent(),/IA-01/)
      await act("execute")
      await decision("available","complete")
      await act("request-incoming")
      await decision("available","incomplete")
      await act("execute-morphology")
      await decision("available","complete")
      await act("request-external")
      await decision("objection","outside this witness")
      assert.equal(await page.locator("#inspection-fixture-override").count(),0)
      historical.push({viewport:[width,height],hasTouch,ia01:"independently complete",
        ia02:"bounded incoming request with evidence initially incomplete",ia03:"independently complete",
        staleTabRefused:true,externalRefused:true})
    } finally { await context.close() }
  }
  await writeFile(process.argv[2],JSON.stringify({executable,live,historical},null,2)+"\n")
} finally {
  await browser.close()
}
