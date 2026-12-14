import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.match(build, /^[a-f0-9]{40}$/)
const isolated = process.env.PSM_TEST_SYNTHETIC_RESTEP === "1"
const docenting = process.env.PSM_DOCENTING === "1"
const groundwardUpstanding = process.env.PSM_GROUNDWARD_UPSTANDING === "1"
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const evidence = []

try {
  for (const [width, height, touch] of [[1280, 920, false], [390, 844, true], [844, 390, true]]) {
    if (process.env.PSM_VIEWPORT_WIDTH && Number(process.env.PSM_VIEWPORT_WIDTH) !== width) continue
    const page = await browser.newPage({viewport: {width, height}, hasTouch: touch, reducedMotion: "reduce"})
    page.setDefaultTimeout(18000)
    const errors = [], materialRequests = [], doorRequests = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("websocket", socket => socket.on("framesent", ({payload}) => {
      const frame = JSON.parse(payload.toString())
      if (frame[3] === "event" && frame[4].event === "at-rest-native-iii" &&
          frame[4].value.action === "door-sweep") doorRequests.push(frame[4].value)
      if (frame[3] === "event" && frame[4].event === "at-rest-native-iii" &&
          frame[4].value.action === "restep-sweep") materialRequests.push(frame[4].value)
    }))
    const $ = name => page.locator(`#at-rest-${name}`)
    const expose = name => $(name).locator(":scope > summary").press("Enter")
    const canvas = $("canvas")
    const native = $("native-iii")
    const action = name => native.locator(`[data-native-iii="${name}"]`)
    const phase = name => native.and(page.locator(`[data-phase="${name}"]`)).waitFor()
    const data = async () => $("hook").evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      return {standing: app.context.standing, restep: app.context.restep, selected: app.context.selected, native: app.context.native_iii, view: app.aperture.dataset.view}
    })
    const send = (event, data) => $("hook").evaluate((el, [event, data]) => new Promise(resolve => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      const {selected} = app.context
      const packet = event === "at-rest-rooming-fashion"
        ? {source: selected.source, holding: selected.groundward?.folder?.id, ...data}
        : data
      app.sendPreference(event, packet, reply => {
        if (reply.context) app.acceptReply({context: reply.context})
        resolve(reply)
      })
    }), [event, data])
    let heldReply, targetRef
    const heldMessage = Promise.withResolvers()
    await page.routeWebSocket("**/live/websocket*", socket=>{
      const server=socket.connectToServer()
      socket.onMessage(message=>{
        const frame=JSON.parse(String(message))
        if(frame[3]==="event" && frame[4].event==="at-rest-docenting-clear") targetRef=frame[1]
        server.send(message)
      })
      server.onMessage(message=>{
        const frame=JSON.parse(String(message))
        if(frame[3]==="phx_reply"&&frame[1]===targetRef&&!heldReply){
          heldReply=()=>socket.send(message)
          heldMessage.resolve()
          return
        }
        socket.send(message)
      })
    })
    assert.equal((await page.goto(entrance)).status(),200)
    await page.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
    await expose("native-iii")
    await action("touch").press("Enter")
    await phase("seated")
    const entering=await data()
    await expose("understage")
    const docent=name=>$("docenting").locator(`[data-docent="${name}"]`)
    const stated=()=> $("hook").evaluate(el=>{
      const app=window.liveSocket.owner(el).getHook(el).appliance
      return {busy:Boolean(app.docenting.busy), entering:Boolean(app.docenting.entering),
        open:app.element("understage").open, turn:app.context.standing.turn,
        locality:app.context.selected?.id??null, focus:document.activeElement?.id}
    })
    await $("docenting").locator("select").selectOption("letter-cage")
    await docent("elect").press("Enter")
    await $("aperture").and(page.locator('[data-selected="letter-cage"]')).waitFor()
    const outer=$("understage").locator('[data-understage="return"]')
    assert.equal(entering.selected,null)
    await docent("return").press("Enter")
    await Promise.race([heldMessage.promise,new Promise((_,reject)=>setTimeout(()=>reject(Error("no signed restore reply")),3000))])
    assert.equal(await outer.isEnabled(),true)
    const pending=await stated()
    assert.equal(pending.busy,true)
    await outer.press("Enter")
    heldReply()
    await page.waitForFunction(()=>{
      const el=document.querySelector("#at-rest-hook")
      return !window.liveSocket.owner(el).getHook(el).appliance.docenting.busy
    })
    const afterFirstPress=await stated()
    assert.equal(afterFirstPress.open,true)
    assert.deepEqual((await data()).standing,entering.standing)
    await outer.press("Enter")
    await page.waitForFunction(()=>!document.querySelector("#at-rest-understage").open)
    const afterRepeat=await stated()
    assert.equal(afterRepeat.turn,0)
    assert.deepEqual(errors,[])
    assert.equal(materialRequests.length,0)
    evidence.push({viewport:[width,height],pending,afterFirstPress,afterRepeat,errors,materialRequests:materialRequests.length,
      delayedEvent:"at-rest-docenting-clear",outerEnabled:true})
    await page.close()
  }
} finally {await browser.close()}
await writeFile(process.env.PSM_EVIDENCE,JSON.stringify({build,evidence},null,2)+"\n")
