import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium}=await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const origin="http://127.0.0.1:4398"
const build="29bc8b90bd4423037b66eda384acda5275f75f7d"
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const cases=[]

async function compare(width,height,touch) {
  const ctx=await browser.newContext({viewport:{width,height},hasTouch:touch})
  const denied=[],errors=[],events=[]
  await ctx.route("**/*", route=>{
    const req=route.request()
    if(new URL(req.url()).origin===origin&&["GET","HEAD"].includes(req.method()))return route.continue()
    denied.push(req.method());return route.abort()
  })
  await ctx.routeWebSocket("**/live/websocket*", ws=>{
    const server=ws.connectToServer()
    ws.onMessage(message=>{
      const row=JSON.parse(String(message))
      if(row[3]==="event"){
        if(!["at-rest-primitive-read","at-rest-circuit-read"].includes(row[4]?.event)){
          denied.push(row[4]?.event);return
        }
        events.push([row[4].event,row[4].value?.id,row[4].value?.chart])
      }
      server.send(message)
    });server.onMessage(data=>ws.send(data))
  })
  try{
    const page=await ctx.newPage()
    page.on("pageerror",error=>errors.push(error.name))
    const status=await ctx.request.get(origin+"/machine/status")
    assert.match(await status.text(),new RegExp(build))
    await page.goto(origin+"/machine/at-rest")
    const main=page.locator("#appliance-shell"), root=page.locator("#shell-aperture")
    assert.equal(await main.getAttribute("data-build"),build)
    await page.waitForFunction(()=>window.liveSocket?.isConnected()&&document.querySelector("#shell-aperture")?.dataset.witness)
    const manifest=JSON.parse(await root.getAttribute("data-primitive-registration"))
    const circuit=JSON.parse(await root.getAttribute("data-circuit-registration"))
    const scene=await root.getAttribute("data-source"), before=await root.getAttribute("data-witness")
    const standing=await main.getAttribute("data-standing")
    assert.equal(JSON.parse(standing).identity,"fresh")
    assert.equal(manifest.geometry_revision,circuit.geometry_revision)
    const evidence=await root.evaluate(el=>[...el.querySelectorAll("button,input,textarea,[contenteditable]")]
      .map(node=>({type:node.tagName,label:(node.getAttribute("aria-label")||node.textContent).trim().replace(/\s+/g," "),
        id:node.id}))
      .filter(row=>/NEEDLE|SOUND|UN-BUTTON|TRAVERSALING SEAT|THROUGH THE BAR|DRAFT|SOUNDING HORN/i.test(row.label)
          ||["INPUT","TEXTAREA"].includes(row.type)))
    const lookup=(event,id,o={})=>root.evaluate((el,{event,params})=>{
      const hook=window.liveSocket.owner(el).getHook(el)
      return new Promise(resolve=>hook.pushEvent(event,params,resolve))
    },{event,params:{id,chart:"A",revision:build,geometry_revision:manifest.geometry_revision,...o}})
    const read=(id,chart)=>lookup("at-rest-primitive-read",id,{chart}).then(r=>r.registration)
    const [needle,posture,scope,light,pointing]=await Promise.all(
      ["G12","G15","G17","G24","G25"].map(id=>read(id,"A")))
    const a=await read("inscription-letter-18","A")
    const b=await read("inscription-letter-18","B")
    assert.equal(a.digest,b.digest)
    assert.equal(a.frame.va_vb,null)
    assert.equal(b.frame.va_vb,null)
    assert.equal(a.geometry.letter,"N")
    assert.deepEqual(await lookup("at-rest-primitive-read",a.id,{geometry_revision:"stale"}),{refusal:"stale_geometry_revision"})
    const credentials={office:"seat",source:circuit.seat.source}
    assert.deepEqual(await lookup("at-rest-circuit-read","seat",{...credentials,geometry_revision:"stale"}),
      {refusal:"stale_geometry_revision"})
    const seat=(await lookup("at-rest-circuit-read","seat",credentials)).reading
    assert.equal(seat.seat_wedging.degrees,135)
    assert.equal(seat.re_sounding.degrees,180)
    const after=await root.getAttribute("data-witness")
    assert.equal(after,before)
    assert.equal(await main.getAttribute("data-standing"),standing)
    assert.equal(await root.getAttribute("data-source"),scene)
    assert.deepEqual(errors,[])
    assert.deepEqual(denied,[])
    return {viewport:[width,height],touch,build,geometry:manifest.geometry_revision,
      pan:needle.geometry.needle.station,postureSourceKeys:Object.keys(posture.geometry.things),
      perch:scope.geometry.perch.origin,shownRegisteredOptics:{eye:light.geometry.optics.eye,light:light.geometry.optics.light},
      pointingable:pointing.geometry.things.pointingable?.origin??null,
      seat:{origin:seat.anchor,wedge:seat.seat_wedging,reSoundingAxis:seat.re_sounding,
        eye:seat.signed.A.eye,referenceCamera:seat.signed.A.reference_camera,relativeLevel:seat.signed.A.relative_level},
      letter:{id:a.id,interval:a.geometry.interval,digest:a.digest,localOnly:true},controls:evidence,
      connectedRefusals:["stale primitive geometry","stale Seat circuit geometry"],
      unchangedViewAndStanding:true,events,denied}
  }finally{await ctx.close()}
}
try{
  for(const size of [[1280,900,false],[390,844,true],[844,390,true]])cases.push(await compare(...size))
  await writeFile(process.argv[2],JSON.stringify({origin,cases},null,2)+"\n")
}finally{await browser.close()}
