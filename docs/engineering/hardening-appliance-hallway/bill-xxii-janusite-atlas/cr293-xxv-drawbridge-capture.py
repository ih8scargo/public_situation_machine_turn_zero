"""Disposable local fixtures only. Reuse signed synthetic opening setup."""
import sys,json
from pathlib import Path
import subprocess
cut=subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip()
assert cut=="0f060a2fe4777e528f7a036c986ec5180991afe2"
source=Path(__file__).with_name('cr293-xxv-opening-capture.py').read_text().replace('a010b4bb70c6eff0a57090b5d9be7e40f13acf9a',cut)
exec(source[:source.rindex("    subprocess.run(['node'")].replace('with tempfile.TemporaryDirectory() as tmp:', 'tmp_holder=tempfile.TemporaryDirectory()\ntmp=tmp_holder.name\nif True:'))
env.update(PSM_ROUNDABOUT_PROFILES=tmp+'/profiles')
script=Path('test/browser/cr293_roundabout_gallery.mjs').read_text()
lines=script.splitlines()
i=next(i for i,line in enumerate(lines) if '["a", "pointer"' in line)
lines[i],lines[i+1]=lines[i+1],lines[i]
script=chr(10).join(lines).replace('    const samples =', '''    const entry=(await read()).native.first_touch
    const stale=await send(null,{operation:"hold",occasion:entry.occasion+1},"at-rest-inaugural-holding")
    assert.ok(stale.refusal)
    assert.deepEqual((await read()).native.first_touch,entry)
    console.log(input,stale.refusal)
    const samples =''').replace('    await settle()\n    await page.waitForFunction(expected', '''    await settle()
    await page.waitForFunction(expected''')
marker='        await panel.getByLabel("Prepared Station").selectOption("26")'
assert marker in script
script=script.replace(marker,'''        const station=panel.getByLabel("Prepared Station")
        for(const value of [24,25,26,27,28,27,26,25,24]){
          await station.selectOption(String(value))
          await panel.getByText(new RegExp("Station "+value+" .* sample "+(48-3*(value-24)))).waitFor({timeout:5000})
          assert.deepEqual((await read()).native.first_touch,entry)
        }
        console.log(input,"24 through 28 and back to 24")
'''+marker)
subprocess.run(['node','--input-type=module'],input=script,text=True,env=env,check=True)
