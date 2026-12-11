import assert from "node:assert/strict"
import {spawn} from "node:child_process"
import {randomBytes} from "node:crypto"
import {once} from "node:events"
import {mkdtemp,rm,writeFile} from "node:fs/promises"
import {tmpdir} from "node:os"
import {join} from "node:path"
import {createInterface} from "node:readline"
import {fileURLToPath} from "node:url"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const dir = await mkdtemp(join(tmpdir(),"psm-eighth-owned-standing-"))
const script = fileURLToPath(new URL("./serve.py",import.meta.url))
const owner = {stand:"000000000010",human:"fixture-eighth-owner",tupleShip:"fixture-eighth-ship",key:randomBytes(32).toString("base64url")}
await writeFile(join(dir,"registrations.json"),JSON.stringify([owner]),{mode:0o600})

let server,browser
const traffic = []
async function start() {
  server = spawn("python3",[script,"--port","0","--custody-directory",dir],{stdio:["ignore","pipe","ignore"]})
  const line = createInterface({input:server.stdout})
  const [readback] = await Promise.race([
    once(line,"line"),
    once(server,"exit").then(([status])=>{throw Error("Eighth custody server exited "+status)}),
  ])
  return readback.split(" at ").at(-1)
}
async function stop() {
  if (!server || server.exitCode!==null || server.signalCode) return
  const exited = once(server,"exit")
  server.kill("SIGKILL")
  assert.deepEqual(await exited,[null,"SIGKILL"])
}
async function visit(url,touch) {
  browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM})
  const context = await browser.newContext({
    viewport:touch ? {width:390,height:844} : {width:1180,height:920},isMobile:touch,hasTouch:touch,reducedMotion:"reduce",
  })
  const page = await context.newPage()
  page.on("request",request=>{
    if (new URL(request.url()).pathname==="/sixth-custody") traffic.push(request.method())
  })
  await page.goto(url)
  await page.locator("#embodied-next").waitFor()
  const press = selector=>touch ? page.locator(selector).tap() : page.locator(selector).click()
  await press("#sixth-tuple-ship summary")
  await page.locator("#sixth-parkinging-stand").fill(owner.stand)
  await page.locator("#sixth-buckle-key").fill(owner.key)
  await press("#sixth-rebuckle")
  return {page,press}
}
const reading = page=>page.locator("#eighth-data").textContent().then(JSON.parse)
try {
  const first = await visit(await start(),false)
  await first.page.waitForFunction(()=>document.querySelector("#sixth-custody-status").textContent.includes("Ready for your first"))
  const next = first.page.locator("#embodied-next")
  for (const key of ["Enter","ArrowDown","Enter"]) await next.press(key)
  for (let i=0;i<6;i++) await next.click()
  assert.equal(await first.page.locator("#geometry").getAttribute("data-embodied-phase"),"table")
  await first.press("#eighth-netting > summary")
  await first.press("#eighth-select")
  await first.page.locator("#eighth-region").selectOption("0.5,0")
  await first.page.locator("#eighth-name").fill("Chair by the Door")
  await first.page.locator("#eighth-here").fill("The quiet corner")
  await first.page.locator("#eighth-words").fill("CHANCE")
  await first.press("#eighth-confirm")
  assert.ok((await reading(first.page)).confirmed)
  assert.deepEqual(traffic,["GET"],"Confirmationing cannot write a Standing")
  await first.press("#eighth-step")
  await first.page.waitForFunction(()=>{
    const data = document.querySelector("#eighth-data").textContent
    return data && JSON.parse(data).settled && document.querySelector("#sixth-custody-status").textContent.includes("Standing retained")
  })
  const before = await reading(first.page)
  assert.equal(before.settled.text,"CHANCE")
  assert.equal(before.settled.fieldside.name,"Chair by the Door")
  assert.equal(before.settled.fieldside.hereHere,"The quiet corner")
  assert.equal(before.settled.secured.receipt,null)
  assert.deepEqual(traffic,["GET","PUT"])
  await browser.close()
  browser = null
  await stop()

  const returned = await visit(await start(),true)
  await returned.page.waitForFunction(()=>document.querySelector("#sixth-custody-status").textContent.includes("RE-BUCKLED"))
  await returned.press("#eighth-netting > summary")
  await returned.page.locator("#eighth-history").selectOption(before.settled.id)
  const after = await reading(returned.page)
  for (const field of ["room","pocket","origin","thing","turns","footings","settled","reading"])
    assert.deepEqual(after[field],before[field],field+" exact through return")
  assert.deepEqual(traffic,["GET","PUT","GET"],"Return and historical Regarding spend zero new writes")
  console.log("Eighth Fieldside custody · exact qualified source, name, HERE HERE, material, ROOMING and reciprocal reading recovered after browser and process restart")
} finally {
  if (browser) await browser.close()
  await stop()
  await rm(dir,{recursive:true,force:true})
}
