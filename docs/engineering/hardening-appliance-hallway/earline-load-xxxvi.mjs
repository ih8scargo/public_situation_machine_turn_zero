// Read-only browser witness. Run at the candidate root, using two existing saved TURN 0 drafts.
// Requires PSM_SEATED_FIXTURE pointing to an isolated gobbs_here_engaging_fixture result.
import {readFileSync} from "node:fs"
import {spawnSync} from "node:child_process"
const source=readFileSync("test/browser/gobbs_seated_wall_facing.mjs","utf8")
const end=source.indexOf("  await open(panel)")
if(end<0)throw Error("Unexpected seated fixture")
for(const [owner,file] of [["first","garden-notes"],["second","garden-log"]]){
 const program=source.slice(0,end).replace("fixture.visitor","fixture."+owner)+`
 const fixed=()=>hook.evaluate(e=>{
   const ctx=window.liveSocket.owner(e).getHook(e).appliance.context
   return [ctx.standing,ctx.receiver_revision,ctx.restep,ctx.native_iii]
 })
 const prior=await fixed(), camera=await view()
 assert.ok(prior[2].prepared)
 assert.equal(prior[2].acquired,null)
 assert.equal(prior[2].token,null)
 assert.equal(prior[2].wedging,null)
 assert.ok(await page.locator("#at-rest-seated-wedging").evaluate(e=>e.hidden))
 await page.evaluate(()=>{
   window.loadClicks=0
   new MutationObserver(rows=>rows.forEach(r=>window.loadClicks+=r.addedNodes.length))
     .observe(document.querySelector("#at-rest-detent"),{childList:true})
 })
 await open(panel)
 const loc=panel.locator("[data-conjoint-localities]")
 const cages=loc.locator("[data-native-cages]")
 const load=cages.locator("[data-native-loading]")
 const initial=await local("A")
 assert.equal(initial.file.id,"${file}")
 await open(loc)
 await open(cages)
 const inspect=async side=>{
   const opening=await local(side)
   assert.deepEqual(opening.file,initial.file)
   const packet=await send("at-rest-conjoint",{action:"inscriptioning"})
   assert.deepEqual(packet.cages.map(c=>c.letter),["O","N","M"])
   assert.equal(packet.localities.chart,side)
   await loc.locator("[data-locality-binding]").getByText("View "+side,{exact:false}).waitFor()
   const ready=packet.native_loading
   assert.equal(ready.standing,"refused")
   for(const k of ["mark","registered_extent","issuing","material_transfer"])assert.equal(ready[k],null)
   assert.equal(await load.evaluate(el=>el.hidden),true)
   assert.ok(await load.locator("[data-loading-elect]").isDisabled())
   assert.ok(!(await loc.innerText()).includes(ready.refusal))
   const wrong=await send("at-rest-conjoint",{action:"elect-loading",occurrence:{identity:"unfiled",ordinal:1,cage_face:packet.cages[0].id,cage_index:packet.cages[0].index,source:{}}})
   assert.equal(wrong.native_loading?.standing,"refused")
   assert.deepEqual(await fixed(),prior)
   return packet
 }
 const a=await inspect("A")
 await press(chart("B"))
 const b=await inspect("B")
 assert.deepEqual(b.cages.map(c=>c.id),a.cages.map(c=>c.id))
 for(const [i,c] of a.cages.entries()){
   assert.deepEqual(c.native,b.cages[i].native)
   pointNear(pointB(c.native.anchor),b.cages[i].signed.anchor)
   c.native.edges.forEach((edge,j)=>edge.forEach((p,k)=>pointNear(pointB(p),b.cages[i].signed.edges[j][k])))
 }
 await press(chart("A"))
 assert.deepEqual(await inspect("A"),a)
 await press(chart("return"))
 await page.locator('#at-rest-conjoint:not([open])').waitFor()
 assert.deepEqual(await view(),camera)
 assert.deepEqual(await fixed(),prior)
 assert.equal(await page.evaluate(()=>window.loadClicks),0)
 await open(page.locator("#at-rest-understage"))
 const part=k=>page.locator("[data-en-helmet-"+k+"]")
 const act=k=>press(page.locator('[data-docent="furnishing-helmet-'+k+'"]'))
 await open(page.locator("[data-en-helmet]"))
 let previous
 for(const side of ["A","B"]){
   await part("face").selectOption(side)
   await act("arcs")
   await part("arcs-status").getByText(new RegExp("Chart "+side+".*Acquired Traversaling is unavailable")).waitFor()
   const arc=JSON.parse(await part("arc-reading").textContent())
   for(const path of ["reference","excursion"]){
     if(previous)assert.deepEqual(arc[path].native,previous[path].native)
     assert.ok(arc[path].inverse_residual<1e-9)
     await part("path").selectOption(path)
     const priorPose=await view()
     await act("point")
     assert.match(await part("position").textContent(),/station 1/)
     await act("later")
     assert.match(await part("position").textContent(),/station 2/)
     await act("withdraw")
     assert.deepEqual(await view(),priorPose)
   }
   previous=arc
   await part("path").selectOption("acquired")
   await act("point")
   assert.match(await part("position").textContent(),/No acquired Road/)
   assert.deepEqual(await fixed(),prior)
 }
 await act("return")
 assert.deepEqual(await fixed(),prior)
 assert.deepEqual(await view(),camera)
 assert.equal(await page.evaluate(()=>window.loadClicks),0)
 assert.deepEqual(errors,[])
 console.log(layout,"${owner}",a.cages.length,"Cages, hidden refusal, A B A and exact Return")
 } finally {await browser.close()}`
 const result=spawnSync(process.execPath,["--input-type=module"],{input:program,stdio:["pipe","inherit","inherit"]})
 if(result.status!==0)process.exit(result.status??1)
}
