import assert from "node:assert/strict"
const { chromium } = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const proof = []
try {
  for (const [width,height,hasTouch] of [[1280,920,false],[390,844,true],[844,390,true]]) {
    const page = await browser.newPage({viewport:{width,height},hasTouch,reducedMotion:"reduce"})
    const history = []
    page.on("pageerror", err => history.push(err.message))
    const get = name => page.locator("#at-rest-"+name)
    const click = element => hasTouch ? element.tap() : element.click()
    await page.goto(process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4402/machine/at-rest")
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor({timeout:20000})
    const revision = await page.locator("#at-rest").getAttribute("data-build")
    assert.equal(revision, "46ba59f27e7cbfa360e59f9bb7956e0459abe55d")
    const geometry = await page.locator("#at-rest").getAttribute("data-geometry-revision")
    const aperture = get("aperture")
    const receiver = await aperture.getAttribute("data-receiver-revision")
    const view = async () => {
      await page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))))
      return JSON.parse(await aperture.getAttribute("data-view"))
    }
    await click(get("two-origins").locator(":scope > summary"))
    const charts = []
    for (const chart of ["A","B"]) {
      await get("two-measures").filter({hasText: new RegExp('"chart": "'+chart+'"')}).waitFor({timeout:10000,state:"attached"})
      const read = JSON.parse(await get("two-measures").textContent())
      assert.equal(read.human.issue_point,null)
      assert.equal(read.machine.pupil,null)
      const entry = await view()
      await click(get("two-center"))
      const center = await view()
      await click(get("two-lower"))
      const corner = await view()
      assert.deepEqual(center.center,read.transverse.monitor.center.native)
      assert.deepEqual(corner.center,read.transverse.monitor.lower_left.native)
      for (const k of ["yaw","elevation","range","zoom"]) assert.equal(corner[k],entry[k])
      if (chart === "A") await click(get("two-return"))
      else await get("two-return").press("Escape")
      assert.deepEqual(await view(),entry)
      assert.equal(await aperture.getAttribute("data-receiver-revision"),receiver)
      charts.push({chart,center:center.center,corner:corner.center,signedCorner:read.transverse.monitor.lower_left.signed,
        exactReturn:true})
      if (chart === "A") await click(get("draft-bearing"))
    }
    assert.deepEqual(history,[])
    proof.push({viewport:[width,height],renderer:"three",revision,geometry,charts})
    await page.close()
  }
  console.log(JSON.stringify({phase:"read-only ordinary Regarding",positive:proof},null,2))
} finally {
  await browser.close()
}
