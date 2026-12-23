import assert from "node:assert/strict"
import {once} from "node:events"
import {createServer} from "node:http"
import {createRequire} from "node:module"
import {readFileSync} from "node:fs"

const require=createRequire(import.meta.url)
const {chromium}=require(process.env.EARLINE_PLAYWRIGHT_PATH || "playwright")
const markup=readFileSync(new URL("./seated-encounter.html",import.meta.url),"utf8")
const server=createServer((request,response)=>{
  if(request.url!=="/seated-encounter.html"){
    response.writeHead(404).end()
    return
  }
  response.writeHead(200,{"Content-Type":"text/html; charset=utf-8"}).end(markup)
})
server.listen(0,"127.0.0.1")
await once(server,"listening")
const route=`http://127.0.0.1:${server.address().port}/seated-encounter.html`
let browser
try{
  browser=await chromium.launch({headless:true,executablePath:process.env.EARLINE_CHROMIUM})
  for(const [name,viewport,hasTouch] of [
    ["desktop",{width:1280,height:940},false],
    ["touch",{width:390,height:844},true],
  ]){
    const page=await browser.newPage({viewport,hasTouch})
    const errors=[],requests=[]
    page.on("pageerror",error=>errors.push(error.message))
    page.on("request",request=>requests.push(request.url()))
    await page.goto(route)
    assert.deepEqual(errors,[])
    const el=id=>page.locator("#"+id)
    const read=id=>el(id).textContent()
    const act=locator=>hasTouch?locator.tap():locator.click()
    const record=async()=>Object.fromEntries(await Promise.all(
      ["particular","depth-read","gauge","cup-read","lines","ledger","station-read","bearing"]
        .map(async id=>[id,await read(id)])
    ))
    const entry=await record()
    const gallery=await el("gallery").innerHTML()
    assert.match(entry.particular,/SIX\/FIRST held/)
    assert.match(entry.ledger,/TURN 0 · sequence 7 · revision 1 · 10 Marks/)
    assert.equal(await page.locator("#doors button").count(),8)

    await act(page.getByRole("button",{name:"ROOMING/07",exact:true}))
    const pointed=await read("particular")
    assert.match(pointed,/FOUR\/07 held · ROOMING\/07 · flat/)
    assert.match(await read("optical"),/t=0\.797912844.*section t=1/)
    await act(el("return"))
    await el("bar").focus()
    for(let i=0;i<6;i++) await page.keyboard.press("ArrowRight")
    assert.equal(await read("particular"),pointed)
    await act(el("throw"))
    assert.match(await read("particular"),/FOUR\/07 held · ROOMING\/07 · UP OVER/)
    assert.match(await read("particular"),/inverse \(U,V,H\) \(2\.250000, 2\.750000, 0\.250000\)/)
    assert.match(await read("optical"),/Monitor first.*PRETEND target/)
    await el("depth").focus()
    await page.keyboard.press("Home")
    assert.match(await read("depth-read"),/Flat limit.*coincide/)
    await page.keyboard.press("End")
    assert.match(await read("depth-read"),/FOUR\/07\/base at H=0.*FOUR\/07\/raised at H=0\.50.*raised comes first.*depth undetermined/)
    const ordinaryGauge=await read("gauge")
    assert.match(ordinaryGauge,/ACROSS 1\.000000 · UP BY 0\.500000 · OUT BY -1\.500000/)
    await act(el("reverse"))
    assert.match(await read("gauge"),/ACROSS -1\.000000 · UP BY -0\.500000 · OUT BY 1\.500000/)
    await act(el("recover"))
    assert.match(await read("particular"),/SIX\/FIRST held.*UP OVER/)
    await act(el("coil"))
    assert.match(await read("offset"),/same plan, \+1 UP/)

    assert.match(await read("cup-read"),/Blank/)
    assert.equal(await read("lines"),"")
    await el("veiling").selectOption("1")
    assert.match(await read("lines"),/Author and scope.*Human/)
    assert.doesNotMatch(await read("lines"),/TERM/)
    await el("veiling").selectOption("2")
    assert.match(await read("lines"),/5b261e35.*TERM.*ZERO/)
    await el("term").selectOption("ONE")
    assert.match(await read("lines"),/TERM and receiving frameONE/)
    await el("veiling").selectOption("3")
    assert.match(await read("lines"),/Held Mark and prior FROMSIX\/FIRST/)
    await el("cup").selectOption("gobbs")
    assert.match(await read("cup-read"),/Gobbs.*Intervening II.*capped/)
    assert.match(await read("lines"),/6013332e.*THROUGH FIVE/)
    assert.doesNotMatch(await read("lines"),/Held Mark and prior FROM/)
    await act(el("withdraw"))
    assert.match(await read("cup-read"),/Gobbs originating offer withdrawn/)
    assert.equal(await read("lines"),"")
    await el("cup").selectOption("human")
    assert.match(await read("cup-read"),/Human HERE.*Open/)

    for(const id of ["24","25","26","27","26","25","24"]){
      await el("station").selectOption(id)
      assert.match(await read("station-read"),new RegExp("/"+id+" · A"))
      assert.match(await el("plan").innerHTML(),new RegExp("VII "+id))
      assert.match(await el("up").innerHTML(),new RegExp("VII "+id))
    }
    await el("chart").selectOption("B")
    assert.match(await read("station-read"),/\/24 · B \(4\.700000, 2\.020000, -3\.200000\)/)
    assert.equal(await el("card").locator("option").count(),20)
    await el("card").selectOption("eighteenth:configuration/across/9")
    await el("register").selectOption("rail-line/9")
    assert.match(await read("motor-read"),/across\/9 · chart B.*Return eighteenth:configuration\/here\/9/)
    assert.match(await read("motor-reverse"),/A → eighteenth:configuration\/here\/9.*B → eighteenth:configuration\/across\/9/)

    await act(el("return"))
    assert.deepEqual(await record(),entry)
    assert.equal(await el("gallery").innerHTML(),gallery)
    assert.match(await read("refusal"),/No acquired directed Road.*Gauge arrival nil/)
    assert.equal(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),true)
    assert.deepEqual(errors,[])
    assert.deepEqual(requests,[route])
    if(process.env.EARLINE_SCREENSHOT&&!hasTouch){
      await act(page.getByRole("button",{name:"ROOMING/07",exact:true}))
      await act(el("throw"))
      await el("station").selectOption("24")
      await page.screenshot({path:process.env.EARLINE_SCREENSHOT})
    }
    await page.close()
    console.log(name+": finger/Bar, two depths, inverse, separate Cups, withdrawal, Mark reversal, 24–27 and Return")
  }
}finally{
  await browser?.close()
  server.close()
}
