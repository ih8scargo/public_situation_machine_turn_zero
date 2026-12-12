import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const entrance = "http://127.0.0.1:4402/machine/at-rest"
const expected = process.env.EARLINE_EXPECT_BUILD ?? "05fd894810b014c017536cf5eb4fdd9ecc11f37b"
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]
})
const allowed = new Set(["at-rest-context","at-rest-regard","at-rest-architecture","at-rest-native-basis"])
const results = []

try {
  for (const [width,height,touch] of [[1280,920,false],[390,844,true],[844,390,true]]) {
    const context = await browser.newContext({viewport:{width,height},hasTouch:touch,reducedMotion:"reduce"})
    const events = [], blocked = [], errors = []
    await context.route("**/*", route => {
      const r = route.request()
      if (new URL(r.url()).origin === new URL(entrance).origin && ["GET","HEAD"].includes(r.method())) return route.continue()
      blocked.push(r.method())
      return route.abort()
    })
    await context.routeWebSocket("**/live/websocket*", socket => {
      const server = socket.connectToServer()
      socket.onMessage(payload => {
        const row = JSON.parse(String(payload))
        if (row[3] === "event") {
          if (!allowed.has(row[4]?.event)) { blocked.push(row[4]?.event); return }
          events.push(row[4].event)
        }
        server.send(payload)
      })
      server.onMessage(payload => socket.send(payload))
    })
    const page = await context.newPage()
    page.setDefaultTimeout(12000)
    page.on("pageerror", error => errors.push(error.name))
    try {
      assert.equal((await page.goto(entrance)).status(),200)
      await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
      assert.equal(await page.locator("#at-rest").getAttribute("data-build"),expected)
      const $ = key => page.locator("#at-rest-"+key)
      const appRead = () => $("hook").evaluate(el => {
        const a = window.liveSocket.owner(el).getHook(el).appliance
        return new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(() => resolve({
          pose:a.aperture.dataset.view,selected:a.context.selected?.id ?? null,
          standing:a.context.standing,geometry:a.context.geometry_revision,native:a.context.native_iii
        }))))
      })
      const resting = await appRead()
      assert.equal(resting.standing.identity,"fresh")
      const things = $("things")
      const localities = {}
      for (const id of ["seat-cushion","mixing-down-under","gallery-floor","ROOMING/01","regarding-eye"]) {
        if (!(await things.evaluate(node => node.open))) await things.locator(":scope > summary").press("Enter")
        const thing = $("thing-list").locator('[data-thing="'+id+'"]')
        await thing.waitFor()
        await thing.press("Enter")
        await $("aperture").and(page.locator('[data-selected="'+id+'"]')).waitFor()
        localities[id] = await $("hook").evaluate(el => {
          const {context} = window.liveSocket.owner(el).getHook(el).appliance
          return {source:context.selected.source, origin:context.selected.origin}
        })
      }
      const entering = await appRead()
      const architecture = $("architecture")
      await architecture.locator(":scope > summary").press("Enter")
      const action = (name,value) => architecture.locator('[data-architecture="'+name+'"]'+
        (value ? '[data-value="'+value+'"]' : "")).filter({visible:true})
      const activate = button => touch ? button.tap() : button.click()
      const read = () => $("aperture").getAttribute("data-architecture-reading").then(JSON.parse)
      const waitForSide = side => page.waitForFunction(side => {
        const reading = JSON.parse(document.querySelector("#at-rest-aperture").dataset.architectureReading || "null")
        return reading?.mode === "harbor" && reading.side === side
      },side)
      await activate(action("open","harbor"))
      await waitForSide("A")
      const a = await read()
      await activate(action("side"))
      await waitForSide("B")
      const b = await read()
      assert.equal(a.four.center.inside,true)
      assert.equal(a.four.off_face.inside,false)
      assert.deepEqual(a.gauge.seat_back,b.gauge.seat_back)
      assert.match(a.status,/passage REFUSED|Seat-back refuses/)
      const joint = a.mouthing && b.mouthing
      if (joint) {
        for (const reading of [a,b]) {
          assert.ok(reading.mouthing.regarding.available)
          assert.equal(reading.mouthing.passage.standing,"REFUSED")
          assert.equal(reading.mouthing.passage.closed_light.inside,false)
          assert.equal(reading.mouthing.passage.opened_polygon,null)
        }
      }
      await activate(action("return"))
      assert.deepEqual(await appRead(),entering)
      assert.deepEqual(entering.standing,resting.standing)
      assert.equal(await page.locator("#at-rest canvas").count(),1)
      assert.deepEqual(blocked,[])
      assert.deepEqual(errors,[])
      results.push({viewport:[width,height,touch],build:expected,localities,scope:entering.geometry,
        historicalHarborVisible:true,jointPresent:Boolean(joint),exactReturn:true,events,blocked,
        a:{side:a.side,status:a.status,block:a.gauge.seat_back,regard:a.mouthing?.regarding??null,
          passage:a.mouthing?.passage??null,stand:a.five},
        b:{side:b.side,status:b.status,block:b.gauge.seat_back,regard:b.mouthing?.regarding??null,
          passage:b.mouthing?.passage??null,stand:b.five}})
    } finally { await context.close() }
  }
  await writeFile(process.argv[2],JSON.stringify({entrance,browser:browser.version(),results},null,2)+"\n")
} finally { await browser.close() }
