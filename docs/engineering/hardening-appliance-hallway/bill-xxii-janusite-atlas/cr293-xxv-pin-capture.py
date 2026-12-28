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
script=script.replace("      await press(opener)",'''      const field=k=>page.locator("#at-rest-rooming-"+k)
      const beta=Math.atan2(1,2)*180/Math.PI
      const inspect=async(y,p=0)=>{
        await field("yaw").fill(String(y))
        await field("pitch").fill(String(p))
        await press(field("virtual-preview"))
        await page.waitForFunction(([y,p])=>{
          const node=document.querySelector("#at-rest-hook")
          const app=window.liveSocket.owner(node).getHook(node).appliance
          const v=app.roomingRegard?.virtual
          return v && !app.roomingRegard.inspectionRequest && v.yaw===y && v.pitch===p
        },[y%360,p],{timeout:12000})
        const v=await page.locator("#at-rest-hook").evaluate(node=>window.liveSocket.owner(node).getHook(node).appliance.roomingRegard.virtual)
        assert.equal(v.physical_support,null)
        assert.equal(v.receiver,null)
        console.log("RAY",key,id,y,p,JSON.stringify([v.render,v.first_limit,v.obstruction?.point]))
        return v
      }
      let frozen
      if(!step){
        await reveal(field("virtual"),field("yaw"))
        for(const y of [359,361,40])await inspect(y)
        assert.deepEqual((await read()).native.first_touch,initial.native.first_touch)
        frozen=await inspect(beta)
      }
      const heldMatrix=await camera()
      await press(opener)''').replace('      const sourceTrace = await trace.textContent()', '''      const sourceTrace = await trace.textContent()
      if(!step){
        const nil=await page.locator("#at-rest-hook").evaluate(node=>{
          const r=window.liveSocket.owner(node).getHook(node).appliance.groundward.pre_reference
          return [r.issuing_file,r.sights.actual_trace,r.sights.supported_join]
        })
        assert.deepEqual(nil,[null,null,null])
        console.log("NO PIN",key)
      }''').replace("assert.deepEqual(await camera(), matrix)","assert.deepEqual(await camera(), heldMatrix)").replace('      assert.deepEqual(await read(), retained)','''      if(!step){
        await inspect(55)
        assert.deepEqual((await inspect(beta)).render,frozen.render)
        const dx=-1,dy=2.2630441023431516-1.63,dz=3-1.2291377518489588
        const h=Math.atan2(dx,dz)*180/Math.PI
        await inspect(h)
        await inspect(h,Math.atan2(dy,Math.hypot(dx,dz))*180/Math.PI)
        await press(field("virtual-return"))
        await page.waitForTimeout(250)
        assert.deepEqual(await camera(),matrix)
        console.log("RESTORED",key)
      }
      assert.deepEqual(await read(), retained)''').replace('      assert.deepEqual(await read(), retained)\n      assert.deepEqual(await camera(), heldMatrix)','      assert.deepEqual(await read(), retained)\n      assert.deepEqual(await camera(), matrix)')
subprocess.run(['node','--input-type=module'],input=script,text=True,env=env,check=True)
