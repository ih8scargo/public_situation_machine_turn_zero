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
    const target=t?.ray?.target??t?.target??r.issuing
    const ndc=project(target), x=box.x+(1+ndc[0])*box.width/2,y=box.y+(1-ndc[1])*box.height/2
    const top=document.elementFromPoint(x,y)
    const points=[]
    scene?.traverse(o=>{
      if(o.isLine)for(let j=0;j<o.geometry.attributes.position.count;j++)
        points.push(pos(target).fromBufferAttribute(o.geometry.attributes.position,j).applyMatrix4(o.matrixWorld).project(app.camera).toArray())
    })
    return {witness,turn:app.context.standing.turn,body:arch.source.body.length,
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
  if(label==="fit")assert.ok(report.marker&&report.ndc.every(n=>Math.abs(n)<=1))
  const archived=!!process.env.SWEEP
  if(process.env.VIEWS && (archived?["piece","gallery0","rodding0","sweep0","sweep3","macaroni2","fit"]:["plan","front","oblique","body","tip2","before","fit","back"]).includes(label))
    await page.locator("#at-rest-canvas").screenshot({path:process.env.VIEWS+"/"+report.turn+"-"+label+".png"})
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
const run=spawnSync(process.execPath,["--input-type=module"],{stdio:["pipe","inherit","inherit"],input:inspect.toString()+"\n"+src+
  "\nassert.equal(evidence.recovered,2); assert.deepEqual(errors,[]); console.log('two recovered')\n}finally{await browser.close()}"})
process.exitCode=run.status??1
