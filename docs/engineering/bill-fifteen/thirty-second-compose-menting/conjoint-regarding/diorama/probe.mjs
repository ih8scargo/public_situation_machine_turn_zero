import assert from "node:assert/strict"
const {chromium}=await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,args:["--no-sandbox"]})
const results=[]
try {
  for (const viewport of [{width:1200,height:860},{width:390,height:844}]) {
    const page=await browser.newPage({viewport,hasTouch:viewport.width<500})
    const errors=[]
    page.on("pageerror",e=>errors.push(e.message))
    assert.equal((await page.goto("http://127.0.0.1:4382")).status(),200)
    const canvas=page.locator("#regarding")
    assert.equal(await canvas.getAttribute("data-regard"),"perch")
    assert.match(await page.locator("#reading").innerText(),/Grounding Flooring FROM HERE/)
    await page.locator('[data-view="section"]').click()
    await page.locator("#office").selectOption("3")
    await page.locator("#bearing").selectOption("b")
    assert.match(await page.locator("#reading").innerText(),/THIS NEXT APPROACHING CEILING FROM HERE/)
    assert.match(await page.locator("#reading").innerText(),/origin or behind/)
    const inspect=()=>canvas.evaluate(el=>{
      const pixels=el.getContext("2d").getImageData(0,0,el.width,el.height).data
      const colors=new Set()
      for(let i=0;i<pixels.length;i+=4) if(pixels[i+3]) colors.add(pixels.slice(i,i+3).join(","))
      return colors.size
    })
    assert.ok(await inspect()>50)
    if(viewport.width===1200 && process.env.FRAMING_SCREENSHOT) await page.screenshot({path:process.env.FRAMING_SCREENSHOT})
    await page.locator('[data-view="body"]').click()
    await page.locator("#pose").selectOption("2")
    await page.locator("#extent").selectOption("3")
    assert.match(await page.locator("#reading").innerText(),/25° body yaw/)
    assert.match(await page.locator("#reading").innerText(),/1\.825054 \/ 0 extents/)
    assert.ok(await inspect()>50)
    await page.locator('[data-view="footings"]').click()
    assert.match(await page.locator("#reading").innerText(),/contacts at the common opening/)
    await page.locator("#coiling").selectOption("helix")
    assert.ok(await inspect()>50)
    if(viewport.width<500) await page.locator("#return").tap()
    else await canvas.press("Escape")
    assert.equal(await canvas.getAttribute("data-regard"),"perch")
    assert.equal(await page.locator("#office").inputValue(),"0")
    assert.equal(await page.locator("#bearing").inputValue(),"a")
    assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth <= innerWidth))
    assert.deepEqual(errors,[])
    results.push({viewport,framing:true,reciprocal:true,body_and_extent:true,footing_and_helix:true,exact_return:true})
  }
  console.log(JSON.stringify(results,null,2))
} finally {await browser.close()}
