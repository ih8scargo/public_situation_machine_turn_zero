"""Disposable local fixtures only. Reuse signed synthetic opening setup."""
import sys,json
from pathlib import Path
import subprocess
cut=subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip()
assert cut=="ba8366d145a20feb4776ec14920b58aa657522e7"
source=Path(__file__).with_name('cr293-xxv-opening-capture.py').read_text().replace('a010b4bb70c6eff0a57090b5d9be7e40f13acf9a',cut)
exec(source[:source.rindex("    subprocess.run(['node'")].replace('with tempfile.TemporaryDirectory() as tmp:', 'tmp_holder=tempfile.TemporaryDirectory()\ntmp=tmp_holder.name\nif True:'))
env.update(PSM_BODILY_PROFILES=tmp+'/profiles')
script=Path('test/browser/cr293_bodily_readiness.mjs').read_text()
if '--openings' in sys.argv:
    env.pop('PSM_EIGHT_ROOMINGS_CAPTURE',None)
    script=Path('test/browser/cr292_eight_roomings.mjs').read_text().replace('["c", "pointer"', '["c", "keyboard"')
    subprocess.run(['node','--input-type=module'],input=script,text=True,env=env,check=True)
    sys.exit()
if '--ordinary'  in sys.argv:
    subprocess.run(['node','--input-type=module'],input=script,text=True,env=env,check=True)
    sys.exit()
script=script[:script.index('    const retained = await read()')]+"""
    const firstState=await read()
    const snap=()=>page.locator('#at-rest-hook').evaluate(n=>{
      const app=window.liveSocket.owner(n).getHook(n).appliance,r=app.roomingRegard.reading,c=app.camera
      c.updateMatrixWorld()
      return {id:r.route.toward,chart:document.querySelector('#at-rest-gallery-regard-chart').value,
       eye:r.eye,target:r.toward,cam:c.matrixWorld.toArray(),pockets:r.gallery.pockets.map(p=>({center:p.center,basis:p.basis})),
       depth:document.querySelector('#at-rest-rooming-pocketing').value}
    })
    const initial=await snap()
    let previous=null
    for(const [j,i] of Array.from({length:17},(_,j)=>(first-1+Math.min(j,16-j))%8+1).entries()){
      const id=room(i)
      if(j)await page.locator('#at-rest-rooming-route-door').selectOption(id)
      await page.waitForFunction(id=>{
        const n=document.querySelector('#at-rest-hook')
        return window.liveSocket.owner(n).getHook(n).appliance.roomingRegard?.reading.route.toward===id
      },id)
      await reveal(agar,opener)
      const depth=page.locator('#at-rest-rooming-pocketing')
      let poses=[]
      for(const [value,label] of [['0','Door'],['1','ONE'],['2','TWO'],['0','Door']]){
        await depth.selectOption(value)
        await page.locator('#at-rest-rooming-depth').getByText(new RegExp('Selected '+label)).waitFor()
        poses.push(await snap())
      }
      const section=agar.locator('[data-gallery-course]')
      await reveal(section,section.getByRole('button',{name:'Begin course at TWO'}))
      const panel=section.locator('[data-drawbridge]')
      const preview=panel.getByRole('button',{name:'PRETEND STEP'})
      await reveal(panel,preview)
      const ready=panel.locator('[data-bodily-readiness]')
      const parent=ready.getByText(/Centered .01 on the original FIRST TOUCH/)
      await parent.waitFor({timeout:10000})
      const mark=await parent.textContent()
      for(const [name,msg] of [['TWO',/succeeding .09 excludes/],['ONE',/Count the included/],['ZERO',/Original prepared Purchase/]]){
        await press(ready.getByRole('button',{name:new RegExp('Regard TURN '+name)}))
        await ready.getByText(msg).waitFor()
        assert.equal(await parent.textContent(),mark)
      }
      const field=panel.getByLabel('Prospective STEP elevation')
      await field.fill('1.275')
      await press(preview)
      await panel.locator('[data-drawbridge-marks][data-elevation="1.275"]').waitFor({timeout:8000})
      const controls=await native.locator('button:visible,select:visible,input:visible').evaluateAll(els=>els.map(e=>e.id||e.getAttribute('aria-label')||e.textContent.trim()).filter(Boolean))
      await press(panel.getByRole('button',{name:'BACK from Drawbridge'}))
      await page.locator('[data-drawbridge]:not([open]) > summary:focus').waitFor()
      const done=await read()
      assert.deepEqual(done.native.first_touch,firstState.native.first_touch)
      assert.deepEqual(done.standing,firstState.standing)
      console.log('ROW'+JSON.stringify({build,input,chart,j,id,poses,mark,controls,back:await snap()}))
    }
    await ctx.close()
  }
  assert.deepEqual(errors,[])
}finally{await browser.close()}
"""
env['PSM_BODILY_REPLAY']=sys.argv[1]
subprocess.run(['node','--input-type=module'],input=script,text=True,env=env,check=True)
