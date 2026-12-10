import assert from "node:assert/strict"
import {join} from "node:path"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const build = process.env.THIRTIETH_EXPECT_BUILD
const url = process.env.PSM_BROWSER_MACHINE_URL
assert.match(build, /^[0-9a-f]{40}$/)
assert.ok(url)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const results = []
try {
  for (const [width,height] of [[1180,920],[820,1180],[390,844],[844,390]]) {
    const page = await browser.newPage({viewport:{width,height}, hasTouch: width < 1000})
    page.setDefaultTimeout(13000)
    const errors = []
    page.on("pageerror", e => errors.push(e.message))
    const root = page.locator("#at-rest")
    const aperture = page.locator("#at-rest-aperture")
    const panel = page.locator("#at-rest-architecture")
    const native = page.locator("#at-rest-native-iii")
    const canvas = page.locator("#at-rest-canvas")
    const button = (id,value) => panel.locator(`[data-architecture="${id}"]` +
      (value === undefined ? "" : `[data-value="${value}"]`) + ":visible")
    const press = (id,value) => button(id,value).press("Enter")
    const read = () => aperture.getAttribute("data-architecture-reading").then(JSON.parse)
    const view = () => aperture.getAttribute("data-view")
    const standing = () => root.getAttribute("data-standing").then(JSON.parse)
    const ready = () => page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    const opened = () => aperture.and(page.locator("[data-architecture-reading]")).waitFor()
    const architecture = async () => {
      await panel.locator("summary").press("Enter")
      await press("open","framing")
      await opened()
    }
    assert.equal((await page.goto(url)).status(),200)
    await ready()
    assert.equal(await root.getAttribute("data-build"),build)
    const original = await view()
    const before = await standing()
    await architecture()
    const diorama = await read()
    assert.deepEqual(diorama.divisions.map(at=>at.z),[-6.5,-4.5,-2.5,-.5,1.5])
    assert.notDeepEqual(diorama.volumes.eight[0],diorama.volumes.six[0])
    await press("framing-corner","0")
    assert.equal((await read()).corner.office,"TOWARD Folder")
    assert.deepEqual((await read()).chronology,[])
    await press("side")
    assert.equal((await read()).side,"B")
    await press("framing-seat")
    const seat = (await read()).seat
    assert.equal(seat.wedgings.length,2)
    assert.equal(seat.toward_wedgings.length,2)
    assert.equal(seat.mounted,false)
    await press("framing-panel","coiling")
    const coiling = await read()
    assert.deepEqual(coiling.footings.map(f=>f.present),[2,2])
    assert.deepEqual(coiling.footings.map(f=>f.awake),[false,false])
    assert.equal(coiling.interference.reason,"occupied_common_aperture_contact")
    assert.deepEqual(coiling.extent,{footing:3,framing:6,alternatives:[3,12]})
    await press("coiling-source")
    assert.equal((await read()).nativeCoil,true)
    await press("coiling-unclasp")
    await press("coiling-count","1")
    await press("coiling-footing","1")
    await press("coiling-count","3")
    assert.deepEqual((await read()).footings.map(f=>[f.present,f.awake]),[[1,false],[3,false]])
    for (const [index, name] of ["from","through","toward"].entries()) {
      await press("coiling-hold",name)
      const anchored = (await read()).relations
      for (const direction of ["from","through","toward"].filter(x=>x !== name))
        await press("coiling-shift",direction+":1")
      const varied = (await read()).relations
      assert.deepEqual(varied[index],anchored[index])
      assert.equal(varied.filter((part,i)=>part.index !== anchored[i].index).length,2)
    }
    await press("coiling-extent","12")
    assert.equal((await read()).alternative,12)
    assert.equal((await read()).extent.framing,6)
    await press("coiling-reclasp")
    assert.equal((await read()).condition,"prepared-reclasp")
    await press("coiling-cancel")
    assert.deepEqual((await read()).footings,coiling.footings)
    assert.deepEqual((await read()).relations,coiling.relations)

    await press("framing-panel","successor")
    assert.ok(await button("successor-floor").isDisabled())
    await press("successor-ceiling")
    assert.ok(await button("successor-floor").isDisabled())
    await press("successor-pocket","0")
    await press("successor-floor")
    const next = await read()
    assert.deepEqual(next.ceiling.a,next.opening.a)
    assert.deepEqual(next.ceiling.normal,[0,1,0])
    assert.deepEqual(next.opening.normal,[0,-1,0])
    assert.deepEqual(next.pockets.map(p=>p.elected),[true,false])
    assert.equal(next.acquired,false)
    assert.equal(next.ceiling.qualification.qualified,false)
    if (process.env.WITNESS_SCREENSHOTS)
      await aperture.screenshot({path:join(process.env.WITNESS_SCREENSHOTS,`recursive-${width}.png`)})
    await press("successor-cancel")
    assert.ok((await read()).pockets.every(p=>!p.elected))
    await press("framing-panel","stringing")
    const contact = (await read()).seam
    assert.ok(contact.point.every((value, index) => Math.abs(value - [3,1.1,-1][index]) < 1e-10))
    await press("stringing-stop","miss")
    const missed = (await read()).seam
    assert.ok(Math.abs(missed.residual-.087942731)<1e-8)
    await press("stringing-snapshot")
    assert.equal((await read()).snapshot.acquired,false)
    assert.ok(await button("stringing-save").isDisabled())
    await press("return")
    await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior, original)
    assert.deepEqual(await standing(),before)
    assert.equal(await root.locator("canvas").count(),1)

    let drafting
    if (width === 1180) {
      await panel.locator("summary").press("Enter")
      await native.locator("summary").press("Enter")
      const nativeButton = action => native.locator(`[data-native-iii="${action}"]`)
      await nativeButton("touch").press("Enter")
      await native.and(page.locator("[data-phase=seated]")).waitFor()
      await canvas.scrollIntoViewIfNeeded()
      const box = await canvas.boundingBox()
      for (let i = 0; i <= 25; i++) {
        const angle = i*Math.PI*1.75/25
        await page.mouse.move(box.x+box.width*(.5+.18*Math.cos(angle)),box.y+box.height*(.5+.18*Math.sin(angle)))
        if (i === 0) await page.mouse.down()
      }
      await page.mouse.up()
      await native.and(page.locator("[data-phase=within]")).waitFor()
      await native.locator('[data-native-door="ROOMING/01"]').press("Enter")
      for (const action of ["door","pocket","lock","confirm"]) {
        await nativeButton(action).waitFor()
        await nativeButton(action).press("Enter")
      }
      await native.and(page.locator("[data-phase=confirmed]")).waitFor()
      await native.locator("summary").press("Enter")
      await architecture()
      await press("framing-panel","stringing")
      const earlierOccasion = (await read()).occasion
      const input = page.locator("#at-rest-native-string")
      await input.fill("TEST STRING")
      await press("stringing-save")
      const signedDraft = () => page.waitForFunction(() => {
        const reading = JSON.parse(document.querySelector("#at-rest-aperture").dataset.architectureReading ?? "null")
        return reading?.section === "stringing" && reading.material.draft === "TEST STRING" && reading.material.section
      })
      await signedDraft()
      const saved = (await read()).material
      assert.ok(saved.section.path.length > 2)
      assert.equal(saved.section.road,"ribbon-source-25")
      const stale = await page.locator("#at-rest-hook").evaluate((el, occasion) => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        return new Promise(resolve => app.sendPreference("at-rest-fashion-string", {text: "STALE", occasion}, resolve))
      }, earlierOccasion)
      assert.match(stale.refusal,/current authored revision|stale/)
      assert.deepEqual(await standing().then(s=>[s.turn,s.material_present]),[0,false])
      await page.reload()
      await ready()
      await architecture()
      await press("framing-panel","stringing")
      await signedDraft()
      assert.equal((await read()).material.draft_revision,saved.draft_revision)
      drafting = {revision:saved.draft_revision, road:saved.section.road, pocket:saved.pocket, recovered:true}
    }
    assert.deepEqual(errors,[])
    results.push({viewport:[width,height], divisions:diorama.divisions, corners:4, twoWedgings:seat.wedgings.length,
      footings:coiling.footings, commonAperture:coiling.interference, prospectiveClosure:next.ceiling,
      prospectiveOpening:next.opening, pockets:next.pockets, seamContact:contact.point, seamMiss:missed.residual,
      drafting, exactReturn:true, standing:before})
    await page.close()
  }
} finally { await browser.close() }
console.log(JSON.stringify({build,results},null,2))
