"""Disposable local fixtures only. Reuse signed synthetic opening setup."""
import sys,json
from pathlib import Path
import subprocess
cut=subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip()
assert cut=="b856ed39b3025baecf32bd5f88ec65ee7554e5ce"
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
env.update(PSM_GALLERY_PROFILES=tmp+'/profiles')
script=Path('test/browser/cr293_gallery_course.mjs').read_text().replace('    const original = await camera()',"""    const original=await camera()
    console.log("START",chart,JSON.stringify(original))""").replace('      await press(next)','      await press(next)').replace('    const ended = await camera()',"""    const ended=await camera()
    console.log("END",chart,JSON.stringify(ended))""")
subprocess.run(['node','--input-type=module'],input=script,text=True,env=env,check=True)
