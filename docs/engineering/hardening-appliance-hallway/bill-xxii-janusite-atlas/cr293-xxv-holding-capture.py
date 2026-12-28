"""Disposable local fixtures only. Reuse signed synthetic opening setup."""
import sys,json
from pathlib import Path
import subprocess
cut=subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip()
assert cut=="f32688f4592302d77ee802eb10aa3a259cfbeff4"
source=Path(__file__).with_name('cr293-xxv-opening-capture.py').read_text().replace('a010b4bb70c6eff0a57090b5d9be7e40f13acf9a',cut)
exec(source[:source.rindex("    subprocess.run(['node'")].replace('with tempfile.TemporaryDirectory() as tmp:', 'tmp_holder=tempfile.TemporaryDirectory()\ntmp=tmp_holder.name\nif True:'))
env.update(PSM_ELEVATIONS_PROFILES=tmp+'/profiles')
script=Path('test/browser/cr293_elevationings.mjs').read_text().replace('    const samples =',"""    const seated=(await read()).native
    const original=seated.first_touch
    console.log(input,original.mode,original.occasion,original.presentation.finitePoint,seated.bar_available)
    assert.equal(original.materialEffect,"none")
    assert.equal(original.actualFinger,null)
    assert.equal(original.chaining.actualJoint,null)
    const samples =""").replace('    assert.deepEqual(await read(), before)','    assert.deepEqual((await read()).native.first_touch,original)\n    assert.deepEqual(await read(), before)')
subprocess.run(['node','--input-type=module'],input=script,text=True,env=env,check=True)
