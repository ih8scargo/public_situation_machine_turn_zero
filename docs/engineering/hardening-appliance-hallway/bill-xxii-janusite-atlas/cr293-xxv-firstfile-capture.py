"""Disposable local fixtures only. Reuse signed synthetic opening setup."""
import sys,json
from pathlib import Path
import subprocess
cut=subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip()
assert cut=="011661e9953c9809b88e5d212f0d09acb69ac87d"
source=Path(__file__).with_name('cr293-xxv-opening-capture.py').read_text().replace('a010b4bb70c6eff0a57090b5d9be7e40f13acf9a',cut)
exec(source[:source.rindex("    subprocess.run(['node'")].replace('with tempfile.TemporaryDirectory() as tmp:', 'tmp_holder=tempfile.TemporaryDirectory()\ntmp=tmp_holder.name\nif True:'))
env.update(PSM_EIGHT_PROFILES=tmp+'/profiles',PSM_EIGHT_REPLAY=sys.argv[1])
script=Path('test/browser/cr293_eight_doors.mjs').read_text()
script=script.replace('plan === "within" ? "0.02" : "0.04"', '"0.04"').replace('        await framing.getByLabel("Footing ONE elevation").fill("1.70")','''        await framing.getByLabel("Up ONE",{exact:true}).fill("-0.03")
        await framing.getByLabel("Depth ONE").fill("0.06")
        await framing.getByLabel("Footing ONE elevation").fill("1.70")''')
script=script.replace('        await framing.getByLabel("Footing TWO elevation").fill("1.71")','''        await framing.getByLabel("Up TWO",{exact:true}).fill(plan==="within"?"0.02":"-0.02")
        await framing.getByLabel("Depth TWO").fill(plan==="within"?"0.01":"-0.03")
        await framing.getByLabel("Footing TWO elevation").fill("1.71")''')
script=script.replace('        const firstAfter =', '''        if(index===first && plan==="within"){
          await page.setViewportSize({width:viewport.width-10,height:viewport.height+20})
          await page.setViewportSize(viewport)
        }
        const firstAfter =''')
script=script.replace('        const before = await read()', '''        const beforeONE=await firstReading.textContent()
        const before = await read()''').replace('        const ended = await read()', '''        assert.equal(await firstReading.textContent(),beforeONE)
        const ended = await read()''')
script=script.replace('    const wrong =', '''    const stale=await send(null,{rooming:chosen,chart,view:"current",holding:signed.holding,occasion:signed.occasion+1},"at-rest-gallery-framing")
    assert.ok(stale.refusal)
    const wrong =''')
if '--guard' in sys.argv:
    script=script.replace('    const retained = await read()', '''    const retained=await read()
    const modal=page.locator("#at-rest-groundward")
    const listing=modal.locator("#at-rest-groundward-entries")
    const trace=modal.locator("#at-rest-groundward-agar-trace")
    const own=retained.native.first_touch
    const probe=async extra=>send(null,{rooming:chosen,chart,view:"current",holding:own.holding,occasion:own.occasion,...extra},"at-rest-gallery-framing")
    const original=(await probe({})).framing
    assert.ok(original)
    const checkFile=async()=>{
      await press(opener)
      await modal.waitFor()
      for(const folder of ["garden","plans"])await press(listing.locator('button[data-id="'+folder+'"]'))
      const file=listing.locator('button[data-id="garden-log"]')
      const revision=await file.getAttribute('data-revision')
      assert.equal(revision,"sha256:3c72dfe051b779ca6e66577c1dc279b5ad6da2315062f0542842d1fc9c7a0625")
      const bad=await send("file",{id:"garden-log",revision:"changed"},"at-rest-groundward")
      assert.match(bad.refusal,/exact source revision/)
      await press(file)
      await trace.getByText(/File-to-angle registration NIL/).waitFor()
      const current=(await probe({})).framing
      assert.deepEqual(current,original)
      for(const extra of [{file_revision:revision},{file_revision:"changed"},{parent:"other"}])
        assert.deepEqual((await probe(extra)).framing,current)
      assert.ok((await probe({receiver_revision:"changed"})).refusal)
      assert.ok((await probe({rooming:"ROOMING/09"})).refusal)
      assert.equal((await probe({rooming:"ROOMING/02"})).framing.door,"ROOMING/02")
      await press(modal.getByRole("button",{name:"Return",exact:true}))
      await modal.waitFor({state:"hidden"})
      assert.deepEqual((await probe({})).framing,original)
      console.log("FILE",revision,"unchanged comparison")
    }
    await checkFile()''').replace('for (const index of targets)','for (const index of [first])').replace('    console.log(JSON.stringify({build, owner, circuit:', '''    await checkFile()
    const lastState=await read()
    assert.deepEqual(lastState.native.first_touch,retained.native.first_touch)
    assert.deepEqual(lastState.standing,retained.standing)
    assert.equal(lastState.native.token,null)
    console.log(JSON.stringify({build, owner, circuit:''').replace('90000','20000')
subprocess.run(['node','--input-type=module'],input=script,text=True,env=env,check=True)
