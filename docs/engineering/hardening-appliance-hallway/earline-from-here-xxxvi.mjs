// Invoke from the pinned native root with the private CR109 pair and VIEWS.
import {readFileSync} from "node:fs"
import {spawnSync} from "node:child_process"
let code=readFileSync(new URL("./earline-netting-xxv.mjs",import.meta.url),"utf8")
function insert(anchor, extra){
  if(code.split(anchor).length!==2)throw Error(anchor)
  code=code.replace(anchor,anchor+"\n"+extra)
}
insert("const {page,button}=actor",`
    const camera=()=>actor.hook.evaluate(el=>{
      const c=window.liveSocket.owner(el).getHook(el).appliance.camera
      return [...c.position.toArray(),...c.quaternion.toArray(),...c.projectionMatrix.elements]
    })
    const savedCamera=await camera()
    assert.ok(savedCamera.every(Number.isFinite))
    const scroll=()=>page.evaluate(()=>[scrollX,scrollY])
    const initialScroll=await scroll()`)
insert("assert.deepEqual(await actor.snapshot(),baseline)",`
    await page.evaluate(()=>new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(()=>r()))))
    const returned=await camera()
    console.log("RETURN",JSON.stringify({exact:JSON.stringify(returned)===JSON.stringify(savedCamera),initialScroll,finalScroll:await scroll(),delta:Math.max(...returned.map((x,i)=>Math.abs(x-savedCamera[i])))}))`)
code=code.replace('"zoom","wall22"','"zoom","reach2","wall22"')
const run=spawnSync(process.execPath,["--input-type=module"],{input:code,stdio:["pipe","inherit","inherit"],env:{...process.env,FOLD:"1",COMBINED:"1"}})
process.exitCode=run.status??1
