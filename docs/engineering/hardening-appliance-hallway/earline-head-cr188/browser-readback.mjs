import assert from "node:assert/strict"
import {spawn} from "node:child_process"
import {existsSync,mkdtempSync,readFileSync,rmSync,writeFileSync,renameSync} from "node:fs"
import {join} from "node:path"
import {setTimeout as delay} from "node:timers/promises"

const scratch=process.env.GOBBS_PLANES_SCRATCH
const route="http://127.0.0.1:"+process.env.GOBBS_PLANES_PORT+"/machine/at-rest"
assert.match(route,/^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const fixture=JSON.parse(readFileSync(join(scratch,"browser-fixture.json"),"utf8"))
const results=[]
for(const [side,width,height,touch] of [["a",1280,920,false],["b",390,844,true]]) {
  const profile=mkdtempSync(join(scratch,"chromium-"))
  const chrome=spawn(process.env.GOBBS_PLANES_CHROMIUM??"chromium",[
    "--headless=new","--no-sandbox","--disable-background-networking","--no-first-run",
    "--use-angle=swiftshader","--enable-unsafe-swiftshader","--remote-debugging-port=0",
    "--user-data-dir="+profile,"about:blank"
  ],{stdio:"ignore"})
  try {
    const portFile=join(profile,"DevToolsActivePort")
    for(let i=0;!existsSync(portFile)&&i<100;i++) await delay(60)
    const port=readFileSync(portFile,"utf8").split("\n")[0]
    const pages=await fetch("http://127.0.0.1:"+port+"/json/list").then(r=>r.json())
    const ws=new WebSocket(pages.find(page=>page.type==="page").webSocketDebuggerUrl)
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
    await open("#at-rest-things")
    if(await evaluate(app+"?.context?.selected?.id")!=="ninth-perch")
      await activate("#at-rest-choice-ninth-perch")
    await until(app+"?.context?.selected?.id === 'ninth-perch'")
    const chooser = "#ninth-course"
    const bar = "#at-rest-originating-bar"
    const regardButton = "#at-rest-regard-bar-1"
    const output = "#at-rest-bar-regarding"
    const instrument = () => evaluate(`JSON.parse(${query(bar)}.dataset.instrument)`)
    const press = async selector => {
      if (!touch) return activate(selector)

      const [x, y] = await evaluate(`(() => {
        const button = ${query(selector)};
        button.scrollIntoView({block: "center", behavior: "instant"});
        const bounds = button.getBoundingClientRect();
        return [(bounds.left + bounds.right) / 2, (bounds.top + bounds.bottom) / 2];
      })()`)
      await send("Input.dispatchTouchEvent", {type:"touchStart", touchPoints:[{x, y}]})
      await send("Input.dispatchTouchEvent", {type:"touchEnd", touchPoints:[]})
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
    const directionButton = "#at-rest-two-to-sacral"
    const pivotButton = "#at-rest-pivot-nine"
    const directionOutput = "#at-rest-sacral-regarding"
    const baseByChart = new Map()
    const visited = new Set()

    let keyboardActivated = false
    const regard = async (chart, button = directionButton, keyboard = false) => {
      const operation = button === directionButton ? "two-to-sacral" : "pivot-nine"
      const response = `(() => {
        const out = ${parse(directionOutput)};
        return out?.provenance?.build === ${JSON.stringify(fixture.build)}
          && out.planes?.chart === "${chart}" && out.operation === "${operation}" ? out : null;
      })()`
      if (keyboard) {
        const focused = await evaluate(`(() => {
          const button = ${query(button)};
          button.scrollIntoView({block:"center",behavior:"instant"});
          button.focus();
          return document.activeElement === button;
        })()`)
        if (focused) {
          await send("Input.dispatchKeyEvent", {type:"rawKeyDown",key:" ",code:"Space",windowsVirtualKeyCode:32})
          await send("Input.dispatchKeyEvent", {type:"keyUp",key:" ",code:"Space",windowsVirtualKeyCode:32})
          for (let i=0; i<15; i++) {
            const reading = await evaluate(response)
            if (reading) {
              keyboardActivated = true
              return reading
            }
            await delay(100)
          }
        }
      }
      await press(button)
      return until(response)
    }
    const exercise = async origin => {
      const reading = await regard(origin.chart)
      assert.deepEqual(reading.direction.from, origin.two.registered_cross)
      assert.deepEqual(reading.direction.toward, origin.zero.pivot)
      assert.equal(reading.planes.standing_from.plane.id,"grounded-HERE")
      assert.equal(reading.planes.regarding_toward.plane.id,"constitutional:HERE")
      assert.equal(reading.direction.sections.length,3)
      assert.ok(reading.direction.sections.every(row=>Math.abs(row.incidence.parameter-1)<1e-9))
      assert.equal(reading.planes.standing_from.turn,1)
      assert.equal(reading.provenance.custody.folder.id,"personal")
      if (!baseByChart.has(origin.chart)) baseByChart.set(origin.chart,reading)
      assert.deepEqual(reading,baseByChart.get(origin.chart))
      visited.add(origin.face)
      return reading
    }
    const barExercised = []
    const compareBar = async (origin, station) => {
      await press(`#at-rest-regard-bar-${station}`)
      const result = await until(`(() => {
        const reading = ${parse(output)};
        return reading?.curve?.station === ${station} ? reading : null;
      })()`)
      assert.deepEqual(result.toward,origin.five.point)
      assert.notDeepEqual(result.toward,origin.zero.pivot)
      barExercised.push({chart:origin.chart,station,fold:result.curve.degrees})
    }
    const traverse = async chart => {
      const path = []
      let origin = await selectCard(0,chart)
      await exercise(origin)
      path.push(origin.face)
      for (let ordinal = 1; ordinal <= 9; ordinal++) {
        await press("#ninth-course-next")
        origin = await expectFace(ordinal,chart)
        await exercise(origin)
        path.push(origin.face)
      }
      for (let ordinal = 8; ordinal >= 0; ordinal--) {
        await press("#ninth-course-back")
        origin = await expectFace(ordinal,chart)
        await exercise(origin)
      }
      return path
    }
    const before = await read()
    assert.equal(await evaluate(query("#at-rest")+".dataset.build"),fixture.build)
    const first = await instrument()
    const initial = await regard("A",directionButton,!touch)
    assert.deepEqual(initial.direction.from,first.two.registered_cross)
    const pivotA = await regard("A",pivotButton)
    assert.equal(pivotA.planes.pivoting.comparison,9)
    assert.deepEqual(pivotA.planes.pivoting.retained,initial.planes.pivoting.retained)
    assert.notDeepEqual(pivotA.direction.sections,initial.direction.sections)
    assert.ok(pivotA.planes.pivoting.inverse_residual<1e-9)
    await compareBar(first,-1)
    await compareBar(first,1)
    await openMotor()
    const pathA = await traverse("A")
    await press("#ninth-course-reciprocal")
    const pathB = await traverse("B")
    const pivotB = await regard("B",pivotButton)
    assert.equal(pivotB.planes.pivoting.comparison,9)
    assert.ok(pivotB.planes.pivoting.inverse_residual<1e-9)
    await compareBar(await instrument(),-1)
    await compareBar(await instrument(),1)
    await press("#ninth-course-reciprocal")
    await exercise(await expectFace(0,"A"))
    assert.equal(visited.size,20)

    if (!touch) {
      const wrong = {plane:"FIVE",direction:"toward-two",chart:"B",face:"wrong-face",origin:"wrong-owner",
        term:"stale-term",turn:"0",generation:"stale-context",operation:"unappointed-pivot"}
      for (const [field,value] of Object.entries(wrong)) {
        const name="phx-value-"+field
        const original=await evaluate(`${query(directionButton)}.getAttribute(${JSON.stringify(name)})`)
        await evaluate(`${query(directionButton)}.setAttribute(${JSON.stringify(name)},${JSON.stringify(value)})`)
        await press(directionButton)
        await until(`${query(directionOutput)}.textContent.includes("Recover the current")`)
        await evaluate(`${query(directionButton)}.setAttribute(${JSON.stringify(name)},${JSON.stringify(original)})`)
        await exercise(await expectFace(0,"A"))
      }
    }
    const after = await read()
    assert.equal(after.sequence,before.sequence)
    assert.deepEqual(after.receipt,before.receipt)
    await send("Page.reload",{ignoreCache:true})
    await until("!!document.querySelector('.phx-connected #steward-authenticated')")
    await until(app+"?.context?.standing?.turn === 1")
    assert.deepEqual(await regard("A"),initial)
    await openMotor()
    await press("#ninth-course-reciprocal")
    await exercise(await selectCard(2,"B"))
    await press("#ninth-course-reciprocal")
    await exercise(await selectCard(2,"A"))
    assert.deepEqual(exceptions,[])
    results.push({side,viewport:[width,height],touch,keyboard:keyboardActivated,exact_reload:true,sequence:before.sequence,
      unique_faces:visited.size,paths:[pathA,pathB],directions:[...baseByChart.entries()],pivots:[pivotA,pivotB],working_bar:barExercised})
    ws.close()
  } finally {
    chrome.kill()
    if(chrome.exitCode===null&&chrome.signalCode===null) await new Promise(done=>chrome.once("exit",done))
    rmSync(profile,{recursive:true,force:true})
  }
}
const done=join(scratch,"browser-done.json")
writeFileSync(done+".next",JSON.stringify({results}),{mode:0o600})
renameSync(done+".next",done)
console.log("Both authenticated owners regarded from TWO toward sacral through all twenty faces and reloaded exact signed results.")
