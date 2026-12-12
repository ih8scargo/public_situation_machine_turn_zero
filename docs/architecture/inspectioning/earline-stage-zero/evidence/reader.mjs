import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const revisions = {
  4351:"310f4240c4fb4b4e8b41c22e0843ba175f4aeb08",
  4390:"98d4c1040a9bc1f0f9d188003b0faec6ee75e169",
  4395:"53fc04ae97d31b9e7d5eae0c8f17245815d47520",
  4396:"e3d22bf97811f74f8a0b211cb84d28022f126050"
}
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const event = "at-rest-primitive-read"
const sha = value => createHash("sha256").update(value).digest("hex")
const expectedStanding = ["elected_locality","holding","identity","material_present","revision","sequence","turn"]
const keys = object => Object.keys(object).sort()
const residual = (left,right) => Math.max(...left.map((n,i)=>Math.abs(n-right[i])))
const transpose = ([x,y,z]) => [x,z,-y]
const bytes = data => new TextEncoder().encode(data).length
const profiles = []

async function audit(port) {
  const context = await browser.newContext({viewport:{width:1280,height:900}})
  const blocked = [], outgoing = new Map(), replies = new Map(), starts = []
  await context.route("**/*", route => {
    const method = route.request().method()
    if (["GET","HEAD","OPTIONS"].includes(method)) return route.continue()
    blocked.push(method)
    return route.abort()
  })
  await context.routeWebSocket("**/live/websocket*", ws => {
    const server = ws.connectToServer()
    ws.onMessage(data => {
      const frame = JSON.parse(String(data))
      if (frame[3] === "event" && (port !== 4396 || frame[4].event !== event)) {
        blocked.push(frame[4].event)
        return
      }
      if (frame[3] === "event") outgoing.set(frame[1],bytes(String(data)))
      server.send(data)
    })
    server.onMessage(data => {
      const frame = JSON.parse(String(data))
      if (outgoing.has(frame[1])) replies.set(frame[1],bytes(String(data)))
      else if (frame[3] === "phx_reply") starts.push(bytes(String(data)))
      ws.send(data)
    })
  })
  try {
    const page = await context.newPage()
    const errors = []
    page.on("pageerror", error=>errors.push(error.name))
    const url = `http://127.0.0.1:${port}/machine/at-rest`
    const status = await context.request.get(new URL("/machine/status",url).href)
    assert.equal((await status.text()).trim(),`PSM private appliance ${revisions[port]}`)
    const response = await page.goto(url)
    assert.equal(response.status(),200)
    await page.waitForFunction(()=>!!document.querySelector("[data-phx-main].phx-connected"))
    const main = page.locator("main[data-build]")
    assert.equal(await main.getAttribute("data-build"),revisions[port])
    const shell = page.locator("#shell-aperture")
    const isShell = await shell.count() === 1
    if (isShell) await page.locator("#shell-aperture[data-witness]").waitFor()
    const manifestText = isShell ? await shell.getAttribute("data-primitive-registration") : null
    const scene = isShell ? await shell.getAttribute("data-source") : null
    const beforeIdle = isShell ? await shell.getAttribute("data-witness") : null
    const initial = await page.evaluate(()=>performance.getEntriesByType("navigation")
      .map(row=>({transfer:row.transferSize,decoded:row.decodedBodySize}))[0])
    await page.waitForTimeout(500)
    assert.equal(outgoing.size,0)
    if (isShell) assert.equal(await shell.getAttribute("data-witness"),beforeIdle)
    const profile = {port,build:revisions[port],initial,joinBytes:starts[0],sceneBytes:scene?bytes(scene):null,
      manifestBytes:manifestText?bytes(manifestText):0,idleWindowMs:500,idleReadEvents:outgoing.size,blocked,errors}
    if (port !== 4396) {
      assert.equal(manifestText,null)
      return profile
    }

    const manifest = JSON.parse(manifestText)
    const held = await main.getAttribute("data-standing")
    const raster = async ()=>sha(await page.locator("#shell-theatre").evaluate(canvas=>canvas.toDataURL()))
    const paint = await raster()
    const call = async params => shell.evaluate(async (element, input) => {
      const hook = window.liveSocket.owner(element).getHook(element)
      const start = performance.now()
      const reply = await new Promise(resolve=>hook.pushEvent("at-rest-primitive-read",input,resolve))
      return {reply,ms:performance.now()-start}
    }, {chart:"A",revision:revisions[port],...params})
    const timing = []
    const read = async (id,extra={}) => {
      const {reply,ms} = await call({id,...extra})
      const record = reply.registration
      assert.ok(record,id)
      assert.equal(record.id,id)
      assert.equal(record.geometry_revision,manifest.geometry_revision)
      assert.equal(record.revision,revisions[port])
      assert.deepEqual(keys(record.held_here),expectedStanding)
      assert.equal(record.held_here.identity,"fresh")
      assert.equal(record.held_here.holding,false)
      assert.equal(record.consequential.approved_by_this_read,false)
      timing.push({id,chart:record.chart,ms,queryBytes:[...outgoing.values()].at(-1),replyBytes:[...replies.values()].at(-1)})
      return record
    }
    const pairs = []
    let transformResidual=0
    const pair = async (id,extra={}) => {
      const a = await read(id,extra), b = await read(id,{...extra,chart:"B"})
      assert.equal(a.digest,b.digest)
      assert.deepEqual(a.geometry,b.geometry)
      if (a.frame.va_vb) {
        const {origin,axes,inverse_axes_to_a:inverse} = a.frame.va_vb
        assert.deepEqual(a.frame.selected.origin,origin.a)
        assert.deepEqual(b.frame.selected.origin,origin.b)
        const mappedOrigin = transpose(origin.a).map((coordinate,i)=>coordinate+[3,5.02,.4][i])
        transformResidual = Math.max(transformResidual,residual(origin.a,origin.inverse),residual(origin.b,mappedOrigin))
        assert.deepEqual(a.frame.selected.basis,axes.map(axis=>axis.a))
        assert.deepEqual(b.frame.selected.basis,axes.map(axis=>axis.b))
        axes.forEach((axis,i)=>{transformResidual=Math.max(transformResidual,
          residual(axis.a,inverse[i]),residual(transpose(axis.a),axis.b))})
      }
      pairs.push({id,digest:a.digest,frame:a.frame.scope,hasWorldInverse:!!a.frame.va_vb,
        geometryKeys:keys(a.geometry),sourceBlob:a.source.blob})
      return a
    }

    assert.equal(manifest.stage,"ZERO")
    assert.equal(manifest.next_stage,"held")
    assert.equal(manifest.audit_rows,306)
    assert.deepEqual(["ac","requirements","witnesses","earline","invariants"]
      .map(id=>manifest.closures["closure-"+id].count),[54,69,16,22,145])
    assert.deepEqual(manifest.addresses,Array.from({length:29},(_,i)=>"G"+String(i+1).padStart(2,"0")))
    const families={}
    for (const id of manifest.addresses) families[id]=await pair(id)
    assert.equal(families.G02.geometry.ids.length,512)
    assert.equal(families.G03.geometry.ids.length,216)
    assert.ok(families.G03.geometry.ids.every(id=>families.G02.geometry.ids.includes(id)))
    assert.equal(families.G02.geometry.census.sourceDigest,JSON.parse(scene).census.sourceDigest)
    const letters=[]
    for (const member of families.G07.geometry.cages) {
      const result=await pair(member.id)
      assert.equal(result.frame.va_vb,null)
      assert.equal(result.geometry.native.faces.length,34)
      assert.equal(result.geometry.native.centerline.length,9)
      assert.deepEqual(result.geometry.interval,member.interval)
      letters.push(result.geometry.letter)
    }
    assert.equal(letters.join(""),"THEPUBLICSITUATIONMACHINE")
    for (const station of families.G06.geometry.rail) {
      assert.deepEqual((await pair(station.id)).geometry.point,station.point)
    }
    for (const station of families.G06.geometry.stations) await pair("theatre-station/"+station.id)
    for (const station of families.G11.geometry.stations) await pair(station.id)
    for (const id of keys(families.G22.geometry.roomings)) await pair(id)
    for (const id of ["EIGHT/0/0/0","EIGHT/7/7/7","EIGHT/1/0/1"]) await pair(id)
    const one=await pair("EIGHT/1/0/1/face/X/1",{within:"SIX"})
    const two=await pair("EIGHT/2/0/1/face/X/-1",{within:"SIX"})
    await pair("EIGHT/0/0/0/face/X/-1")
    assert.equal(one.geometry.interface,two.geometry.interface)
    assert.deepEqual(one.geometry.origin,two.geometry.origin)
    assert.equal(residual(one.geometry.basis[2],two.geometry.basis[2].map(n=>-n)),0)
    assert.equal(one.geometry.stitch,null)
    assert.ok(transformResidual<1e-10)

    const controls = [
      [{id:"G02",revision:revisions[4390]},"stale_revision"],
      [{id:"G02",chart:"VA"},"unregistered_chart"],
      [{id:["G02","G03"]},"ambiguous_identity"],
      [{},"missing_address_or_revision"],
      [{id:"G30"},"unregistered_identity"],
      [{id:"inscription-letter-26"},"unregistered_letter"],
      [{id:"EIGHT/8/0/0"},"unregistered_cell_or_face"],
      [{id:"EIGHT/1/0/1/face/Y/0"},"unregistered_cell_or_face"],
      [{id:"EIGHT/0/0/0",within:"SIX"},"outside_named_region"],
      [{id:"EIGHT/1/0/1",within:"FOUR"},"unregistered_region"],
      [{id:"vertical-rail-10"},"unregistered_station"],
      [{id:"bar/+1"},"unregistered_station"],
      [{id:"ROOMING/09"},"unregistered_rooming"]
    ]
    for (const [request,reason] of controls) assert.deepEqual((await call(request)).reply,{refusal:reason})

    // Warm, interleaved bounded reads compare like-for-like round trips and reply sizes.
    for (let i=0;i<12;i++) for (const id of ["G07","inscription-letter-13","EIGHT/1/0/1","EIGHT/1/0/1/face/X/1","vertical-rail-4","G28"]) {
      await read(id)
    }
    assert.equal(await shell.getAttribute("data-witness"),beforeIdle)
    assert.equal(await main.getAttribute("data-standing"),held)
    assert.equal(await shell.getAttribute("data-source"),scene)
    assert.equal(await raster(),paint)
    assert.deepEqual(blocked,[])
    assert.deepEqual(errors,[])

    // The build pin is enforced; optional extra geometry/owner hints neither bind nor replace the live socket context.
    const extra=(await call({id:"G28",geometry_revision:"earlier-geometry",owner:"fixture-other",holding:"fixture-other"})).reply.registration
    assert.ok(extra)
    assert.equal(extra.geometry_revision,manifest.geometry_revision)
    assert.deepEqual(extra.held_here,families.G28.held_here)
    await page.locator("#shell-regard-3").focus()
    await page.keyboard.press("Enter")
    const cardMoved=JSON.parse(await shell.getAttribute("data-witness")).address
    const afterCard=await read("G28")
    assert.equal(cardMoved,"3")
    await page.keyboard.press("Escape")
    const viewRestored=JSON.parse(await shell.getAttribute("data-witness")).address==="0"
    return {...profile,geometry:manifest.geometry_revision,pairs,controls,transformResidual,timing,
      closureReferences:manifest.closures,readbackKeys:keys(afterCard.held_here),focusAndLocality:{
        localCardAfterEnter:cardMoved,serverElectedLocality:afterCard.held_here.elected_locality,
        escapeReturnedToZero:viewRestored,focusedControl:await page.evaluate(()=>document.activeElement.id)},
      extraQueryFieldsIgnored:true,unchangedAfterReads:true,letterOrder:letters.join("")}
  } finally { await context.close() }
}

try {
  for (const port of [4351,4390,4395,4396]) profiles.push(await audit(port))
  await writeFile(process.argv[2],JSON.stringify({browser:browser.version(),profiles},null,2)+"\n")
} finally { await browser.close() }
