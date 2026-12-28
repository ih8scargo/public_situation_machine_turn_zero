"""Disposable local fixtures only. Reuse signed synthetic opening setup."""
import sys,json
from pathlib import Path
import subprocess
cut=subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip()
assert cut in ["9169b2e82d19fb41e83c5765f80c3ed487ca34a1","a246f4ed091effbb5c76e0ee18c298d18ef7c7be"]
source=Path(__file__).with_name('cr293-xxv-opening-capture.py').read_text().replace('a010b4bb70c6eff0a57090b5d9be7e40f13acf9a',cut)
if '--eligible' in sys.argv:sys.argv.append('--successor')
source=source.replace('   name="xxv-next-', """
   alias PublicSituationMachineTurnZero.Architecture.{FurnishingSurface,SeatEqualization,CardThreshold,GalleryInspection}
   original_cards=after_read
   alias PublicSituationMachineTurnZero.Architecture.AtRestStringing
   alias PublicSituationMachineTurnZero.Repo
   {:ok,_,file}=Grounding.ordinary_resources(owner,"personal",["garden"],"garden-notes",0)
   src=%{"descriptor"=>Map.delete(file,"preview"),"path"=>["garden"]}
   true=AtRestStringing.authorized?(after_read,"personal")
   false=AtRestStringing.authorized?(after_read,"foreign")
   turn=to_string(SeatEqualization.read(after_read)["turn"])
   true=FurnishingSurface.ordinary?(after_read)
   draft=fn cards,text ->
     {:ok,next}=FurnishingSurface.ordinary_draft(cards,%{"text"=>text,"turn"=>turn,"expected_occasion"=>FurnishingSurface.ordinary_occasion(cards)})
     next
   end
   head=fn cards -> get_in(cards,["inaugural_coming_aboard","firstHead"]) end
   nil=head.(after_read)
   gallery=CardThreshold.gallery_rotation("ROOMING/01")
   heads=for yaw <- [40,26.56505117707799,nil] do
     if yaw do
     view=GalleryInspection.pretend(gallery,%{"yaw"=>yaw,"pitch"=>0,"offset"=>[0,0,0],"target"=>0})
     ^yaw=view.yaw
     end
     result=draft.(after_read,"I")
     original=head.(result)
     ^original=head.(draft.(result,"I"))
     params=%{"text"=>"I","occasion"=>FurnishingSurface.ordinary_occasion(after_read),"draft_source"=>src,"yaw"=>yaw}
     params=if is_nil(yaw), do: Map.delete(params,"yaw"), else: params
     {:error,_}=AtRestStringing.save(owner,after_read,%{params|"occasion"=>"stale"})
     {:error,:trial}=Repo.transaction(fn ->
       {:ok,_}=AtRestStringing.save(owner,after_read,params)
       saved=get.()
       ^original=head.(saved)
       ^src=FurnishingSurface.read(saved)["draftSource"]
       ^original=head.(draft.(saved,"IX"))
       IO.puts("SAVED #{inspect(yaw)} #{file["revision"]}")
       {:error,_}=AtRestStringing.save(owner,after_read,params)
       Repo.rollback(:trial)
     end)
     true=get.()==original_cards
     IO.inspect({yaw,original})
     original
   end
   1=length(Enum.uniq(heads))
   nil=head.(draft.(after_read,""))
   %{"character"=>" "}=head.(draft.(after_read," I"))
   true=get.()==original_cards
   IO.puts("SOURCE RETAINED")
   name="xxv-next-""")
exec(source[:source.rindex("    subprocess.run(['node'")].replace('with tempfile.TemporaryDirectory() as tmp:', 'tmp_holder=tempfile.TemporaryDirectory()\ntmp=tmp_holder.name\nif True:'))
if '--save-only' in sys.argv:sys.exit()
env.update(PSM_FOLD_PROFILES=tmp+'/profiles',PSM_FOLD_REPLAY='a')
script=Path('test/browser/cr293_folded_square.mjs').read_text()
script=script.replace('    const retained = await read()',"""
    const snapshot=async()=>page.locator('#at-rest-hook').evaluate(node=>{
      let app=window.liveSocket.owner(node).getHook(node).appliance
      let c=app.camera
      c.updateMatrixWorld()
      return {origin:c.position.toArray(),matrix:c.matrixWorld.toArray(),projection:c.projectionMatrix.toArray(),fov:c.fov,aspect:c.aspect,near:c.near,far:c.far,zoom:c.zoom}
    })
    const eye0=await snapshot()
    console.log("EYE",JSON.stringify(eye0))
    await press(action("rooming-camera"))
    await page.waitForFunction(()=>document.querySelector('[data-native-iii="rooming-camera"]').getAttribute('aria-pressed')==='true')
    const table0=await snapshot()
    console.log("TABLE",JSON.stringify(table0))
    assert.notDeepEqual(eye0.origin,table0.origin)
    await press(action("rooming-camera"))
    await page.waitForFunction(()=>document.querySelector('[data-native-iii="rooming-camera"]').getAttribute('aria-pressed')==='false')
    assert.deepEqual(await snapshot(),eye0)
    const retained = await read()""").replace('    assert.notEqual(after[0]', '''    console.log('FOLD',await degrees.textContent(),JSON.stringify(after))
    assert.deepEqual(await snapshot(),eye0)
    assert.notEqual(after[0]''').replace('    assert.deepEqual(await read(), retained)','    assert.deepEqual(await read(), retained);assert.deepEqual(await snapshot(),eye0)')
subprocess.run(['node','--input-type=module'],input=script,text=True,env=env,check=True)
