import assert from "node:assert/strict"
import {spawn} from "node:child_process"
import {existsSync,mkdtempSync,readFileSync,rmSync,writeFileSync,renameSync} from "node:fs"
import {join} from "node:path"
import {setTimeout as delay} from "node:timers/promises"

const scratch=process.env.EARLINE_CR192_SCRATCH
const route="http://127.0.0.1:"+process.env.EARLINE_CR192_PORT+"/machine/at-rest"
assert.match(route,/^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const fixture=JSON.parse(readFileSync(join(scratch,"browser-fixture.json"),"utf8"))
const results=[]
for(const [side,width,height,touch] of [["a",1280,920,false],["b",390,844,true]]) {
  const profile=mkdtempSync(join(scratch,"chromium-"))
  const chrome=spawn(process.env.EARLINE_CR192_CHROMIUM??"chromium",[
    "--headless=new","--no-sandbox","--disable-background-networking","--no-first-run",
    "--use-angle=swiftshader","--enable-unsafe-swiftshader","--remote-debugging-port=0",
    "--user-data-dir="+profile,"about:blank"
  ],{stdio:"ignore"})
  try {
    const portFile = join(profile, "DevToolsActivePort")
    let page
    for (let attempt = 0; !page && attempt < 100; attempt++) {
      if (existsSync(portFile)) {
        const port = readFileSync(portFile, "utf8").split("\n")[0]
        if (/^\d+$/.test(port)) {
          const pages = await fetch("http://127.0.0.1:" + port + "/json/list")
            .then(response => response.json())
            .catch(() => [])
          page = pages.find(target => target.type === "page")
        }
      }
      if (!page) await delay(60)
    }
    assert.ok(page?.webSocketDebuggerUrl, "Chromium DevTools page did not become ready")
    const ws = new WebSocket(page.webSocketDebuggerUrl)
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
    const read=()=>evaluate(`(()=>{const x=${app};return {
      turn:x.context.standing.turn,sequence:x.context.standing.sequence,
      pocket:x.context.restep.prepared?.pocket,address:x.context.restep.prepared?.address,
      draft:x.context.restep.prepared?.draft_revision,receipt:x.context.restep.acquired??null,
      selected:x.context.selected?.id,view:x.aperture.dataset.view,token:!!x.context.restep.token,
      receiver:x.context.receiver_revision
    }})()`)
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
    await until(app+"?.context?.standing?.turn === 1")
    assert.equal(await evaluate(query("#at-rest")+".dataset.build"),fixture.build)
    const preRegard = await read()
    await open("#at-rest-things")
    await activate("#at-rest-choice-ninth-perch")
    await until(app+"?.context?.selected?.id === 'ninth-perch'")
    const chooser = "#ninth-course"
    const bar = "#at-rest-originating-bar"
    const instrument = () => evaluate(`JSON.parse(${query(bar)}.dataset.instrument)`)
    const press = async selector => {
      const [x, y] = await evaluate(`(() => {
        const button = ${query(selector)};
        button.scrollIntoView({block: "center", behavior: "instant"});
        const bounds = button.getBoundingClientRect();
        return [(bounds.left + bounds.right) / 2, (bounds.top + bounds.bottom) / 2];
      })()`)
      if (touch) {
        await send("Input.dispatchTouchEvent", {type:"touchStart", touchPoints:[{x, y}]})
        await send("Input.dispatchTouchEvent", {type:"touchEnd", touchPoints:[]})
      } else {
        await send("Input.dispatchMouseEvent", {type:"mousePressed", x, y, button:"left", clickCount:1})
        await send("Input.dispatchMouseEvent", {type:"mouseReleased", x, y, button:"left", clickCount:1})
      }
    }
    const parse = selector => `JSON.parse(${query(selector)}.dataset.reading || "null")`
    const openMotor = async () => {
      await press("#ninth-course-open")
      return until(`${parse(chooser)}?.chart`)
    }
    const expectFace = async (ordinal, chart) => {
      const face = `eighteenth:configuration/${chart === "A" ? "here" : "across"}/${ordinal}`
      await until(`(() => {
        const card = ${parse(chooser)};
        const origin = JSON.parse(${query(bar)}.dataset.instrument);
        return card?.ordinal === ${ordinal} && card?.chart === "${chart}" && origin.face === "${face}";
      })()`)
      return await instrument()
    }
    const selectCard = async (ordinal, chart) => {
      await evaluate(`(() => {
        const select = ${query("#ninth-course-card")};
        select.value = "${ordinal}";
        select.dispatchEvent(new Event("change", {bubbles: true}));
      })()`)
      return await expectFace(ordinal, chart)
    }
    const slider = "#ninth-course-road-position"
    const value = () => evaluate(`Number(${query(slider)}.value)`)
    const status = () => evaluate(query("#ninth-course-road-reading")+".textContent")
    const lineRead = (ordinal, chart) =>
      until(`(() => {
        const reading = ${parse(chooser)};
        return reading?.line?.source_line?.course && reading.ordinal === ${ordinal} &&
          reading.chart === "${chart}" && !document.querySelector("#ninth-course-acquired").hidden ?
          reading.line.source_line : null;
      })()`)
    const orig = await read()
    assert.equal(orig.turn, preRegard.turn)
    assert.equal(orig.sequence, preRegard.sequence)
    const audioGuard = `(() => {
      window.lineAudioStarts = 0;
      const start = AudioScheduledSourceNode.prototype.start;
      AudioScheduledSourceNode.prototype.start = function (...args) {
        window.lineAudioStarts++;
        return start.apply(this, args);
      };
    })()`
    await evaluate(audioGuard)
    const firstChart = side === "a" ? "A" : "B"
    const secondChart = firstChart === "A" ? "B" : "A"
    const openLine = async () => {
      await openMotor()
      if (await evaluate(`${parse(chooser)}.chart`) !== firstChart) await press("#ninth-course-reciprocal")
      await until(`${parse(chooser)}?.chart === "${firstChart}"`)
      await selectCard(0, firstChart)
      await open("#ninth-course-line")
      await press("#ninth-course-follow")
      return lineRead(0, firstChart)
    }
    const first = await openLine()
    const posed = () => evaluate(`${parse(chooser)}.line.seated`)
    const seatedFirst = await posed()
    assert.equal(seatedFirst.offices.length, 11)
    assert.deepEqual(seatedFirst.agar.sight, [...seatedFirst.agar.return].reverse())
    await open("#ninth-course-seated")
    assert.match(await evaluate(query("#ninth-course-seated-center")+".textContent"), /Cabinet CENTER/)
    assert.equal(await evaluate(query("#ninth-course-seated-offsets")+".children.length"), 11)
    assert.deepEqual(await evaluate(`Array.from(${query("#ninth-course-interim")}.children).map(row=>row.textContent[0])`), ["0","I"])
    assert.match(await evaluate(query("#ninth-course-succession")+".textContent"), /Station 27 pending/)
    assert.equal(first.regarding.e14.binding, null)
    assert.equal(first.regarding.additional_u.bar_binding, null)
    const adverse = await evaluate(`(async () => {
      const root = document.querySelector("#ninth-course");
      const main = root.closest("main");
      const request = {...JSON.parse(main.dataset.encompassingContext),
        ordinal: 0, chart: ${JSON.stringify(firstChart)}, mode: "thing", elected: true,
        source: ${JSON.stringify(first.addresses[0].address)},
        line: {from: ${JSON.stringify(first.addresses[0].address)},
          return: ${JSON.stringify(first.addresses[0].reciprocal)}}};
      const el = document.querySelector("#at-rest-hook");
      const hook = window.liveSocket.owner(el).getHook(el);
      const read = fields => new Promise(resolve =>
        hook.pushEvent("at-rest-encompassing-read", {...request, ...fields}, resolve));
      const cases = [
        {owner_scope: "foreign"}, {revision: "stale"}, {draft_digest: "foreign"},
        {turn: 27}, {elected: false}, {ordinal: 10},
        {line: {from: request.line.return, return: request.line.from}}
      ];
      return (await Promise.all(cases.map(read))).map(reply => reply.refusal);
    })()`)
    assert.deepEqual(adverse, ["foreign_owner","stale_revision","stale_draft","stale_turn",
      "missing_election","unregistered_ordinal","wrong_line_source"])
    assert.equal(await value(), 0)
    const count = first.course.intervals.length
    assert.ok(count >= 1)
    const observed = []
    for (let i = 1; i <= count; i++) {
      await press("#ninth-course-road-push")
      assert.equal(await value(), i)
      assert.match(await status(), /PUSH$/)
      observed.push(i)
    }
    assert.equal(await evaluate(query("#ninth-course-road-push")+".disabled"), true)
    for (let i = count - 1; i >= 0; i--) {
      await press("#ninth-course-road-pull")
      assert.equal(await value(), i)
      assert.match(await status(), /PULL$/)
      observed.push(i)
    }
    assert.equal(await evaluate(query("#ninth-course-road-pull")+".disabled"), true)
    if (touch) {
      await press(slider)
      assert.ok(await value() > 0)
    } else {
      await evaluate(query(slider)+".focus()")
      for (const type of ["rawKeyDown", "keyUp"]) {
        await send("Input.dispatchKeyEvent", {type,key:"ArrowRight",code:"ArrowRight",windowsVirtualKeyCode:39})
      }
      assert.equal(await value(), 1)
    }
    const retained = await value()
    const faces = []
    for (const chart of [firstChart,secondChart]) {
      if (chart !== firstChart) {
        await press("#ninth-course-reciprocal")
        const other = await lineRead(9, chart)
        assert.notDeepEqual(other.interim.map(x=>x.reference), first.interim.map(x=>x.reference))
        assert.notDeepEqual((await posed()).axle.foot, seatedFirst.axle.foot)
      }
      for (let ordinal = 0; ordinal <= 9; ordinal++) {
        await selectCard(ordinal, chart)
        const current = await lineRead(ordinal, chart)
        assert.deepEqual(current.exact_return, first.exact_return)
        assert.deepEqual(current.marks, first.marks)
        assert.equal(await value(), retained)
        faces.push(current.addresses[ordinal].address)
      }
    }
    assert.equal(new Set(faces).size, 20)
    await press("#ninth-course-reciprocal")
    const returned = await lineRead(9, firstChart)
    assert.deepEqual(returned.course, first.course)
    assert.equal(await value(), retained)
    await press("#ninth-course-road-zero")
    assert.equal(await value(), 0)
    await press("#ninth-course-road-push")
    await press("#ninth-course-unfollow")
    await until(`${parse(chooser)}?.ordinal === 9 && !${parse(chooser)}.line && ${query("#ninth-course-acquired")}.hidden`)
    assert.equal(await evaluate(query("#ninth-course-interim")+".children.length"), 0)
    assert.equal(await evaluate(query("#ninth-course-seated")+".hidden"), true)
    await press("#ninth-course-follow")
    await lineRead(9, firstChart)
    assert.equal(await value(), 0)
    assert.equal(await evaluate("window.lineAudioStarts"), 0)
    await press("#ninth-course-road-push")
    await press("#ninth-course-return")
    await until(query("#ninth-course-open")+'.getAttribute("aria-expanded")==="false"')
    assert.deepEqual(await read(), orig)
    const paired = await evaluate(`(async () => {
      const appliance = ${app};
      const send = data => new Promise(resolve => appliance.sendPreference("at-rest-on-on", data, resolve));
      const begin = await send({operation:"begin"});
      if (!begin.token) return {refusal:begin.refusal};
      const {source, endpoints} = ${JSON.stringify(fixture.bar)};
      const assign = (side, l, r) => ({operation:"pair", token:begin.token, side, source,
        contacts:[{id:11, point:endpoints[0], delta:l},{id:22, point:endpoints[1], delta:r}]});
      const rows = [];
      for (const chart of ["${firstChart}", "${secondChart}"]) {
        for (const [l,r] of [[0,0],[0,1],[1,0],[-1,1],[1,1]]) {
          const reply = await send(assign(chart,l,r));
          if (!reply.pair) return {refusal:reply.refusal};
          const {common, differential, seam_preview:view} = reply.pair;
          rows.push({chart,l,r,common,differential,residual:view.inverse_residual,
            motion:view.edges.map(edge=>edge.displacement.some(p=>Math.hypot(...p)>1e-12))});
        }
      }
      const wrong = await send({...assign("${firstChart}",0,0), source:"foreign"});
      const neutral = await send({operation:"return", token:begin.token});
      return {rows, wrong:!!wrong.refusal, returned:neutral.returned===true};
    })()`)
    assert.equal(paired.refusal, undefined)
    for (const row of paired.rows) {
      assert.equal(row.common, (row.l+row.r)/2)
      assert.equal(row.differential, (row.r-row.l)/2)
      assert.deepEqual(row.motion, [row.l !== 0, row.r !== 0])
      assert.ok(row.residual < 1e-12)
    }
    assert.ok(paired.wrong && paired.returned)
    assert.equal(await evaluate("window.lineAudioStarts"), 0)
    assert.deepEqual(await read(), orig)
    await send("Page.reload",{ignoreCache:true})
    await until("!!document.querySelector('.phx-connected #at-rest-hook')")
    if (!await evaluate("!!document.querySelector('#steward-authenticated')")) await signIn()
    await until(app+"?.context?.standing?.turn === 1")
    await open("#at-rest-things")
    await activate("#at-rest-choice-ninth-perch")
    await until(app+"?.context?.selected?.id === 'ninth-perch'")
    const reloaded = await openLine()
    assert.deepEqual(reloaded.exact_return, first.exact_return)
    assert.equal(await value(), 0)
    assert.equal(exceptions.length, 0, JSON.stringify(exceptions.map(e=>e.text)))
    results.push({side, firstChart, faces, observed, retainedThroughCharts:retained,
      input:touch?"touch range and buttons":"keyboard range and pointer buttons",
      releasedAtZero:true, reloadedAtZero:true, returnedToNormal:true, audioStarts:0, adverse, firstRegardNoIssue:true, offsets:11, interim:["0","I"], paired})
    ws.close()
  } finally {
    const exited = new Promise(resolve=>chrome.once("exit",resolve))
    chrome.kill()
    await Promise.race([exited,delay(2000)])
    rmSync(profile,{recursive:true,force:true})
  }
}
const destination=join(scratch,"browser-done.json")
writeFileSync(destination+".next",JSON.stringify({results},null,2),{mode:0o600})
renameSync(destination+".next",destination)
