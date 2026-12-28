"""Disposable local fixtures only. Reuse signed synthetic opening setup."""
import sys,json
from pathlib import Path
source=Path(__file__).with_name('cr293-xxv-opening-capture.py').read_text().replace('a010b4bb70c6eff0a57090b5d9be7e40f13acf9a','7a75a51ba978f007bf4d8af00d4d7f5c4b7d02b3')
if '--eligible' in sys.argv:sys.argv.append('--successor')
exec(source[:source.rindex("    subprocess.run(['node'")].replace('with tempfile.TemporaryDirectory() as tmp:', 'tmp_holder=tempfile.TemporaryDirectory()\ntmp=tmp_holder.name\nif True:'))
env['PSM_PREREF_PROFILES']=tmp+'/profiles'
if '--eligible' in sys.argv:
    path=Path(tmp+'/profiles')
    path.write_text(json.dumps({'a':json.loads(path.read_text())['successor']}))
    env.update(PSM_PREREF_ELIGIBLE='1',PSM_PREREF_REPLAY='a')
script=Path('test/browser/cr293_pre_reference.mjs').read_text().replace('      await press(file)','      console.log("REV",key,id,fileId,revision)\n      await press(file)')
subprocess.run(['node','--input-type=module'],input=script,text=True,env=env,check=True)
