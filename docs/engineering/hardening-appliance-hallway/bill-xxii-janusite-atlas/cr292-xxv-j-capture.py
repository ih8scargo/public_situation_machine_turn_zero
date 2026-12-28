"""Run from activated 0e1cdd6d dev tree, existing isolated Phoenix fixture 4531. See Return."""
import os,sys,subprocess,hashlib
from pathlib import Path
build='0e1cdd6d07a080b0d5f77349787815ebf3403ed9'
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()==build
outdir=Path(os.environ['XXV_PRIVATE_TRIAL'])
width,height=map(int,sys.argv[1:3])
touch=width<1000
assert os.environ["PSM_DEV_DATABASE"] == os.environ["PSM_COMPOSITION_FIXTURE_DB"] == "psm_thirtieth_xxv_nav"
assert os.environ["PSM_DB_HOST"] == "127.0.0.1" and os.environ["PGPORT"] == "55731"
assert not os.getenv("PSM_CR058_FIXTURE_FILE")
if '--gallery' in sys.argv:
    old=Path(__file__).with_name("cr292-xxv-u13-capture.py").read_text()
    script=old[:old.index("        import json")]+old[old.index("        click(loc('#at-rest-groundward-open"):]
    script=script.replace("4008d213b8dcc57dc8b7f6db80160fa9c246a64d",build)
    script=script.replace("            for v in ['0.273511885'", """            click(loc('[data-rooming-gallery-limit]'))
            val.get_by_text('0.000000000 remaining.',exact=False).first.wait_for()
            assert amt.input_value()=='0.2735118856906871'
            print(s,'exact limit',amt.input_value())
            for v in ['0.273511885'""")
    exec(script)
    sys.exit()
fixture="""
alias PublicSituationMachineTurnZero.Grounding
owner=Ecto.UUID.generate()
name="xxv-j-"<>String.slice(owner,0,8)
{:ok,_}=Grounding.open_personal(owner,:ft)
{:ok,_}=Grounding.CoStewardingProfile.claim(owner,name,"synthetic-private-passphrase",preserve_standing: true)
IO.puts("PROFILE="<>name)
"""
out=subprocess.run(['mix','run','--no-compile','-e',fixture],capture_output=True,text=True,check=True)
name=next(line[8:] for line in out.stdout.splitlines() if line.startswith("PROFILE="))
from playwright.sync_api import sync_playwright
with sync_playwright() as p:
        browser=p.chromium.launch(executable_path='/usr/bin/chromium',args=['--use-angle=swiftshader','--enable-unsafe-swiftshader'])
        page=browser.new_page(viewport={'width':width,'height':height},has_touch=touch,device_scale_factor=2 if touch else 1)
        def click(x): x.tap() if touch else x.click()
        page.set_default_timeout(20000)
        assert page.goto('http://127.0.0.1:4531/machine/at-rest').status==200
        page.locator('#at-rest-aperture[data-view]').wait_for()
        root=page.locator('#at-rest')
        assert root.get_attribute('data-build')==build
        def state():
            return [root.get_attribute('data-'+key) for key in ['standing','encompassing-context']]+[page.locator('#at-rest-aperture').get_attribute('data-view')]
        page.wait_for_timeout(800)
        def open_details(d):
            if not d.evaluate('e=>e.open'): click(d.locator(':scope > summary'))
        def snap(tag,el):
            el.scroll_into_view_if_needed()
            page.wait_for_timeout(350)
            el.screenshot(path=str(outdir/f'{width}-{tag}.png'))
        loc=page.locator
        open_details(loc('#steward-profile'))
        loc('#profile_name').fill(name)
        loc('#profile_password').fill('synthetic-private-passphrase')
        click(loc('#steward-credentials button[value="return"]'))
        loc('.phx-connected #steward-authenticated').wait_for(state="attached")
        assert root.get_attribute('data-build')==build
        open_details(loc('#at-rest-things'))
        click(loc('#at-rest-choice-ninth-perch'))
        loc('#at-rest-aperture[data-selected="ninth-perch"]').wait_for()
        if "--civic" in sys.argv:
            import json
            card=lambda name:loc('#ninth-course-'+name)
            initial=state()
            click(card('open'))
            def wait(test):
                page.wait_for_function("""()=>{const r=JSON.parse(document.querySelector('[data-ninth-course]').dataset.reading||'null'); return r?.square_office_binding && ("""+test+")}")
                return json.loads(loc('[data-ninth-course]').get_attribute('data-reading'))
            if wait('true')['chart']!='B': click(card('reciprocal'))
            wait("r.chart==='B'")
            card('card').select_option('9')
            wait("r.ordinal===9")
            open_details(card('stanchion'))
            wait('r.stanchion')
            sel=card('stanchion-letter')
            opts=sel.locator('option').all_text_contents()
            print(width,opts)
            assert len(opts)==25
            for s in 'BA':
                if s=='A':
                    click(card('reciprocal'))
                    assert wait("r.chart==='A'")['stanchion']['cage']['office']['id']=='inscription-letter-25'
                for i,g in enumerate('THEPUBLICSITUATIONMACHINE',1):
                    key='inscription-letter-'+str(i)
                    sel.select_option(key)
                    st=wait(f"r.stanchion?.cage?.office?.id==='{key}'")['stanchion']
                    assert st['chart']==s and st['cage']['recipient'] is st['table']['receiver'] is st['detent']['mounted_receiver'] is None
                    assert opts[i-1].split(' · ')[0]==str(i+1) and opts[i-1].endswith(f'{g} · civic {i}')
                    if i==13:
                        snap(s,sel)
                        center=st['projectioning_center']
                        assert center['ordered_signed_measure'] is None
                        assert center['comparison']['addresses'][key]['trial_bar_boundaries']==[12.5,13.5]
                        open_details(card('signed-winding'))
                        for n in [0,8,16]:
                            card('winding-dial').select_option(str(n))
                            rd=wait(f"r.winding_addressing?.signed?.station?.index==={n}")
                            assert rd['stanchion']['cage']['office']['id']==key
                            print(s,n,rd['winding_addressing']['signed']['signed_elevation'])
            click(card("return"))
            page.wait_for_timeout(750)
            print("Stanchion return",[x==y for x,y in zip(initial,state())])
            assert initial[0]==state()[0] and initial[2]==state()[2]
            browser.close()
            sys.exit()
        native=loc('#at-rest-native-iii')
        act=lambda k:native.locator(f'[data-native-iii="{k}"]')
        phase=lambda k:loc(f'#at-rest-native-iii[data-phase="{k}"]').wait_for()
        open_details(native)
        click(act('touch'))
        phase('seated')
        panel=loc('#at-rest-door-regard')
        open_details(panel)
        def selected(i):
            loc(f'#at-rest-aperture[data-selected="ROOMING/0{i}"]').wait_for()
        before=state()
        for i in range(1,9):
            click(panel.locator(f'[data-direct-door="ROOMING/0{i}"]'))
            selected(i)
            phase('seated')
            print(i,panel.locator('[data-door-field=center]').inner_text())
            snap(i,panel.locator('[data-door-reading]'))
            click(panel.locator('[data-door-correction=back]'))
            page.wait_for_timeout(900)
            print("back",[x==y for x,y in zip(state(),before)])
            import json
            a,b=[json.loads(v[1]) for v in (before,state())]
            print("changed keys",[k for k in a if a[k]!=b.get(k)])
            assert state()[0]==before[0] and state()[2]==before[2]
        import math
        canvas=loc('#at-rest-canvas')
        canvas.evaluate('e=>e.scrollIntoView({block:"center"})')
        page.wait_for_timeout(500)
        box=canvas.bounding_box()
        def xy(a):
            return dict(x=box['x']+box['width']*(.5+.18*math.cos(a)),y=box['y']+box['height']*(.5+.18*math.sin(a)))
        start=next(i*math.pi/6 for i in range(12) if canvas.evaluate('(e,p)=>document.elementFromPoint(p.x,p.y)===e',xy(i*math.pi/6)))
        if touch: session=page.context.new_cdp_session(page)
        for i in range(27):
            pt=xy(start+i*math.pi*1.75/26)
            if touch: session.send('Input.dispatchTouchEvent',dict(type='touchMove' if i else 'touchStart',touchPoints=[pt]))
            else:
                page.mouse.move(**pt)
                if i==0: page.mouse.down()
        if touch: session.send('Input.dispatchTouchEvent',dict(type='touchEnd',touchPoints=[]))
        else: page.mouse.up()
        phase('within')
        base=state()[0]
        for i in [2,3,4,5,6,7,8,1]:
            click(native.locator(f'[data-native-door="ROOMING/0{i}"]'))
            selected(i)
            click(act('door'))
            if i!=1:
                loc('#at-rest-native-status').get_by_text('no directed receiver',exact=False).wait_for()
                phase('within')
                assert state()[0]==base
                print(i,'refused')
            else:
                phase('rooming')
                print('1 rooming')
        browser.close()
