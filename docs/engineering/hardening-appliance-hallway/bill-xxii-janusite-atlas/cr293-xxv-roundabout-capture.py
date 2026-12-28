"""Disposable local fixtures only. Reuse signed synthetic opening setup."""
import sys,json
from pathlib import Path
import subprocess
cut=subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip()
assert cut=="9f79a063ed02c470a9c7cd60a6479abac827c913"
source=Path(__file__).with_name('cr293-xxv-opening-capture.py').read_text().replace('a010b4bb70c6eff0a57090b5d9be7e40f13acf9a',cut)
exec(source[:source.rindex("    subprocess.run(['node'")].replace('with tempfile.TemporaryDirectory() as tmp:', 'tmp_holder=tempfile.TemporaryDirectory()\ntmp=tmp_holder.name\nif True:'))
gallery="--gallery" in sys.argv
env.update(PSM_HOLDING_PROFILES=tmp+'/profiles')
script=Path('test/browser/cr293_inaugural_holding.mjs').read_text()
if gallery:
    env.update(PSM_GALLERY_PROFILES=tmp+"/profiles")
    script=Path("test/browser/cr293_gallery_course.mjs").read_text().replace("    const samples =", "    const touchReceipt=(await read()).native.first_touch"+chr(10)+"    const samples =").replace("    const ended = await camera()", "    assert.deepEqual((await read()).native.first_touch,touchReceipt)"+chr(10)+"    const ended = await camera()")
lines=script.splitlines()
i=next(i for i,line in enumerate(lines) if '["a", "pointer"' in line)
assert '["b", "touch"' in lines[i+1]
lines[i],lines[i+1]=lines[i+1],lines[i]
subprocess.run(['node','--input-type=module'],input=chr(10).join(lines),text=True,env=env,check=True)
