"""Disposable local fixtures only. Reuse signed synthetic opening setup."""
import sys,json
from pathlib import Path
import subprocess
cut=subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip()
assert cut=="be6262bed421d8a053da81f67c51111daea8c4bc"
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
env.update(PSM_DEFLECT_PROFILES=tmp+'/profiles')
script=Path('test/browser/cr293_deflectioning.mjs').read_text().replace('"A", 1,','"A", 2,').replace('    const {ctx, page, press','    if(key==="c")continue\n    const {ctx, page, press')
script=script.replace('    const retained = await read()',"""
    const settled=async y=>page.waitForFunction(y=>{
      const node=document.querySelector('#at-rest-hook')
      return Math.abs(window.liveSocket.owner(node).getHook(node).appliance.camera.position.y-y)<1e-8
    },y,{timeout:9000})
    const state=async()=>page.locator('#at-rest-hook').evaluate(node=>{
      const app=window.liveSocket.owner(node).getHook(node).appliance
      const c=app.camera,r=app.roomingRegard.reading
      c.updateMatrixWorld()
      return {id:r.route.toward,chart:document.querySelector('#at-rest-gallery-regard-chart').value,origin:c.position.toArray(),matrix:c.matrixWorld.toArray(),projection:c.projectionMatrix.toArray(),eye:r.eye,door:r.toward,pockets:r.gallery.pockets.map(x=>x.center),up:c.up.toArray()}
    })
    const path=[2,3,4,5,6,7,8,1,2]
    if(key==="b")path.unshift(5)
    let start=null
    const initial=await read()
    for(const [j,i] of path.entries()){
      const id=room(i)
      if(j)await page.locator('#at-rest-rooming-route-door').selectOption(id)
      await page.waitForFunction(id=>{
        const n=document.querySelector('#at-rest-hook')
        return window.liveSocket.owner(n).getHook(n).appliance.roomingRegard?.reading.route.toward===id
      },id)
      await reveal(agar,opener)
      const depth=page.locator('#at-rest-rooming-pocketing')
      const poses=[]
      for(const [value,label] of [['0','Door'],['1','ONE'],['2','TWO'],['0','Door']]){
        await depth.selectOption(value)
        await page.locator('#at-rest-rooming-depth').getByText(new RegExp('Selected '+label)).waitFor()
        const pose=await state()
        assert.equal(pose.id,id)
        assert.equal(pose.chart,chart)
        poses.push(pose)
        if(value==='0' && poses.length===1){
          await press(action('rooming-camera'))
          await settled(6)
          const tab=await state()
          assert.notDeepEqual(tab.origin,pose.origin)
          console.log('TABLE',JSON.stringify(tab))
          await press(action('rooming-camera'))
          await settled(1.63)
          assert.deepEqual(await state(),pose)
        }
      }
      assert.deepEqual(poses[0],poses[3])
      if(i===2){if(start)assert.deepEqual(poses,start);else start=poses}
      assert.deepEqual((await read()).native.first_touch,initial.native.first_touch)
      console.log('POSE',JSON.stringify(poses))
    }
    const retained = await read()""")
subprocess.run(['node','--input-type=module'],input=script,text=True,env=env,check=True)
