// From a84775c8 use the CR-127 wrapper beside this file and isolated saved TWO fixture.
import {readFileSync} from "node:fs"
import {spawnSync} from "node:child_process"
const [mode,owner]=process.argv.slice(2)
process.env.PSM_PAIR_POCKET="rooming:pretend/01/pocketing/02"
if(!["pair","wall"].includes(mode)||!["first","second"].includes(owner))throw Error("mode and owner")
let base=readFileSync(new URL("./earline-wall-xxxvi.mjs",import.meta.url),"utf8")
const extra=mode==="pair"?`
  program=program.replace("app.aperture.dataset.view]","app.aperture.dataset.view,app.context.restep,app.context.native_iii]")
  after("const prior=await snapshot()",\`
    assert.equal(prior[3].acquired,null)
    assert.equal(prior[3].token,null)
    console.log("prepared",!!prior[3].prepared,"owner ${owner}")
  \`)
  after("await waitPair(l,r)",\`
    const current=(await read()).pair
    assert.deepEqual(current.receiver_revision,prior[1])
    if(prior[3].prepared){
      assert.equal(current.subject.pocket,prior[3].prepared.pocket)
      assert.deepEqual(current.subject.address,prior[3].prepared.address)
    }
    const result=await hook.evaluate(async e=>{
      const app=window.liveSocket.owner(e).getHook(e).appliance
      const {contacts,source,side}=app.architecture.barPair
      const [a,b]=contacts
      const data={operation:"pair",token:app.onOnToken,source,side,contacts}
      const send=patch=>new Promise(resolve=>app.sendPreference("at-rest-on-on",{...data,...patch},resolve))
      const bad=[]
      for(const patch of [{contacts:[b,a]},{contacts:[a]},{contacts:[b]},{contacts:[a,{...b,id:a.id}]},{contacts:[a,{...b,point:a.point}]},{token:"stale"},{source:"other"},{contacts:[a,{...b,delta:6}]}]){
        const r=await send(patch)
        bad.push(Boolean(r.refusal && !r.pair))
      }
      const ok=await send({})
      return {bad,ok:JSON.stringify(ok.pair)===JSON.stringify(app.architecture.barPair)}
    })
    assert.deepEqual(result,{bad:Array(8).fill(true),ok:true})
    assert.deepEqual(await snapshot(),prior)
    assert.match(await el("architecture-status").textContent(),/Same grip references on B/)
  \`)
  program=program.replace('const profile=(await readFile(process.env.PSM_PAIR_PROFILE,"utf8")).trim()', 'const profile=JSON.parse(await readFile(process.env.PSM_HERE_FIXTURE,"utf8")).${owner}')
`:`
  const start=program.indexOf("  await open(panel)")
  const end=program.indexOf("  const architecture=page.locator")
  if(start<0||end<=start)throw Error("wrong harness")
  program=program.slice(0,start)+observer+";"+program.slice(end)
  program=program.replace("fixture.second","fixture.${owner}")
  program=program.replace("receiver: app.context.receiver_revision","receiver: app.context.receiver_revision,restep:app.context.restep,native:app.context.native_iii")
  after("  const held=await view()",\`
    assert.equal(held.restep.acquired,null)
    assert.equal(held.restep.token,null)
    console.log("prepared",!!held.restep.prepared,"owner ${owner}")
  \`)
  after("    const m=await atlas()",\`
    if([0,1,4,22].includes(i)){
      for(const mode of ["ground","inclined"]){
        await use("atlas-motion",mode)
        const trial=await atlas()
        assert.equal(trial.index,i)
        assert.match(trial.note,/coral B at 90° trial.*binding open.*WIDTH unelected.*no Window or A04 arrival/)
        assert.match(trial.note,mode==="ground"?/Eye parallel/:/Light outside V 1.217425.*inside V 0.967425/)
        await use("side")
        assert.notEqual((await atlas()).chart,trial.chart)
        await use("side")
        assert.deepEqual(await atlas(),trial)
      }
      await use("atlas-motion","wall")
      assert.deepEqual(await atlas(),m)
    }
  \`)
`
base=base.replace('const run=spawnSync',extra+'\nconst run=spawnSync')
const result=spawnSync(process.execPath,["--input-type=module","-",mode],{input:base,stdio:["pipe","inherit","inherit"]})
process.exitCode=result.status??1
