import assert from "node:assert/strict"
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const build = process.env.THIRTIETH_EXPECT_BUILD
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4351/machine"
assert.match(build, /^[a-f0-9]{40}$/)
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const results = []
try {
  for (const [width,height] of [[1180,920],[390,844]]) {
    const touch = width < 1000
    const page = await browser.newPage({viewport:{width,height},hasTouch:touch})
    page.setDefaultTimeout(8500)
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    const standing = () => page.locator("#at-rest").getAttribute("data-standing").then(JSON.parse)
    const aperture = page.locator("#at-rest-aperture")
    const canvas = page.locator("#at-rest-canvas")
    const panel = page.locator("#at-rest-native-iii")
    const status = page.locator("#at-rest-native-status")
    const act = el => el.press("Enter")
    const connected = () => page.locator(".phx-connected #at-rest-aperture[data-context-generation]").waitFor()
    const phase = name => page.locator(`#at-rest-native-iii[data-phase="${name}"]`).waitFor()
    const button = id => panel.locator(`[data-native-iii="${id}"]`)
    const command = (action,data) => page.locator("#at-rest-hook").evaluate((el,params) => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      return new Promise(resolve => app.sendPreference("at-rest-native-iii",params,resolve))
    },{action,...data})
    const native = () => page.locator("#at-rest-hook").evaluate(el =>
      window.liveSocket.owner(el).getHook(el).appliance.native)
    const circuit = async (extent,cancel) => {
      const rect = await canvas.boundingBox()
      const at = index => {
        const angle = extent * index / 24
        return {x:rect.x + rect.width * (0.5 + 0.18 * Math.cos(angle)),
          y:rect.y + rect.height * (0.5 + 0.18 * Math.sin(angle))}
      }
      if (touch) {
        const cdp = await page.context().newCDPSession(page)
        await cdp.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[at(0)]})
        for (let i = 1; i <= 24; i++)
          await cdp.send("Input.dispatchTouchEvent",{type:"touchMove",touchPoints:[at(i)]})
        await cdp.send("Input.dispatchTouchEvent",{type:cancel ? "touchCancel" : "touchEnd",touchPoints:[]})
        await cdp.detach()
      } else {
        const start = at(0)
        await page.mouse.move(start.x,start.y)
        await page.mouse.down()
        for (let i = 1; i <= 24; i++) {
          const point = at(i)
          await page.mouse.move(point.x,point.y)
        }
        if (cancel) await canvas.evaluate(el => {
          const app = window.liveSocket.owner(el).getHook(document.querySelector("#at-rest-hook")).appliance
          el.dispatchEvent(new PointerEvent("pointercancel",{pointerId:app.rehearsalContact.id,bubbles:true}))
        })
        await page.mouse.up()
      }
    }
    async function door(id) {
      await act(panel.locator(`[data-native-door="ROOMING/0${id}"]`))
      await aperture.and(page.locator(`[data-selected="ROOMING/0${id}"]`)).waitFor()
    }
    await page.goto(entrance)
    await connected()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
    assert.equal((await standing()).holding,false)
    const initial = await aperture.getAttribute("data-view")
    await act(panel.locator("summary"))
    await act(button("touch"))
    await phase("seated")
    const seat = await standing()
    assert.equal(seat.holding,true)
    assert.equal(seat.sequence,1)
    await circuit(Math.PI,true)
    assert.equal((await standing()).sequence,1)
    await circuit(Math.PI,false)
    await status.filter({hasText:"The signed SWIRL stopped short of the native locative threshold."}).waitFor()
    assert.equal((await standing()).sequence,1)
    await circuit(Math.PI * 1.7,false)
    await phase("within")
    assert.equal((await standing()).sequence,2)
    await door(2)
    await act(button("door"))
    await status.filter({hasText:"This surveyed Door has no directed receiver for ordinary inaugural ROOMING."}).waitFor()
    assert.equal((await standing()).sequence,2)
    await door(1)
    await act(button("door"))
    await phase("rooming")
    assert.equal((await standing()).sequence,3)
    const off = await command("pocket",{address:[15,15]})
    assert.match(off.refusal,/finite TWO|directed receiving|inside/)
    await act(button("pocket"))
    await page.getByText(/Cross prepared toward Pocketing 1/).waitFor()
    assert.equal(await page.locator("#at-rest-hook").evaluate(el =>
      window.liveSocket.owner(el).getHook(el).appliance.nativeCross.children.length),3)
    await act(button("lock"))
    await page.getByText(/Cross locked/).waitFor()
    const token = (await native()).token
    const wrongFace = await command("confirm",{token,face:"B"})
    assert.match(wrongFace.refusal,/originating Face/)
    const stale = await command("confirm",{token:"stale",face:"A"})
    assert.match(stale.refusal,/unused LOCK/)
    assert.equal((await standing()).sequence,3)
    await act(button("confirm"))
    await phase("confirmed")
    assert.match(await status.textContent(),/Pocketing 1 confirmed/)
    const receipt = (await native()).receipt
    assert.equal(receipt.door,"ROOMING/01")
    assert.equal(receipt.pocket,"rooming:pretend/01/pocketing/01")
    assert.equal(receipt.sequence,4)
    assert.ok(receipt.holding)
    assert.deepEqual(receipt.address,[0,0])
    const replay = await command("confirm",{token,face:"A"})
    assert.match(replay.refusal,/unused LOCK/)
    await canvas.press("ArrowRight")
    await act(button("return"))
    await page.waitForFunction(previous => document.querySelector("#at-rest-aperture").dataset.view === previous,initial)
    await page.reload()
    await connected()
    await phase("confirmed")
    assert.deepEqual((await native()).receipt,receipt)
    const final = await standing()
    assert.equal(final.sequence,4)
    assert.equal(final.turn,0)
    assert.equal(final.material_present,false)
    const stranger = await browser.newPage({viewport:{width,height}})
    await stranger.goto(entrance)
    await stranger.locator("#at-rest-aperture[data-context-generation]").waitFor()
    assert.equal(JSON.parse(await stranger.locator("#at-rest").getAttribute("data-standing")).holding,false)
    await stranger.close()
    assert.deepEqual(errors,[])
    const {holding: _holding, ...publishedReceipt} = receipt
    results.push({viewport:[width,height],receipt:publishedReceipt,holdingRecovered:true,
      canceled:true,partial:true,unsupportedDoor:true,offFootprint:off.refusal,
      wrongFace:wrongFace.refusal,stale:stale.refusal,replay:replay.refusal,standing:final})
    await page.close()
  }
} finally { await browser.close() }
console.log(JSON.stringify({build,results},null,2))
