import assert from "node:assert/strict"

export async function checkPlan({page, touch, click, read, open, width}) {
  const plan = page.locator("#at-rest-gallery-plan")
  const btn = n => plan.locator('[data-plan-door="'+n+'"]')
  const range = plan.locator("input")
  const original = await read()
  const boxes = await plan.locator("[data-plan-door]").evaluateAll(buttons =>
    buttons.map(button => {
      const {x,y,width,height} = button.getBoundingClientRect()
      return [x+width/2,y+height/2,width,height]
    }))
  assert.equal(boxes.length,8)
  assert.ok(boxes.every(([x,y,w,h]) => w>=44 && h>=44 && x>=22 && x<=width-22))
  assert.ok(boxes[0][1]<boxes[1][1] && boxes[1][0]>boxes[0][0])
  assert.ok(Math.abs(boxes[0][0]-boxes[4][0])<1)
  assert.ok(Math.abs(boxes[2][1]-boxes[6][1])<1)
  const inspect = async n => {
    await click(btn(n))
    assert.equal(await btn(n).getAttribute("aria-pressed"),"true")
  }
  for (const n of [1,2,3,2,1,6,7,6]) await inspect(n)
  await btn(6).scrollIntoViewIfNeeded()
  const box = await btn(6).boundingBox()
  const x = box.x + box.width/2, y = box.y + box.height/2
  if (touch) {
    const cdp = await page.context().newCDPSession(page)
    await cdp.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[{x,y}]})
    await page.waitForTimeout(700)
    await cdp.send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]})
    await cdp.detach()
  } else {
    await page.mouse.move(x,y)
    await page.mouse.down()
    await page.waitForTimeout(700)
    await page.mouse.up()
  }
  await plan.locator("output").getByText(/ROOMING\/06 · 253.91°/).waitFor()
  await plan.locator("[data-plan-depth]").waitFor()
  const resolved = await plan.locator("[data-plan-depth]").textContent()
  assert.match(resolved,/Fixed Door A/)
  const survey = await plan.locator("output").textContent()
  assert.equal(await range.inputValue(),"100")
  await inspect(7)
  await inspect(6)
  await range.press("Home")
  await range.press("ArrowRight")
  assert.equal(await range.inputValue(),"1")
  await range.press("End")
  await click(plan.locator("[data-regular]"))
  await plan.locator("output").getByText(/ROOMING\/06 · 225.00°/).waitFor()
  await inspect(1)
  await open(plan.locator("details"))
  const source = await plan.locator("[data-plan-source]").textContent()
  assert.match(source,/3.158484605/)
  assert.match(source,/2.396150/)
  assert.match(source,/-0.007508394/)
  assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth))
  if (process.env.GALLERY_CAPTURE) await plan.screenshot({path:process.env.GALLERY_CAPTURE+width+".png"})
  await click(plan.locator("summary"))
  assert.deepEqual(await read(),original)
  return {survey,resolved,source,targets:boxes.map(b=>b.slice(2)),unchanged:true}
}
