import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"
const origin=process.env.EARLINE_ORIGIN || "http://127.0.0.1:14746"
assert.match(origin,/^http:\/\/127\.0\.0\.1:\d+$/)
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT)
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const result=[]
try {
  for (const [width,height,input] of [[1280,920,"mouse"],[390,844,"touch"],[844,390,"keyboard"]]) {
    const page=await browser.newPage({viewport:{width,height},hasTouch:input==="touch",reducedMotion:"reduce"})
    const refused = await browser.newPage({viewport:{width,height},hasTouch:input==="touch",reducedMotion:"reduce"})
    await refused.addInitScript(() => {
      const ac=window.AudioContext??window.webkitAudioContext
      ac.prototype.resume=()=>Promise.reject(new DOMException("Test denied", "NotAllowedError"))
    })
    const read = pg => pg.locator("#at-rest-sounding")
    const activate = locator => input==="touch"?locator.tap():input==="keyboard"?locator.press("Enter"):locator.click()
    const use=async pg=>{
      const errors=[]; pg.setDefaultTimeout(8000)
      pg.on("pageerror",e=>errors.push(e.message))
      assert.equal((await pg.goto(origin+"/machine/at-rest")).status(),200)
      await pg.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
      assert.equal(await pg.locator("#at-rest").getAttribute("data-build"),"d15137eb66185f3d844380d266f1666acec24508")
      const status=read(pg).locator("span[role=status]")
      assert.equal(await status.textContent(),"SOUNDING off")
      assert.equal(await read(pg).getByRole("button",{name:"Test SOUNDING"}).isDisabled(),true)
      await activate(read(pg).getByRole("button",{name:"Enable SOUNDING"}))
      return {status,errors}
    }
    const ok=await use(page)
    await page.waitForFunction(()=>document.querySelector("#at-rest-sounding [role=status]").textContent==="SOUNDING enabled")
    const mute=read(page).getByRole("button",{name:"Mute",exact:true})
    await activate(mute)
    await page.waitForFunction(()=>document.querySelector("#at-rest-sounding [role=status]").textContent==="Muted")
    assert.equal(await mute.getAttribute("aria-pressed"),"true")
    assert.equal(await read(page).getByRole("button",{name:"Test SOUNDING"}).isDisabled(),true)
    const denied=await use(refused)
    await refused.waitForFunction(()=>document.querySelector("#at-rest-sounding [role=status]").textContent==="SOUNDING unavailable")
    assert.equal(await read(refused).getByRole("button",{name:"Test SOUNDING"}).isDisabled(),true)
    assert.deepEqual(ok.errors,[])
    assert.deepEqual(denied.errors,[])
    result.push({viewport:[width,height],input,initialSilent:true,trustedEnable:true,simulatedBrowserAdmissionRefusal:true,mutedAccessible:true})
    await page.close()
    await refused.close()
  }
} finally {await browser.close()}
await writeFile(process.argv[2]||"/tmp/earline-native-audio.json",JSON.stringify(result,null,2)+"\n")
