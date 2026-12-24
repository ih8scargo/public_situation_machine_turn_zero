import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readFile, writeFile} from "node:fs/promises"
import {join} from "node:path"
import {pathToFileURL} from "node:url"

const seal = "1e77618566cd0d347e0c88a20f3e7201095cb6e4"
const source = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr201/browser.mjs"
let code = execFileSync("git", ["show", seal + ":" + source], {encoding:"utf8"})
const patch = (anchor, insertion, after = false) => {
  assert.equal(code.split(anchor).length, 2, anchor)
  code = code.replace(anchor, () => after ? anchor + "\n" + insertion : insertion + "\n" + anchor)
}

patch('    if (elected) {\n      assert.equal(await evaluate(app+".docenting.furnishing.embodied.canSweep()"),true)',
  '    if (elected && !lockRefusal) assert.fail("Stop before any qualified material sweep.")')

const stageRead = function(chart) {
  const output = document.querySelector("[data-en-ex-result]").textContent
  let stage
  try { stage = JSON.parse(output) } catch { return null }
  if (stage?.office !== "RE-SEATING FOR STAGING" || (chart && stage.chart !== chart)) return null
  return {chart:stage.chart, center:stage.center, registration:stage.registration, turn:stage.turn,
    acquisition:stage.acquisition, six:stage.six.cut, route:stage.path.receipt,
    distinctHere:stage.supplying_here.grounding !== stage.receiving_here.grounding}
}
const selectChart = function(chart) {
  const select = document.querySelector("[data-en-harbor-chart]")
  select.value = chart
  select.dispatchEvent(new Event("change",{bubbles:true}))
}
const selectBodyChart = function(chart) {
  const select = document.querySelector("[data-cob-chart]")
  select.value = chart
  select.dispatchEvent(new Event("change",{bubbles:true}))
}
const chartRegistration = JSON.parse(await readFile("priv/grounding/twentieth/lawful-relationings.json","utf8")).chart
const readStage = JSON.stringify(stageRead.toString())
const setChart = JSON.stringify(selectChart.toString())
patch('    results.push({side,width,height,touch, keyboard:!touch, chartReturn:true, localReturn:true, explicitReceipt:true, centerStatus, nativeTable:true, station24:true, missingHandoffRefused:true, fixedTarget:true, fourDirections:true, heldLongPress:touch, releaseReselect:true, acquiredUnchanged:true})',[
  '    const readStage = ' + readStage + ';',
  '    const selectChart = ' + setChart + ';',
  '    const read = chart => until("(" + readStage + ")(" + JSON.stringify(chart) + ")");',
  '    const first = await read(null);',
  '    const across = first.chart === "A" ? "B" : "A";',
  '    await evaluate("(" + selectChart + ")(" + JSON.stringify(across) + ")");',
  '    await regard(metadata);',
  '    await until("!"+query(centerControl)+".hidden");',
  '    await regard(centerControl);',
  '    const second = await read(across);',
  '    assert.equal(second.registration,first.registration);',
  '    assert.equal(second.route,first.route);',
  '    assert.ok(first.center.native.every((v,i)=>Math.abs(v-second.center.native[i])<1e-12));',
  '    assert.ok([first,second].every(s=>s.turn===1 && s.acquisition===null && s.distinctHere && s.six?.hit?.inside));',
  '    await open(embodied);',
  '    await regard(cob("receive"));',
  '    await until(query(cobReading)+".textContent.includes("+JSON.stringify("Contour 16.000000000")+")");',
  '    await regard(cob("lift-table"));',
  '    await until(query(cobReading)+".textContent.includes("+JSON.stringify("Zero-depth lift")+")");',
  '    const afterCenterVisual = await evaluate(query(cobReading)+".textContent");',
  '    assert.match(afterCenterVisual,/mounted Table Fashioning target remains unregistered/);',
  '    assert.equal(afterCenterVisual.includes(first.registration),false);',
  '    const localPoint = await evaluate(app + ".docenting.furnishing.embodied.tableVisualFrom");',
  '    assert.match(afterCenterVisual,/^Chart A/);',
  '    await evaluate(' + JSON.stringify('(' + selectBodyChart.toString() + ')("B")') + ');',
  '    await until(query(cobReading)+".textContent.startsWith("+JSON.stringify("Chart B")+")");',
  '    await regard(cob("receive"));',
  '    await until(query(cobReading)+".textContent.includes("+JSON.stringify("Contour 16.000000000")+")");',
  '    await regard(cob("lift-table"));',
  '    await until(query(cobReading)+".textContent.includes("+JSON.stringify("Zero-depth lift")+")");',
  '    const acrossPoint = await evaluate(app + ".docenting.furnishing.embodied.tableVisualFrom");',
  '    const frame = ' + JSON.stringify(chartRegistration) + ';',
  '    const expected = frame.table.map((n,i)=>n+frame.basis.reduce((v,axis,j)=>v+axis[i]*(localPoint[j]-frame.native[j]),0));',
  '    assert.ok(expected.every((v,i)=>Math.abs(v-acrossPoint[i])<1e-12));',
  '    assert.deepEqual(await read(across),second);',
  '    await regard(cob("receive"));',
  '    await until("!"+query(cobReading)+".textContent.includes("+JSON.stringify("Signed Table ·")+")");',
  '    assert.deepEqual(await context(),before);',
  '    writeFileSync(join(scratch,"head-a-center-"+side+".json"),JSON.stringify({first,second,afterCenterVisual,localPoint,acrossPoint,localCleared:true,acquiredUnchanged:true},null,2));'
].join("\n"))
const destination = join(process.env.GOBBS_CONJOINT_SCRATCH,"head-a-connected.mjs")
await writeFile(destination,code)
await import(pathToFileURL(destination))
