"""From the repository root at the sealed revision. Isolated JS consumer, no HTTP or shared session."""
from pathlib import Path
from tempfile import TemporaryDirectory
import json, sys, subprocess, shutil
from playwright.sync_api import sync_playwright
site=Path(__file__).resolve().parent
w=json.loads((site/'witness.json').read_text())
if len(sys.argv)>1:
    assert w==json.loads(Path(sys.argv[1]).read_text())
with TemporaryDirectory() as name:
    dst=Path(name)
    for file,arg in [('solve.py',dst/'dial.json'),('plates.py',dst)]:
        subprocess.run([sys.executable,str(site/file),str(arg)],check=True)
    for f in ['dial.json','dial.svg','quarter.svg','section.svg','return.svg']:
        assert (dst/f).read_bytes()==(site/f).read_bytes(),f
print('Independent replay matches the numerical register & all four plates')
live=Path('lib/public_situation_machine_turn_zero_web/live')
ordinary=(live/'at_rest_live_ordinary.html.heex').read_text()
cards=(live/'at_rest_live_encompassing.html.heex').read_text()
btn='<button id="ninth-course-seventh-pivot">'+cards.split('id="ninth-course-seventh-pivot">',1)[1].split('</button>',1)[0]+'</button>'
markup='<details id="at-rest-seventh-pivot">'+ordinary.split('data-reference={@seventh_pivot_reference}>',1)[1].split('<details :if={@succession} id="at-rest-rugging"',1)[0]
js=Path('assets/js/at-rest-seventh-pivot.js').read_text()
# Only substitute the module export. The consumer, field labels and arithmetic are unchanged.
with sync_playwright() as pw:
    browser=pw.chromium.launch(executable_path=shutil.which('chromium'),args=['--no-sandbox'])
    print('Chromium',browser.version)
    for width,how in [(1280,'click'),(740,'press'),(360,'tap')]:
        page=browser.new_page(viewport={'width':width,'height':850},has_touch=how=='tap',reduced_motion='reduce')
        page.set_default_timeout(3500)
        errors=[]
        page.on('pageerror',lambda e:errors.append(str(e)))
        page.set_content(btn+markup)
        page.add_script_tag(content=js.replace('export class SeventhPivot','window.SeventhPivot=class SeventhPivot'))
        page.evaluate("""ref=>{
          const el=document.querySelector('#at-rest-seventh-pivot')
          el.dataset.reference=JSON.stringify(ref)
          window.a={context:{scope:'local-a',geometry_revision:1,receiver_revision:1},
            model:{view:{angle:17,zoom:2,center:{p:[2,3,5],clone(){return {p:[...this.p]}},copy(v){this.p=[...v.p]}}}},
            listen:(el,ev,fn)=>el.addEventListener(ev,fn),invalidate(){},
            viewFrom(eye,target){this.model.view.center.p=[...target];this.model.view.angle=71}}
          window.reader=new SeventhPivot(a,el,document.querySelector('button'))
        }""",w['pivot'])
        def use(sel):
            z=page.locator(sel)
            if how=='press':z.press('Enter')
            elif how=='tap':z.tap()
            else:z.click()
        button='#ninth-course-seventh-pivot'
        act=lambda k:use('[data-sp-action="'+k+'"]')
        field=lambda name:page.locator('[data-sp-'+name+']')
        pose=lambda:page.evaluate('a.model.view')
        prior=pose()
        def aim():
            use(button)
            field('chart').select_option(chart)
            act('six')
            assert pose()['center']['p']==w['centers'][22]
        def cancel():
            act('cancel')
            assert page.evaluate('reader.step===0 && document.activeElement.id==="ninth-course-seventh-pivot"')
        for chart in 'AB':
            for repeat in range(2):
                aim()
                for k,deg in zip(['reverse','advance','advance','advance','reverse','reverse'],[0,45,90,90,45,0]):
                    act(k)
                    status=field('status').text_content()
                    assert f'Chart {chart} · SEVENTH {deg}°' in status and 'Mounted receiver held' in status
                    assert ('interferes at 24' in status)==bool(deg)
                    details=field('stations').text_content()
                    assert all(f'Station {i} ·' in details for i in range(24,29))
                    if deg==90:assert '4.10548544355' in details
                if repeat:act('advance')
                cancel()
                assert pose()==prior
        page.locator('#at-rest-seventh-pivot details summary').click()
        for tail in ['1','2']:
            field('decimal').fill('1.27500000000000000'+tail)
            page.set_viewport_size({'width':width+int(tail),'height':800})
            assert '0.00000000000000000'+tail+' EX-TENT' in field('remainder').text_content()
        field('decimal').fill('1.0e3')
        assert 'Enter a signed decimal' in field('remainder').text_content()
        for change in ["a.context.scope='local-b'","a.context.geometry_revision++","a.context.receiver_revision++","a.context=null"]:
            aim()
            before=pose()
            page.evaluate(change)
            cancel()
            assert 'Recover the originating owner' in field('status').text_content() and pose()==before
            page.evaluate("""()=>{a.context={scope:'local-a',geometry_revision:1,receiver_revision:1}
                a.model.view.center.p=[2,3,5];a.model.view.angle=17}""")
        # Direct Understage opening without a Cards invoker. Report actual focus separately.
        act('six');act('advance');act('cancel')
        assert pose()==prior
        focus=page.evaluate("document.activeElement.dataset.spAction||document.activeElement.tagName")
        assert not errors,errors
        print(width,how,'A/B x 2, pose, focus from Cards, precision, four source refusals passed. Direct Cancel focus:',focus)
        page.close()
    browser.close()
