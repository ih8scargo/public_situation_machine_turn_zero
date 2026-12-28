"""Disposable local fixtures only. Reuse signed synthetic opening setup."""
import sys,json
from pathlib import Path
import subprocess
cut=subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip()
assert cut=="cea38e4369b313af2f4eaf72f8e05163a5827d22"
source=Path(__file__).with_name('cr293-xxv-opening-capture.py').read_text().replace('a010b4bb70c6eff0a57090b5d9be7e40f13acf9a',cut)
exec(source[:source.rindex("    subprocess.run(['node'")].replace('with tempfile.TemporaryDirectory() as tmp:', 'tmp_holder=tempfile.TemporaryDirectory()\ntmp=tmp_holder.name\nif True:'))
env.update(PSM_DRAWBRIDGE_PROFILES=tmp+'/profiles',PSM_DRAWBRIDGE_REPLAY='b')
script=Path('test/browser/cr293_drawbridge.mjs').read_text()
start=script.index('    await panel.getByLabel("Drawbridge Station")')
end=script.index('    await press(panel.getByRole("button",{name:"BACK from Drawbridge"}))',start)
script=script[:start]+"""
    const original=await read(), firstTouch=original.native.first_touch
    const camera=()=>page.locator("#at-rest-hook").evaluate(n=>window.liveSocket.owner(n).getHook(n).appliance.camera.matrixWorld.toArray())
    const entryCam=await camera()
    const params={rooming:chosen,chart,holding:firstTouch.holding,occasion:firstTouch.occasion,operation:"read"}
    const request=fields=>send(null,{...params,...fields},"at-rest-drawbridge")
    let parent
    for(const [station,elevation] of [[27,1.23],[28,1.32],[27,1.23]]){
      await panel.getByLabel("Drawbridge Station").selectOption(String(station))
      await panel.getByText(new RegExp("Station "+station+" · FIRST TOUCH")).waitFor({timeout:7000})
      await panel.getByLabel("Prospective STEP elevation").fill(String(elevation))
      await press(preview)
      await panel.locator('[data-drawbridge-marks][data-elevation="'+elevation+'"]').waitFor({timeout:7000})
      const {drawbridge:d}=await request({station})
      assert.equal(d.halves.road,null)
      assert.equal(d.halves.entered_half,null)
      assert.equal(d.receiving_face,null)
      assert.equal(d.material_step,null)
      assert.equal(d.actual,null)
      assert.deepEqual((await read()).native.first_touch,firstTouch)
      if(!parent)parent=d
      if(station===27)assert.deepEqual(d,parent)
      for(const k of ["seat","bar","camera","source","reference","occasion"])assert.deepEqual(d[k],parent[k])
      console.log(JSON.stringify([d.chart,d.door,d.occasion,d.station.station,d.station.sample,d.seat,d.bar,d.reference,d.camera.eye,d.source]))
    }
    for(const bad of [{occasion:params.occasion+1},{holding:"other"}])assert.ok((await request({station:28,...bad})).refusal)
    await press(panel.getByRole("button",{name:"Withhold STEP"}))
    await panel.getByText(/STEP withheld/).waitFor()
    await press(panel.getByRole("button",{name:"Re-clasp original"}))
    await panel.getByText(/Re-clasped the original comparison/).waitFor()
"""+script[end:]
script=script[:script.index('    console.log(JSON.stringify({build')]+"""
    assert.deepEqual(ending.standing,original.standing)
    assert.deepEqual(ending.selected,original.selected)
    assert.deepEqual(await camera(),entryCam)
    console.log(build,chart,"same camera, selected, FIRST, focus and standing")
"""+script[script.index('    await ctx.close()'):]
subprocess.run(['node','--input-type=module'],input=script,text=True,env=env,check=True)
