"""Disposable local fixtures only. Reuse signed synthetic opening setup."""
import sys,json
from pathlib import Path
import subprocess
cut=subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip()
assert cut=="422a22cfcfde20eacb72b4fdca330e548561d8f1"
source=Path(__file__).with_name('cr293-xxv-opening-capture.py').read_text().replace('a010b4bb70c6eff0a57090b5d9be7e40f13acf9a',cut)
exec(source[:source.rindex("    subprocess.run(['node'")].replace('with tempfile.TemporaryDirectory() as tmp:', 'tmp_holder=tempfile.TemporaryDirectory()\ntmp=tmp_holder.name\nif True:'))
env.update(PSM_EIGHT_PROFILES=tmp+'/profiles',PSM_EIGHT_REPLAY=sys.argv[1])
script=Path('test/browser/cr293_eight_doors.mjs').read_text()
script=script.replace('        const wrong = await send("file",','''        await groundwardEntries.locator('[data-id="garden-log"]').waitFor()
        const wrong = await send("file",''')
script=script.replace('    await go(first)\n    const reference', '''    if(input!=="keyboard"){
      const paths=[[2,4,6,4,2],[8,1,2,1,8],[2,3,4,5,6,7,8,1,2,1,8,7,6,5,4,3,2]]
      const visits=new Map()
      for(const path of paths){
        for(const index of path){
          await go(index)
          await fileRead.getByText(/Antecedent File/).waitFor()
          const state=await read()
          assert.deepEqual(state.native.first_touch,initial.native.first_touch)
          assert.equal(state.standing.turn,0)
          const snap=await page.locator("#at-rest-hook").evaluate(n=>{
            const app=window.liveSocket.owner(n).getHook(n).appliance
            app.camera.updateMatrixWorld()
            return {cam:app.camera.matrixWorld.toArray(),route:app.roomingRegard.reading.route.toward}
          })
          const data=[await fileRead.textContent(),await addressRead.textContent(),await firstReading.textContent(),await secondReading.textContent(),await navOutline.textContent(),snap.cam]
          const prev=visits.get(index)
          const same=prev?data.map((x,j)=>JSON.stringify(x)===JSON.stringify(prev[j])):null
          console.log("VISIT"+JSON.stringify({chart,index,same,...snap}))
          if(!prev)visits.set(index,data)
        }
      }
    }
    await go(first)
    const reference''')
subprocess.run(['node','--input-type=module'],input=script,text=True,env=env,check=True)
