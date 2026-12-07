import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const machine = new URL(process.env.TENTH_MACHINE_URL || process.env.TENTH_URL || "http://127.0.0.1:4310/machine")
assert.equal(machine.hostname,"127.0.0.1","use the private loopback appliance")
const inherited = await readFile(new URL("../../docs/architecture/constitutional-operationings/developmental-inscriptionings.md", import.meta.url),"utf8")
const browser = await chromium.launch({
  executablePath:process.env.STEERING_CHROMIUM || process.env.BROWSER_BIN
})

function visit(page,path) {
  return page.goto(new URL(path,machine).href)
}

function press(page,selector,touch) {
  const target = page.locator(selector)
  return touch ? target.tap() : target.click()
}

function decision(page,standing,inspection) {
  return page.locator(
    '#inspection-decision[data-standing="'+standing+'"][data-inspection="'+inspection+'"]'
  ).waitFor()
}

async function connected(page) {
  await page.waitForFunction(()=>window.liveSocket?.isConnected())
}

async function gallery(page,touch) {
  await visit(page,machine.pathname+"#machine-gallery")
  await connected(page)
  const entry = page.locator("#machine-gallery")
  await entry.waitFor()
  const links = await entry.locator("#machine-gallery-workshops a").evaluateAll(nodes=>
    nodes.map(link=>({path:link.pathname,origin:link.origin,target:link.target}))
  )
  assert.equal(links.length,8)
  assert.ok(links.every(link=>link.origin===machine.origin && link.target==="_blank"))
  for (const workshop of links.slice(0,3)) {
    assert.equal((await page.request.get(new URL(workshop.path,machine).href)).status(),200)
  }
  const historical = await entry.locator("#machine-gallery-history a").evaluateAll(nodes=>
    nodes.map(link=>link.pathname)
  )
  assert.ok(historical.every(path=>/\/blob\/[a-f0-9]{40}\//.test(path)))
  for (const id of ["pedal","rest","contraption","zip","unicycle","airplane","cob","footings"]) {
    await entry.locator("#machine-toy-"+id).waitFor()
  }
  assert.match(await entry.locator("#machine-toy-footings").textContent(),
    /little receiving platform is a Little ROUNDING Footing/)
  assert.match(await entry.locator("#machine-gallery-yellow").textContent(),
    /station 24, margin −0.15 extent/)
  await press(page,"#machine-gallery-inscriptionings details summary",touch)
  const exact = (await page.locator("#machine-reciprocal-inscription").textContent()).trim()
  assert.ok(inherited.includes(exact))
  assert.ok(exact.includes("Standing FROM the NINTH THROUGH the ZEROETH,"))
  assert.ok(exact.includes("and standing FROM the ZEROETH TOWARD the NINTH,"))
  await press(page,'#machine-gallery a[href="/machine/inaugural-inspectioning"]',touch)
  await page.waitForURL("**/machine/inaugural-inspectioning")
  await connected(page)
}

async function verify(viewport,touch) {
  const context = await browser.newContext({viewport,isMobile:touch,hasTouch:touch})
  try {
    const page = await context.newPage()
    const issues = []
    page.on("pageerror",error=>issues.push(error.message))
    await gallery(page,touch)
    const witness = page.locator("#inspection-witness")
    await witness.waitFor()
    assert.equal(await witness.getAttribute("data-revision"),"0")

    await press(page,"#inspection-request-commission",touch)
    await decision(page,"objection","incomplete")
    const original = page.locator("#inspection-decision")
    assert.match(await original.textContent(),/IA-01/)
    assert.match(await original.textContent(),/57 directed Relationings/)
    assert.match(await original.textContent(),/lawful continuation/i)
    assert.match(await page.locator("#inspection-evidence-standing").textContent(),/unexecuted/)

    const stale = await context.newPage()
    await visit(stale,"/machine/inaugural-inspectioning")
    await connected(stale)
    await decision(stale,"objection","incomplete")
    await press(page,"#inspection-fixture-override",touch)
    await decision(page,"available","incomplete")
    const inscription = page.locator("#inspection-inscription-1")
    await inscription.waitFor()
    await press(page,"#inspection-inscription-1 summary",touch)
    assert.match(await inscription.textContent(),/original objection/i)
    assert.match(await inscription.textContent(),/Inspectioning at override · incomplete/)

    await press(stale,"#inspection-execute",touch)
    await stale.locator("#inspection-notice").waitFor()
    assert.match(await stale.locator("#inspection-notice").textContent(),/revision changed/)
    assert.match(await stale.locator("#inspection-evidence-standing").textContent(),/unexecuted/)
    await stale.close()

    await page.reload()
    await connected(page)
    await decision(page,"available","incomplete")
    await inscription.waitFor()
    await press(page,"#inspection-request-labor",touch)
    await decision(page,"objection","incomplete")
    assert.match(await original.textContent(),/corresponding PRETEND laboring/)
    await press(page,"#inspection-execute",touch)
    await decision(page,"available","complete")
    await press(page,"#inspection-request-external",touch)
    await decision(page,"objection","outside this witness")
    assert.match(await original.textContent(),/external Observationing HELD/)
    assert.equal(await page.locator("#inspection-fixture-override").count(),0)
    assert.equal(await page.locator("#inspection-inscriptions article").count(),1)
    const foreignHost = await page.request.get(new URL("/machine/inaugural-inspectioning",machine).href,{
      headers:{host:"localhost:"+machine.port}
    })
    assert.equal(foreignHost.status(),404,"the constitutional fixture grants no appliance ingress")

    await press(page,'#inaugural-inspectioning a[href="/machine#machine-gallery"]',touch)
    await page.waitForURL("**/machine#machine-gallery")
    await page.locator("#machine-gallery").waitFor()
    assert.deepEqual(issues,[])
    console.log("Tenth Gallery "+viewport.width+"×"+viewport.height+
      " · exact public Inscriptioning, same-origin entrances, IA-01 objection, scoped IA-02 inscription, stale refusal, real evidence, external boundary and Return passed.")
  } finally {
    await context.close()
  }
}

try {
  await verify({width:1180,height:920},false)
  await verify({width:390,height:844},true)
  await verify({width:844,height:390},true)
} finally {
  await browser.close()
}
