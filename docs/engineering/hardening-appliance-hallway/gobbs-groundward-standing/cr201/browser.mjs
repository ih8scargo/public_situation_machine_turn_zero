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

    let lockRefusal
    if (elected) {
      await open("#at-rest-native-iii")
      lockRefusal = await evaluate(`new Promise(resolve => {
        const aperture = ${app};
        aperture.sendPreference("at-rest-native-iii",{action:"material-lock"}, reply=>{
          if(reply.context) aperture.acceptReply({context:reply.context});
          resolve(reply.refusal ?? null);
        });
      })`)
      if (lockRefusal) assert.match(lockRefusal,/no eligible material approach/)
      else await until(`Boolean(${app}?.context?.restep?.token)`)
    }
    await open("#at-rest-understage")
    await until("!document.querySelector('[data-docent-furnishing]').hidden")
    const netting = "[data-en-netting]"
    const netReading = "[data-en-netting-reading]"
    const hold = "[data-en-netting-hold]"
    const release = "[data-en-netting-release]"
    const ask = '[data-docent="furnishing-ask"]'
    const purchasing = "[data-en-purchasing-open]"
    const regard = selector => touch ? press(selector) : keyboard(selector)
    const text = () => evaluate(query(netReading)+".textContent")

    await regard(ask)
    await until(`!${query(purchasing)}.hidden`)
    await regard(purchasing)
    const embodied = "[data-en-embodied]"
    const cobReading = "[data-cob-reading]"
    const status = "[data-cob-status]"
    const pad = "[data-cob-pad]"
    const cob = action => `[data-cob-act="${action}"]`
    await open(embodied)
    await until(`${query(cobReading)}.textContent.includes("Finger ONE")`)
    const beforeLift = await evaluate(query(cobReading)+".textContent")
    const stableSleeve = beforeLift.split("\n").find(line=>line.startsWith("AT REST Sleeve"))
    assert.match(beforeLift,/native HALF pointer/)
    assert.match(beforeLift,/Developed 1.500000000/)
    assert.equal(await evaluate(query("[data-cob-gallery]")+".children.length"),8)
    assert.equal(await evaluate(query(cob("tap"))+".disabled"),true)
    if (touch) {
      await press(pad,30,true)
      await until(`${query(status)}.textContent.includes("Sleeve datum at rest")`)
      assert.equal(await evaluate(query(cob("tap"))+".disabled"),true)
      await press(pad)
    } else {
      await keyboard(cob("hold"))
      await until(`${query(status)}.textContent.includes("One Finger held")`)
      await keyboard(cob("lift"))
    }
    await until(`${query(status)}.textContent.includes("Finger withdrawn")`)
    assert.equal((await evaluate(query(cobReading)+".textContent")).split("\n").find(line=>line.startsWith("AT REST Sleeve")),stableSleeve)
    if (touch) await press(pad)
    else await keyboard(cob("tap"))
    await until(`${query(status)}.textContent.includes("Fresh tap recorded")`)
    const noHandoff = await evaluate(`new Promise(resolve => {
      const aperture = ${app};
      aperture.sendPreference("at-rest-native-iii", {
        action:"restep-sweep", face:"A", token:aperture.context.restep.token,
        from:[300,0], toward:[300,54]
      }, reply => resolve(reply.refusal));
    })`)
    assert.match(noHandoff,/Lift the PRETEND contact/)
    if (elected && lockRefusal) {
      assert.equal(await evaluate(app+".docenting.furnishing.embodied.canSweep()"),false)
      assert.equal((await context()).turn,0)
      assert.equal((await context()).acquired,null)
      results.push({side,width,height,keyboard:true,independentLockRefusal:lockRefusal,previousTurn:0,acquiredTurn:null})
      ws.close()
      continue
    }
    if (elected) {
      assert.equal(await evaluate(app+".docenting.furnishing.embodied.canSweep()"),true)
      const handoff = await evaluate(app+".docenting.furnishing.embodied.handoff")
      assert.ok(handoff)
      await keyboard('[data-native-iii="restep-accessible"]')
      await until(`${app}?.context?.restep?.acquired?.turn === 1`)
      const acquired = await context()
      assert.ok(acquired.acquired.saved_rooming.pending)
      const refused = await evaluate(`new Promise(resolve => {
        const aperture = ${app};
        aperture.sendPreference("at-rest-native-iii", {
          action:"restep-sweep", face:"A", from:[300,0], toward:[300,54],
          embodied_contact:${JSON.stringify(handoff)}
        }, reply => resolve(Boolean(reply.refusal) && reply.context.standing.turn === 1))
      })`)
      assert.equal(refused,true)
      assert.deepEqual(await context(),acquired)
      assert.equal(exceptions.length,0)
      results.push({side,width,height,keyboard:true,embodiedContact:true,previousTurn:0,acquiredTurn:1,replayRefused:true})
      ws.close()
      continue
    }
    assert.equal(await evaluate(app+".docenting.furnishing.embodied.canSweep()"),false)

    await regard(cob("receive"))
    await until(`${query(cobReading)}.textContent.includes("Own visual COB receiving") &&
      ${query(cobReading)}.textContent.includes("Contour 16.000000000")`)
    await regard(cob("lift-table"))
    await until(`${query(cobReading)}.textContent.includes("Zero-depth lift") &&
      ${query(cobReading)}.textContent.includes("mounted Table Fashioning target remains unregistered")`)
    await regard(cob("receive"))
    await until(`!${query(cobReading)}.textContent.includes("Signed Table ·")`)
    assert.deepEqual(await context(),before)
    const section = "[data-en-purchasing-relation]"
    await evaluate(`(() => {
      const select = ${query(section)};
      const option = [...select.options].find(option => option.textContent.includes("Station 24 · native Pan"));
      select.value = option.value;
      select.dispatchEvent(new Event("change",{bubbles:true}));
    })()`)
    const sectionReading = "[data-en-purchasing-reading]"
    await until(`${query(sectionReading)}.textContent.includes("Native Pan margin -0.15")`)
    const selectOption = (selector, name) => evaluate(`(() => {
      const select = ${query(selector)};
      const option = [...select.options].find(option => option.textContent.includes(${JSON.stringify(name)}));
      select.value = option.value;
      select.dispatchEvent(new Event("change",{bubbles:true}));
    })()`)
    await selectOption(section, "NINTH CUP")
    for (const chart of ["A", "B"]) {
      await selectOption("[data-en-purchasing-chart]", chart)
      await until(`${query(sectionReading)}.textContent.includes("Folder · ${chart}") &&
        ${query(sectionReading)}.textContent.includes("Signed side +2.69") &&
        ${query(sectionReading)}.textContent.includes("MISS")`)
    }
    await evaluate(`(() => {
      const select = ${query("[data-cob-side]")}
      select.value = "right"
      select.dispatchEvent(new Event("change", {bubbles:true}))
    })()`)
    await until(`${query(cobReading)}.textContent.includes("right Wrist")`)
    assert.equal((await evaluate(query(cobReading)+".textContent")).split("\n").find(line=>line.startsWith("AT REST Sleeve")),stableSleeve)
    await regard(cob("cancel"))
    await until(`${query(status)}.textContent.includes("Sleeve datum at rest")`)
    assert.deepEqual(await context(),before)

    await open(netting)
    if (touch) {
      await press(hold,30,true)
      await delay(550)
      assert.equal(await text(),"")
      assert.equal(await evaluate(query(hold)+".disabled"),false)
      await press(hold,650)
    } else await keyboard(hold)
    await until(`${query(netReading)}.textContent.includes("Held field-side")`)
    const initial = await text()
    const corner = "[data-en-cornering]"
    const cornerReading = "[data-en-cornering-reading]"
    await open(corner)
    await until(`${query(cornerReading)}.textContent.includes("Forward PRETEND")`)
    const forward = await evaluate(query(cornerReading)+".textContent")
    assert.match(forward,/Water Table/)
    assert.match(forward,/thickness 0.040000000/)
    assert.match(forward,/Developed Road .* chord/)
    assert.match(forward,/Corner 1 .* in .* out/)
    assert.match(forward,/25 native Letters/)
    assert.match(forward,/U13/)
    const order = "[data-en-netting-order]"
    const chooseOrder = value => evaluate(`(() => {
      const select = ${query(order)}
      select.value = ${JSON.stringify(value)}
      select.dispatchEvent(new Event("change",{bubbles:true}))
    })()`)
    await chooseOrder("reverse")
    await until(`${query(cornerReading)}.textContent.includes("Reverse PRETEND")`)
    const reverse = await evaluate(query(cornerReading)+".textContent")
    assert.equal(reverse.split("\n").find(line=>line.startsWith("Developed Road")).split(" · inverse")[0],
      forward.split("\n").find(line=>line.startsWith("Developed Road")).split(" · inverse")[0])
    const endpoints = value=>value.split("\n").find(line=>line.startsWith("Entrance")).match(/Entrance (.+) → departure (.+)/).slice(1)
    assert.deepEqual(endpoints(reverse), endpoints(forward).reverse())
    await chooseOrder("forward")
    await until(`${query(cornerReading)}.textContent.includes("Forward PRETEND")`)
    const fixed = initial.split("\n").slice(0,2)
    const steady = initial.split("\n").find(line=>line.startsWith("Groundward"))
    assert.match(initial,/SEVENTH/)
    assert.match(initial,/Candidate edge 4/)
    for (const move of ["left","right","up","down"]) {
      const previous = await text()
      await regard(`[data-en-net-move="${move}"]`)
      await until(`${query(netReading)}.textContent !== ${JSON.stringify(previous)} && ${query(netReading)}.textContent.includes("Held field-side")`)
      const next = await text()
      assert.deepEqual(next.split("\n").slice(0,2),fixed)
      assert.equal(next.split("\n").find(line=>line.startsWith("Groundward")),steady)
      assert.notEqual(next.split("\n").find(line=>line.startsWith("Segment 1")),
        initial.split("\n").find(line=>line.startsWith("Segment 1")))
    }
    assert.equal(await evaluate(query("[data-en-netting-target]")+".disabled"),true)
    await evaluate(`(() => {
      const select = ${query("[data-en-netting-table]")}
      select.value = "9"
      select.dispatchEvent(new Event("change",{bubbles:true}))
    })()`)
    await until(`${query(netReading)}.textContent.includes("tabletop 9°")`)
    assert.equal((await text()).split("\n").find(line=>line.startsWith("Table THREE")).split("· tabletop")[0],
      initial.split("\n").find(line=>line.startsWith("Table THREE")).split("· tabletop")[0])
    await regard(release)
    await until(`!${query(hold)}.disabled && ${query(netReading)}.textContent === ""`)
    await evaluate(query("[data-en-netting-target]")+'.value = "crossing"')
    if (touch) await press(hold,650)
    else await keyboard(hold)
    await until(`${query(netReading)}.textContent.includes("Held crossing")`)
    assert.notEqual((await text()).split("\n")[0],fixed[0])
    await regard(release)
    await until(`${query(netReading)}.textContent === ""`)
    assert.deepEqual(await context(), before)

    await open(harbor)
    await open(exchange)
    await enter()
    await (touch ? activate(plate+" > summary") : keyboard(plate+" > summary"))
    await until(`${query(reading)}.textContent.includes("Prepared aperture")`)
    const prepared = await evaluate(query(reading)+".textContent")
    assert.ok(prepared.includes(fixture.openings[side].reference))
    assert.match(prepared,/Corner 4/)
    assert.match(prepared,/Own MEDIUM B/)
    assert.match(prepared,/Inverse residual/)

    const choose = async value => {
      await evaluate(`(() => {
        const select = ${query("[data-en-ex-recepting-chart]")}
        select.value = "${value}"
        select.dispatchEvent(new Event("change", {bubbles:true}))
      })()`)
      await until(`${query(reading)}.textContent.includes("TWO · ${value} ·")`)
    }
    await choose("A")
    const native = await evaluate(query(reading)+".textContent")
    assert.notEqual(native, prepared)
    await choose("B")
    assert.equal(await evaluate(query(reading)+".textContent"), prepared)

    await (touch ? activate(exchange+" > summary") : keyboard(exchange+" > summary"))
    await until(`${query(plate)}.hidden && ${query(reading)}.textContent === ""`)
    assert.deepEqual(await context(), before)

    await open(exchange)
    await enter()
    await (touch ? press(receive) : keyboard(receive))
    await until(`${query("[data-en-ex-status]")}.textContent.includes("this one Hailing received") && !${query(plate)}.hidden`)
    await (touch ? activate(plate+" > summary") : keyboard(plate+" > summary"))
    await until(`${query(reading)}.textContent.includes("Explicit Hailing received at own TWO")`)
    const received = await evaluate(query(reading)+".textContent")
    assert.ok(received.includes(fixture.openings[side].reference))
    assert.match(received,/issuing Screen center.*receiving Screen center.*own sacral/)
    const centerControl = '[data-docent="furnishing-ex-stage-center"]'
    await until(`!${query(centerControl)}.hidden`)
    await regard(centerControl)
    const centerStatus = await until(`(() => {
      const status = ${query("[data-en-ex-status]")}.textContent;
      return status.includes("Staged toward my TWO CENTER") && status;
    })()`)
    assert.deepEqual(await context(), before)
    assert.equal(exceptions.length,0)
    results.push({side,width,height,touch, keyboard:!touch, chartReturn:true, localReturn:true, explicitReceipt:true, centerStatus, nativeTable:true, station24:true, missingHandoffRefused:true, fixedTarget:true, fourDirections:true, heldLongPress:touch, releaseReselect:true, acquiredUnchanged:true})
    ws.close()
  } finally {
    const exited = new Promise(resolve => chrome.once("exit",resolve))
    chrome.kill()
    await exited
    rmSync(profile,{recursive:true,force:true})
  }
}

const target = join(scratch,"browser-done.json")
writeFileSync(target+".next",JSON.stringify(results,null,2))
renameSync(target+".next",target)
