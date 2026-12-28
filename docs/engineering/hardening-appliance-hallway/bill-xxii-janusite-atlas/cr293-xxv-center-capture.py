"""Disposable local fixtures only. Reuse signed synthetic opening setup."""
import sys,json
from pathlib import Path
import subprocess
cut=subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip()
assert cut=="81302a558185ba4ff9c4ec209cb824b12f8a2e12"
source=Path(__file__).with_name('cr293-xxv-opening-capture.py').read_text().replace('a010b4bb70c6eff0a57090b5d9be7e40f13acf9a',cut)
exec(source[:source.rindex("    subprocess.run(['node'")].replace('with tempfile.TemporaryDirectory() as tmp:', 'tmp_holder=tempfile.TemporaryDirectory()\ntmp=tmp_holder.name\nif True:'))
env.update(PSM_HALF_PROFILES=tmp+'/profiles',PSM_HALF_REPLAY='b')
script=Path('test/browser/cr293_half_passageway.mjs').read_text()
script=script.replace('selectOption("26")','selectOption("27")').replace('Station 26 · FIRST TOUCH.*cage sample 42','Station 27 · FIRST TOUCH.*cage sample 39').replace('station:26','station:27')
script=script.replace('    const original = await read()', '''    const original = await read()
    const cam=()=>page.locator("#at-rest-hook").evaluate(n=>window.liveSocket.owner(n).getHook(n).appliance.camera.matrixWorld.toArray())
    const saved=await cam()''')
script=script.replace('    const attempted =', '''    const pair=[]
    for(const side of ["B","A"]){
      const {drawbridge:d}=await send(null,{...params,chart:side,operation:"preview",passage:true,passage_side:"across",direction:"across",elevation:1.32},"at-rest-drawbridge")
      assert.equal(d.passage.parent_occurred_at,params.occasion)
      assert.equal(d.passage.road_receipt,null)
      assert.equal(d.passage.actual_purchase,null)
      assert.equal(d.passage.supported_side,null)
      assert.equal(d.actual,null)
      assert.equal(d.authored_i,null)
      assert.equal(d.passage.succeeding.positive.allowed,true)
      pair.push(d)
    }
    console.log("PAIR"+JSON.stringify(pair))
    const attempted =''').replace('    assert.equal(ending.standing.turn, 0)','''    assert.equal(ending.standing.turn, 0)
    assert.deepEqual(ending.selected, original.selected)
    assert.deepEqual(ending.standing,original.standing)
    assert.deepEqual(await cam(),saved)''')
subprocess.run(['node','--input-type=module'],input=script,text=True,env=env,check=True)
