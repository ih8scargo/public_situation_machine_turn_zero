// From the pinned native root using disposable CR109 synthetic credentials.
import {readFileSync} from "node:fs"
import {spawnSync} from "node:child_process"
async function inspect(actor,label) {
  const {page,hook}=actor
  await page.evaluate(()=>new Promise(done=>requestAnimationFrame(()=>requestAnimationFrame(()=>done()))))
  const report=await hook.evaluate((el,label)=>{
    const app=window.liveSocket.owner(el).getHook(el).appliance
    const arch=app.architecture, group=arch.group, a=arch.source.atlas, r=a.seating
    const t=arch.wallTrial, scene=group.getObjectByName("registered-atlas")
    const pos=p=>app.camera.position.clone().fromArray(p)
    const project=p=>pos(p).project(app.camera).toArray()
    const canvas=app.renderer.domElement, box=canvas.getBoundingClientRect()
    const lines=[]
    group.traverse(o=>{if(o.isLine)lines.push(o.geometry.attributes.position.array)})
    const error=path=>{
      const v=path.flat()
      return Math.min(...lines.filter(l=>l.length===v.length).map(l=>Math.max(...v.map((x,i)=>Math.abs(x-l[i])))))
    }
    const paths=[...arch.source.body]
    const key=arch.focus, i=arch.stage
    if(key==="house"||key==="seated"){
      const ray=i===0?r.outward:r.returning
      paths.push([ray.from,ray.toward])
    }
    if(key==="scissors")paths.push(a.scissors[i].table,a.scissors[i].seam)
    const sw=a.sweep
    let witness={}
    if(sw && !t){
      if(["house","piece","seated","sweep"].includes(key))
        paths.push(...sw.piece.lower,...sw.piece.upper,...sw.stock.seat,...sw.stock.axle)
      if(key==="sweep"){
        const q=sw.poses[i]
        paths.push(...q.rims,sw.cylinder)
        witness={minY:Math.min(...q.rims.flat().map(p=>p[1])),sample:q.sample,center:q.center,tilt:q.tilt}
      }
      if(key==="gallery"){
        const w=sw.wedges[i]
        paths.push(...sw.wedges.map(v=>v.floor),w.opening,[r.issuing,w.center])
        witness={id:w.id,az:w.azimuth}
      }
      if(key==="macaroni"){
        const f=sw.sections[i%4],q=sw.poses[i<4?0:5]
        paths.push(sw.tube,...sw.sections.map(v=>v.section),f.opening,q.rims[0],[q.center,f.a])
        witness={angle:f.angle,open:f.opening_hit.inside,t:f.section_hit.parameter,center:q.center}
      }
      if(key==="rodding"){
        const seat=arch.source.seat_back,q=seat.receivers[i]
        paths.push(q.corners,sw.cylinder,[seat.table,q.target,seat.groundward],[seat.from_here,q.target])
        witness={key:q.key,seat:q.seat_forward?.parameter,from:seat.table,to:q.target}
      }
    }
    if(t)paths.push([t.from,t.target])
    let target=t?.ray?.target??t?.target??r.issuing
    if(key==="fold"){
      const e=r.excursion, f=arch.foldRead()
      target=f.target
      paths.push(e.placed,e.original,[r.eye,e.direct.tip],[e.direct.tip,e.direct.to],e.upper,f.wall.corners,e.seam,e.bar,e.post,f.table.rims[0],...e.xt.map(x=>x.points))
      const neutral=e.wall[0].corners
      witness={mode:arch.motion,i,chart:arch.side,stations:f.wall.stations,angle:f.wall.degrees,
        length:f.leg?.length,tip:f.leg?.tip,installed:e.installed,
        inverse:Math.max(...f.wall.inverse.map((p,j)=>pos(p).distanceTo(pos(neutral[j])))),
        fixed:f.wall.corners.map((p,j)=>pos(p).distanceTo(pos(neutral[j]))<1e-9),
        marked:scene.children.some(o=>o.isMesh && o.position.distanceTo(pos(target))<1e-8)}
    }
    if(key==="squares"&&i===3){
      const q=r.binding.squares[i]
      paths.push(q.placed,q.original)
      target=q.placed[2]
      witness={stage:i,chart:arch.side,source:q.original[2],direct:pos(r.eye).distanceTo(pos(target)),via:pos(r.issuing).distanceTo(pos(target))}
    }
    if(key==="scissors"){
      const q=a.scissors[i]
      paths.push(q.upper,q.lower)
      target=q.lower[0]
      witness={stage:i,angle:q.degrees}
    }
    const ndc=project(target), x=box.x+(1+ndc[0])*box.width/2,y=box.y+(1-ndc[1])*box.height/2
    const top=Number.isFinite(x+y)?document.elementFromPoint(x,y):null
    const points=[]
    scene?.traverse(o=>{
      if(o.isLine)for(let j=0;j<o.geometry.attributes.position.count;j++)
        points.push(pos(target).fromBufferAttribute(o.geometry.attributes.position,j).applyMatrix4(o.matrixWorld).project(app.camera).toArray())
    })
    return {witness,problem:ndc.every(Number.isFinite)?undefined:{eye:app.camera.position.toArray(),view:arch.view(),invalid:lines.map((l,i)=>l.every(Number.isFinite)?null:i).filter(x=>x!=null)},turn:app.context.standing.turn,body:arch.source.body.length,
      attached:group.parent===app.scene&&group.visible,err:Math.max(...paths.map(error)),
      client:[x,y,innerWidth,innerHeight],dims:[box.width,box.height],target,ndc,top:top===canvas?"canvas":top?.id||top?.tagName||"outside viewport",
      marker:group.children.some(o=>o.isMesh&&o.position.distanceTo(pos(target))<1e-8),
      beyond:points.filter(p=>p.some(v=>Math.abs(v)>1)).length,vertices:points.length,
      ...(key==="scissors"?{tilt:a.scissors[i].tilt,wall:a.scissors[i].degrees}:{}),
      ...(t?{msg:app.element("wall-locator").textContent}:{}),
      ...(label==="plan"?{seating:[r.eye,r.issuing,r.binding.table,a.seat,a.sacral],bodyBinding:a.public_sources["seated-human"].source}:{}),
      ...(label==="net"?{net:arch.seatReading.wall.cob?.net?.hit?.parameter??null}:{})}
  },label)
  console.log(label,JSON.stringify(report))
  assert.ok(report.attached&&report.body>0&&report.err!==null&&report.err<1e-5)
  if(report.witness.mode){
    if(process.env.CONTROL)assert.ok(report.ndc.every(Number.isFinite))
    assert.equal(report.witness.installed,null)
    assert.ok(report.witness.marked && report.witness.inverse<1e-9)
    const [left,right]=report.witness.stations
    assert.deepEqual(report.witness.fixed,[!left,!right,!right,!left])
    if(label==="zoom")assert.ok(Math.hypot(...report.ndc.slice(0,2))<1e-6)
  }
  if(label==="fit")assert.ok(report.marker&&report.ndc.every(n=>Math.abs(n)<=1))
  const archived=!!process.env.SWEEP
  if(process.env.VIEWS && (process.env.COMBINED?["plan","front","transverse","oblique","zoom","wall22","half2","table3"]:process.env.FOLD?["fieldplan","fieldfront","fieldoblique","fieldB","flap"]:archived?["piece","gallery0","rodding0","sweep0","sweep3","macaroni2","fit"]:["plan","front","oblique","body","tip2","before","fit","back"]).includes(label))
    await page.locator("#at-rest-canvas").screenshot({path:process.env.VIEWS+"/"+report.turn+"-"+label+(label==="flap"?report.witness.stage:"")+".png"})
}
let src=readFileSync("test/browser/cr109.mjs","utf8").split("  await a.enter()")[0]
function add(key,code){
  if(!src.includes(key))throw Error(key)
  src=src.replace(key,key+"\n"+code)
}
add('assert.equal((await atlas()).aspect,aspect)','await inspect(actor,aspect)')
add('await press("atlas-focus",name)','await inspect(actor,name)')
add('const atStart = await atlas()',`
if(!${src.includes('["sweep",6]')} && (name==="scissors"||name==="seated"||name==="squares")){
  for(let j=0;j<count;j++){
    await inspect(actor,(name==="scissors"?"tip":name)+j)
    await press("atlas-step","1")
  }
  assert.deepEqual(await atlas(),atStart)
}`)
if(src.includes('["sweep",6]')){
  add('for(let i=1;i<atStart.count;i++) {','await inspect(actor,name+(i-1))')
  add('assert.notEqual((await atlas()).chart,atStart.chart)','await inspect(actor,name+"B")')
  add('assert.equal((await atlas()).index,atStart.count-1)','if(["sweep","gallery","macaroni","rodding"].includes(name))await inspect(actor,name+(atStart.count-1))')
}
add('await result(/Observationary Net · interior/)','await inspect(actor,"net")')
add('const saved = await aperture.getAttribute("data-view")','await inspect(actor,"before")')
add('await page.waitForFunction(()=>document.querySelector("#at-rest-wall-locator").textContent.startsWith("Target in frame"))','await inspect(actor,"fit")')
add('await page.waitForFunction(v=>document.querySelector("#at-rest-aperture").dataset.view===v,saved)','await inspect(actor,"back")')
if(process.env.FOLD){
  const boundary=src.indexOf("  // Exercise both independent receivers")
  if(boundary<1)throw Error("Check receiver fixture")
  // Optional local causal control. Change one argument in the disposable
  // browser response only. Do not change the served assets or checkout.
  if(process.env.CONTROL){
    if(!process.env.COMBINED)throw Error("Use COMBINED for the control")
    const anchor="  const page = await context.newPage()"
    if(!src.slice(0,boundary).includes(anchor))throw Error(anchor)
    src=src.replace(anchor,anchor+`
    await page.route(/assets.*app.*[.]js/,async route=>{
      const url=new URL(route.request().url())
      assert.equal(url.hostname,"127.0.0.1")
      const response=await route.fetch()
      const body=await response.text()
      const before="dir.length, color.active, 0.16, 0.09"
      assert.equal(body.split(before).length,2)
      console.log("BROWSER CONTROL ONLY")
      await route.fulfill({response,body:body.replace(before,"dir.length(), color.active, 0.16, 0.09")})
    })`)
  }
  src=src.slice(0,src.indexOf("  // Exercise both independent receivers"))+`
  for(const actor of (resume?[a,b]:[b,a])){
    const peer=actor===a?b:a
    const baseline=await actor.snapshot(),untouched=await peer.snapshot()
    const {page,button}=actor
    const panel=page.locator("#at-rest-architecture")
    if(await panel.getAttribute("open")===null)await button(panel.locator(":scope > summary"))
    const press=(k,v)=>button(panel.locator('[data-architecture="'+k+'"]'+(v===undefined?'':'[data-value="'+v+'"]')).filter({visible:true}))
    await press("open","framing")
    await press("framing-panel","diorama")
    if(process.env.COMBINED){
      await press("atlas-focus","fold")
      for(const aspect of ["plan","front","transverse","oblique"]){
        await press("atlas-view",aspect)
        await inspect(actor,aspect)
      }
      await press("atlas-target")
      await inspect(actor,"zoom")
      await press("atlas-target")
      for(const [motion,count] of [["reach",5],["wall",25],["half",4],["table",6]]){
        await press("atlas-motion",motion)
        const read=()=>actor.hook.evaluate(el=>window.liveSocket.owner(el).getHook(el).appliance.architecture.atlasRead())
        const initial=await read()
        assert.equal(initial.motion,motion)
        assert.equal(initial.count,count)
        if(process.env.CONTROL && !["reach","half"].includes(motion))continue
        const sign=resume?-1:1
        for(let j=0;j<count;j++){
          const k=(j*sign+count)%count
          assert.equal((await read()).index,k)
          await inspect(actor,motion+k)
          await press("atlas-step",String(sign))
        }
        assert.deepEqual(await read(),initial)
        await press("side")
        await inspect(actor,motion+"B")
        await press("side")
        assert.deepEqual(await read(),initial)
      }
    }else{
    await press("atlas-focus","squares")
    await press("atlas-step","-1")
    for(const aspect of ["plan","front","oblique"]){
      await press("atlas-view",aspect)
      await inspect(actor,"field"+aspect)
    }
    await press("side")
    await inspect(actor,"fieldB")
    await press("side")
    await press("atlas-focus","scissors")
    for(const step of [-1,-1,1,1]){
      await press("atlas-step",String(step))
      await inspect(actor,"flap")
    }
    }
    await press("atlas-return")
    await press("return")
    await page.waitForFunction(v=>{const d=document.querySelector("#at-rest-aperture").dataset;return !d.architectureReading&&d.view===v},baseline.view)
    assert.deepEqual(await peer.snapshot(),untouched)
    assert.deepEqual(await actor.snapshot(),baseline)
  }
  assert.deepEqual(errors,[])
  console.log("fold views returned")
  `
}
const run=spawnSync(process.execPath,["--input-type=module"],{stdio:["pipe","inherit","inherit"],input:inspect.toString()+"\n"+src+(process.env.FOLD?"\n}finally{await browser.close()}":
  "\nassert.equal(evidence.recovered,2); assert.deepEqual(errors,[]); console.log('two recovered')\n}finally{await browser.close()}")})
process.exitCode=run.status??1
