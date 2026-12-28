"""Disposable local fixtures only. Reuse signed synthetic opening setup."""
import sys,json
from pathlib import Path
source=Path(__file__).with_name('cr293-xxv-opening-capture.py').read_text().replace('a010b4bb70c6eff0a57090b5d9be7e40f13acf9a','6d966a380cd0297d695789726d91eedf6d069deb')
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
   heads=for yaw <- [40,26.56505117707799,1] do
     view=GalleryInspection.pretend(gallery,%{"yaw"=>yaw,"pitch"=>0,"offset"=>[0,0,0],"target"=>0})
     ^yaw=view.yaw
     result=draft.(after_read,"I")
     original=head.(result)
     ^original=head.(draft.(result,"I"))
     params=%{"text"=>"I","occasion"=>FurnishingSurface.ordinary_occasion(after_read),"draft_source"=>src,"yaw"=>yaw}
     {:error,_}=AtRestStringing.save(owner,after_read,%{params|"occasion"=>"stale"})
     {:error,:trial}=Repo.transaction(fn ->
       {:ok,_}=AtRestStringing.save(owner,after_read,params)
       saved=get.()
       ^original=head.(saved)
       ^src=FurnishingSurface.read(saved)["draftSource"]
       ^original=head.(draft.(saved,"IX"))
       IO.puts("SAVED #{yaw} #{file["revision"]}")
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
