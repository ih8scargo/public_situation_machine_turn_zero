"""Disposable local fixtures only. Reuse signed synthetic opening setup."""
import sys,json
from pathlib import Path
import subprocess
cut=subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip()
assert cut=="f5f7aace404a809f11d93efa939deaa64acf42c3"
source=Path(__file__).with_name('cr293-xxv-opening-capture.py').read_text().replace('a010b4bb70c6eff0a57090b5d9be7e40f13acf9a',cut)
exec(source[:source.rindex("    subprocess.run(['node'")].replace('with tempfile.TemporaryDirectory() as tmp:', 'tmp_holder=tempfile.TemporaryDirectory()\ntmp=tmp_holder.name\nif True:'))
env.update(PSM_EIGHT_PROFILES=tmp+'/profiles',PSM_EIGHT_REPLAY=sys.argv[1])
script=Path('test/browser/cr293_eight_doors.mjs').read_text()
script=script.replace('      await controls.getByLabel("Bellows slice").selectOption("3")','''      const slice=controls.getByLabel("Bellows slice")
      const witness=new Map()
      for(const index of [0,1,0,1,2,3,2,1,0,3]){
        await slice.selectOption(String(index))
        const txt=await controls.locator("[data-camera-course-bellows]").textContent()
        if(witness.has(index))assert.equal(witness.get(index),txt)
        else witness.set(index,txt)
      }
      assert.equal(new Set(witness.values()).size,4)
      console.log("WINDOWS"+JSON.stringify([...witness.values()]))''')
subprocess.run(['node','--input-type=module'],input=script,text=True,env=env,check=True)
