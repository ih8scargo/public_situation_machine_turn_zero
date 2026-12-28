"""Isolated c68ef19f replay, based on its existing three-viewport browser test."""
from pathlib import Path
import os,subprocess,tempfile,sys
env=os.environ.copy()
build='c68ef19fe1fbf84aa031ea7b75e238ba33d7cfb5'
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()==build
assert env['PSM_DEV_DATABASE']==env['PSM_COMPOSITION_FIXTURE_DB']=='psm_thirtieth_xxv_nav'
assert env['PSM_DB_HOST']=='127.0.0.1' and env['PGPORT']=='55731'
fixture="""
alias PublicSituationMachineTurnZero.Grounding
names=Map.new(~w(a b c d wide phone square),fn key ->
 owner=Ecto.UUID.generate()
 name="xxv-seat-"<>String.slice(owner,0,10)
 {:ok,_}=Grounding.open_personal(owner,:ft)
 {:ok,_}=Grounding.CoStewardingProfile.claim(owner,name,"synthetic-private-passphrase",preserve_standing: true)
 {key,name}
end)
File.write!(System.fetch_env!("PSM_EIGHT_ROOMINGS_PROFILES"),Jason.encode!(Map.put(names,"gallery",Map.take(names,~w(wide phone square)))))
"""
owners='''
alias PublicSituationMachineTurnZero.Grounding
alias PublicSituationMachineTurnZero.Architecture.{InauguralComingAboard,CardMotor,ResponsiveApproach,AtRestNativeIII}
true=System.fetch_env!("PSM_DEV_DATABASE")=="psm_thirtieth_xxv_nav"
true=PublicSituationMachineTurnZero.Repo.config()[:database]=="psm_thirtieth_xxv_nav"
for n <- [2,2,1] do
 owner=Ecto.UUID.generate()
 {:ok,_}=Grounding.open_personal(owner,:ft)
 event=fn op,x -> Grounding.card_event(owner,:ft,op,x,CardMotor.initial()) end
 get=fn -> Grounding.diorama_standing(owner).cards end
 door=InauguralComingAboard.prepared()
 for {op,data} <- [{"inaugural_seat",%{}},{"inaugural_within",%{"direction"=>1}},{"inaugural_rooming",%{"door"=>door}}] do
   {:ok,_}=event.(op,data)
 end
 cards=get.()
 r=Enum.at(InauguralComingAboard.pockets(door),n-1)
 {:ok,p}=InauguralComingAboard.prospect(door,r["key"],[0,0],ResponsiveApproach.initial())
 {:ok,held}=AtRestNativeIII.operate(owner,cards,%{AtRestNativeIII.initial()|prospect: p},%{"action"=>"lock"},door)
 result=AtRestNativeIII.operate(owner,cards,held,%{"action"=>"confirm","token"=>held.lock.token,"face"=>"A"},door)
 after_read=get.()
 IO.inspect({n,elem(result,0),get_in(after_read,["pocket","key"])})
 if n==1 do
   c=InauguralComingAboard.successor_candidate(after_read)
   {:ok,l}=InauguralComingAboard.successor_prospect(after_read,Map.merge(c,%{"address"=>[0,0],"placement"=>"from-within"}))
   req=%{"expected_holding"=>"personal","face"=>"A","lock"=>l,"expected_sequence"=>after_read["sequence"]}
   {:error,_}=event.("inaugural_successor",%{req|"expected_sequence"=>0})
   {:ok,_}=event.("inaugural_successor",req)
   IO.inspect({:successor,get_in(get.(),["pocket","key"])})
 end
end
'''
if "--withhold" in sys.argv:
    source=Path(__file__).with_name("cr292-xxv-j-capture.py").read_text()
    s=source[:source.index("        import math\n        canvas")].replace("0e1cdd6d07a080b0d5f77349787815ebf3403ed9",build)
    s=s.replace("for i in range(1,9):","for i in (5,1):").replace("            snap(i,panel.locator('[data-door-reading]'))","""            center=panel.locator('[data-door-field=center]').inner_text()
            click(panel.locator('[data-door-correction=withhold]'))
            panel.get_by_text('Withheld.',exact=False).first.wait_for()
            assert panel.locator('[data-door-field=center]').inner_text()==center
            print('Withheld',i)""")
    exec(s+"        browser.close()\n")
    sys.exit()
if "--owners" in sys.argv:
    subprocess.run(["mix","run","--no-compile","-e",owners],env=env,check=True)
    raise SystemExit
if "--body" in sys.argv:
    source=Path(__file__).with_name('cr292-xxv-j-capture.py').read_text()
    prefix=source[:source.index('        if "--civic"')].replace('0e1cdd6d07a080b0d5f77349787815ebf3403ed9',build)
    exec(prefix+"""
        panel=loc('#at-rest-conjoint')
        open_details(panel)
        loc('#at-rest-conjoint[data-chart=A]').wait_for()
        click(panel.locator('[data-conjoint-action=B]'))
        loc('#at-rest-conjoint[data-chart=B]').wait_for()
        detail=panel.locator('[data-conjoint-tupleship]')
        open_details(detail)
        before=state()
        detail.locator('[data-tuple-survey-door]').select_option('ROOMING/05')
        plan=detail.locator('[data-tuple-survey-plan]')
        plan.get_by_text('Tuple Ship B · own HERE').wait_for()
        detail.locator('[data-tuple-survey-view]').select_option('elevation')
        plan.get_by_text('elevation',exact=False).first.wait_for()
        snap('body',plan)
        click(detail.locator('[data-tuple-action=survey-return]'))
        detail.locator('[data-tuple-reading]').get_by_text('Returned to your own HERE',exact=False).wait_for()
        print('Return',[x==y for x,y in zip(before,state())])
        assert before[0]==state()[0] and before[2]==state()[2]
        browser.close()
""")
    sys.exit()
with tempfile.TemporaryDirectory() as tmp:
    env.update(PSM_EIGHT_ROOMINGS_PROFILES=tmp+'/profiles',PSM_EIGHT_ROOMINGS_CAPTURE=env['XXV_PRIVATE_TRIAL'],
        STEERING_CHROMIUM='/usr/bin/chromium',THIRTIETH_EXPECT_BUILD=build,PSM_BROWSER_MACHINE_URL='http://127.0.0.1:4531/machine/at-rest',
        STEERING_PLAYWRIGHT=subprocess.check_output(['node','-p',"require.resolve('playwright')"],text=True).strip().removesuffix('js')+'mjs')
    subprocess.run(['mix','run','--no-compile','-e',fixture],env=env,check=True,capture_output=True)
    script=Path('test/browser/cr292_eight_roomings.mjs').read_text()
    script=script.replace('["c", "pointer"', '["d", "keyboard", "B", {width: 1152,height: 880}],["c", "pointer"')
    script=script.replace('const before = await read()', '''const before = await read()
      const focus=()=>page.evaluate(()=>document.activeElement?.id||document.activeElement?.dataset?.nativeIii||"other")
      const initialFocus=await focus()''')
    script=script.replace('assert.equal(survey.repinning.prepared[chart].residual,0)', '''assert.equal(survey.repinning.prepared[chart].residual,0)
        if(id==="ROOMING/01" && chart===first) { await surveyOutput.evaluate(el=>el.scrollIntoView({block:"start"})); await page.waitForTimeout(450); await page.locator("#at-rest-gallery-regard-chart").screenshot({path:captures+"/"+key+"-survey.png"}) }''')
    script=script.replace('assert.deepEqual((await read()).view, before.view)', '''assert.deepEqual((await read()).view, before.view)
      console.log(key,id,"focus",initialFocus,await focus(),"selection",(await read()).selected?.id===before.selected?.id)''')
    script=script.replace('if (captures &&','if (false &&')
    if "--cards" in sys.argv:
        env["PSM_REGISTER_PROFILES"]=tmp+"/profiles"
        script=Path("test/browser/cr292_register_standing.mjs").read_text().replace("const after = await snapshot()", """const after = await snapshot()
    console.log("focus", input, await page.evaluate(()=>[document.activeElement.tagName,document.activeElement.id]))""")
    if "--ground" in sys.argv:
        env["PSM_GROUNDWARD_PROFILES"]=tmp+"/profiles"
        script=Path("test/browser/cr292_groundward_reciprocal.mjs").read_text()
    subprocess.run(['node','--input-type=module'],input=script,text=True,env=env,check=True)
