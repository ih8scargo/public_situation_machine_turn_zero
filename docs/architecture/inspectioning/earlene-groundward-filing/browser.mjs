import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {writeFile} from "node:fs/promises"
import {join} from "node:path"
import {fileURLToPath} from "node:url"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const live = "http://127.0.0.1:4402"
const isolated = "http://127.0.0.1:4470"
const build = "7da5cc0fc079b9426536b7c28b0c4153db8a8e10"
const fixture = process.env.EARLENE_EXACT_FIXTURE
const browser = await chromium.launch({
  executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]
})

function seed() {
  assert.ok(fixture.startsWith("/tmp/psm-earlene-filing."))
  assert.ok(fixture.endsWith("/exact"))
  const env = {
    ...process.env,PGPORT:"55436",PSM_DEV_DATABASE:"psm_thirtieth_earlene_filing",
    PSM_COMPOSITION_FIXTURE_DB:"psm_thirtieth_earlene_filing",
    PSM_GROUNDWARD_CABINET_ROOT:join(fixture,"../cabinet"),MIX_ENV:"dev",ERL_FLAGS:"+S 4:4"
  }
  const owner = execFileSync("psql", ["-h","127.0.0.1","-p","55436","-U","postgres","-d",
    env.PSM_DEV_DATABASE,"-Atc","select id from grounding_stands order by updated_at desc limit 1"],
  {encoding:"utf8"}).trim()
  assert.match(owner,/^[a-f0-9-]{36}$/)
  const witness = fileURLToPath(new URL("./witness.exs",import.meta.url))
  execFileSync("mix",["run",witness,join(fixture,"../browser-seed.json"),owner],
    {cwd:fixture,env,stdio:["ignore","ignore","pipe"]})
}

async function check(origin,[width,height,touch],signed) {
  const context = await browser.newContext({viewport:{width,height},hasTouch:touch,reducedMotion:"reduce"})
  const allowed = new Set(["at-rest-context","at-rest-conjoint"])
  if (signed) allowed.add("at-rest-native-iii")
  const events = new Set(), blocked = []
  await context.route("**/*",route=>{
    const request = route.request()
    if (new URL(request.url()).origin===origin && ["GET","HEAD"].includes(request.method())) return route.continue()
    blocked.push(request.method())
    return route.abort()
  })
  await context.routeWebSocket("**/live/websocket*",socket=>{
    const server = socket.connectToServer()
    socket.onMessage(payload=>{
      const frame=JSON.parse(String(payload))
      if (frame[3]==="event") {
        const {event} = frame[4]
        if (!allowed.has(event)) {blocked.push(event);return}
        events.add(event)
      }
      server.send(payload)
    })
    server.onMessage(payload=>socket.send(payload))
  })

  try {
    const page=await context.newPage()
    page.setDefaultTimeout(12000)
    const q=id=>page.locator("#at-rest-"+id)
    const press=locator=>touch?locator.tap():locator.press("Enter")
    const ready=()=>page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    assert.equal((await page.goto(origin+"/machine/at-rest")).status(),200)
    await ready()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
    if (signed) {
      const intro=q("native-iii")
      await press(intro.locator(":scope > summary"))
      await press(intro.locator('[data-native-iii="touch"]'))
      await page.locator('#at-rest-native-iii[data-phase="seated"]').waitFor()
      seed()
      await page.reload()
      await ready()
    }
    await q("hook").evaluate(el=>{
      const app=window.liveSocket.owner(el).getHook(el).appliance
      app.sendPreference("at-rest-context",{
        restore:"ninth-perch", source: app.things.get("ninth-perch").source
      },reply=>app.acceptReply(reply))
    })
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
    const panel=q("conjoint")
    const command=action=>panel.locator('[data-conjoint-action="'+action+'"]')
    const snapshot=()=>q("hook").evaluate(el=>{
      const app=window.liveSocket.owner(el).getHook(el).appliance
      return new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(()=>resolve({
        pose:JSON.parse(app.aperture.dataset.view),
        standing:app.context.standing,receiver:app.context.receiver_revision,receipts:app.context.native_iii
      }))))
    })
    const entry=await snapshot()
    const read=async chart=>{
      await panel.and(page.locator('[data-chart="'+chart+'"]')).waitFor()
      return JSON.parse(await panel.locator("[data-conjoint-measures]").textContent())
    }
    await press(panel.locator(":scope > summary"))
    const a=await read("A")
    const scope={}
    assert.equal(a.computing.real_real.point,null)
    assert.equal(a.phase.pending.opened,false)
    assert.equal(a.optical.opened.moving_pan_polygon,null)
    assert.deepEqual(a.workshop.passage.incidence.map(part=>part.inside_opening.length),[4,0,4])
    if (signed) {
      assert.equal(a.material.identity.turn,2)
      assert.equal(a.groundward.file.descriptor.id,"garden-notes")
      assert.equal(a.groundward.acquired_file.descriptor.id,"garden-log")
      assert.equal(a.groundward.cabinet.file_status,"verified")
      assert.equal(a.material.ordinary_resource.id,"garden-log")
      Object.assign(scope,{
        turn:2,draftFile:a.groundward.file.descriptor.id,
        acquiredFile:a.groundward.acquired_file.descriptor.id,cabinet:"verified"
      })
    } else {
      assert.equal(a.material.identity,undefined)
    }
    await press(command("B"))
    const b=await read("B")
    assert.notDeepEqual((await snapshot()).pose,entry.pose)
    assert.deepEqual(b.material.identity,a.material.identity)
    assert.equal(b.material.material_receipt,a.material.material_receipt)
    assert.deepEqual(b.groundward,a.groundward)
    await press(command("A"))
    assert.deepEqual(await read("A"),a)
    await press(command("return"))
    await panel.and(page.locator(":not([open])")).waitFor()
    assert.deepEqual(await snapshot(),entry)
    assert.equal(await q("aperture").locator("canvas").count(),1)
    assert.deepEqual(blocked,[])
    return {viewport:[width,height],signed,scope,exactReturn:true,events:[...events]}
  } finally {await context.close()}
}

try {
  const result={executable:build,readOnly:[],isolated:null}
  for (const layout of [[1280,920,false],[390,844,true],[844,390,true]]) {
    result.readOnly.push(await check(live,layout,false))
  }
  if(fixture) result.isolated=await check(isolated,[1280,920,false],true)
  await writeFile(process.argv[2],JSON.stringify(result,null,2)+"\n")
} finally {await browser.close()}
