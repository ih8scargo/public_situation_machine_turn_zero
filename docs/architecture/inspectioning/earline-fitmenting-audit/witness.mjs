import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {writeFile} from "node:fs/promises"

const repo=process.cwd()
const git=(...args)=>execFileSync("git",args,{cwd:repo,encoding:"utf8"}).trim()
const executable="7da5cc0fc079b9426536b7c28b0c4153db8a8e10"
const plan="570513d426981c8ab9483a69a2ef75ba93033485"
const auditAuthority="cec0b1eb6f5dfb322abe948c613be4504f96d1fc"
const bill="b28a795b77b0c7df6f57478b6804eb451603c780"
const proposal="docs/engineering/hardening-appliance-hallway/one-appliance/groundward-fitmenting/"
const native=JSON.parse(git("show",plan+":"+proposal+"registrations.json"))
const early=JSON.parse(git("show","ff58e7c364ef9c820a8e3ee3c9c42103af450244:docs/architecture/inspectioning/earlene-groundward-filing/native.json"))
const near=(a,b)=>assert.ok(Math.abs(a-b)<1e-11)
const coordinates=(a,b)=>a.forEach((n,i)=>near(n,b[i]))
const pointB=([x,y,z])=>[x+3,z+5.02,.4-y]
const vectorB=([x,y,z])=>[x,z,-y]
const ci="docs/architecture/constitutional-invariants/"
const registry=ci+"register.json"
const gate=ci+"constructioning-gate.mjs"
const custody=[registry,gate,ci+"engineering-round.mjs",".github/workflows/constitutional-gate.yml"].map(path=>{
  const blob=git("rev-parse",executable+":"+path)
  assert.equal(git("rev-parse","HEAD:"+path),blob)
  return {path,blob}
})
assert.equal(git("diff","--name-only",executable,bill,"--","lib","assets","config","priv","test","mix.exs","mix.lock"),"")
const needle=native.needle_and_XT
const xyz=native.landinging.volumetric_six
const datum=native.here_here.ceiling_successor_floor
needle.native_shaft_A.forEach((p,i)=>coordinates(pointB(p),needle.native_shaft_B[i]))
coordinates(vectorB(needle.native_shaft_axis_A),needle.native_shaft_axis_B)
coordinates(vectorB(datum.receiving_normal_ceiling_A),datum.receiving_normal_ceiling_B)
coordinates(vectorB(datum.receiving_normal_floor_A),datum.receiving_normal_floor_B)
coordinates(vectorB(xyz.axisA),xyz.axisB)
assert.equal(datum.actual_acquired,false)
const inverseMisses=Object.fromEntries(Object.entries(needle.address_comparisons).map(([key,value])=>{
  assert.equal(value.inside_drawn_segment,false)
  assert.ok(value.unbounded_axis_parameter<0 || value.unbounded_axis_parameter>1)
  return [key,{axisDistance:value.unbounded_axis_distance,segmentParameter:value.unbounded_axis_parameter}]
}))
const fitments={
  wheel:native.landinging.installed_EN_Throning_Wheel,
  firstXt:needle.mounted_first_XT,secondXt:needle.mounted_second_XT,needleAxis:needle.mounted_axis,
  socketExtents:native.groundward_attachment.mounted_eye_socket_extents,
  attachedFolder:native.groundward_attachment.physical_folder_attachment,
  valveCollar:native.mixing_collar_cloth.mounted_valve_to_collar,
  loadedCloth:native.mixing_collar_cloth.loaded_cloth_deformation,
  wall:native.wall_to_surfacing.directed_installed_transform,
  bodilyLanding:native.wall_to_surfacing.qualified_bodily_landing,
  recurringFour:native.wall_to_surfacing.recurring_FOUR
}
assert.ok(Object.values(fitments).every(v=>v===null))
const preserved=early.replay.files
assert.equal(preserved.draft_origin.id,"garden-notes")
assert.equal(preserved.turn_two_bound_file,"garden-log")
assert.deepEqual(preserved.verified_cabinet_turns,[1,2])

const {chromium}=await import(process.env.STEERING_PLAYWRIGHT??"playwright")
const address="http://127.0.0.1:4402"
assert.equal((await (await fetch(address+"/machine/status")).text()).trim(),"PSM private appliance "+executable)
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const results=[]

try {
  for(const [width,height,touch] of [[1280,920,false],[390,844,true],[844,390,true]]) {
    const context=await browser.newContext({viewport:{width,height},hasTouch:touch,reducedMotion:"reduce"})
    const forwarded=new Set()
    const blocked=[]
    await context.route("**/*",route=>{
      const request=route.request()
      if(new URL(request.url()).origin===address && ["GET","HEAD"].includes(request.method())) return route.continue()
      blocked.push(request.method())
      return route.abort()
    })
    await context.routeWebSocket("**/live/websocket*",socket=>{
      const server=socket.connectToServer()
      socket.onMessage(payload=>{
        const frame=JSON.parse(String(payload))
        if(frame[3]==="event") {
          const event=frame[4].event
          if(!["at-rest-context","at-rest-conjoint"].includes(event)){
            blocked.push(event)
            return
          }
          forwarded.add(event)
        }
        server.send(payload)
      })
      server.onMessage(payload=>socket.send(payload))
    })
    try {
      const page=await context.newPage()
      page.setDefaultTimeout(10000)
      assert.equal((await page.goto(address+"/machine/at-rest")).status(),200)
      await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
      assert.equal(await page.locator("#at-rest").getAttribute("data-build"),executable)
      const panel=page.locator("#at-rest-conjoint")
      const summary=panel.locator(":scope > summary")
      const button=name=>panel.locator('[data-conjoint-action="'+name+'"]')
      const activate=target=>touch?target.tap():target.press("Enter")
      const hook=page.locator("#at-rest-hook")
      const snapshot=()=>hook.evaluate(el=>{
        const app=window.liveSocket.owner(el).getHook(el).appliance
        return new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(()=>resolve({
          pose:JSON.parse(app.aperture.dataset.view), standing:app.context.standing,
          receiver:app.context.receiver_revision, storage:app.context.native_iii,
          geometry:app.context.geometry_revision
        }))))
      })
      await hook.evaluate(el=>{
        const app=window.liveSocket.owner(el).getHook(el).appliance
        app.sendPreference("at-rest-context",{
          restore:"ninth-perch",source:app.things.get("ninth-perch").source
        },reply=>app.acceptReply(reply))
      })
      await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
      const before=await snapshot()
      assert.equal(before.geometry,native.geometry)
      const read=async chart=>{
        await panel.and(page.locator('[data-chart="'+chart+'"]')).waitFor()
        const json=await panel.locator("[data-conjoint-measures]").textContent()
        return {data:JSON.parse(json),bytes:Buffer.byteLength(JSON.stringify(JSON.parse(json)))}
      }
      await activate(summary)
      const a=await read("A")
      await activate(button("B"))
      const b=await read("B")
      assert.equal(a.data.optical.opened.moving_pan_polygon,null)
      assert.equal(a.data.phase.pending.opened,false)
      assert.equal(a.data.material.identity,undefined)
      assert.equal(a.data.computing.real_real.point,null)
      assert.deepEqual(a.data.groundward,b.data.groundward)
      await activate(button("A"))
      assert.deepEqual((await read("A")).data,a.data)
      await activate(button("return"))
      await panel.and(page.locator(":not([open])")).waitFor()
      assert.deepEqual(await snapshot(),before)
      assert.equal(await page.locator("#at-rest-aperture canvas").count(),1)

      let delayedFirstReply=null
      if(!touch) {
        await hook.evaluate(el=>{
          const app=window.liveSocket.owner(el).getHook(el).appliance
          const original=app.sendPreference.bind(app)
          app.sendPreference=(event,data,reply)=>{
            if(event==="at-rest-conjoint"&&data.action==="elect"){
              original(event,data,packet=>{
                window.releaseEarlineRead=()=>{
                  delete window.releaseEarlineRead
                  app.sendPreference=original
                  reply(packet)
                }
              })
              return
            }
            original(event,data,reply)
          }
        })
        await activate(summary)
        await page.waitForFunction(()=>typeof window.releaseEarlineRead==="function")
        await page.locator("#at-rest-canvas").press("ArrowRight")
        const pending=await snapshot()
        assert.notDeepEqual(pending.pose,before.pose)
        await page.evaluate(()=>window.releaseEarlineRead())
        await read("A")
        await activate(button("B"))
        await read("B")
        await activate(button("return"))
        await panel.and(page.locator(":not([open])")).waitFor()
        assert.deepEqual(await snapshot(),pending)
        delayedFirstReply={viewChangedBeforeReply:true,returnToReplyTimeView:true,
          returnToElectionTimeView:false,standingPreserved:true}
      }
      assert.deepEqual(blocked,[])
      results.push({viewport:[width,height],touch,events:[...forwarded],exactQuiescentReturn:true,
        compactReadingBytes:{A:a.bytes,B:b.bytes},delayedFirstReply})
    } finally {await context.close()}
  }
} finally {await browser.close()}

await writeFile(process.argv[2],JSON.stringify({
  authority:auditAuthority,proposal:plan,billClosure:bill,executable,geometry:native.geometry,
  custody,fitments,finiteNeedleControls:inverseMisses,preparedCeilingNormalsOpposed:true,
  independentlyReadPriorTwoFilePacket:{draft:preserved.draft_origin.id,acquired:preserved.turn_two_bound_file,
    verifiedCabinetTurns:preserved.verified_cabinet_turns},
  results
},null,2)+"\n")
