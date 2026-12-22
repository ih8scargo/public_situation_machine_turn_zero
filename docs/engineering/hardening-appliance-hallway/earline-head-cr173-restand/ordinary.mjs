import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const url = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4175/machine/at-rest"
const expected = "93b55e5f68ff60c9950417eb110e2a65b72e90a0"
assert.match(url, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const profiles = JSON.parse(await readFile(process.argv[2],"utf8"))
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})

async function witness(input,width,height,profile) {
  const touch=input==="touch"
  const context=await browser.newContext({viewport:{width,height},hasTouch:touch,reducedMotion:"reduce"})
  try {
    const page=await context.newPage()
    const errors=[]
    page.on("pageerror",error=>errors.push(error.message))
    page.setDefaultTimeout(23000)
    const press=locator=>touch?locator.tap():input==="keyboard"?locator.press("Enter"):locator.click()
    const open=async details=>{
      if(await details.getAttribute("open")===null) await press(details.locator(":scope > summary"))
    }
    await page.goto(url)
    await open(page.locator(".phx-connected #steward-profile"))
    const form=page.locator("#steward-credentials")
    await form.locator("#profile_name").fill(profiles[profile])
    await form.locator("#profile_password").fill("synthetic-private-passphrase")
    await Promise.all([page.waitForNavigation({waitUntil:"domcontentloaded"}),
      press(form.locator('[value="return"]'))])
    await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
    const build=await page.locator("#at-rest").getAttribute("data-build")
    assert.equal(build,expected)
    const things=page.locator("#at-rest-things")
    const choose=async id=>{
      await open(things)
      await press(page.locator(`#at-rest-choice-${id}`))
      await page.locator(`#at-rest-aperture[data-selected="${id}"]`).waitFor()
    }
    const hook=page.locator("#at-rest-hook")
    const state=()=>hook.evaluate(node=>{
      const app=window.liveSocket.owner(node).getHook(node).appliance
      const visible=selector=>{
        const node=document.querySelector(selector)
        return Boolean(node?.getClientRects().length)
      }
      return {selected:app.selected,view:app.aperture.dataset.view,
        selectedSource:app.context.selected?.source??null,
        phase:app.native.phase,door:app.native.door?.id??null,
        preparedGallery:app.native.gallery?.prepared??null,
        prepared:app.native.prospect??null,lock:Boolean(app.native.token),
        detent:document.querySelector("#at-rest-detent")?.textContent.trim()||null,
        restepPrepared:Boolean(app.context.restep.prepared),
        restepAvailable:visible('[data-native-iii="restep-accessible"]'),
        turn:app.context.standing.turn,file:app.context.standing.file??null,
        term:app.context.restep.acquired?.draft_revision??null,
        reference:app.context.receiver_revision,acquired:app.context.restep.acquired??null}
    })
    function sameMaterial(now,before) {
      for(const key of ["turn","file","term","acquired"]) assert.deepEqual(now[key],before[key])
    }
    const bounds=()=>page.evaluate(()=>{
      const rect=id=>{
        const r=document.querySelector(id).getBoundingClientRect()
        return [r.x,r.y,r.width,r.height]
      }
      return {viewport:[innerWidth,innerHeight],documentWidth:document.documentElement.scrollWidth,
        aperture:rect("#at-rest-aperture"),panel:rect("#at-rest-understage")}
    })
    const restore=before=>page.waitForFunction(saved=>{
      const aperture=document.querySelector("#at-rest-aperture")
      return aperture.dataset.view===saved.view && aperture.dataset.selected===saved.selected
    },before)
    await choose("ninth-perch")
    const starting=await state()
    assert.equal(starting.turn,0)
    assert.equal(starting.acquired,null)
    const initialBounds=await bounds()
    const under=page.locator("#at-rest-understage")
    await open(under)
    const openedBounds=await bounds()
    const labels=await under.locator("button[data-understage]").evaluateAll(buttons=>
      buttons.map(el=>[el.dataset.understage,el.textContent.trim()]))
    const cross=under.locator('[data-understage="cross"]')
    await press(cross)
    await page.locator('#at-rest-aperture[data-selected="projectioning-crossing"]').waitFor()
    const crossState=await state()
    sameMaterial(crossState,starting)
    await press(under.locator('[data-understage="return"]'))
    await restore(starting)
    assert.deepEqual(await state(),starting)
    const native=page.locator("#at-rest-native-iii")
    const canvas=page.locator("#at-rest-canvas")
    const action=name=>native.locator(`[data-native-iii="${name}"]`)
    const status=page.locator("#at-rest-first-touch-purchase")
    await open(native)
    await action("touch").waitFor()
    let inside=null
    let firstEntry=await state()
    if(input==="keyboard") {
      await action("touch").press("Enter")
    } else {
      await choose("seated-human")
      await press(page.locator("#at-rest-center"))
      await press(page.locator("#at-rest-isolate"))
      await page.locator('#at-rest-isolate[aria-pressed="true"]').waitFor()
      await canvas.evaluate(node=>node.scrollIntoView({block:"center"}))
      firstEntry=await state()
      inside=await hook.evaluate(node=>{
        const app=window.liveSocket.owner(node).getHook(node).appliance
        const rect=app.canvas.getBoundingClientRect()
        for(let row=2;row<58;row++) for(let col=2;col<58;col++) {
          const x=rect.left+rect.width*col/60,y=rect.top+rect.height*row/60
          if(document.elementFromPoint(x,y)===app.canvas &&
             app.hitIds({clientX:x,clientY:y})[0]==="seated-human") return {x,y}
        }
        return null
      })
      assert.ok(inside,"Seated Human landmark is visible")
      if(touch) await page.touchscreen.tap(inside.x,inside.y)
      else await page.mouse.click(inside.x,inside.y)
    }
    const accepted=await status.getByText(/No material TURN/).waitFor({timeout:6500}).then(()=>true,error=>{
      if(error.name!=="TimeoutError") throw error
      return false
    })
    const first=(await status.textContent()).trim()
    if(!accepted) {
      const final=await state()
      sameMaterial(final,starting)
      assert.deepEqual(errors,[])
      return {build,input,profile,starting,initialBounds,openedBounds,crossState,exactUnderstageReturn:true,
        cameraTouch:inside,first,accepted,firstEntry,afterTouch:final,swirlExposesDoor:false,
        swirlAndSeparateDoor:null,backAtNinth:final}
    }
    assert.match(first,input==="keyboard"?/Screen ray.*unavailable/:/registered landmark trace.*signed elevation/)
    const afterTouch=await state()
    sameMaterial(afterTouch,starting)
    await action("touch").waitFor({state:"hidden"})
    const door=native.getByRole("button",{name:"Door 1",exact:true})
    const accessibleFirstTouch=await status.evaluate(el=>({role:el.getAttribute("role"),text:el.textContent.trim()}))
    const preSwirlDoors=await native.locator("#at-rest-native-doors").isVisible()
    const preSwirlDoor=await door.isVisible()
    const directCandidate=await hook.evaluate(node=>{
      const app=window.liveSocket.owner(node).getHook(node).appliance
      const box=app.canvas.getBoundingClientRect()
      for(let row=2;row<30;row++) for(let col=2;col<30;col++) {
        const x=box.left+box.width*col/30,y=box.top+box.height*row/30
        if(document.elementFromPoint(x,y)===app.canvas &&
           app.hitIds({clientX:x,clientY:y})[0]==="ROOMING/01") return {x,y}
      }
      return null
    })
    const directOnly=profile==="direct"
    if (directCandidate && (input !== "keyboard" || directOnly)) {
      if(touch) await page.touchscreen.tap(directCandidate.x,directCandidate.y)
      else await page.mouse.click(directCandidate.x,directCandidate.y)
      await page.waitForFunction(()=>document.querySelector("#at-rest-aperture").dataset.selected==="ROOMING/01",
        null,{timeout:3000}).catch(error=>{if(error.name!=="TimeoutError") throw error})
    }
    const directPick=directOnly?await page.evaluate(()=>{
      const choices=document.querySelector("#at-rest-hit-choices")
      return {note:document.querySelector("#at-rest-pick-status")?.textContent.trim(),
        choices:choices.hidden?[]:Array.from(choices.querySelectorAll("button"),button=>
          [button.dataset.thing,button.textContent.trim()])}
    }):null
    const afterFirstDoorContact=directOnly?await state():null
    const explicitDoorChoice=page.locator('#at-rest-hit-choices [data-thing="ROOMING/01"]')
    if(directOnly && await explicitDoorChoice.isVisible()) {
      await explicitDoorChoice.click()
      await page.locator('#at-rest-aperture[data-selected="ROOMING/01"]').waitFor()
    }
    const afterDirect=await state()
    assert.equal(afterDirect.phase,"seated")
    assert.equal(afterDirect.door,null)
    sameMaterial(afterDirect,starting)
    let swirlAndSeparateDoor=null
    let swirlExposesDoor=false
    let afterSwirl=null
    if(!directOnly) {
      if(input==="pointer" || touch) await press(page.locator("#at-rest-isolate"))
      await canvas.evaluate(node=>node.scrollIntoView({block:"center"}))
      const box=await canvas.boundingBox()
      const cdp=touch?await context.newCDPSession(page):null
      const samples=touch?140:28
      for(let index=0;index<=samples;index++) {
        const theta=index*Math.PI*1.75/samples
        const point={x:box.x+box.width*(.5+.18*Math.cos(theta)),
          y:box.y+box.height*(.5+.18*Math.sin(theta))}
        if(touch) await cdp.send("Input.dispatchTouchEvent",{
          type:index===0?"touchStart":"touchMove",touchPoints:[point]})
        else {
          await page.mouse.move(point.x,point.y)
          if(index===0) await page.mouse.down()
        }
      }
      if(touch) await cdp.send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]})
      else await page.mouse.up()
      swirlExposesDoor=await door.waitFor({timeout:5500}).then(()=>true,error=>{
        if(error.name!=="TimeoutError") throw error
        return false
      })
      afterSwirl=await state()
      sameMaterial(afterSwirl,starting)
      if(swirlExposesDoor) {
        assert.equal(await door.getAttribute("aria-pressed"),"false")
        await press(door)
        await page.locator('#at-rest-aperture[data-selected="ROOMING/01"]').waitFor()
        await action("door").waitFor()
        const addressed=await state()
        sameMaterial(addressed,starting)
        // ROOMING Regard is a read. Its BACK is separate from native Return.
        await press(action("regard-rooming"))
        await action("back-gallery").waitFor()
        await press(action("back-gallery"))
        await action("door").waitFor()
        const backed=await state()
        sameMaterial(backed,starting)
        await press(action("door"))
        await action("pocket").waitFor()
        await press(action("pocket"))
        await action("lock").waitFor()
        const prepared=await state()
        assert.deepEqual(prepared.prepared.address,[0,0])
        assert.equal(prepared.lock,false)
        await press(action("lock"))
        await action("unlock").waitFor()
        const locked=await state()
        assert.equal(locked.lock,true)
        assert.equal(locked.detent,null)
        assert.equal(locked.restepAvailable,false)
        await press(action("unlock"))
        await action("lock").waitFor()
        const unlocked=await state()
        assert.equal(unlocked.lock,false)
        assert.deepEqual(unlocked.prepared,prepared.prepared)
        await press(action("close"))
        await page.waitForFunction(()=>{
          const node=document.querySelector("#at-rest-hook")
          return window.liveSocket.owner(node).getHook(node).appliance.native.phase==="within"
        })
        const withdrawn=await state()
        assert.equal(withdrawn.prepared,null)
        assert.equal(withdrawn.lock,false)
        for(const phase of [prepared,locked,unlocked,withdrawn]) sameMaterial(phase,starting)
        swirlAndSeparateDoor={afterSwirl,addressed,backed,prepared,locked,unlocked,withdrawn,
          doorWasUnselected:true}
      }
    }
    await action("return").press("Enter")
    await page.waitForFunction(()=>!document.querySelector("#at-rest-first-touch-purchase").textContent.trim())
    const nativeCameraRestored=await page.waitForFunction(
      view=>document.querySelector("#at-rest-aperture").dataset.view===view,
      firstEntry.view,{timeout:3000}).then(()=>true,error=>{
        if(error.name!=="TimeoutError") throw error
        return false
      })
    const returned=await state()
    sameMaterial(returned,starting)
    await choose("ninth-perch")
    const backAtNinth=await state()
    sameMaterial(backAtNinth,starting)
    assert.deepEqual(errors,[])
    return {build,input,starting,initialBounds,openedBounds,understageLabels:labels,
      crossState,exactUnderstageReturn:true,cameraTouch:inside,first,accepted,firstEntry,afterTouch,
      accessibleFirstTouch,profile,preSwirlDoors,preSwirlDoor,directCandidate,directPick,afterFirstDoorContact,afterDirect,
      swirlExposesDoor,afterSwirl,swirlAndSeparateDoor,returned,nativeCameraRestored,backAtNinth}
  } finally {
    await context.close()
  }
}

try {
  const output=[]
  const cases=process.argv[4]==="--direct"
    ? [["keyboard",1280,920,"direct"]]
    : [["keyboard",1280,920,"keyboard"],["pointer",1280,920,"pointer"],
      ["touch",390,844,"portrait"],["touch",390,844,"portraitrepeat"],["touch",844,390,"landscape"]]
  for(const args of cases) {
    output.push(await witness(...args))
    console.log("Read",args.join(" "))
  }
  await writeFile(process.argv[3],JSON.stringify(output,null,2)+"\n")
} finally {
  await browser.close()
}
