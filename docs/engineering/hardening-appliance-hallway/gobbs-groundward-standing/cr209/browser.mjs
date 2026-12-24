import assert from "node:assert/strict"
import {spawn} from "node:child_process"
import {existsSync,mkdtempSync,readFileSync,rmSync,writeFileSync,renameSync} from "node:fs"
import {join} from "node:path"
import {setTimeout as delay} from "node:timers/promises"

const scratch=process.env.GOBBS_CONJOINT_SCRATCH
const route="http://127.0.0.1:"+process.env.GOBBS_CONJOINT_PORT+"/machine/at-rest"
assert.match(route,/^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const fixture=JSON.parse(readFileSync(join(scratch,"browser-fixture.json"),"utf8"))
const targets = ["center","lower-left","lower-right","upper-right","upper-left"]
const close = (actual, expected) => assert.ok(Math.abs(actual-expected)<1e-8, `${actual} ≠ ${expected}`)
const vectorClose = (actual, expected) => actual.forEach((value,index)=>close(value,expected[index]))
const checkRay = (regard, from) => {
  assert.deepEqual(regard.ray.endpoints[0],from)
  assert.deepEqual(regard.ray.reciprocal,[...regard.ray.endpoints].reverse())
  vectorClose(regard.ray.reciprocal_displacement,regard.ray.displacement.map(x=>-x))
  close(regard.ray.inverse,0)
  for (const {forward,reciprocal} of [regard.near,regard.far]) {
    if (forward.parameter == null) {
      assert.equal(forward.status,reciprocal.status)
    } else {
      close(forward.parameter+reciprocal.parameter,1)
      close(forward.signed,-reciprocal.signed)
      vectorClose(forward.point,reciprocal.point)
      vectorClose(forward.uv,reciprocal.uv)
      assert.equal(forward.face,reciprocal.face)
    }
  }
}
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
    const oagPanel = "[data-conjoint-harbor-oag]"
    assert.match(await evaluate(query(oagPanel)+".textContent"),/current accepted Harbor stage/)
    const withoutStage = await nativeRequest("at-rest-center-clip", {action:"regard",source,chart:"A",choice:"center"})
    assert.match(withoutStage.refusal,/current signed Harbor CENTER/)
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
      const unknownTarget = await nativeRequest("at-rest-center-clip", {...packet,center_target:"edge-midpoint"})
      assert.match(unknownTarget.refusal,/filed CENTER or corner/)
      const readings = {}
      for (const choice of ["center", "toward-here", "out"]) {
        await choose("[data-en-ex-center-extent]",choice)
        await evaluate("window.observedCenterClip = null")
        await regard(clip)
        const read = await until("window.observedCenterClip")
        assert.equal(read.registration,stagedData.registration)
        assert.equal(read.oag.registration,read.registration)
        assert.equal(read.oag.chart,chart)
        assert.equal(read.oag.pathway,read.pathway)
        assert.equal(read.oag.holding,"personal")
        assert.deepEqual(read.oag.eye.origin,read.visual.toward)
        assert.notDeepEqual(read.oag.eye.origin,read.grounded.camera)
        assert.deepEqual(read.oag.groundward,read.grounded)
        assert.deepEqual(read.oag.five,read.surface)
        assert.deepEqual(read.oag.selection,read.clip)
        assert.deepEqual(read.oag.cob_pair,read.cob_pair)
        assert.deepEqual(read.oag.table_reference,read.wrist_trial.division)
        assert.match(read.oag.terminal.standing,/owner-local Bar E14/)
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
      const chooseE = "[data-en-ex-groundward-e]"
      const chooseRooming = "[data-en-ex-groundward-room]"
      const wedge = "[data-en-ex-groundward-wedge]"
      const eView = "[data-en-ex-groundward-e-view]"
      const readClip = async () => {
        await evaluate("window.observedCenterClip = null")
        await regard(clip)
        return until("window.observedCenterClip")
      }
      const rooms = readings.center.groundward_incidence.survey
      assert.equal(rooms.length,8)
      await choose(chooseE,"bar-e14")
      const e14 = await readClip()
      const closure = e14.groundward_incidence.closure
      assert.ok(closure)
      const material = e14.oag.material_regard
      assert.equal(material.standing,"Current owner-local material source revalidated")
      assert.equal(material.registration,e14.registration)
      assert.equal(material.receiver,e14.receiver)
      assert.equal(material.chart,chart)
      assert.equal(material.turn,1)
      assert.equal(material.recorded.term,closure.cord.term)
      assert.equal(material.recorded.road,closure.cord.registration)
      assert.equal(material.recorded.turn,e14.turn)
      assert.equal(material.recorded.phase,"recorded · qualified computational")
      assert.equal(material.recorded.inverse<1e-9,true)
      assert.equal(material.recorded.prefix.length>0,true)
      assert.equal(material.prepared.preceding_turn,1)
      assert.equal(material.prepared.next_turn,2)
      assert.equal(material.prepared.acquisition,null)
      assert.equal(material.prepared.phase,"prepared · authored computational prospect")
      assert.match(material.prepared.term,/^[a-f0-9]{64}$/)
      assert.notEqual(material.prepared.term,material.recorded.term)
      assert.ok(material.prepared.address[0].includes("pocketing"))
      assert.ok(material.prepared.road.registration)
      assert.ok(material.prepared.section.head?.length===2)
      assert.ok(material.prepared.receiving.receiver)
      assert.notEqual(material.prepared.section.tail,null)
      const forged = await nativeRequest("at-rest-center-clip", {
        ...packet,material_regard:{recorded:{term:"foreign"},prepared:{acquisition:"qualified"}}
      })
      assert.deepEqual(forged.clip.oag.material_regard,material)
      assert.equal(material.cob.actual_section,null)
      assert.equal(material.cob.prepared_section,null)
      assert.equal(material.cob.parameter,null)
      assert.equal(material.cob.cushioning,null)
      assert.equal(material.e_material.actual_segments,null)
      close(material.e_material.shortfall,.550985928595)
      assert.equal(material.finite_transition.state,"finite centerline MISS below both Water Table planes")
      assert.ok(material.finite_transition.upper_signed<material.finite_transition.lower_signed)
      assert.ok(material.finite_transition.lower_signed<0)
      assert.equal(material.finite_transition.occupied_profile,null)
      close(material.finite_transition.reciprocal_upper,-material.finite_transition.upper_signed)
      close(material.finite_transition.reciprocal_lower,-material.finite_transition.lower_signed)
      close(material.accounting.geometric_prefix,closure.cord.retained_prefix)
      close(material.accounting.geometric_suffix,closure.cord.filed_after_prefix)
      assert.ok(Object.values(material.accounting.quantities.stringing).every(value=>value===null))
      assert.ok(Object.values(material.accounting.quantities.chaining).every(value=>value===null))
      assert.equal(e14.oag.law_status.installed,"held")
      assert.equal(e14.oag.law_status.requirements.catalogue,"registered")
      const obligations = e14.oag.law_status.requirements.obligations
      assert.deepEqual(obligations.map(row=>row.id),["ordered_extent","finite_opening","half_turn","gallery_mount","u13_return"])
      assert.ok(obligations.every(row=>row.installed==="unbound"))
      assert.equal(obligations.filter(row=>row.bounded).length,1)
      assert.equal(obligations[4].bounded.standing,"qualified_in_scope")
      close(obligations[4].bounded.evidence.forward.parameter+obligations[4].bounded.evidence.reverse.parameter,1)
      assert.equal(e14.oag.law_status.bar_stock.ordered_section_bounds,null)
      close(e14.oag.law_status.bar_stock.extent,2.4)
      assert.match(await evaluate(query(oagPanel)+".textContent"),/Current owner-local material source revalidated/)
      const terminal = e14.oag.terminal
      assert.equal(e14.oag.registration,e14.registration)
      assert.equal(terminal.from.source,closure.trial.e25_source)
      assert.deepEqual(terminal.from.endpoints,[closure.trial.e25_preceding,closure.trial.e25])
      assert.deepEqual(terminal.from.tangent,closure.trial.e25_incoming)
      assert.deepEqual(terminal.from.sampled_tangent,closure.trial.e25_sampled_incoming)
      assert.deepEqual(terminal.from.normal,closure.trial.e25_normal)
      assert.notDeepEqual(terminal.from.tangent,terminal.from.sampled_tangent)
      assert.deepEqual(terminal.turning.endpoints,[closure.trial.e25,e14.grounded.center])
      assert.deepEqual(terminal.turning.reverse_endpoints,[e14.grounded.center,closure.trial.e25])
      assert.equal(terminal.turning.inverse,0)
      assert.deepEqual(terminal.turning.bearing.vector.map(n=>-n),terminal.turning.reverse.vector)
      assert.deepEqual(terminal.pinning.from,closure.trial.e25)
      assert.equal(terminal.pinning.face,null)
      assert.equal(terminal.pinning.interval,null)
      assert.equal(terminal.pinning.seat,null)
      assert.equal(terminal.pinning.support,null)
      assert.notDeepEqual(terminal.pinning.independent_endpoints[0],terminal.pinning.from)
      assert.equal(terminal.e14.separation,closure.trial.separation)
      assert.equal(terminal.e14.material_head,null)
      assert.deepEqual(e14.oag.bar.grip,closure.trial.frame.origin)
      assert.equal(e14.oag.bar.lexical_choice,"bar-e14")
      assert.ok(Number.isFinite(e14.oag.bar.signed_eye_angle))
      const oagText = await evaluate(query(oagPanel)+".textContent")
      assert.match(oagText,/PINNING FROM E25/)
      assert.match(oagText,/turning back TOWARD HERE/)
      assert.ok((await evaluate(query(clipReading)+".textContent")).includes(oagText))
      assert.equal(e14.groundward_incidence.e.id,"bar-e14")
      assert.equal(e14.groundward_incidence.e.receipt,null)
      assert.equal(e14.groundward_incidence.e.head_of_string,null)
      assert.equal(e14.groundward_incidence.e.paths.length,4)
      const direction = ([from,toward]) => toward.map((n,i)=>n-from[i])
      const [post,...bars] = e14.groundward_incidence.e.paths.map(direction)
      assert.ok(bars.every(bar=>Math.abs(bar.reduce((dot,n,i)=>dot+n*post[i],0))<1e-9))
      assert.equal(closure.lexical.ordered.length,25)
      assert.equal(closure.lexical.four.length,26)
      assert.equal(closure.lexical.bunting.length,25)
      assert.equal(closure.lexical.reserve.lexical_address,17)
      assert.equal(closure.lexical.reserve.signed_metric_interval,null)
      assert.equal(closure.lexical.reserve.material_debit,null)
      assert.deepEqual(closure.lexical.ordered.map(row=>row.four_address),Array.from({length:26},(_,n)=>n+1).filter(n=>n!==17))
      assert.equal(closure.lexical.exact_complement,true)
      assert.ok(closure.lexical.ordered.every(row=>row.exact))
      assert.equal(closure.trial.seven.length,7)
      assert.ok(closure.trial.seven.every(row=>row.registered_bar.distance>0))
      assert.equal(closure.trial.binding,null)
      assert.ok(closure.trial.separation>0)
      assert.ok(closure.trial.inverse<1e-9)
      assert.equal(closure.u17.mount,null)
      assert.ok(closure.u13.identity)
      assert.equal(closure.law.ordered_signed_measure,null)
      assert.match(closure.law.refusals[0],/signed 26-to-25/)
      assert.ok(Math.abs(closure.cob_out.extent-.01)<1e-9)
      assert.ok(closure.cord)
      assert.ok(closure.cord.developed>closure.cord.chord)
      assert.ok(closure.cord.filed_after_prefix>0)
      assert.equal(closure.cord.paid_out_balance,null)
      assert.equal(closure.cord.mark.spatial_mark,null)
      const dist = (a,b) => Math.hypot(...a.map((v,i)=>v-b[i]))
      assert.ok(Math.abs(dist(...closure.cord.straight)-closure.cord.developed)<1e-9)
      assert.equal(closure.angle.incidence.inside,true)
      const reject = reply => assert.match(reply.refusal,/filed CENTER or corner/)
      await nativeRequest("at-rest-center-clip", {...packet,e_source:"bar-e14",wedge:1.01}).then(reject)
      await nativeRequest("at-rest-center-clip", {...packet,e_source:"bar-e14",line_term:"stale"}).then(reject)
      const sweep = []
      for (const fraction of [-1, -.42, 0, .39, 1]) {
        await choose(wedge,String(fraction))
        const result = await readClip()
        const angle = result.groundward_incidence.closure.angle
        assert.equal(angle.fraction,fraction)
        assert.equal(angle.incidence.inside,Math.abs(fraction)<1)
        assert.deepEqual(result.surface,e14.surface)
        sweep.push(angle)
      }
      const centerRead = readings.center.oag.center_through
      assert.equal(centerRead.turn,1)
      assert.deepEqual(centerRead.centers.groundward.center,readings.center.grounded.center)
      assert.notDeepEqual(centerRead.centers.groundward.center,centerRead.centers.five.center)
      assert.notDeepEqual(centerRead.centers.five.center,centerRead.centers.full_screen.center)
      assert.notDeepEqual(centerRead.centers.full_screen.center,centerRead.centers.projected_four_center)
      assert.notDeepEqual(centerRead.centers.full_screen.center,centerRead.centers.screen_edge_midpoint)
      assert.equal(centerRead.bow.reference_cut.forward.status,"interior · at endpoint")
      vectorClose(centerRead.bow.reference_cut.forward.uv,[.5,.5])
      close(centerRead.bow.reference_cut.forward.parameter,1)
      assert.notDeepEqual(centerRead.bow.stock.original_return,centerRead.bow.appointed_return.endpoints)
      assert.equal(centerRead.bow.support,null)
      assert.equal(centerRead.cob.parameter,null)
      assert.equal(centerRead.cob.cushioning,null)
      close(centerRead.cob.endpoint_inquiry.magnitude,.005411961001)
      vectorClose(centerRead.cob.endpoint_inquiry.delta,chart==="A" ? [0,-.002071067812,.005] : [0,.005,.002071067812])
      assert.equal(centerRead.cob.comparison.actual.phase,"recorded")
      assert.equal(centerRead.cob.comparison.pretend.phase,"prepared")
      assert.equal(centerRead.cob.comparison.actual.turn,1)
      close(centerRead.cob.comparison.up,-centerRead.cob.comparison.reciprocal_up)
      close(centerRead.cob.comparison.out,-centerRead.cob.comparison.reciprocal_out)
      assert.equal(centerRead.particular.retained.turn,1)
      assert.equal(centerRead.particular.acquired_pinning.turn,1)
      assert.equal(centerRead.particular.acquired_pinning.support,null)
      assert.ok(centerRead.particular.retained.developed >= centerRead.particular.retained.chord)
      assert.equal(centerRead.particular.prospective.turn,2)
      const comparisonVectors = []
      for (const choice of ["center","toward-here","out"]) {
        const reading = readings[choice].oag.center_through
        for (const key of ["bow","reference_six","yt_to_xt"]) assert.deepEqual(reading[key],centerRead[key])
        assert.deepEqual(reading.particular.retained,centerRead.particular.retained)
        comparisonVectors.push(reading.particular.selected_comparison.displacement)
      }
      assert.equal(new Set(comparisonVectors.map(vector=>JSON.stringify(vector))).size,3)
      const chooseTarget = "[data-en-ex-groundward-target]"
      const galleryMatrix = []
      await choose(wedge,"0")
      for (const room of rooms) {
        await choose(chooseRooming,room.id)
        const spatial = await readClip()
        const selected = spatial.groundward_incidence
        assert.equal(selected.gallery.id,room.id)
        assert.equal(selected.e.id,"bar-e14")
        assert.deepEqual(selected.e.paths,e14.groundward_incidence.e.paths)
        const joined = spatial.oag.center_through
        assert.equal(joined.gallery.id,room.id)
        assert.deepEqual(joined.gallery.threshold,selected.gallery.threshold)
        assert.equal(joined.receiver,spatial.receiver)
        assert.equal(joined.registration,spatial.registration)
        assert.deepEqual(spatial.oag.material_regard,material)
        assert.equal(joined.selected.id,"center")
        assert.deepEqual(joined.reference_six,centerRead.reference_six)
        assert.deepEqual(joined.bow,centerRead.bow)
        assert.deepEqual(joined.rows.map(row=>row.id),targets)
        for (const [index,row] of joined.rows.entries()) {
          for (const key of ["five","screen"]) {
            const face = key === "five" ? spatial.surface : joined.bow.full_screen
            const endpoint = index === 0 ? face.center : face.corners[index-1]
            const regard = row[key]
            checkRay(regard,joined.gallery.threshold)
            assert.deepEqual(regard.ray.endpoints[1],endpoint)
            assert.equal(regard.far.forward.status,index === 0 ? "interior · at endpoint" : "boundary · at endpoint")
          }
        }
        galleryMatrix.push({gallery:joined.gallery,rows:joined.rows})
      }
      assert.equal(new Set(galleryMatrix.map(({gallery})=>JSON.stringify(gallery.threshold))).size,8)
      for (const target of targets.slice(1)) {
        await choose(chooseTarget,target)
        const read = await readClip()
        assert.deepEqual(read.oag.center_through.selected,galleryMatrix.at(-1).rows.find(row=>row.id===target))
        assert.match(await evaluate(query(oagPanel)+".textContent"),new RegExp("CENTER THROUGH CENTER.*"+target))
      }
      await choose(chooseTarget,"center")
      await choose(eView,"face-on")
      if (!touch && chart === "A") {
        await send("Emulation.setDeviceMetricsOverride",{width:320,height:620,deviceScaleFactor:2,mobile:false})
      }
      const face = await readClip()
      if (!touch && chart === "A") {
        await send("Emulation.setDeviceMetricsOverride",{width,height,deviceScaleFactor:1,mobile:false})
      }
      assert.deepEqual(face.groundward_incidence.e.paths,e14.groundward_incidence.e.paths)
      assert.deepEqual(face.groundward_incidence.e.face_on,e14.groundward_incidence.e.face_on)
      assert.equal(await evaluate(query("[data-en-ex-groundward-face]")+".hidden"),false)
      await choose(chooseE,"inscription-letter-25")
      const e25 = await readClip()
      assert.equal(e25.groundward_incidence.e.id,"inscription-letter-25")
      assert.notDeepEqual(e25.groundward_incidence.e.paths,e14.groundward_incidence.e.paths)
      assert.equal(e25.groundward_incidence.e.receipt,null)
      assert.match(e25.oag.terminal.standing,/owner-local Bar E14/)
      const corners = []
      for (const row of e25.groundward_incidence.choices) {
        await choose("[data-en-ex-groundward-corner]",String(row.address))
        const heldCorner = await readClip()
        assert.equal(heldCorner.oag.incidence.address,row.address)
        assert.deepEqual(heldCorner.oag.incidence.near,row.near)
        assert.deepEqual(heldCorner.oag.incidence.far,row.far)
        corners.push(heldCorner.oag.incidence)
      }
      await regard(clipReturn)
      await until(`${query(clipStatus)}.textContent.includes("Returned to the same accepted CENTER")`)
      assert.equal(await evaluate(query(clipReading)+".textContent"),"")
      assert.match(await evaluate(query(oagPanel)+".textContent"),/current accepted Harbor stage/)
      assert.equal((await evaluate(`JSON.parse(${query("[data-en-ex-result]")}.textContent)`)).registration,stagedData.registration)
      assert.equal(await evaluate(query("[data-en-ex-center-wrist]")+".value"),"straight")
      const {surface, visual, grounded, cob_pair:pair, wrist_trial:wrist} = readings.center
      const signedEndpoint = ({provenance, ...shown}) => shown
      records[chart] = {
        surface, grounded, centerMonitor:visual.center_finite, wrist,
        pair:{ft:signedEndpoint(pair.ft),tf:signedEndpoint(pair.tf),
          reference:pair.reference_course, arcMatched:Boolean(pair.traversaling_course.matched_arc)},
        changed:changed.cob_pair.tf.trial,
        conjointOag: {eye:e14.oag.eye, camera:e14.grounded.camera, table:e14.oag.table_reference,
          heldFrom:e14.grounded.center, selected:e14.oag.selection, bar:e14.oag.bar, sameReading:true, corners,
          terminal:(({cord,e14:post,...rest})=>({...rest,e14:(({term,...signed})=>signed)(post)}))(terminal)},
        letterClosure:{lexical:closure.lexical,termHeld:true,rooms:rooms.map(room=>room.id),u13:closure.u13,
          u17:closure.u17,law:closure.law,trial:closure.trial,angleSweep:sweep,cobOut:closure.cob_out,
          cord:(({registration,term,...signed})=>signed)(closure.cord),
          bothEViews:true, e25Separate:true, rightAngleBars:true},
        materialRegard: {
          ...material, registration:undefined, receiver:undefined,
          recorded: {...material.recorded,term:undefined,road:undefined,file:undefined,
            head:{source:material.recorded.head.source,head:material.recorded.head.head,toward:material.recorded.head.toward}},
          distinctTerms: material.prepared.term!==material.recorded.term,
          prepared: {...material.prepared,term:undefined,file:undefined,
            road:(({registration,...road})=>road)(material.prepared.road)}
        },
        lawStatus:e14.oag.law_status,
        centerThrough:{galleryMatrix, selectedTargets:targets, centers:centerRead.centers, bow:centerRead.bow,
          referenceSix:centerRead.reference_six, ytToXt:centerRead.yt_to_xt, comparisonVectors, acquiredPinning:centerRead.particular.acquired_pinning,
          retained:(({term,...scope})=>scope)(centerRead.particular.retained), prospective:centerRead.particular.prospective, cob:centerRead.cob},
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
