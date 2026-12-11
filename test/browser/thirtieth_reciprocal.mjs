import assert from "node:assert/strict"
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const build = process.env.THIRTIETH_EXPECT_BUILD
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4351/machine"
assert.match(build, /^[a-f0-9]{40}$/)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const results = []
try {
  for (const [width, height] of [[1180,920],[390,844]]) {
    if (process.env.WITNESS_VIEWPORT && Number(process.env.WITNESS_VIEWPORT) !== width) continue
    const touch = width !== 1180
    const page = await browser.newPage({viewport:{width,height},hasTouch:touch})
    page.setDefaultTimeout(6500)
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    const act = locator => locator.press("Enter")
    const menu = page.locator("#at-rest-things > summary")
    const saved = page.locator("#at-rest-saved > summary")
    const main = page.locator("#at-rest")
    const selected = id => page.locator(`#at-rest-aperture[data-selected="${id}"]`).waitFor()
    const card = id => page.locator(`#at-rest-current[data-source="${id}"]`)
    const open = () => page.locator(".phx-connected #at-rest-aperture[data-renderer=three][data-context-generation]").waitFor()
    async function elect(id) {
      await act(menu)
      await act(page.locator(`#at-rest-choice-${id}`))
      await selected(id)
    }
    async function savedMenu() {
      await act(menu)
      if ((await page.locator("#at-rest-saved").getAttribute("open")) === null) await act(saved)
    }
    await page.goto(entrance)
    await open()
    assert.equal(await main.getAttribute("data-build"), build)
    const standing = await main.getAttribute("data-standing")
    const sceneBytes = (await page.locator("#at-rest-scene-source").getAttribute("data-scene")).length
    assert.equal(await page.locator(".at-rest-readback:visible").count(), 0)
    const target = await page.evaluate(() => {
      const hook = document.querySelector("#at-rest-hook")
      const view = window.liveSocket.owner(hook).getHook(hook).appliance
      const rect = view.canvas.getBoundingClientRect()
      for (const wanted of ["working-seam","transverse-bar","table","here"]) {
        for (let y = rect.height * 0.2; y < rect.height * 0.8; y += 4) {
          for (let x = rect.width * 0.2; x < rect.width * 0.8; x += 4) {
            const clientX = Math.round(rect.left + x), clientY = Math.round(rect.top + y)
            if ([[0,0],[-1,0],[1,0],[0,-1],[0,1]].every(([dx,dy]) => {
              const sx = clientX + dx, sy = clientY + dy
              return document.elementFromPoint(sx,sy) === view.canvas &&
                view.hitIds({clientX:sx,clientY:sy}).includes(wanted)
            })) return {x:clientX,y:clientY,id:wanted}
          }
        }
      }
      return null
    })
    assert.ok(target, "A real geometry pick is available in this viewport")
    if (touch) await page.touchscreen.tap(target.x,target.y)
    else await page.mouse.click(target.x,target.y)
    const overlap = page.locator(`#at-rest-hit-choices button[data-thing="${target.id}"]`)
    let pickedFromCanvas = true
    if (await overlap.isVisible()) await act(overlap)
    try {
      await page.locator(`#at-rest-aperture[data-selected="${target.id}"]`).waitFor({timeout:1700})
    } catch (error) {
      if (!touch) throw error
      await elect(target.id)
      pickedFromCanvas = false
    }
    const visited = ["table","left-xt-hip","seat-back","waistband"]
    for (const id of visited) await elect(id)
    assert.equal(await page.locator("#at-rest-retained .at-rest-readback:visible").count(), 0)

    await page.locator("#at-rest-canvas").press("Home")
    await elect("working-seam")
    let first = card("working-seam")
    async function revealCard(locator) {
      if (!await locator.isVisible()) {
        const isolate = page.locator("#at-rest-isolate[aria-pressed=false]")
        if (await isolate.isVisible()) await act(isolate)
        await act(page.locator("#at-rest-center"))
      }
      for (let step = 0; step < 3 && !await locator.isVisible(); step++) {
        const aperture = page.locator("#at-rest-aperture")
        const before = await aperture.getAttribute("data-draws")
        await act(page.locator("#at-rest-away"))
        await page.waitForFunction(draws => document.querySelector("#at-rest-aperture").dataset.draws !== draws, before)
      }
      await locator.waitFor()
    }
    await revealCard(first)
    const signDetails = first.locator("[data-field=readback-details]")
    const disclosure = first.locator("[data-field=details-toggle]")
    if ((await signDetails.getAttribute("open")) === null) await act(disclosure)
    await signDetails.locator("[data-sign-retain]").waitFor()
    await act(signDetails.locator("[data-sign-retain]"))
    assert.equal(await signDetails.locator("[data-sign-retain]").getAttribute("aria-pressed"), "true")
    await act(signDetails.locator("[data-sign-width='24']"))
    const link = await first.locator("[data-field=connection]").evaluate(el =>
      el.hidden ? null : {source:el.dataset.source,anchor:JSON.parse(el.dataset.anchor),width:parseFloat(el.style.width)})
    if (width === 1180) {
      assert.ok(link?.width > 18)
      assert.equal(link.source,"working-seam")
    }
    await act(page.locator("#at-rest-return"))
    await elect("transverse-bar")
    const retained = page.locator("#at-rest-retained [data-source=working-seam]")
    await retained.waitFor()
    assert.equal(await page.locator("#at-rest-retained .at-rest-readback:visible").count(), 1)
    if (touch) await retained.locator("[data-field=thing]").tap()
    else await act(retained.locator("[data-field=thing]"))
    await selected("working-seam")
    first = card("working-seam")
    await revealCard(first)
    assert.ok(await first.getAttribute("data-active") !== null)
    if (!touch) assert.equal(await page.evaluate(() => document.activeElement.id),"at-rest-thing")
    if ((await first.locator("[data-field=readback-details]").getAttribute("open")) === null)
      await act(first.locator("[data-field=details-toggle]"))
    await act(first.locator("[data-sign-hide]"))
    await first.waitFor({state:"hidden"})
    await savedMenu()
    await act(page.locator("[data-reopen=working-seam]"))
    await selected("working-seam")
    await first.waitFor()

    await page.reload()
    await open()
    assert.equal(await page.locator(".at-rest-readback:visible").count(),0)
    assert.equal(await page.locator("#at-rest-aperture").getAttribute("data-selected"),null)
    await savedMenu()
    await act(page.locator("#at-rest-reopen-retained"))
    await act(menu)
    await retained.waitFor()
    await act(retained.locator("[data-field=thing]"))
    await selected("working-seam")
    await card("working-seam").waitFor()
    assert.equal(await page.locator("#at-rest-hook").evaluate(el =>
      window.liveSocket.owner(el).getHook(el).appliance.offsets.get("working-seam").width), 240)
    const stranger = await browser.newPage({viewport:{width,height},hasTouch:touch})
    await stranger.goto(entrance)
    await stranger.locator("#at-rest-aperture[data-context-generation]").waitFor()
    assert.equal(await stranger.locator("#at-rest-saved-list button").count(),0)
    await stranger.close()
    assert.equal(await main.getAttribute("data-standing"),standing)
    await page.locator("#at-rest-canvas").waitFor({state:"attached"})
    assert.equal(await page.evaluate(() => document.querySelectorAll("canvas").length),1)
    assert.deepEqual(errors,[])
    results.push({viewport:[width,height],geometryPick:target.id,pickedFromCanvas,reverseElection:"working-seam",
      visited,retainedAndRecovered:"working-seam",link,sceneBytes,standing:JSON.parse(standing)})
    await page.close()
  }
} finally { await browser.close() }
console.log(JSON.stringify({build,results},null,2))
