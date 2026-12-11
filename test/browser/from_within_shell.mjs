import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {join} from "node:path"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const results = []
try {
  for (const [width,height] of [[1280,900],[390,844]]) {
    const touch = width<500
    const page = await browser.newPage({viewport:{width,height},hasTouch:touch})
    const dossier = process.env.WITNESS_SCREENSHOTS
    const errors = []
    const writes = []
    page.on("pageerror",error=>errors.push(error.message))
    page.on("request",request=>{if(request.method() !== "GET") writes.push(request.method())})
    const use = element => touch ? element.tap() : element.press("Enter")
    const aperture = page.locator("#shell-aperture")
    const canvas = aperture.locator("canvas")
    const note = aperture.locator("#shell-ninth")
    const stage = () => aperture.getAttribute("data-within")
    const standing = () => page.locator("#appliance-shell").getAttribute("data-standing")
    const witness = () => aperture.getAttribute("data-witness")
    const pixels = async () => createHash("sha256").update(await canvas.evaluate(el=>el.toDataURL())).digest("hex")
    const shot = id => dossier ? page.screenshot({path:join(dossier,id+"-"+width+".png")}) : Promise.resolve()
    const url = process.env.PSM_BROWSER_MACHINE_URL
    assert.ok(url)
    assert.equal((await page.goto(url)).status(),200)
    await aperture.and(page.locator("[data-witness]")).waitFor()
    if (process.env.THIRTIETH_EXPECT_BUILD) {
      assert.equal(await page.locator("#appliance-shell").getAttribute("data-build"),process.env.THIRTIETH_EXPECT_BUILD)
    }
    assert.equal(await canvas.count(),1)
    assert.equal(await page.locator("#shell-ninth").count(),1)
    assert.equal(await note.isVisible(),false)
    await use(aperture.locator("#shell-regard-3"))
    await use(aperture.locator("#shell-cob"))
    const prior = await witness()
    const priorPixels = await pixels()
    const held = await standing()
    await use(note.locator("[data-within]"))
    assert.equal(await stage(),"flooring")
    assert.match(await note.locator("[data-census]").innerText(),/3.1 extents/)
    assert.notEqual(await pixels(),priorPixels)
    await shot("flooring")
    await use(note.locator("[data-through]"))
    assert.equal(await stage(),"translation")
    assert.match(await note.locator("[data-census]").innerText(),/82.837679%/)
    await shot("translation")
    await use(note.locator("[data-through]"))
    assert.equal(await stage(),"receiving")
    assert.match(await note.locator("[data-census]").innerText(),/0.228132, 0.114066/)
    await use(note.locator("[data-sign]"))
    assert.equal(await aperture.getAttribute("data-side"),"B")
    await shot("receiving")
    await use(note.locator("[data-through]"))
    assert.equal(await stage(),"folded")
    assert.match(await note.locator("[data-census]").innerText(),/R12 0.16 × 0.04/)
    await shot("folded")
    if (touch) await use(note.locator("[data-return]"))
    else await page.keyboard.press("Escape")
    assert.equal(await stage(),"")
    assert.equal(await witness(),prior)
    assert.equal(await pixels(),priorPixels)
    assert.equal(await standing(),held)
    assert.equal(await note.locator("[data-within]").evaluate(el=>el===document.activeElement),true)
    assert.deepEqual(errors,[])
    assert.deepEqual(writes,[])
    results.push({viewport:[width,height],stages:["flooring","translation","receiving","folded"],
      exact_a_return_from_b:true,standing_held:true,pixel_return:true,focus_return:true})
    await page.close()
  }
  console.log(JSON.stringify(results,null,2))
} finally {
  await browser.close()
}
