import assert from "node:assert/strict"
import {spawn} from "node:child_process"
import {existsSync,mkdtempSync,readFileSync,rmSync,writeFileSync,renameSync} from "node:fs"
import {join} from "node:path"
import {setTimeout as delay} from "node:timers/promises"

const scratch=process.env.GOBBS_CONJOINT_SCRATCH
const route="http://127.0.0.1:"+process.env.GOBBS_CONJOINT_PORT+"/machine/at-rest"
assert.match(route,/^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const fixture=JSON.parse(readFileSync(join(scratch,"browser-fixture.json"),"utf8"))
const results=[]
let firstOwnerReference
for(const [side,width,height,touch] of [["a",1280,920,false],["b",390,844,true],["elector",1280,920,false]]) {
  const profile=mkdtempSync(join(scratch,"chromium-"))
  const chrome=spawn(process.env.GOBBS_CONJOINT_CHROMIUM??"chromium",[
    "--headless=new","--no-sandbox","--disable-background-networking","--no-first-run",
    "--use-angle=swiftshader","--enable-unsafe-swiftshader","--remote-debugging-port=0",
    "--user-data-dir="+profile,"about:blank"
  ],{stdio:"ignore"})
  try {
    const portFile=join(profile,"DevToolsActivePort")
    for(let i=0;!existsSync(portFile)&&i<100;i++) await delay(60)
    const port=readFileSync(portFile,"utf8").split("\n")[0]
    let page
    for (let attempt=0; !page && attempt<100; attempt++) {
      const pages = await fetch("http://127.0.0.1:"+port+"/json/list").then(r=>r.json())
      page = pages.find(target=>target.type==="page")
      if (!page) await delay(60)
    }
    assert.ok(page,"Chromium did not expose its initial page")
    const ws=new WebSocket(page.webSocketDebuggerUrl)
    await new Promise((ok,reject)=>{ws.addEventListener("open",ok);ws.addEventListener("error",reject)})
    const pending=new Map()
    const exceptions=[]
    let id=0
    ws.addEventListener("message",({data})=>{
      const msg=JSON.parse(data)
      if(msg.id){pending.get(msg.id)(msg);pending.delete(msg.id)}
      if(msg.method==="Runtime.exceptionThrown") exceptions.push(msg.params.exceptionDetails)
    })
    async function send(method,params={}) {
      const key=++id
      const reply=await new Promise(ok=>{pending.set(key,ok);ws.send(JSON.stringify({id:key,method,params}))})
      assert.ok(!reply.error,JSON.stringify(reply.error))
      return reply.result
    }
    async function evaluate(expression) {
      const {result,exceptionDetails}=await send("Runtime.evaluate",{expression,awaitPromise:true,returnByValue:true})
      assert.ok(!exceptionDetails,JSON.stringify(exceptionDetails))
      return result.value
    }
    async function until(expression) {
      for(let i=0;i<240;i++){
        const answer=await evaluate(expression)
        if(answer) return answer
        await delay(100)
      }
      throw new Error("Native browser condition did not settle: "+expression)
    }
    const query=s=>"document.querySelector("+JSON.stringify(s)+")"
    const app="window.liveSocket?.owner(document.querySelector('#at-rest-hook'))?.getHook(document.querySelector('#at-rest-hook'))?.appliance"
    const activate=s=>evaluate(query(s)+".click()")
    const open=async s=>{if(!await evaluate(query(s)+".open")) await activate(s+" > summary")}
    await send("Page.enable")
    await send("Runtime.enable")
    await send("Emulation.setDeviceMetricsOverride",{width,height,deviceScaleFactor:1,mobile:touch})
    if(touch) await send("Emulation.setTouchEmulationEnabled",{enabled:true,maxTouchPoints:1})
    await send("Page.navigate",{url:route})
    const signIn = async () => {
      await until("!!document.querySelector('.phx-connected #steward-credentials')")
      await open("#steward-profile")
      await evaluate(`(()=>{
        const form=document.querySelector("#steward-credentials");
        form.querySelector("#profile_name").value=${JSON.stringify(fixture[side])};
        form.querySelector("#profile_password").value="synthetic-private-passphrase";
        form.requestSubmit(form.querySelector('[name="profile[action]"][value="return"]'));
      })()`)
      await until("!!document.querySelector('.phx-connected #steward-authenticated')")
    }
    await signIn()
    const elected = side === "elector"
    await until(app+"?.context?.standing?.turn === "+(elected ? 0 : 1))
    await until(`${query("#at-rest")}?.dataset.build === ${JSON.stringify(fixture.build)}`)
    await open("#at-rest-things")
    await activate("#at-rest-choice-ninth-perch")
    await until(app+"?.context?.selected?.id === 'ninth-perch'")
    const press = async (selector, holdMs = 0, cancel = false) => {
      if (!touch) return activate(selector)

      const [x, y] = await evaluate(`(() => {
        const button = ${query(selector)};
        button.scrollIntoView({block: "center", behavior: "instant"});
        const bounds = button.getBoundingClientRect();
        return [bounds.left + Math.min(24, bounds.width / 2), (bounds.top + bounds.bottom) / 2];
      })()`)
      await send("Input.dispatchTouchEvent", {type:"touchStart", touchPoints:[{x, y}]})
      if (holdMs) await delay(holdMs)
      await send("Input.dispatchTouchEvent", {type:cancel ? "touchCancel" : "touchEnd", touchPoints:[]})
    }
    const keyboard = async selector => {
      assert.equal(await evaluate(`(() => {const node = ${query(selector)}; node.focus(); return document.activeElement === node})()`), true, selector)
      await send("Input.dispatchKeyEvent", {type:"keyDown", key:"Enter", code:"Enter", windowsVirtualKeyCode:13, text:"\r", unmodifiedText:"\r"})
      await send("Input.dispatchKeyEvent", {type:"keyUp", key:"Enter", code:"Enter", windowsVirtualKeyCode:13})
    }
    const harbor = "[data-en-harbor]"
    const exchange = "[data-en-exchange]"
    const plate = "[data-en-ex-recepting]"
    const reading = "[data-en-ex-recepting-reading]"
    const invitation = "[data-en-ex-invitation]"
    const metadata = '[data-docent="furnishing-ex-metadata"]'
    const receive = '[data-docent="furnishing-ex-receive-hailing"]'
    const context = () => evaluate(`(() => {
      const x = ${app}.context
      return {turn: x.standing.turn, sequence: x.standing.sequence, acquired: x.restep.acquired}
    })()`)
    const before = await context()
    assert.equal(before.turn,elected ? 0 : 1)
    const enter = async () => {
      await evaluate(`(() => {
        const input = ${query(invitation)}
        input.value = ${JSON.stringify(fixture.openings[side].invitation)}
        input.dispatchEvent(new Event("input", {bubbles:true}))
      })()`)
      await (touch ? press(metadata) : keyboard(metadata))
      await until(`!${query(plate)}.hidden && !${query(receive)}.hidden`)
    }

    const regard = selector => touch ? press(selector) : keyboard(selector)
    const nativeRequest = (event, fields) => evaluate(`new Promise(resolve =>
      ${app}.sendPreference(${JSON.stringify(event)}, ${JSON.stringify(fields)}, resolve))`)

    if (elected) {
      await open("#at-rest-native-iii")
      const reply = await nativeRequest("at-rest-native-iii", {action:"material-lock"})
      assert.match(reply.refusal, /no eligible material approach/)
      assert.equal(reply.context.standing.turn,0)
      assert.equal(reply.context.restep.acquired,null)
      results.push({side, lockRefusal:reply.refusal, previousTurn:0, acquiredTurn:null})
      ws.close()
      continue
    }

    await open("#at-rest-understage")
    await until("!document.querySelector('[data-docent-furnishing]').hidden")
    await regard('[data-docent="furnishing-ask"]')
    await until(`!${query("[data-en-purchasing-open]")}.hidden`)
    await regard("[data-en-purchasing-open]")
    await open(harbor)
    await open(exchange)
    await enter()
    await regard(receive)
    const status = "[data-en-ex-status]"
    const staged = '[data-docent="furnishing-ex-stage-center"]'
    const clipStatus = "[data-en-ex-center-status]"
    const clipReading = "[data-en-ex-center-reading]"
    const clipPanel = "[data-en-ex-center-clip]"
    const clip = "[data-en-ex-center-regard]"
    const clipReturn = "[data-en-ex-center-return]"
    await until(`${query(status)}.textContent.includes("this one Hailing received")`)

    // Keep the ordinary event path while recording its signed result for assertions.
    await evaluate(`(() => {
      const aperture = ${app};
      const send = aperture.sendPreference.bind(aperture);
      aperture.sendPreference = (event, data, result) => send(event, data, reply => {
        if (event === "at-rest-center-clip" && reply.clip) window.observedCenterClip = reply.clip;
        result(reply);
      });
    })()`)
    const source = await evaluate(app+".context.selected.source")
    const choose = (selector, value) => evaluate(`(() => {
      const select = ${query(selector)};
      select.value = ${JSON.stringify(value)};
      select.dispatchEvent(new Event("change", {bubbles:true}));
    })()`)
    const records = {}
    const refusal = reply => assert.match(reply.refusal, /current signed Harbor CENTER/)
    let originalRegistration, originalReference
    for (const chart of ["A", "B"]) {
      if (chart === "B") {
        await choose("[data-en-harbor-chart]", "B")
        await until(`${query(clipPanel)}.hidden`)
        refusal(await nativeRequest("at-rest-center-clip",
          {action:"regard", source, reference:originalReference, chart:"A", choice:"center"}))
        await regard(metadata)
        await until(`${query(status)}.textContent.includes("this one Hailing received")`)
      }
      await regard(staged)
      await until(`${query(status)}.textContent.includes("SIX finite Regarding") && !${query(clipPanel)}.hidden`)
      const stagedData = await evaluate(`JSON.parse(${query("[data-en-ex-result]")}.textContent)`)
      assert.equal(stagedData.chart, chart)
      const reference = await evaluate(app+".docenting.furnishing.exchange.stagedCenter.reference")
      const packet = {action:"regard", source, reference, chart, choice:"center"}
      if (chart === "A") {
        originalRegistration = stagedData.registration
        originalReference = reference
        if (side === "a") firstOwnerReference = reference
        if (side === "b") refusal(await nativeRequest("at-rest-center-clip", {...packet,reference:firstOwnerReference}))
      }
      assert.equal(stagedData.registration,originalRegistration)
      assert.ok(Math.abs(stagedData.six.cut.hit.parameter - (chart === "A" ? .607028754 : .392971246)) < 1e-8)
      refusal(await nativeRequest("at-rest-center-clip", {...packet,chart:chart === "A" ? "B" : "A"}))
      refusal(await nativeRequest("at-rest-center-clip", {...packet,reference:"stale"}))
      const unsupported = await nativeRequest("at-rest-center-clip", {...packet,choice:"unregistered"})
      assert.match(unsupported.refusal,/supported Purchasing extent/)
      const unknownPose = await nativeRequest("at-rest-center-clip", {...packet,wrist_pose:"unregistered"})
      assert.match(unknownPose.refusal,/supported Purchasing extent/)
      const readings = {}
      for (const choice of ["center", "toward-here", "out"]) {
        await choose("[data-en-ex-center-extent]",choice)
        await evaluate("window.observedCenterClip = null")
        await regard(clip)
        const read = await until("window.observedCenterClip")
        assert.equal(read.registration,stagedData.registration)
        assert.equal(read.term,stagedData.path.term)
        assert.equal(read.receiver,stagedData.center.screen)
        assert.deepEqual(read.surface.corners,stagedData.center.corners)
        assert.deepEqual(read.surface.center,stagedData.center.point)
        assert.ok(read.surface.edges.every(edge=>Math.abs(edge-4)<1e-9))
        assert.ok(Math.abs(read.surface.area-16)<1e-9)
        assert.ok(read.surface.inverse<1e-9)
        assert.ok(read.surface.center.every((v,i)=>Math.abs(v-read.clip.returned[i])<1e-9))
        assert.equal(read.visual.center_finite.finite,false)
        assert.ok(Math.abs(read.wrist_trial.optical_beyond_table.developed-1.5)<1e-9)
        assert.ok(Math.abs(read.wrist_trial.native_here.developed-1.5)>1e-6)
        assert.equal(read.wrist_trial.sleeve_clearance,null)
        assert.equal(read.wrist_trial.appointed,false)
        assert.equal(read.grounded.corners.length,4)
        assert.ok(Math.abs(read.grounded.span-3.616228769)<1e-9)
        assert.ok(read.grounded.inverse<1e-9)
        assert.ok(read.grounded.delta.every((v,i)=>v===-read.grounded.return_delta[i]))
        assert.equal(read.cob_pair.registration,read.registration)
        assert.notEqual(read.cob_pair.ft.provenance,read.cob_pair.tf.provenance)
        for (const endpoint of [read.cob_pair.ft, read.cob_pair.tf]) {
          assert.equal(endpoint.opening.length,4)
          assert.equal(endpoint.turn,1)
          assert.equal(endpoint.trial.incoming.developed,1.5)
          assert.equal(endpoint.trial.reserved.developed,1.5)
          assert.ok(Math.abs(endpoint.trial.developed-3)<1e-9)
          assert.ok(Math.abs(endpoint.trial.chord-3)<1e-9)
          assert.equal(endpoint.trial.wrist_origin,null)
          assert.equal(endpoint.trial.fitted_clearance,null)
          assert.equal(endpoint.trial.cuts.length,2)
          assert.ok(endpoint.trial.cuts.every(cut=>cut.bore && !cut.finite))
        }
        assert.equal(read.cob_pair.dollop,null)
        assert.equal(read.cob_pair.table_edge_opening,null)
        assert.equal(read.cob_pair.traversaling_course.matched_arc,null)
        assert.match(await evaluate(query(clipReading)+".textContent"),/FIVE.*Observationing Harbor/)
        readings[choice] = read
      }
      assert.equal(readings.center.clip.signed_extent,0)
      assert.ok(readings["toward-here"].clip.signed_extent>0)
      assert.equal(readings["toward-here"].clip.signed_extent,-readings.out.clip.signed_extent)
      const ground = readings.center.groundward_incidence
      assert.equal(ground.choices.length,16)
      assert.equal(new Set(ground.choices.map(row=>row.source)).size,4)
      assert.equal(ground.survey.length,8)
      assert.equal(ground.sq_binding,null)
      assert.equal(ground.axle.bore,true)
      assert.equal(ground.axle.reverse_bore,false)
      assert.equal(ground.axle.exterior_bore,false)
      assert.equal(ground.axle.mount,null)
      assert.ok(ground.axle.inverse<1e-9)
      assert.equal(ground.physical_place,null)
      assert.match(ground.resource,/External editing requires/)
      assert.ok(Math.abs(ground.unit_diagonal-Math.SQRT2)<1e-10)
      assert.ok(Math.abs(ground.resolution.appointed_seventh-35.264389683)<1e-9)
      assert.equal(ground.e.receipt,null)
      assert.equal(ground.e.head_of_string,null)
      assert.notDeepEqual(ground.near.center,ground.far.center)
      const rejectedCorner = await nativeRequest("at-rest-center-clip", {...packet,corner:16})
      assert.match(rejectedCorner.refusal,/filed corner/)
      const rejectedE = await nativeRequest("at-rest-center-clip", {...packet,e_source:"unknown"})
      assert.match(rejectedE.refusal,/filed corner/)
      const slotRead = []
      const roomRead = new Map()
      const readClip = async (operate = () => regard(clip)) => {
        await evaluate("window.observedCenterClip = null")
        await operate()
        return until("window.observedCenterClip")
      }
      for (const row of ground.choices) {
        const door = ground.survey[row.address%8].id
        await choose("[data-en-ex-groundward-corner]",String(row.address))
        await choose("[data-en-ex-groundward-room]",door)
        const result = await readClip()
        const selected = result.groundward_incidence
        assert.deepEqual(result.surface,readings.center.surface)
        assert.deepEqual(result.grounded,readings.center.grounded)
        assert.equal(selected.selected.address,row.address)
        assert.deepEqual(selected.selected,row)
        assert.ok(row.inverse<1e-9)
        assert.equal(selected.gallery.id,door)
        assert.ok(selected.gallery.inverse<1e-9)
        assert.equal(selected.gallery.mounted,null)
        assert.ok(selected.gallery.pocketing.length>0)
        slotRead.push(row)
        roomRead.set(door,selected.gallery)
      }
      assert.equal(roomRead.size,8)
      const beforePlace = (await readClip()).groundward_incidence
      await choose("[data-en-ex-groundward-place]","compact")
      await choose("[data-en-ex-groundward-e-view]","face-on")
      const changeDevice = !touch && chart === "A"
      if (changeDevice) {
        await send("Emulation.setDeviceMetricsOverride",{width:320,height:620,deviceScaleFactor:2,mobile:true})
        await send("Emulation.setTouchEmulationEnabled",{enabled:true,maxTouchPoints:1})
      }
      const touchClip = async () => {
        const [x,y] = await evaluate(`(() => {
          const node = ${query(clip)};
          node.scrollIntoView({block:"center"});
          const box = node.getBoundingClientRect();
          return [box.left + Math.min(20,box.width/2),box.top+box.height/2];
        })()`)
        await send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[{x,y}]})
        await send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]})
      }
      const compact = (await readClip(changeDevice ? touchClip : undefined)).groundward_incidence
      assert.equal(compact.place,"compact")
      assert.equal(compact.e.mode,"face-on")
      assert.deepEqual(compact.e.paths,beforePlace.e.paths)
      assert.equal(compact.e.id,beforePlace.e.id)
      assert.deepEqual(compact.near,beforePlace.near)
      assert.deepEqual(compact.far,beforePlace.far)
      assert.deepEqual(compact.gallery,beforePlace.gallery)
      assert.equal(await evaluate(query("[data-en-ex-groundward-face]")+".hidden"),false)
      if (changeDevice) {
        await send("Emulation.setTouchEmulationEnabled",{enabled:false})
        await send("Emulation.setDeviceMetricsOverride",{width,height,deviceScaleFactor:1,mobile:false})
      }
      await choose("[data-en-ex-groundward-place]","desk")
      await choose("[data-en-ex-groundward-e-view]","spatial")
      const back = (await readClip()).groundward_incidence
      assert.deepEqual(back,beforePlace)
      const held = readings.out
      await choose("[data-en-ex-center-wrist]","upstanding")
      await evaluate("window.observedCenterClip = null")
      await regard(clip)
      const changed = await until("window.observedCenterClip")
      assert.deepEqual(changed.cob_pair.ft,held.cob_pair.ft)
      assert.deepEqual(changed.grounded,held.grounded)
      assert.deepEqual(changed.surface,held.surface)
      assert.deepEqual(changed.clip,held.clip)
      assert.equal(changed.cob_pair.tf.provenance,held.cob_pair.tf.provenance)
      assert.deepEqual(changed.cob_pair.tf.opening,held.cob_pair.tf.opening)
      assert.deepEqual(changed.cob_pair.tf.trial.incoming,held.cob_pair.tf.trial.incoming)
      assert.equal(changed.cob_pair.tf.trial.pose,"upstanding")
      assert.ok(Math.abs(changed.cob_pair.tf.trial.developed-3)<1e-9)
      assert.ok(Math.abs(changed.cob_pair.tf.trial.chord-2.507764209)<1e-9)
      assert.ok(changed.cob_pair.tf.trial.cuts.every(cut=>cut.bore && !cut.finite))
      assert.equal(changed.cob_pair.tf.trial.fitted_clearance,null)
      assert.match(await evaluate(query(clipReading)+".textContent"),/HALF reserved/)
      await regard(clipReturn)
      await until(`${query(clipStatus)}.textContent.includes("Returned to the same accepted CENTER")`)
      assert.equal(await evaluate(query(clipReading)+".textContent"),"")
      assert.equal((await evaluate(`JSON.parse(${query("[data-en-ex-result]")}.textContent)`)).registration,stagedData.registration)
      assert.equal(await evaluate(query("[data-en-ex-center-wrist]")+".value"),"straight")
      const {surface, visual, grounded, cob_pair:pair, wrist_trial:wrist} = readings.center
      const signedEndpoint = ({provenance, ...shown}) => shown
      records[chart] = {
        surface, grounded, centerMonitor:visual.center_finite, wrist,
        pair:{ft:signedEndpoint(pair.ft),tf:signedEndpoint(pair.tf),
          reference:pair.reference_course, arcMatched:Boolean(pair.traversaling_course.matched_arc)},
        changed:changed.cob_pair.tf.trial,
        groundwardIncidence:{near:ground.near,far:ground.far,monitor:ground.monitor,axle:ground.axle,sixBase:ground.six_base,
          slots:slotRead, rooms:[...roomRead.values()].map(({id,table,threshold_source,floor_source,inverse,pocketing}) =>
            ({id,table,threshold_source,floor_source,inverse,pocketingCount:pocketing.length})),
          sameEInBothViews:true, placePreviewRoundTrip:true, sequentialEmulatedInputChange:changeDevice, materialE:false},
        toward:readings["toward-here"].clip, out:readings.out.clip, six:stagedData.six.cut.hit.parameter
      }
    }

    await regard(metadata)
    const privateReturn = '[data-docent="furnishing-ex-returned"]'
    await until(`!${query("[data-en-ex-answer]")}.hidden && !${query(privateReturn)}.hidden`)
    await regard(privateReturn)
    await until(`${query(status)}.textContent.includes("Private Hailing · returned")`)
    await evaluate(`(() => {
      const input = ${query(invitation)};
      input.value = ${JSON.stringify(fixture.openings[side].invitation)};
      input.dispatchEvent(new Event("input", {bubbles:true}));
    })()`)
    await regard(metadata)
    await until(`${query(status)}.textContent.includes("Private answer returned")`)
    assert.equal((await evaluate(`JSON.parse(${query("[data-en-ex-result]")}.textContent)`)).registration,originalRegistration)
    assert.deepEqual(await context(),before)
    assert.equal(exceptions.length,0)
    results.push({side, touch, keyboard:!touch, turn:before.turn, signedAcquiredUnchanged:true,
      oneSideChangedOtherHeld:true, localReturn:true, privateHailingReturn:true, exactReceiptReadback:true, wrongChartRefused:true, staleReferenceRefused:true,
      foreignReferenceRefused:side === "b", unsupportedExtentRefused:true, records})
    ws.close()
  } finally {
    const exited = new Promise(resolve => chrome.once("exit",resolve))
    chrome.kill()
    await exited
    rmSync(profile,{recursive:true,force:true,maxRetries:5,retryDelay:100})
  }
}

const target = join(scratch,"browser-done.json")
writeFileSync(target+".next",JSON.stringify(results,null,2))
renameSync(target+".next",target)
