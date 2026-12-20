// Native root. Same disposable CR109 pair, with PSM_CAMERA_ONLY=1.
import {readFileSync} from "node:fs"
import {spawnSync} from "node:child_process"
let source=readFileSync("test/browser/cr109.mjs","utf8")
function add(key,extra){
  if(source.split(key).length!==2)throw Error(key)
  source=source.replace(key,key+"\n"+extra)
}
add("const initialScroll = await scroll()",`
  const focus=()=>page.evaluate(()=>document.activeElement.id)
  await page.evaluate(()=>{
    const el=document.querySelector("#at-rest-restep-status")
    window.ringChanges=[]
    new MutationObserver(()=>window.ringChanges.push(el.textContent)).observe(el,{subtree:true,childList:true,characterData:true})
  })`)
add("const across = await capture()",`
  assert.equal(await focus(),"at-rest-ninth-switch")`)
add("const restored = await capture()",`
  assert.equal(await focus(),"at-rest-ninth-switch")`)
add("await button(back)",`
  assert.equal(await focus(),"at-rest-canvas")`)
const start=source.indexOf('      await press("atlas-focus","body")')
const stop=source.indexOf('      if (process.env.PSM_CAMERA_ONLY',start)
if(start<0 || stop<start)throw Error("Unexpected course")
source=source.slice(0,start)+`
  await press("atlas-focus","gallery")
  const initial=await atlas()
  assert.equal(initial.count,8)
  const scenes=[]
  const frames=[]
  for(let i=0;i<8;i++){
    const mark=await atlas()
    assert.equal(mark.index,i)
    if(!mark.note.includes("W → opening"))throw Error("origin")
    if(i<3){
      await page.waitForTimeout(300)
      assert.deepEqual(await atlas(),mark)
      await press("atlas-show")
      const picture=await capture()
      frames.push(picture)
      scenes.push(picture.center)
      await button(page.locator("#at-rest-atlas-back"))
      await press("side")
      assert.notEqual((await atlas()).chart,mark.chart)
      await press("side")
      assert.deepEqual(await atlas(),mark)
    }
    await press("atlas-step","1")
  }
  assert.deepEqual(await atlas(),initial)
  console.log("Distinct centers",new Set(scenes.map(p=>p.toString("base64"))).size)
  await press("atlas-return")
  assert.deepEqual(await camera(actor),entering)
  assert.deepEqual(await camera(other),peer)
  `+source.slice(stop)
add('await actor.snapshot(),baseline)\n        assert.deepEqual(await other.snapshot(),untouched)',`
    for(const delta of [-54,54,54]){
      const refused=await actor.hook.evaluate((el,d)=>new Promise(resolve=>{
        const app=window.liveSocket.owner(el).getHook(el).appliance
        app.sendPreference("at-rest-native-iii",{action:"restep-sweep",token:"unarmed",face:"A",from:[300,60],toward:[300,60+d]},r=>resolve(!!r.refusal))
      }),delta)
      assert.ok(refused)
    }
    assert.deepEqual(await actor.snapshot(),baseline)
    assert.deepEqual(await other.snapshot(),untouched)
    console.log("status mutations",await page.evaluate(()=>window.ringChanges.length))`)
const r=spawnSync(process.execPath,["--input-type=module"],{input:source,stdio:["pipe","inherit","inherit"],env:{...process.env,PSM_CAMERA_ONLY:"1"}})
process.exitCode=r.status??1
