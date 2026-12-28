"""Run from activated 4008d213 dev tree, existing isolated Phoenix fixture 4531. See Return."""
import os,sys,subprocess,hashlib
from pathlib import Path
build='4008d213b8dcc57dc8b7f6db80160fa9c246a64d'
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()==build
outdir=Path(os.environ['XXV_PRIVATE_TRIAL'])
width,height=map(int,sys.argv[1:3])
touch=width<1000
assert os.environ["PSM_DEV_DATABASE"] == os.environ["PSM_COMPOSITION_FIXTURE_DB"] == "psm_thirtieth_xxv_nav"
assert os.environ["PSM_DB_HOST"] == "127.0.0.1" and os.environ["PGPORT"] == "55731"
assert not os.getenv("PSM_CR058_FIXTURE_FILE")
fixture = r"""
alias PublicSituationMachineTurnZero.Grounding

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  AtRestReceivingCourse,
  AtRestNativeIII,
  InauguralComingAboard,
  RoomingFashion,
  FurnishingSurface,
  AtRestGoldRing
}

true = System.fetch_env!("PSM_DEV_DATABASE") == "psm_thirtieth_xxv_nav"
nil = System.get_env("PSM_CR058_FIXTURE_FILE")

true =
  PublicSituationMachineTurnZero.Repo.config()[:database] == System.fetch_env!("PSM_DEV_DATABASE")

Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
alias CR058HarborFixture, as: Fixture
profile = Fixture.profile()
cards = Grounding.diorama_standing(profile.token).cards
candidate = InauguralComingAboard.successor_candidate(cards)

{:ok, lock} =
  InauguralComingAboard.successor_prospect(
    cards,
    Map.merge(candidate, %{"address" => [0, 0], "placement" => "from-within"})
  )

{:ok, _} =
  Fixture.event(profile.token, "inaugural_successor", %{
    "lock" => lock,
    "face" => "A",
    "expected_sequence" => cards["sequence"],
    "expected_holding" => "personal"
  })
IO.puts("REPLAY="<>profile.name)
"""
out=subprocess.run(['mix','run','--no-compile','-e',fixture],capture_output=True,text=True,check=True)
name=next(x[7:] for x in out.stdout.splitlines() if x.startswith('REPLAY='))
digest=hashlib.sha256(b'I').hexdigest()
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
        click(page.locator("#steward-profile > summary"))
        page.locator("#profile_name").fill(name)
        page.locator("#profile_password").fill("synthetic-private-passphrase")
        click(page.locator('#steward-credentials button[value="return"]'))
        page.locator(".phx-connected #steward-authenticated").wait_for(state="attached")
        page.locator("#at-rest-aperture[data-view]").wait_for()
        page.wait_for_timeout(800)
        def open_details(d):
            if not d.evaluate('e=>e.open'): click(d.locator(':scope > summary'))
        loc=page.locator
        open_details(loc('#at-rest-things'))
        click(loc('#at-rest-thing-list [data-thing="ninth-perch"]'))
        loc('#at-rest-aperture[data-selected="ninth-perch"]').wait_for()
        def snap(tag,el):
            el.scroll_into_view_if_needed()
            page.wait_for_timeout(350)
            el.screenshot(path=str(outdir/f'{width}-{tag}.png'))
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
                assert opts[i-1].split(' · ')[0]==str(i+1) and opts[i-1][-1].upper()==g
                if i==13: snap(s,sel)
        click(card('return'))
        page.wait_for_timeout(600)
        assert initial==state()
        print('50 verified')
        click(loc('#at-rest-groundward-open'))
        cab=loc('#at-rest-groundward')
        for label in ['Garden Situationing','Garden Notes']:
            click(cab.get_by_role('button',name=label,exact=True))
        loc('#at-rest-groundward:not([aria-busy]) [data-id="garden-notes"][aria-pressed="true"]').wait_for()
        click(loc('#at-rest-groundward-use'))
        cab.wait_for(state='hidden')
        arch=loc('#at-rest-architecture')
        open_details(arch)
        click(arch.locator('[data-architecture="open"][data-value="framing"]:visible'))
        click(arch.locator('[data-architecture="framing-panel"][data-value="stringing"]:visible'))
        click(loc('#at-rest-draft-edit'))
        loc('#at-rest-native-string').fill('I')
        snap('draft',loc('#at-rest-native-string'))
        click(loc('#at-rest-draft-editor-return'))
        click(arch.locator('[data-architecture="stringing-save"]:visible'))
        page.wait_for_function("""()=>{let m=JSON.parse(document.querySelector('#at-rest-aperture').dataset.architectureReading||'null')?.material;return m?.draft==='I'&&m.draft_source?.id==='garden-notes'}""")
        print(width,'Garden Notes • I saved')
        click(arch.locator('[data-architecture="return"]:visible'))
        open_details(loc('#at-rest-conjoint'))
        loc('#at-rest-conjoint[data-chart="A"]').wait_for()
        panel=loc('#at-rest-rooming-fashion')
        before=state()
        open_details(panel)
        loc('[data-rooming-fashion="one"]:enabled').wait_for()
        open_details(loc('[data-rooming-measuring]'))
        val=loc('[data-rooming-measure-values]')
        val.locator('dt').first.wait_for()
        amt=loc('[data-rooming-gallery-extent]')
        status=loc('[data-rooming-measure-status]')
        for s in ('AB' if width==800 else 'BA'):
            loc('[data-rooming-measure-chart]').select_option(s)
            choice=loc('[data-rooming-gallery-choice]')
            choice.select_option('one')
            amt.fill('0.04')
            click(loc('[data-rooming-gallery-preview]'))
            status.get_by_text('Elect the Gallery Pocketing that owns',exact=False).wait_for()
            choice.select_option('two')
            click(loc('[data-rooming-gallery-preview]'))
            val.get_by_text('COB OUT-Reading-Menting',exact=True).wait_for()
            bearings=set()
            for way in ['forward','reverse','downward']:
                loc('[data-rooming-gallery-direction]').select_option(way)
                lines=val.inner_text().splitlines()
                def after(name): return lines[lines.index(name)+1]
                bearings.add(after("NINTH Regard and Return"))
                assert digest in after("Human Consoling for LONGHOUSE Gallery")
                assert "pocketing/02" in after("Human Consoling for LONGHOUSE Gallery")
                assert "pocketing/01" in after("First purchase · retained")
                assert "3.358600686" in after("COB OUT-Reading-Menting")
                assert "0.040000" in after("Human Surfacing")
                assert "inverse residual 0.000000000" in after("SIX · reliable Framing")
                assert "supported receiving mate is HELD" in after("FIVE · prospective second purchase")
            assert len(bearings)==3
            print(after("Voicing Boxing and CUBICAL Letter Caging"))
            if s=="B":
                snap("choice",loc("[data-rooming-gallery-extent]").locator(".."))
                saved=after("Human Consoling for LONGHOUSE Gallery")
                assert 'inscription-letter-1' in after('Voicing Boxing and CUBICAL Letter Caging')
                for v in ['0.02','0.04']:
                    amt.fill(v)
                    amt.blur()
                    page.wait_for_timeout(350)
                    click(loc('[data-rooming-gallery-preview]'))
                    val.get_by_text("Human Consoling for LONGHOUSE Gallery",exact=True).wait_for()
                    lines=val.inner_text().splitlines()
                    assert saved==after("Human Consoling for LONGHOUSE Gallery")
                    assert v+'0000' in after("Human Surfacing")
            print(s,after("FIVE · prospective second purchase"),after("SIX · reliable Framing"))
            for v in ['0.273511885','0.2735118856906871','0.2735118856906872','0.273511886']:
                amt.fill(v)
                amt.blur()
                page.wait_for_timeout(300)
                click(loc('[data-rooming-gallery-preview]'))
                page.wait_for_timeout(700)
                lines=val.inner_text().splitlines()
                print(s,v,after("Human Surfacing") if "Human Surfacing" in lines else status.inner_text())
            amt.fill('1')
            click(loc('[data-rooming-gallery-preview]'))
            status.get_by_text("The EX-TENT must be within",exact=False).wait_for()
            print(status.inner_text())
            assert 'COB OUT-Reading-Menting' not in val.inner_text()
        click(loc('[data-rooming-fashion="return"]'))
        page.wait_for_timeout(600)
        print('return',[a==b for a,b in zip(before,state())])
        assert before==state() and all(before)
        browser.close()
