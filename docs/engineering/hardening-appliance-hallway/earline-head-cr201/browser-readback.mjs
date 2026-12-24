import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {writeFile} from "node:fs/promises"
import {join} from "node:path"
import {pathToFileURL} from "node:url"

const sealed = "63c361f090cc58fc7f9c5f462c83080088b0cdef"
const source = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr200/browser.mjs"
let program = execFileSync("git",["show",sealed + ":" + source],{encoding:"utf8"})
const patch = (from,to) => {
  assert.equal(program.split(from).length,2,from)
  program = program.replace(from,() => to)
}

// If eligibility changes, this witness stops before the consequential control.
patch('    if (elected) {\n      assert.equal(await evaluate(query(cob("sweep"))+".disabled"),false)',
      '    if (elected) {\n      assert.fail("Ordinary material qualification unexpectedly opened. No sweep requested.")')
patch('    const embodied = "[data-en-embodied]"',[
  '    let purchasingOutput = null;',
  '    if (!elected) {',
  '      const purchasingReading = "[data-en-purchasing-reading]";',
  '      await until(query(purchasingReading)+".textContent.includes(\\"COB OUT 0.01\\")");',
  '      const ninth = await evaluate(query(purchasingReading)+".textContent");',
  '      const relation = "[data-en-purchasing-relation]";',
  '      await evaluate("(() => { const select = " + query(relation) + "; const option = [...select.options].find(x => x.text.startsWith(\\"Dandelion\\")); if (!option) throw new Error(\\"Dandelion source unavailable\\"); select.value = option.value; select.dispatchEvent(new Event(\\"change\\",{bubbles:true})); })()");',
  '      await until(query(purchasingReading)+".textContent.includes(\\"Dandelion\\")");',
  '      purchasingOutput = {ninth,dandelion:await evaluate(query(purchasingReading)+".textContent")};',
  '    }',
  '    const embodied = "[data-en-embodied]"'
].join("\n"))
patch('    await regard(cob("receive"))',[
  '    if (touch) await regard(cob("receive"));',
  '    else {',
  '      const [x,y] = await evaluate("(() => { const node = " + query(cob("receive")) + "; node.scrollIntoView({block:\\"center\\"}); const r = node.getBoundingClientRect(); return [r.left+r.width/2,r.top+r.height/2]; })()");',
  '      await send("Input.dispatchMouseEvent",{type:"mousePressed",button:"left",clickCount:1,x,y});',
  '      await send("Input.dispatchMouseEvent",{type:"mouseReleased",button:"left",clickCount:1,x,y});',
  '    }'
].join("\n"))
const predicate = function(chart) {
  const result = document.querySelector("[data-en-ex-result]").textContent
  const status = document.querySelector("[data-en-ex-status]").textContent
  let item
  try { item = JSON.parse(result) } catch {}
  if (item?.office === "RE-SEATING FOR STAGING" && item.chart === chart) {
    return {chart:item.chart,center:item.center,turn:item.turn,acquisition:item.acquisition,
      six:item.six, distinctHere:item.supplying_here.grounding !== item.receiving_here.grounding}
  }
  if (status && !status.includes("this one Hailing received") && /held|refus|unauthoriz|eligible|available|staged/i.test(status)) {
    return {refusal:status}
  }
  return null
}
patch('    assert.match(received,/issuing Screen center.*receiving Screen center.*own sacral/)',[
  '    assert.match(received,/issuing Screen center.*receiving Screen center.*own sacral/);',
  '    const stageButton = \'[data-docent="furnishing-ex-stage-center"]\';',
  '    await regard(metadata);',
  '    await until(query("[data-en-ex-status]")+".textContent !== " + JSON.stringify("Checking this signed Harbor."));',
  '    const stages = [];',
  '    for (const chart of ["A","B"]) {',
  '      await evaluate("(() => {const select = " + query("[data-en-harbor-chart]") + "; select.value = " + JSON.stringify(chart) + "; select.dispatchEvent(new Event(\\"change\\",{bubbles:true}));})()");',
  '      if (await evaluate(query(stageButton)+".hidden")) { stages.push({chart,activated:false}); continue; }',
  '      await regard(stageButton);',
  '      const completion = await until("(" + ' + JSON.stringify(predicate.toString()) + ' + ")(" + JSON.stringify(chart) + ")");',
  '      stages.push({chart,...completion});',
  '    }',
  '    if (stages.length===2 && stages.every(item=>item.center)) {',
  '      assert.ok(stages[0].center.native.every((v,i)=>Math.abs(v-stages[1].center.native[i])<1e-12));',
  '      assert.ok(stages.every(item=>item.turn===1 && item.acquisition===null && item.distinctHere));',
  '    }',
  '    writeFileSync(join(scratch,"head-a-connected-"+side+".json"),JSON.stringify({stages,purchasingOutput,sleeve:stableSleeve,materialExact:JSON.stringify(await context())===JSON.stringify(before)},null,2));'
].join("\n"))
const amended = join(process.env.GOBBS_EMBODIED_SCRATCH,"head-a-replay.mjs")
await writeFile(amended,program)
await import(pathToFileURL(amended))
