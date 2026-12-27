"""Exercise the exact self-contained drawing without a server. Requires Python Playwright."""
from pathlib import Path
import os,json
from playwright.sync_api import sync_playwright

root=Path(__file__).resolve().parent
html=(root/'study.html').read_text()
expected=json.loads((root/'witness.json').read_text())
url='https://station26.invalid/public-drawing'
with sync_playwright() as pw:
    browser=pw.chromium.launch(executable_path=os.environ.get('CHROMIUM','/usr/bin/chromium'),args=['--no-sandbox'])
    errors=[]
    def page(width,touch):
        p=browser.new_page(has_touch=touch,viewport={'width':width,'height':930})
        p.set_default_timeout(3500)
        p.on('pageerror',lambda e:errors.append(str(e)))
        def local(route):
            if route.request.url!=url:
                errors.append(route.request.url)
                return route.abort()
            route.fulfill(content_type='text/html',body=html)
        p.route('**/*',local);p.goto(url)
        return p
    p=page(1140,False);ev=p.evaluate
    def get(id):return p.locator('#'+id)
    def click(id):get(id).press('Enter')
    def select(id,value):get(id).select_option(str(value))
    def status():return get('status').inner_text()
    def valid():
        assert ev('validView(s)&&$("plots").childElementCount===3&&!/NaN|undefined|Infinity/.test($("plots").innerHTML+$("facts").textContent)')
        assert ev('JSON.stringify(W.compare)')==held
    assert ev('W')==expected
    held=ev('JSON.stringify(W.compare)')
    for chart in ['A','B']:
        click('home');select('chart',chart)
        for mode in ['Placed','Civic']:
            select('mode',mode)
            for i in [8,11,16,23]:
                select('letter',i);valid()
                assert ('I'+str(i)+' belongs') in status()
                a=ev('data.sourcePlaneA.gap');assert abs(a-(.8713408778475663 if mode=='Placed' else -.9053559326390332))<1e-12
        for i in range(1,6):
            click('visitWord');assert ev('s.visit')==i%5;valid()
        for x in ['wrong','swap','repeat','refuse']:
            click(x);assert 'Refused' in status();valid()
        click('restore');assert 'original' in get('legend').inner_text();valid()
        click('page1')
        for i in [8,11,16,17,18,19,23]:
            select('letter',i)
            for d in [2,4,8]:
                select('div',d)
                for face in ['front','rear']:
                    select('face',face);valid();assert ev('data.inverseResidual')<1e-10
                click('inspectSide');valid()
                assert ('passes' in status())==bool(ev('row(s.letter).accepted.length'))
        click('overlay');assert 'comparison only' in status().lower()
        click('page2')
        click('eCourse');assert 'Prepared E' in status();valid()
        click('twoSix');assert 'gap 2.4' in status();valid()
        click('page2')
        for k in range(20,33):
            select('station',k);valid();assert ev('data.sample')==(48-3*(k-24) if 24<=k<=28 else None)
        select('station',26);click('i8');assert ev('data.sample')==45
        click('i8');assert ev('data.sample')==42
        click('limit');assert 'Refused' in status()
        click('page3')
        for travel in range(3):
            select('travel',travel)
            for key,values in [('table',[-45,45,0]),('seat',[15,45,0]),('wrist',[-9,9,0])]:
                for v in values:
                    select(key,v);valid()
                    assert ev('data.inversePivot<1e-10 && dist(data.fixedCamera,pt([6,6,-2]))<1e-10')
        click('camera');assert 'Refused' in status()
        click('page4');click('gallery');valid()
        for door in [5,6]:
            select('door',door)
            for pocket in [1,2]:
                select('pk',pocket)
                for mode in ['Fixed X','Bearing']:
                    select('op',mode)
                    for depth in [34,36,38,39,40]:
                        select('depth',depth);valid();assert ev('data.residual<1e-10')
                        assert 'missed' in status()
                    click('returnCap');click('keep')
                    old=ev('data')
                    for j in range(3):
                        click('closeCap');click('closeCap')
                        assert ev('s.depth===38')
                        click('returnCap');assert ev('data')==old
                    click('closeCap');click('cancel');assert ev('data')==old
        click('page5');assert ev('data.scalarPixels')=='5.04'
        click('near');assert ev('data.samePixel&&!data.sameInput')
        click('tiny');assert ev('data.scalarPixels')=='0.00000056'
        click('keep');click('same');assert ev('data.sameInput')
        p.reload();assert ev('data.raw')==['0.02000001','0.02000002']
        for x,y,dist in [('1.2300000000000001','1.2300000000000002','0.0000000000000001'),('-0.21','0.409','0.619'),('-1.05','-1.025','0.025'),('0.30','0.3','0'),('0','4','4')]:
            get('a').fill(x);get('z').fill(y);click('apply')
            assert ev('data.separation')==dist
            for width in [112,224,448,896]:
                select('width',width);valid()
                click('reverse');click('reverse');assert ev('data.raw')==[x,y]
        get('a').fill('5.2');click('apply');assert 'Refused' in status()
        click('cancel');assert ev('data.raw')==['0.02000001','0.02000002']
        click('home');p.reload();assert ev('s.page===0&&s.letter===8&&kept===null')
    for width in [320,390,768,1220]:
        p.set_viewport_size({'width':width,'height':910})
        for j in range(6):
            get('page'+str(j)).click();valid()
            assert ev('document.documentElement.scrollWidth<=innerWidth'),(width,j)
    phone=page(360,True)
    for x in ['page4','closeCap','keep','returnCap','cancel']:phone.locator('#'+x).tap()
    assert phone.evaluate('s.depth===38&&s.page===4')
    assert not errors,errors
    browser.close()
    print('Both charts, source identity, ordered rims, refusal, pivots, 80 CAP comparisons, cancellation, reload, pixel precision, keyboard, pointer, emulated touch and four widths passed.')
