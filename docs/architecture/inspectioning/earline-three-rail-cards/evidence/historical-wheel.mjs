import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium}=await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const origin="http://127.0.0.1:4424"
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,args:["--no-sandbox"]})
try {
  const page=await browser.newPage({viewport:{width:1100,height:920}})
  const denied=[], errors=[]
  await page.route("**/*", route=>{
    const request=route.request()
    if(request.method()==="GET"&&new URL(request.url()).origin===origin)return route.continue()
    denied.push(request.method())
    return route.abort()
  })
  page.on("pageerror", error=>errors.push(error.name))
  const by=id=>page.locator("#"+id)
  const text=id=>by(id).textContent()
  await page.goto(origin+"/?at-rest&engineering")
  await page.waitForSelector("#controls:not([hidden])")
  await by("aboard").click()
  const custody=async()=>Promise.all([text("grounding"),text("toward")])
  const held=await custody()
  const share=async()=>({
    level:await text("level-status"),origin:await text("geometry"),
    room:await by("rooming").inputValue(),reference:await by("reference").inputValue(),scene:await by("scene").inputValue()
  })
  const start=await share()
  await by("next").click()
  const around=await share()
  assert.notEqual(around.room,start.room)
  assert.equal(around.level,start.level)
  await by("prev").click()
  const aroundReturn=await share()
  assert.equal(aroundReturn.room,start.room)
  assert.equal(aroundReturn.level,start.level)
  assert.equal(aroundReturn.reference,start.reference)
  const changedScene=aroundReturn.scene!==start.scene
  await by("scene").selectOption(start.scene)
  assert.deepEqual(await share(),start)
  await by("up").click()
  const up=await share()
  assert.match(up.level,/LEVEL \+1/)
  await by("down").click()
  const levelReturn=await share()
  assert.equal(levelReturn.level,start.level)
  assert.equal(levelReturn.room,start.room)
  assert.equal(levelReturn.reference,start.reference)
  await by("scene").selectOption(start.scene)
  assert.deepEqual(await share(),start)
  assert.deepEqual(await custody(),held)
  assert.deepEqual(denied,[])
  assert.deepEqual(errors,[])
  delete start.origin
  delete around.origin
  delete up.origin
  await writeFile(process.argv[2],JSON.stringify({source:"cde6ad66d68d83f1a80fc335f69bc164797cd4aa",
    scope:"detached Steering Storybooking without a custody directory",start,around,up,
    stationAndLevelReturn:true,changedScene,sceneRestoredByExplicitElection:true,unchangedFolderReadback:true,denied,errors},null,2)+"\n")
} finally {await browser.close()}
