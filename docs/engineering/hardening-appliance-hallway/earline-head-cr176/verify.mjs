import assert from "node:assert/strict"
import {once} from "node:events"
import {createServer} from "node:http"
import {createRequire} from "node:module"
import {readFileSync} from "node:fs"

const require = createRequire(import.meta.url)
const {chromium} = require(process.env.EARLINE_PLAYWRIGHT_PATH || "playwright")
const document = new URL("./first-approach.html", import.meta.url)
const markup = readFileSync(document,"utf8")
const server = createServer((request,response)=>{
  if (request.url !== "/first-approach.html") {
    response.writeHead(404).end()
    return
  }
  response.writeHead(200,{"Content-Type":"text/html; charset=utf-8"}).end(markup)
})
server.listen(0,"127.0.0.1")
await once(server,"listening")
const address = `http://127.0.0.1:${server.address().port}/first-approach.html`
let browser
try {
  browser = await chromium.launch({headless:true, executablePath:process.env.EARLINE_CHROMIUM})
  for (const [label, viewport, hasTouch] of [
    ["desktop", {width:1280,height:940}, false],
    ["touch", {width:390,height:844}, true],
  ]) {
    const page = await browser.newPage({viewport,hasTouch})
    const errors = [], requests = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("request", request => requests.push(request.url()))
    await page.goto(address)
    const read = id => page.locator("#"+id).textContent()
    const value = id => page.locator("#"+id).inputValue()
    const button = id => page.locator("#"+id)
    const act = locator => hasTouch ? locator.tap() : locator.click()

    const entry = {
      geometry:await page.locator("#gallery").innerHTML(),
      fixed:await read("fixed"),
      ledger:await read("ledger"),
      held:await read("held"),
      hailing:await read("hailing"),
      gauge:await read("gauge"),
    }
    assert.equal(await page.locator("#doors button").count(),8)
    assert.equal(await button("projection").isEnabled(),false)
    assert.equal(await value("slice"),"3")
    assert.doesNotMatch(await read("hailing"),/FIVE/)
    await act(page.getByRole("button",{name:"ROOMING/02",exact:true}))
    const held = await read("held")
    assert.match(held,/ROOMING\/02/)
    assert.match(await read("obstruction"),/Monitor first at t=0.797912844/)
    assert.match(await read("target"),/Section intersection t=1.000000000/)
    assert.doesNotMatch(await page.locator("#side").innerHTML(),/PRETEND/)
    await act(button("projection"))
    assert.match(await read("target"),/projected target PRETEND/)
    assert.match(await read("obstruction"),/Monitor first at t=0.797912844/)
    assert.match(await page.locator("#side").innerHTML(),/PRETEND/)
    for (const [index,t] of [["0","1.012722646"],["1","0.924669404"],["2","0.853687789"],["3","0.797912844"]]) {
      await button("slice").selectOption(index)
      assert.ok((await read("obstruction")).includes(t))
      assert.match(await read("target"),/Section intersection t=1.000000000/)
    }
    await act(button("projection"))
    assert.equal(await read("held"),held)
    assert.doesNotMatch(await read("target"),/projected target/)
    await act(button("restore"))
    assert.equal(await read("held"),entry.held)
    await button("bar").focus()
    await page.keyboard.press("ArrowRight")
    assert.equal(await read("held"),held)

    assert.match(await read("gauge"),/signed radial -0.500000/)
    await act(button("reverse"))
    assert.match(await read("gauge"),/FOUR → SIX.*signed radial 0.500000/)
    const beforePivot = await page.locator("#marks-side").innerHTML()
    const signed = await read("gauge")
    await act(button("pivot"))
    assert.notEqual(await page.locator("#marks-side").innerHTML(),beforePivot)
    assert.equal(await read("gauge"),signed)
    await button("mark").selectOption("EIGHT")
    assert.match(await read("gauge"),/EIGHT → SIX.*signed radial -0.500000/)
    await act(button("reference"))
    assert.equal(await read("gauge"),entry.gauge)

    for (const offer of ["unavailable","foreign","stale","withdrawn"]) {
      await button("offer").selectOption(offer)
      assert.match(await read("hailing"),/Unavailable/)
      assert.equal(await button("bug").isEnabled(),false)
    }
    await button("offer").selectOption("current")
    assert.match(await read("hailing"),/Retained FIVE.*17 prepared/)
    await act(button("bug"))
    assert.match(await read("hailing"),/ROOMING\/02\/BAR\/BUG/)
    await button("offer").selectOption("withdrawn")
    assert.doesNotMatch(await read("hailing"),/Elected/)
    assert.equal(await button("bug").isEnabled(),false)
    await act(button("restore"))
    assert.equal(await read("held"),entry.held)
    assert.equal(await read("hailing"),entry.hailing)
    assert.equal(await read("gauge"),entry.gauge)
    assert.equal(await page.locator("#gallery").innerHTML(),entry.geometry)
    assert.equal(await read("fixed"),entry.fixed)
    assert.equal(await read("ledger"),entry.ledger)
    assert.equal(await page.evaluate(()=>document.documentElement.scrollWidth <= innerWidth),true)
    assert.deepEqual(requests,[address])
    assert.deepEqual(errors,[])
    assert.equal(markup.includes("<audio"),false)
    if (process.env.EARLINE_SCREENSHOT && !hasTouch) {
      await act(page.getByRole("button",{name:"ROOMING/02",exact:true}))
      await act(button("projection"))
      await page.screenshot({path:process.env.EARLINE_SCREENSHOT,fullPage:true})
    }
    await page.close()
    console.log(label+": same finger/Bar Particular, four paired sight rows, Gauge reversal, no overlay residue, silent Bell")
  }
} finally {
  await browser?.close()
  server.close()
}
