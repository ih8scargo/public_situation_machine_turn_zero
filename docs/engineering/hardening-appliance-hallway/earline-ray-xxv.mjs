// Run from held checkout with synthetic CR109 environment. No profile data printed.
import {readFileSync} from "node:fs"
import {spawnSync} from "node:child_process"
const prefix=readFileSync("test/browser/cr109.mjs","utf8").split("  // Exercise both independent receivers")[0]
if(!prefix.endsWith("assert.equal(landing.standing.turn,0)\n"))throw Error("Check fixture")
async function visit(actor,peer,turn){
  const {page,button,hook,snapshot}=actor
  const q=id=>page.locator("#ninth-course-"+id)
  const press=id=>button(q(id))
  const initial=await snapshot(), untouched=await peer.snapshot()
  const at=async(i,side,compare=false)=>{
    await page.waitForFunction(([i,side,c])=>{
      const r=JSON.parse(document.querySelector("#ninth-course").dataset.reading||"null")
      return r?.ordinal===i && r.chart===side && (!c || !!r.conjoint)
    },[i,side,compare],{timeout:12000})
    return JSON.parse(await page.locator("#ninth-course").getAttribute("data-reading"))
  }
  const packet=async()=>page.locator("#ninth-course").evaluate(el=>{
    const ctx=JSON.parse(el.closest("main").dataset.encompassingContext)
    const card=JSON.parse(el.dataset.ninthCourse)[9]
    return {...ctx,source:card.charts.A,ordinal:9,mode:"thing",chart:"A",elected:true}
  })
  const request=(who,p)=>who.hook.evaluate((el,p)=>new Promise(done=>{
    window.liveSocket.owner(el).getHook(el).pushEvent("at-rest-encompassing-read",p,done)
  }),p)
  await press("open")
  await q("card").selectOption("0")
  await at(0,"A")
  const faces=new Set()
  for(let i=0;i<=9;i++){
    if(i)await press("next")
    const r=await at(i,"A")
    assert.equal(r.shared_seat.turn,turn)
    assert.equal(r.shared_seat.material_delta,0)
    await press("reciprocal")
    const b=await at(i,"B")
    assert.equal(b.shared_seat.turn,turn)
    if(!turn) assert.equal(b.receiver,null)
    for(const v of [r,b])faces.add(v.shared_seat.chart+"-"+v.chart+"-"+v.ordinal)
    await press("reciprocal")
    await at(i,"A")
  }
  assert.equal(faces.size,20)
  assert.ok(await q("next").isDisabled())
  console.log(turn,"20 readings")
  const p=await packet()
  for(const [change,why] of [[{owner_scope:"other"},"foreign_owner"],[{receiver_revision:null},"stale_receiver"],[{ordinal:10},"unregistered_ordinal"],[{conjoint:{door:"wrong",index:0,source:"wrong"}},"wrong_conjoint_source"]]){
    assert.equal((await request(actor,{...p,...change})).refusal,why)
  }
  assert.ok((await request(peer,p)).refusal)
  const extra=await request(actor,{...p,region:"unregistered"})
  assert.equal(extra.reading.ordinal,9)
  assert.ok(!extra.reading.conjoint)
  await button(q("conjoint").locator(":scope > summary"))
  await press("compare")
  await at(9,"A",true)
  await press("back")
  assert.ok(!(await at(8,"A")).conjoint)
  await press("next")
  assert.ok(!(await at(9,"A")).conjoint)
  for(let i=8;i>=0;i--){await press("back");await at(i,"A")}
  assert.ok(await q("back").isDisabled())
  await press("return")
  assert.deepEqual(await snapshot(),initial)
  console.log(turn,"comparison lost on exit, exact Card Return")
  const pick=async id=>{
    const list=page.locator("#at-rest-things")
    if(await list.getAttribute("open")===null)await button(list.locator(":scope > summary"))
    await button(page.locator("#at-rest-choice-"+id))
    await page.locator('#at-rest-aperture[data-selected="'+id+'"]').waitFor()
  }
  const tamp=(action,token,patch={})=>hook.evaluate((el,p)=>new Promise(done=>{
    const app=window.liveSocket.owner(el).getHook(el).appliance
    app.sendPreference("at-rest-tamping",{revision:app.root.dataset.build,source:app.context.selected.source,...p},done)
  }),{action,token,...patch})
  assert.ok((await tamp("elect")).refusal)
  await pick("pointingable")
  const baseline=await snapshot()
  assert.ok((await tamp("elect",null,{source:"foreign"})).refusal)
  const first=await tamp("elect")
  assert.ok(first.token)
  const moved=await tamp("away",first.token)
  assert.ok(moved.token)
  assert.ok((await tamp("toward",first.token)).refusal)
  assert.ok((await tamp("away",moved.token)).refusal)
  const flip=await tamp("chart",moved.token)
  const pull=await tamp("toward",flip.token)
  const ret=await tamp("return",pull.token)
  assert.ok(ret.returned)
  assert.deepEqual(ret.reading,first.reading)
  assert.ok((await tamp("away",pull.token)).refusal)
  assert.deepEqual(await snapshot(),baseline)
  await pick("ninth-perch")
  assert.deepEqual(await snapshot(),initial)
  assert.deepEqual(await peer.snapshot(),untouched)
  console.log(turn,"TAMPING exact Return and peer unchanged")
}
const run=spawnSync(process.execPath,["--input-type=module"],{stdio:["pipe","inherit","inherit"],input:prefix+"\n"+visit.toString()+
  "\n await visit(b,a,0); await visit(a,b,1); assert.deepEqual(errors,[])\n}finally{await browser.close()}"})
process.exitCode=run.status??1
