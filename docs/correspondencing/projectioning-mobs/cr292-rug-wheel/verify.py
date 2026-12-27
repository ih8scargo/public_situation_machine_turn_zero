"""Rehearse both public local fixtures offline in Chromium, without a product connection."""
from pathlib import Path
import json, os, shutil, subprocess, sys
from playwright.sync_api import sync_playwright
root=Path(__file__).resolve().parent
html=(root/'study.html').read_text()
native=json.loads((root/'witness.json').read_text())
derived=json.loads(subprocess.check_output([sys.executable,root/'solve.py'],text=True).splitlines()[-1])
with sync_playwright() as q:
    b=q.chromium.launch(executable_path=shutil.which(os.environ.get('CHROMIUM','chromium')),args=['--no-sandbox'])
    errors=[]
    for w in (1280,390,320):
        p=b.new_page(viewport={'width':w,'height':900},has_touch=w!=1280,reduced_motion='reduce')
        p.set_default_timeout(3000)
        p.on('pageerror',lambda e:errors.append(str(e)))
        p.route('**/*',lambda r:r.abort())
        p.set_content(html)
        assert p.evaluate('W')==native and p.evaluate('R')==derived
        def val(x='s'):return p.evaluate(x)
        def press(e):
            if isinstance(e,str):e=p.locator('#'+e)
            if w==320:e.press('Enter')
            elif w==390:e.tap()
            else:e.click()
        def tab(i):press(p.locator('nav button').nth(i))
        def action(i):press(p.locator('#controls button').nth(i))
        def fit():
            assert val('document.documentElement.scrollWidth<=innerWidth'),(w,val('s.page'))
            assert val('document.querySelectorAll("svg").length')==2
            assert not val('/NaN|undefined/.test(document.getElementById("plates").innerHTML)')
            assert val('valid(s)')
        assert val('s.whole')
        fit()
        for actor in ['local-a','local-b']:
            p.select_option('#owner',actor)
            before=val()
            assert before['owner']==actor and before['original']==native['owners'][actor]
            assert before['posture']=='seated'
            press('pose')
            assert val('s.posture')=='standing'
            stood=val()
            press('away')
            assert not p.locator('#plates').is_visible()
            for c in ('stale','foreign'):
                press(c)
                assert 'HELD' in p.inner_text('#notice') and val('parked')==stood
            press('resume')
            assert val()==stood
            for i in range(8):
                tab(i);fit()
                if i==0:
                    action(1);action(2);assert val('s.through && s.align===12')
                    action(2);action(1)
                    action(3);action(1);action(2)
                    assert val('s.unroll===0 && s.align===12')
                    action(1)
                    for _ in range(4):action(2)
                    assert val('proof.seat===1 && Math.abs(proof.point[1]+1.2)<1e-10')
                    action(2);action(0)
                if i==1:
                    for j in range(1,5):
                        action(0);assert val('s.orbit')==j
                    action(1);action(2)
                if i==3:
                    action(4);assert val('s.hub') and '1.785' in p.inner_text('#plates')
                    action(4);action(0);beforeCut=val()
                    assert 'Outside' in val('pick(1.97,4.5)') and val()==beforeCut
                    assert 'margin' in val('pick(1.13,3.55)') and val()==beforeCut
                    action(1);action(0)
                    reset=val()
                    for j in range(9):action(2)
                    assert val('s.target===0 && stack.length===9')
                    for _ in range(9):press('return')
                    assert val()==reset
                    if w!=320:
                        box=p.locator('#dial').bounding_box()
                        x,y=box['x']+box['width']*285/490,box['y']+box['height']*157/334
                        if w==390:
                            p.locator('#dial').scroll_into_view_if_needed()
                            box=p.locator('#dial').bounding_box()
                            p.touchscreen.tap(x,box['y']+box['height']*157/334)
                        else:p.mouse.click(x,y)
                        assert val('s.target')==2
                        action(3);assert val('s.page')==1
                        press('return');assert val()==reset
                if i==4:
                    action(0);assert '1.138165426' in p.inner_text('#notes')
                    action(0)
                if i==5:
                    action(0);assert val('s.reverse')
                    for _ in range(8):action(1)
                    for _ in range(10):action(2)
                    assert val('s.card===0 && s.room===0')
                if i==6:
                    for _ in range(4):
                        action(0)
                        assert val('proof.u13.id')=='inscription-letter-13'
                        assert val('document.querySelectorAll("#plates svg")[1].querySelector("circle").getAttribute("cx")')=='245'
                if i==7:
                    assert val('s.half')==(actor=='local-b')
                    action(0);action(0)
                fit()
            for k in range(9):
                p.select_option('#target',str(k))
                previous=val();press('steer')
                assert val('s.target')==k and val('valid(s)')
                p.set_viewport_size({'width':w+37,'height':870})
                assert val('s.original')==before['original']
                p.set_viewport_size({'width':w,'height':900})
                press('return')
                assert val()==previous
            p.locator('details summary').first.click()
            if not val('document.querySelector("details").open'):p.locator('details summary').first.click()
            fit()
            assert val('s.line')==native['inscription'] and val('s.original')==before['original']
            assert val('stack.length')==0
            print(w,actor,'passed · stand, away, refuse, resume, eight pages, nine targets and reverse')
        p.select_option('#owner','local-a')
        assert val('s.original')==native['owners']['local-a']
        p.close()
    b.close()
    assert not errors,errors
print('No page errors. No connected authorization or feedback device was tested.')
