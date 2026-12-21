// ee09d447, two existing TURN 0 owners. No card event, lock or sweep.
import {readFileSync} from "node:fs"
import {spawnSync} from "node:child_process"
const src=readFileSync("test/browser/gobbs_seated_wall_facing.mjs","utf8")
const end=src.indexOf("  await open(panel)")
if(end<0)throw Error("seated harness changed")
for(const owner of ["first","second"]){
 const script=src.slice(0,end).replace("fixture.visitor","fixture."+owner)+`
 const arch=page.locator("#at-rest-architecture")
 const act=(k,v)=>press(arch.locator('[data-architecture="'+k+'"]'+(v?'[data-value="'+v+'"]':'')).filter({visible:true}))
 const atlas=()=>page.locator("#at-rest-aperture").evaluate(el=>JSON.parse(el.dataset.architectureReading).atlas)
 const receipt=()=>hook.evaluate(el=>{
   const c=window.liveSocket.owner(el).getHook(el).appliance.context
   return [c.standing,c.receiver_revision,c.restep,c.native_iii]
 })
 const entry=await view(), before=await receipt()
 assert.ok(before[2].prepared&&!before[2].acquired&&!before[2].token)
 await page.evaluate(()=>{
   window.count130=0
   new MutationObserver(rows=>rows.forEach(r=>window.count130+=r.addedNodes.length)).observe(document.querySelector("#at-rest-detent"),{childList:true})
 })
 await open(arch)
 await act("open","framing")
 await act("framing-panel","diorama")
 const home=await view()
 await act("atlas-focus","cards")
 const seen=new Set(), cards=[]
 for(let i=9;i>=0;i--){
   const x=await atlas()
   cards[i]=x
   assert.equal(x.index,i)
   assert.match(x.note,/NINE needs the signed SEAM assignment/)
   seen.add(x.face)
   await act("side")
   const y=await atlas()
   seen.add(y.face)
   assert.equal(y.index,i)
   assert.notEqual(x.chart,y.chart)
   assert.deepEqual(await receipt(),before)
   await act("side")
   assert.deepEqual(await atlas(),x)
   if(i)await act("atlas-step","-1")
 }
 assert.equal(seen.size,20)
 for(let i=1;i<=9;i++){
   await act("atlas-step","1")
   assert.deepEqual(await atlas(),cards[i])
 }
 console.log("${owner} all 20 faces, inverse and forward")
 await act("atlas-focus","doors")
 const initial=await atlas()
 const doors=new Set()
 for(let i=0;i<8;i++){
   const d=await atlas()
   doors.add(d.door)
   await act("side")
   assert.equal((await atlas()).door,d.door)
   await act("side")
   assert.deepEqual(await atlas(),d)
   await act("atlas-step","1")
 }
 assert.equal(doors.size,8)
 assert.deepEqual(await atlas(),initial)
 await act("atlas-focus","pointer")
 const w=await atlas()
 let n=0
 for(let i=0;i<w.count;i++){
   const item=await atlas()
   assert.match(item.note,/No stock clearance inferred/)
   if(item.note.includes("within SIX"))n++
   await act("atlas-step","1")
 }
 assert.deepEqual(await atlas(),w)
 await act("atlas-return")
 assert.deepEqual(await view(),home)
 await act("return")
 assert.deepEqual(await view(),entry)
 assert.deepEqual(await receipt(),before)
 assert.equal(await page.evaluate(()=>window.count130),0)
 assert.deepEqual(errors,[])
 console.log("${owner} 8 bearings, within SIX",n,"of",w.count,"exact Return")
 } finally {await browser.close()}`
 const r=spawnSync(process.execPath,["--input-type=module"],{input:script,stdio:["pipe","inherit","inherit"]})
 if(r.status!==0)process.exit(r.status??1)
}
