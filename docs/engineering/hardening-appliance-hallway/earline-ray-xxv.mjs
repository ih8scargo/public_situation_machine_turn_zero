// Run from held checkout with synthetic CR109 environment. No profile data printed.
import {readFileSync} from "node:fs"
import {spawnSync} from "node:child_process"
async function visual(actor,owner,stage){
  const {page,hook}=actor
  await page.evaluate(()=>new Promise(done=>requestAnimationFrame(()=>requestAnimationFrame(()=>done()))))
  const result=await hook.evaluate(el=>{
    const app=window.liveSocket.owner(el).getHook(el).appliance
    const arch=app.architecture, t=arch.wallTrial, ray=t.ray
    const objects=arch.group.children
    const lines=objects.filter(o=>o.isLine && o.geometry.attributes.position)
    const projected=p=>app.camera.position.clone().fromArray(p).project(app.camera).toArray()
    const check=points=>{
      const ideal=points.flat()
      const errors=lines.map(o=>o.geometry.attributes.position.array).filter(v=>v.length===ideal.length)
        .map(v=>Math.max(...ideal.map((x,i)=>Math.abs(x-v[i]))))
      return Math.min(...errors)
    }
    const expected=[t.face,t.table.path,[t.from,t.target],arch.seatReading.wall.seam,
      arch.seatReading.wall.faces.monitor_near,t.room.edges]
    if(ray)expected.push([ray.center,ray.target])
    if(t.mobile)expected.push(t.mobile.screen,t.mobile.net,[t.mobile.camera,ray.target],[t.mobile.eye,ray.target])
    if(t.upper)expected.push(t.upper)
    const target=ray?.target??t.target
    const p=projected(target)
    return {side:arch.side,faces:expected.length,residual:Math.max(...expected.map(check)),
      marker:objects.some(o=>o.isMesh && o.position.distanceTo(app.camera.position.clone().fromArray(target))<1e-8),
      bounds:p,visible:arch.group.visible,attached:arch.group.parent===app.scene,
      turn:app.context.standing.turn,pin:!!arch.seatReading.wall.cob,
      trial:ray?[ray.center,ray.target,ray.b,ray.back]:[t.target],
      size:[app.renderer.domElement.width,app.renderer.domElement.height]}
  })
  console.log(owner,stage,JSON.stringify(result))
  assert.ok(result.attached && result.visible && result.marker && result.residual<1e-6)
  assert.equal(result.pin,owner==="issuer")
  const canvas=page.locator("#at-rest-canvas")
  await canvas.screenshot({path:process.env.RAY_VIEWS+"/"+owner+"-"+stage+"-"+result.side+".png"})
}
async function checkSweep(w,owner){
  const {roundabout,mobile}=await import("file://"+process.cwd()+"/assets/js/at-rest-wall.js")
  const polar=(angle,elevation=0,depth=3)=>roundabout(w,{aim:"polar",angle:String(angle),elevation:String(elevation),depth:String(depth)})
  const close=(a,b)=>assert.ok(Math.hypot(...a.map((v,i)=>v-b[i]))<1e-9)
  const outcomes={}
  for(let i=-360;i<=360;i++){
    const r=polar(i)
    close(r.target,polar(i+360).target)
    close(r.back,r.target)
    for(const h of r.hits)outcomes[h.state]=(outcomes[h.state]||0)+1
  }
  for(const a of [-135.25,0,45.25,90.1,359.999]){
    for(const e of [-90,-25,25,90]){
      const r=polar(a,e)
      close(r.target,r.back)
    }
  }
  for(const bad of [()=>polar(0,91),()=>polar(0,0,0),()=>roundabout(w,{aim:"address"},w.screen)])assert.throws(bad)
  for(const a of [89.999,89.9999,89.99999,90,90.00001]){
    try{polar(a); console.log(owner,a,"returned")}catch(e){console.log(owner,a,e.message)}
  }
  // Place only synthetic instruments about the existing pin, never change its standing.
  const target=w.cob?.pin??w.screen
  const pos=(z,x=0)=>target.map((v,i)=>v+[x,0,z][i]).join(" ")
  const input={unit:"ft",six:"6",chair:w.body.seat.join(" "),offset:"0 0 0",normal:"0 1 0",
    x:"1 0 0",y:"0 1 0",right:"1 0 0",up:"0 1 0",glass:pos(-1),width:"1",height:"1",
    phoneX:"1 0 0",netX:"1 0 0",phoneY:"0 1 0",netY:"0 1 0",phoneW:".2",phoneH:".3",
    netW:"1",netH:"1",phone:pos(-2.1),net:pos(-.5),optical:pos(-2),viewer:pos(-3),mobile:"catch",aim:"pin"}
  const trial=(diff={},point=target)=>mobile(w,{...input,...diff},point).verdict
  assert.throws(()=>trial({optical:pos(0)}),/depth/)
  if(w.cob){
    assert.match(trial(),/Registered COB pin reference only/)
    for(const x of [.5,1])assert.match(trial({net:pos(-.5,x)}),/outside receiving Net/)
    assert.match(trial({glass:pos(-1,2)}),/check Eye/)
    assert.match(trial({},w.screen),/changed COB/)
  }else assert.match(trial(),/Refused/)
  console.log(owner,trial())
  const r=polar(0)
  console.log(owner,"sweep",outcomes,"offsets",r.offsets,"screen",r.center,"target",r.target)
}
if(process.argv.includes("--visual")){
  let src=readFileSync("test/browser/cr109.mjs","utf8").split("  await a.enter()")[0]
  const after=(key,more)=>{
    if(!src.includes(key))throw Error(key)
    src=src.replace(key,key+"\n"+more)
  }
  after('assert.equal(seat.wall.facet_assignment,null)','await checkSweep(seat.wall,actor===a?"issuer":"visitor")')
  after('await result(/Observationary Net · interior/)','await visual(actor,actor===a?"issuer":"visitor","net")')
  after('assert.match(await output.textContent(),/B target/)','await visual(actor,actor===a?"issuer":"visitor","net")')
  src=src.replace('        await field("width").fill("0")','        await visual(actor,actor===a?"issuer":"visitor","swing")\n        await field("width").fill("0")')
  const run=spawnSync(process.execPath,["--input-type=module"],{stdio:["pipe","inherit","inherit"],input:visual.toString()+"\n"+checkSweep.toString()+"\n"+src+
    "\nassert.equal(evidence.recovered,2); assert.deepEqual(errors,[]); console.log('owner order and reload passed')\n}finally{await browser.close()}"})
  process.exit(run.status??1)
}
async function postCourse(){
  const {chromium}=await import(process.env.STEERING_PLAYWRIGHT)
  const {default:assert}=await import("node:assert/strict")
  const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,args:["--no-sandbox","--enable-unsafe-swiftshader"]})
  try{
    for(const order of ["next","back"]){
      const page=await browser.newPage({viewport:{width:1440,height:980}})
      page.setDefaultTimeout(15000)
      const q=id=>page.locator("#diorama-"+id)
      await page.goto("http://127.0.0.1:4819/workshop/engineering-quarry/diorama-at-rest")
      await page.waitForSelector("#diorama-at-rest[data-regarding]")
      const read=()=>page.evaluate(()=>new Promise(done=>requestAnimationFrame(()=>requestAnimationFrame(()=>done({
        state:JSON.parse(document.querySelector("#diorama-at-rest").dataset.regarding),
        pose:JSON.parse(document.querySelector("#diorama-record-text").textContent).comparison.rotation
      })))))
      if(await q("90544").getAttribute("open")===null)await q("90544").locator("summary").first().click()
      await q("standing").selectOption("EIGHTH/reciprocal")
      const initial=(await read()).state
      assert.equal(initial.selected.id,"cb:yt-pipe/outer/28-29/2-3")
      const step=async dir=>{
        await q("rotation-"+dir).press("Enter")
        const {state,pose}=await read()
        assert.deepEqual(state.selected,initial.selected)
        return pose
      }
      let poses=[]
      for(let i=0;i<10;i++){
        const p=await step(order)
        assert.equal(p.angle_about_plus_Y,order==="next"?(i%9)*45:360-(i%9)*45)
        poses.push(p)
      }
      assert.equal(new Set(poses.map(p=>p.rest_digest)).size,1)
      assert.deepEqual(poses[0],poses[9])
      for(let i=0;i<3;i++)await step(order)
      const restart=await step(order==="next"?"back":"next")
      assert.equal(restart.angle_about_plus_Y,order==="next"?360:0)
      await q("return").press("Enter")
      assert.deepEqual((await read()).state,initial)
      console.log(order,poses.map(p=>p.angle_about_plus_Y),restart.angle_about_plus_Y,"exact Return")
      await page.close()
    }
  }finally{await browser.close()}
}
if(process.argv.includes("--post")){await postCourse();process.exit(0)}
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
