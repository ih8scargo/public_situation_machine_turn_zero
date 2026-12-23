import assert from "node:assert/strict"
import {checkPlan} from "./gobbs_cr173_pointer.mjs"

// Imported by the ordinary Pedal witness so the same signed LOCK survives
// every displayed chart, survey and Return before the existing sweep.
export async function checkLanterns({page,touch,click,read,open,width,mode}) {
  const plan=page.locator("#at-rest-gallery-plan")
  const before=await read()
  const inspect=plan.locator("details")
  assert.match(await plan.locator("[data-material-cross]").textContent(),/LOCK .*pocketing\/02 .*zero issued/)
  const initial=await plan.locator("[data-bug-rays]").textContent()
  if (mode!=="keyboard") await checkPlan({page,touch,click,read,open,width})
  await open(inspect)
  const select=async (name,value)=>{
    const control=plan.locator("[data-"+name+"]")
    if(mode==="keyboard") await control.press(["B","W"].includes(value)?"End":"Home")
    else await control.selectOption(value)
    assert.equal(await control.inputValue(),value)
  }
  const readings=[]
  for(let i=1;i<=8;i++) {
    const button=plan.locator('[data-plan-door="'+i+'"]')
    if(mode==="keyboard") await button.press("Enter")
    else await click(button)
    const id="ROOMING/0"+i+"/BAR/BUG"
    assert.equal(await button.getAttribute("data-bug-id"),id)
    const rays=plan.locator("[data-bug-rays]")
    const a=await rays.textContent()
    assert.ok(a.startsWith("A · "+id))
    assert.match(a,/EYE FROM 3.000000, 1.630000, -3.000000/)
    assert.match(a,/LIGHT FROM 3.000000, 3.630000, -1.000000/)
    await select("chart","B")
    const b=await rays.textContent()
    assert.ok(b.startsWith("B · "+id))
    await select("ring","W")
    assert.notEqual(await rays.textContent(),b)
    await select("ring","T")
    await select("chart","A")
    assert.equal(await rays.textContent(),a)
    readings.push({id,a,b})
  }
  await plan.locator('[data-plan-door="1"]').press("Enter")
  assert.equal(await plan.locator("[data-bug-rays]").textContent(),initial)
  await inspect.locator("summary").press("Enter")
  assert.deepEqual(await read(),before)
  assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth))
  if(process.env.BARS_CAPTURE) await plan.screenshot({path:process.env.BARS_CAPTURE+mode+".png"})
  return readings
}
