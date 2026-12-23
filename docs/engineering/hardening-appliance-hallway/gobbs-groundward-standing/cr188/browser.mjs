import assert from "node:assert/strict"
import {spawn} from "node:child_process"
import {existsSync,mkdtempSync,readFileSync,rmSync,writeFileSync,renameSync} from "node:fs"
import {join} from "node:path"
import {setTimeout as delay} from "node:timers/promises"

const scratch=process.env.GOBBS_LETTERING_SCRATCH
const route="http://127.0.0.1:"+process.env.GOBBS_LETTERING_PORT+"/machine/at-rest"
assert.match(route,/^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const fixture=JSON.parse(readFileSync(join(scratch,"browser-fixture.json"),"utf8"))
const results=[]
for(const [side,width,height,touch] of [["a",1280,920,false],["b",390,844,true]]) {
  const profile=mkdtempSync(join(scratch,"chromium-"))
  const chrome=spawn(process.env.GOBBS_LETTERING_CHROMIUM??"chromium",[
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
    const letterSection = "#at-rest-bar-lettering"
    const form = "#at-rest-bar-lettering-form"
    const rooming = "#at-rest-letter-rooming"
    const letterField = "#at-rest-bar-letter"
    const letters = ["C","I","T","M","W","V","R"]
    const roomings = Array.from({length:8},(_,i)=>"ROOMING/0"+(i+1))
    const viewed = new Set()
    const rootReading = parse(letterSection)
    const reading = (chart, letter, room) => until(`(() => {
      const row = ${rootReading};
      return row?.frame?.chart === ${JSON.stringify(chart)} && row.letter === ${JSON.stringify(letter)}
        && row.regarding.rooming === ${JSON.stringify(room)} ? row : null;
    })()`)
    const select = (selector,value) => evaluate(`(() => {
      const field = ${query(selector)};
      field.value = ${JSON.stringify(value)};
      field.dispatchEvent(new Event("change",{bubbles:true}));
    })()`)
    let keyboard = false
    const submit = async operation => {
      const button = `${form} button[value="${operation}"]`
      if (touch || keyboard || operation !== "regard") return press(button)

      assert.ok(await evaluate(`(() => {
        const button = ${query(button)};
        button.scrollIntoView({block:"center",behavior:"instant"});
        button.focus();
        return document.activeElement === button;
      })()`))
      await send("Input.dispatchKeyEvent",{type:"rawKeyDown",key:" ",code:"Space",windowsVirtualKeyCode:32})
      await send("Input.dispatchKeyEvent",{type:"keyUp",key:" ",code:"Space",windowsVirtualKeyCode:32})
      keyboard = true
    }
    const enter = async (chart, letter, room) => {
      const current = await evaluate(rootReading)
      if (current?.frame.chart === chart && current.letter === letter && current.regarding.rooming === room)
        return current
      await select(letterField,letter)
      await select(rooming,room)
      await submit("regard")
      return reading(chart,letter,room)
    }
    const visit = async (ordinal, chart) => {
      const origin = await expectFace(ordinal,chart)
      const value = await reading(chart,"R",roomings.at(-1))
      assert.ok(value.frame.origin.every((v,i)=>Math.abs(v-(origin.bar.working.endpoints[0][i]+origin.bar.working.endpoints[1][i])/2)<1e-12))
      viewed.add(origin.face)
    }
    const traverse = async chart => {
      await selectCard(0,chart)
      await visit(0,chart)
      for (let ordinal=1;ordinal<=9;ordinal++) {
        await press("#ninth-course-next")
        await visit(ordinal,chart)
      }
      for (let ordinal=8;ordinal>=0;ordinal--) {
        await press("#ninth-course-back")
        await visit(ordinal,chart)
      }
    }
    const complete = async chart => {
      const blank = await enter(chart,"",roomings[0])
      assert.deepEqual(blank.geometry.ordered_source,[])
      const samples = []
      for (const letter of letters) {
        const data = await enter(chart,letter,roomings[0])
        assert.ok(data.geometry.inverse_residual<1e-12)
        assert.ok(data.geometry.ordered_source.length>0)
        assert.deepEqual(data.guide,blank.guide)
        assert.equal(data.material_deformation,null)
        assert.equal(data.provenance.custody.file_status,"verified")
        assert.equal(data.purchasing.custody.turn,1)
        assert.ok(data.purchasing.road)
        if (letter==="W" || letter==="V") assert.match(data.definition.family,/Provisional PRETEND/)
        samples.push(data)
      }
      const rooms=[]
      for (const room of roomings) {
        const data = await enter(chart,"R",room)
        assert.deepEqual(data.geometry.ordered_source,samples.at(-1).geometry.ordered_source)
        rooms.push({regarding:data.regarding, projection:data.geometry.projection})
      }
      assert.equal(new Set(rooms.map(item=>item.regarding.bearing_a)).size,8)
      return {letters:samples,roomings:rooms}
    }
    const before=await read()
    await openMotor()
    const aRead=await complete("A")
    await traverse("A")
    await press("#ninth-course-reciprocal")
    await reading("B","R",roomings.at(-1))
    const bRead=await complete("B")
    await traverse("B")
    await press("#ninth-course-reciprocal")
    const again=await reading("A","R",roomings.at(-1))
    assert.equal(viewed.size,20)
    for (const [index, room] of roomings.entries()) {
      const reReference = await enter("A","R",room)
      assert.deepEqual({regarding:reReference.regarding,projection:reReference.geometry.projection},aRead.roomings[index])
    }
    const boundaries = {chart:"B",face:"unknown",plane:"TWO",origin:"foreign",
      generation:"stale",term:"bad-term",turn:"0",rooming:"unappointed",letter:"?"}
    if (!touch) {
      for (const [name,value] of Object.entries(boundaries)) {
        await evaluate(`(() => {
          const field=${query(form)}.elements.namedItem(${JSON.stringify(name)});
          if (field.tagName==="SELECT") field.add(new Option("adverse",${JSON.stringify(value)}));
          field.value=${JSON.stringify(value)};
        })()`)
        await submit("regard")
        await until(`${query(letterSection)}.textContent.includes("Recover the current")`)
        await enter("A","R",roomings.at(-1))
      }
    }
    await submit("unload")
    const unloaded=await reading("A","",roomings.at(-1))
    assert.deepEqual(unloaded.geometry.ordered_source,[])
    assert.equal(await evaluate(`!!${query(letterSection+" svg")}`),false)
    const restored=await enter("A","R",roomings.at(-1))
    assert.deepEqual(restored,again)
    await send("Page.reload",{ignoreCache:true})
    await until("!!document.querySelector('.phx-connected #steward-authenticated')")
    await until(app+"?.context?.standing?.turn === 1")
    await open("#at-rest-things")
    await activate("#at-rest-choice-ninth-perch")
    await until(app+"?.context?.selected?.id === 'ninth-perch'")
    assert.equal(await evaluate(rootReading),null)
    const afterReload=await enter("A","R",roomings.at(-1))
    assert.deepEqual(afterReload,again)
    const after=await read()
    assert.equal(after.sequence,before.sequence)
    assert.deepEqual(after.receipt,before.receipt)
    assert.deepEqual(exceptions,[])
    results.push({side,start_chart: "A",viewport:[width,height],touch,keyboard,exact_reload:true,sequence:before.sequence,
      unique_faces:viewed.size,charts:{a:aRead,b:bRead},rereferenced:roomings,unloaded:true})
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
console.log("Both authenticated owners exercised the seven Bar Letters and eight ROOMING references and reloaded exact results.")
