import assert from "node:assert/strict"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const base = process.env.DIORAMA_BASE_URL || "http://127.0.0.1:4391"
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const errors = []
const results = []
try {
  for (const touch of [false, true]) {
    const page = await browser.newPage({hasTouch:touch, viewport:touch ?
      {width:390,height:844} : {width:1460,height:1000}})
    page.on("pageerror", error => errors.push(error.message))
    const activate = button => touch ? button.tap() : button.press("Enter")
    const response = await page.goto(base + "/workshop/diorama-at-rest")
    assert.equal(response.status(),200)
    await page.getByRole("link", {name:"Dimensional Regarding"}).click()
    const root = page.locator("#diorama-dimensional")
    assert.equal(await root.getAttribute("data-build"), process.env.THIRTIETH_EXPECT_BUILD)
    const signed = root.locator("[data-signed]")
    await signed.getByText(/inverse/).waitFor()
    await root.locator("[data-render-error]").waitFor({state:"hidden"})
    const source = await root.getAttribute("data-dimensional")
    const geometry = JSON.parse(source)
    assert.deepEqual(geometry.table.stock.height, [2.98,3.02])
    assert.equal(geometry.table.stock.outer_radius,1.5)
    assert.equal(geometry.table.stock.inner_radius,.32)
    assert.deepEqual(geometry.table.pivot.height,[2.94,3.06])
    assert.equal(geometry.table.pivot.outer_radius,.32)
    assert.ok(geometry.table.stock.faces.length > 30)
    assert.equal(geometry.footings.length,2)
    assert.ok(geometry.coil.points.length > 100)
    assert.ok(geometry.datums.filter(d => d.id.includes("pocketing")).length >= 2)
    if (!touch && process.env.CAPTURE_DIR) await page.screenshot({
      path:process.env.CAPTURE_DIR+"/dimensional-diorama.png"})
    for (const choice of ["Above","Over across","Through · section","Down under","Overview"]) {
      const button = root.getByRole("button",{name:choice,exact:true})
      await activate(button)
      assert.equal(await button.getAttribute("aria-pressed"),"true")
      if (choice.startsWith("Through") && !touch && process.env.CAPTURE_DIR) {
        await page.screenshot({path:process.env.CAPTURE_DIR+"/table-cross-section.png"})
      }
    }
    const start = await signed.textContent()
    await root.locator("select[data-chart]").selectOption("B")
    await root.locator("select[data-toward]").selectOption("surfacing")
    assert.equal(await signed.textContent(),start)
    await activate(root.getByRole("button",{name:"Regard this relation"}))
    assert.equal(await signed.getAttribute("data-chart"),"B")
    assert.equal(await signed.getAttribute("data-toward"),"surfacing")
    assert.match(await signed.textContent(), /Native UP 2\.02/)
    assert.match(await signed.textContent(), /inverse 0\.00e\+0/)
    await activate(root.getByRole("button",{name:"Wall stock",exact:true}))
    await activate(root.locator("button[data-return]"))
    assert.equal(await root.locator("[data-layer=table]").getAttribute("aria-pressed"),"true")
    assert.equal(await signed.textContent(),start)
    for (const [label, read] of [["COB and coiling course",/missing joint/],["Wall stock",/Local recovery frame/],
      ["Footing trials",/Shared source frame/] ]) {
      await activate(root.getByRole("button",{name:label,exact:true}))
      assert.match(await root.locator("[data-view-note]").textContent(),read)
    }
    await activate(root.getByRole("button",{name:"Conditioned",exact:true}))
    assert.equal(await root.locator("[data-phase]").getAttribute("data-phase"),"conditioned")
    assert.equal(await root.locator(".bug").count(),2)
    assert.match(await root.locator("[data-condition-status]").textContent(),/prepared dimming only/)
    await activate(root.locator('button[data-condition="return"]'))
    assert.equal(await root.locator("[data-phase]").getAttribute("data-phase"),"before")
    const refusal = await root.evaluate(el => {
      const hook = window.liveSocket.owner(el).getHook(el)
      return new Promise(resolve => hook.pushEvent("storybooking", {action:"seal", text:"adverse"}, resolve))
    })
    assert.equal(refusal.status,"held")
    assert.equal(await root.getAttribute("data-dimensional"),source)
    assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth))
    if (touch && process.env.CAPTURE_DIR) await page.screenshot({path:process.env.CAPTURE_DIR+"/dimensional-mobile.png"})
    results.push({input:touch?"touch":"keyboard", views:5, sourceGroups:4, affineInverse:0,
      previousRestored:true, conditioningReturned:true, storybookingRefused:true, sourceUnchanged:true})
    await page.close()
  }
  assert.deepEqual(errors, [])
  console.log(JSON.stringify({build:process.env.THIRTIETH_EXPECT_BUILD, results}))
} finally {
  await browser.close()
}
