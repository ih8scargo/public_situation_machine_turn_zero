import assert from "node:assert/strict"
import {mkdir} from "node:fs/promises"
import {join} from "node:path"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM})
const url = new URL("?at-rest&theatre-witness", process.env.STEERING_URL || "http://127.0.0.1:4220/")
const captures = process.env.THEATRE_CAPTURE_DIR
if (captures) await mkdir(captures, {recursive: true})
const viewports = [
  {width: 390, height: 844, touch: true},
  {width: 1180, height: 920, touch: false},
  {width: 844, height: 390, touch: true},
]
try {
  for (const {touch, width, height} of viewports) {
    const context = await browser.newContext({viewport: {width, height}, hasTouch: touch, isMobile: touch})
    const page = await context.newPage()
    const cdp = await context.newCDPSession(page)
    const errors = []
    page.on("pageerror", error => errors.push(String(error)))
    page.on("request", request => {
      if (request.method() !== "GET" || new URL(request.url()).origin !== url.origin) errors.push(request.url())
    })
    const node = id => page.locator("#" + id)
    const read = async (id = "theatre-readback") => JSON.parse(await node(id).textContent())
    const select = (id, value) => node(id).selectOption(value)
    const style = (id, prop) => node(id).evaluate((el, prop) => getComputedStyle(el)[prop], prop)
    const shown = id => node(id).isVisible()
    const capture = async name => {
      if (captures && (width === 390 || name === "07-executive")) {
        await page.screenshot({path: join(captures, name + ".png"), animations: "disabled"})
      }
    }
    async function scroll(delta, x = width - 3, y = height * .72) {
      await page.mouse.move(x,y)
      await page.mouse.wheel(0, delta)
      await page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))))
    }
    async function position(locator, travel = true) {
      if (typeof locator === "string") locator = node(locator)
      for (let count = 0; count < 12; count++) {
        const witness = await locator.evaluate(element => {
          const rect = element.getBoundingClientRect()
          const x = rect.x + rect.width / 2, y = rect.y + rect.height / 2
          let scroller = element.parentElement
          while (scroller && scroller !== document.body) {
            if (/auto|scroll/.test(getComputedStyle(scroller).overflowY) && scroller.scrollHeight > scroller.clientHeight) break
            scroller = scroller.parentElement
          }
          const clipping = scroller !== document.body && scroller?.getBoundingClientRect().toJSON()
          return {x, y, shape: rect.width * rect.height, hit: element.contains(document.elementFromPoint(x,y)), clipping}
        })
        assert.ok(witness.shape, "Expected a furnished control: " + locator)
        const {x,y,hit,clipping} = witness
        if (hit && y >= 10 && y < height - 10 && x > 0 && x < width) return [x,y]
        assert.ok(travel, "The associated control must already be in this view: " + locator)
        const channel = clipping && clipping.top < height - 26 && clipping.bottom > 26
        if (channel && (y >= clipping.bottom || y <= clipping.top)) {
          const amid = (Math.max(0,clipping.top) + Math.min(height,clipping.bottom)) / 2
          await scroll(y - amid, clipping.left + clipping.width*.62, amid)
        } else await scroll(y - height * .48)
      }
      assert.fail("Cannot reach visible control: " + locator)
    }
    async function click(locator, travel = true) {
      const coords = await position(locator, travel)
      if (touch) await page.touchscreen.tap(...coords)
      else await page.mouse.click(...coords)
    }
    async function drag(start, end, cancel = false) {
      const via = start.map((value,i) => value + (end[i]-value)*.55)
      if (touch) {
        const send = (type,p) => cdp.send("Input.dispatchTouchEvent", {type,
          touchPoints: p ? [{x:p[0], y:p[1], id:0}] : []})
        await send("touchStart", start)
        await send("touchMove", via)
        await send("touchMove", end)
        await send(cancel ? "touchCancel" : "touchEnd")
      } else {
        await page.mouse.move(...start)
        await page.mouse.down()
        await page.mouse.move(...via,{steps:3})
        await page.mouse.move(...end,{steps:3})
        await page.mouse.up()
      }
    }
    async function gesture(id, dx, dy, cancel = false) {
      const p = await position(id)
      await drag(p,[p[0]+dx,p[1]+dy],cancel)
    }
    async function detail(id, name) {
      const locator = node(id).getByText(name, {exact:true})
      if (!await locator.evaluate(elem => elem.parentElement.open)) await click(locator)
    }
    async function geometryPoint(name) {
      return page.locator("#geometry [data-registration='" + name + "']").evaluateAll((els, name) => {
        for (const el of els) {
          const samples = el instanceof SVGCircleElement ? [new DOMPoint(el.cx.baseVal.value, el.cy.baseVal.value)] :
            Array.from({length:48}, (_,i) => el.getPointAtLength(el.getTotalLength() * i / 47))
          for (const sample of samples) {
            const p = sample.matrixTransform(el.getScreenCTM())
            const x = Math.round(p.x), y = Math.round(p.y)
            if (document.elementFromPoint(x,y)?.closest("[data-registration]")?.dataset.registration === name) return [x,y]
          }
        }
        return null
      }, name)
    }
    async function pointAt(name) {
      const coords = await geometryPoint(name)
      assert.ok(coords, name + " has an exposed projected surface")
      if (touch) await page.touchscreen.tap(...coords)
      else await page.mouse.click(...coords)
    }
    async function waitRead(predicate) {
      await page.waitForFunction(predicate)
    }
    await page.goto(url.href)
    await node("theatre-tab").waitFor()
    assert.equal(await shown("geometry"), false)
    assert.equal(await shown("mobile-well"), false)
    assert.equal(await node("theatre-tab").textContent(), "Pull the tab to stand open the Toy Box FROM HERE.")
    await capture("01-inaugural-pull")
    await gesture("theatre-tab", 47, 1)
    assert.equal(await shown("geometry"), false)
    if (touch) {
      await gesture("theatre-tab", 0, 39, true)
      assert.equal(await shown("geometry"), false)
    }
    await gesture("theatre-tab", 0, 54)
    assert.equal((await read()).opened.direction, "DOWN TOWARD HERE")
    assert.equal((await read()).opened.actualAcquisitionDelta, 0)
    assert.equal(await page.locator("#geometry circle[data-theatre-door]").count(), 8)
    assert.equal(await page.locator("#geometry [data-theatre-table]").count(), 3)
    assert.equal(await page.locator("#geometry [data-here-square]").count(), 1)
    assert.equal(await shown("mobile-well"), false)
    const square = await node("geometry").boundingBox()
    assert.ok(Math.abs(square.width - square.height) < 2)
    const original = await read()
    await capture("02-open-theatre")
    const dragFrom = [square.x + square.width*.29, square.y + square.height*.37]
    await drag(dragFrom,[dragFrom[0]+46,dragFrom[1]-29])
    assert.deepEqual(await read(),original)
    await click("theatre-return-view")
    await click("theatre-enter")
    assert.equal((await read("human-readback")).room,null)
    await select("theatre-door-choice","theatre:door/1")
    assert.match(await node("theatre-selection").textContent(),/Selectioning/)
    assert.equal((await read()).choice.reference.length,3)
    if (touch) {
      await gesture("theatre-sweep", 0, -29, true)
      assert.equal((await read()).approval,null)
    }
    await gesture("theatre-sweep", 0, -30)
    assert.match(await node("theatre-selection").textContent(),/APPROACHING/)
    assert.equal((await read()).turns.length,0)
    assert.equal((await read("human-readback")).room,null)
    assert.equal((await read()).approval.samples.length,4)
    await capture("03-approaching")
    await click("theatre-within")
    assert.equal((await read()).turns.length,1)
    assert.equal((await read("human-readback")).room,"rooming:pretend/01")
    assert.match(await node("theatre-selection").textContent(),/Standing WITHIN/)
    assert.equal(await shown("theatre-door-table"),true)
    await click("theatre-approach")
    assert.equal((await read()).approval.mode,"pocket")
    assert.equal((await read()).turns.length,1)
    await click("theatre-within")
    assert.equal((await read()).turns.length,2)
    assert.equal((await read("human-readback")).pocket,"rooming:pretend/01/pocketing/01")
    await click("theatre-fresh")
    assert.equal((await read("mobile-readback")).held.inputMode,"fresh")
    assert.match(await node("theatre-cob-voice").textContent(),/Needle/)
    await node("mobile-text").fill("ROOM")
    const authored = (await read("mobile-readback")).held
    assert.equal(authored.text,"ROOM")
    assert.match(authored.source.id,/authored-string$/)
    assert.equal(await node("theatre-string-material").getAttribute("data-material"),authored.material)
    assert.equal(await page.locator("#geometry [data-material]").getAttribute("data-material"),authored.material)

    await click("human-geometry")
    const same = await node("diorama").getAttribute("data-scene")
    assert.equal(same,"ball")
    await select("register-thing","pointer")
    await click("register-add")
    await click("register-approach")
    await select("label-mode","all")
    await node("geometry").focus({preventScroll:true})
    await page.keyboard.press("+")
    const orbit = await node("geometry").getAttribute("data-orbit")
    assert.match(orbit,/"zoom":1\.18/)
    await page.keyboard.press("ArrowRight")
    await waitRead(() => document.querySelector("#geometry").dataset.contextApproach === "1.00")
    for (let n = 0; n < 4 && (await node("geometry").boundingBox()).y < 0; n++) await scroll(-height)
    await pointAt("table")
    assert.equal(await node("register-thing").inputValue(),"table")
    const offset = await read("register-offset")
    assert.match(offset.FROM,/Pointer/)
    assert.equal(offset.TOWARD[0].status,"Derived from registered coordinates")
    assert.equal(offset.TOWARD[0].displacement.length,3)
    assert.equal((await read("mobile-readback")).held.revision,authored.revision)
    await capture("04-pointer-comparison")
    await select("register-thing","fold")
    assert.equal((await read("register-offset")).TOWARD[0].status,"Incompatible charts")
    await click("register-withdraw")
    assert.ok(await page.locator("#geometry [data-registration=pointer]").count())
    await select("label-mode","off")
    assert.equal(await page.locator("#geometry [data-label]:visible").count(),0)

    if (width === 390) {
      await page.emulateMedia({reducedMotion:"reduce"})
      assert.equal(await style("geometry","touchAction"),"none")
      await cdp.send("Emulation.setPageScaleFactor",{pageScaleFactor:1.25})
      assert.equal(await page.evaluate(() => visualViewport.scale),1.25)
      assert.equal((await read("mobile-readback")).held.revision,authored.revision)
      await cdp.send("Emulation.setPageScaleFactor",{pageScaleFactor:1})
    }

    if (width === 390) {
      await click("human-geometry")
      await click("harbor-stage-foot")
      await click("harbor-confirm-foot")
      await waitRead(() => JSON.parse(document.querySelector("#mobile-readback").textContent).held === null)
      await click("harbor-adjacent")
      assert.equal((await read("human-readback")).pocket,"rooming:pretend/01/pocketing/02")
      await click("theatre-fresh")
      await node("mobile-text").fill("ANOTHER")
      await click("human-well-open")
      await click("human-well-open")
      await click("mobile-confirm")
      await waitRead(() => JSON.parse(document.querySelector("#mobile-readback").textContent).held === null)
      await click(node("human-files").getByRole("button",{name:"ROOM",exact:true}))
      await click("human-bring-file")
      await node("mobile-text").fill("SECOND")
      await click("harbor-stage-foot")
      await click("harbor-confirm-foot")
      await waitRead(() => JSON.parse(document.querySelector("#mobile-readback").textContent).held === null)
      async function cast(bearing, route) {
        if (!await shown("human-netting-tools")) await click("human-pick")
        await detail("human-netting-tools","THIS HERE HERE and ABOUT")
        await click("harbor-reference")
        await select("harbor-bearing",bearing)
        await click("harbor-about")
        await detail("human-netting-tools","Cast and appoint IF–THEN")
        await click("harbor-cast")
        await detail("human-netting-tools","Evaluate and Regard a TERM")
        await select("harbor-route",route)
        const length = (await read("harbor-readback")).terms.length
        await click("harbor-run")
        await page.waitForFunction(count => JSON.parse(document.querySelector("#harbor-readback").textContent).terms.length > count,length)
        return (await read("harbor-readback")).terms.at(-1)
      }
      const a = await cast("30","crossing")
      assert.equal(a.measure.status,"encounter")
      await click(node("human-files").getByRole("button",{name:"ANOTHER",exact:true}))
      const b = await cast("-30","crossing")
      assert.equal(b.measure.status,"encounter")
      assert.equal((await read("human-readback")).ready.ready,false)
      await click("human-framing")
      await click("harbor-ceiling")
      await click("harbor-entry")
      assert.equal((await read("human-readback")).ready.ready,true)
      const executive = await node("human-executive-at-cob").boundingBox()
      const openingCard = await node("human-opening").boundingBox()
      assert.ok(executive.y + executive.height <= openingCard.y ||
        executive.x + executive.width <= openingCard.x ||
        openingCard.x + openingCard.width <= executive.x)
      const qualified = await position("harbor-step",false)
      assert.ok(qualified[1] < height)
      await capture("07-executive")
      await click("harbor-step",false)
      const after = await read()
      assert.equal(after.rail.length,1)
      assert.equal(after.rail[0].authority,"bounded executive computational RE-STEP")
      assert.equal((await read("harbor-readback")).terms.at(-1).id,b.id)
      await select("theatre-rail",after.rail[0].id)
      assert.equal((await read()).rail.length,1)
      assert.equal((await read("harbor-readback")).terms.at(-1).id,b.id)
      assert.match(await node("theatre-quiet").textContent(),/quietly Bobbining/)
    }

    await page.reload()
    await node("theatre-tab").waitFor()
    await gesture("theatre-tab",0,54)
    await click("theatre-enter")
    await select("theatre-door-choice","theatre:door/1")
    await click("theatre-approach")
    await click("theatre-within")
    await detail("theatre-groundward","Groundward Standing")
    assert.equal(await node("theatre-file").isDisabled(),true)
    assert.equal((await read()).groundward,null)
    await select("theatre-folder","folder:local-groundward")
    await select("theatre-file","fixture:local-field-note")
    assert.equal((await read()).groundward.appointed,false)
    assert.equal((await read("mobile-readback")).held,null)
    const source = new URL("local-field-note.txt",page.url()).href
    const before = await (await page.request.get(source)).body()
    await click("theatre-appoint-file")
    assert.equal((await read()).groundward.appointed,true)
    await scroll(-1400)
    if (width === 844) await click("human-well-open")
    else await gesture("human-cob",0,65)
    assert.equal(await node("geometry").getAttribute("data-cob-side"),"under")
    assert.equal(await page.locator("#geometry [data-pointer-side=over]").count(),1)
    await capture("05-through")
    await click("mobile-draw")
    assert.equal((await read("mobile-readback")).held.source.id,"fixture:local-field-note")
    if (width === 844) await click("human-well-open")
    else await gesture("human-cob",0,-68)
    assert.equal(await node("geometry").getAttribute("data-cob-side"),"over")
    assert.equal(await page.locator("#geometry [data-exchange=over-bridge]").count(),1)
    assert.equal(await page.locator("#geometry [data-receiver]").count(),1)
    assert.equal((await read("human-readback")).exchange.committed,false)
    assert.equal((await read()).fit.unmounted,true)
    await capture("06-return-over")
    await click("mobile-confirm")
    await waitRead(() => JSON.parse(document.querySelector("#mobile-readback").textContent).held === null)
    assert.deepEqual(await (await page.request.get(source)).body(),before)
    assert.equal((await read("human-readback")).exchange.committed,true)
    await page.reload()
    await node("theatre-tab").waitFor()
    await gesture("theatre-tab",0,54)
    await click("theatre-fresh")
    const defaultOrigin = await read()
    assert.equal(defaultOrigin.groundward,null)
    assert.equal(defaultOrigin.originating["Originating File File"].origin,"Human-authored within this TERM")
    assert.equal(defaultOrigin.originating.actualAcquisitionDelta,0)
    assert.ok((await read("mobile-readback")).held)
    assert.deepEqual(errors,[])
    console.log(width + "×" + height + " " + (touch ? "touch" : "pointer") +
      " · pull, Theatre, ROUNDABOUT, discrete TURN, same material, Pointer neighbors, file custody and signed exchange passed.")
    await context.close()
  }
} finally {
  await browser.close()
}
