// Native fbdb7ad8 root, fresh isolated CR094 pair only.
import {readFileSync} from "node:fs"
import {spawnSync} from "node:child_process"
let src=readFileSync("test/browser/cr094.mjs","utf8")
const replace=(key,repl)=>{
  if(src.split(key).length!==2)throw Error("fixture changed")
  src=src.replace(key,repl)
}
replace('    assert.equal((await state()).isolated,true)',`
    assert.equal((await state()).isolated,true)
    await actor.hook.evaluate(el=>{
      const app=window.liveSocket.owner(el).getHook(el).appliance
      const raw=app.sendPreference.bind(app)
      const log=window.events124=[]
      const output=document.querySelector("#at-rest-detent")
      if(output.textContent.trim())throw Error("premature")
      new MutationObserver(rs=>rs.forEach(r=>r.addedNodes.forEach(n=>log.push(n.textContent))))
        .observe(output,{childList:true})
      app.sendPreference=(type,p,cb)=>{
        if(p?.action!=="restep-sweep")return raw(type,p,cb)
        window.repeat124=()=>new Promise(resolve=>raw(type,p,r=>{cb(r);resolve(!!r.refusal)}))
        raw(type,p,r=>{cb(r);cb(r);window.deliver124=()=>cb(r)})
      }
    })`)
replace('    await act("restep-accessible")',`
    const events=()=>page.evaluate(()=>window.events124)
    assert.deepEqual(await events(),[])
    const refused=await actor.hook.evaluate((el,token)=>new Promise(resolve=>{
      const app=window.liveSocket.owner(el).getHook(el).appliance
      app.sendPreference("at-rest-native-iii",{action:"restep-sweep",token,face:"B",
        from:[300,0],toward:[300,54]},r=>resolve(!!r.refusal))
    }),lock.token)
    assert.ok(refused)
    assert.deepEqual(await state(),lock)
    assert.deepEqual(await events(),[])
    await act("restep-accessible")`)
replace('    return b\n}',`
    const once=await events()
    assert.equal(once.length,1)
    assert.match(once[0],/PRETEND.*CLICK.*RE-STANDING COB.*TURN 0 → 1/)
    await page.evaluate(()=>window.deliver124())
    assert.ok(await page.evaluate(()=>window.repeat124()))
    assert.deepEqual((await state()).acquired,acquired)
    assert.deepEqual(await events(),once)
    console.log("one visual event, duplicate and spent replay held",page.viewportSize())
    return b
}`)
replace('fixture.pupil,layouts[0]','fixture.pupil,layouts[2]')
src=src.slice(0,src.indexOf('  if(!resume) {'))+`
  assert.equal(errors.length,0)
} finally {await browser.close()}`
const r=spawnSync(process.execPath,["--input-type=module"],{input:src,stdio:["pipe","inherit","inherit"],env:{...process.env,PSM_RESUME:""}})
process.exitCode=r.status??1
