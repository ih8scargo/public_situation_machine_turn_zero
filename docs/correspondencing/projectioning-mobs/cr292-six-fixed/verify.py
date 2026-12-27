"""Reproduce after solve.py. Requires Playwright, Chromium and Poppler."""
from pathlib import Path
import subprocess,sys
from playwright.sync_api import sync_playwright
root=Path(__file__).resolve().parent
out=Path(sys.argv[1]).resolve()
html=(root/'study.html').read_text()
assert html==(root/'plate.html').read_text().replace('/*DATA*/',(out/'geometry.json').read_text())
assert isinstance(__import__('json').loads((out/'geometry.json').read_text())['full']['remainder'],str)
errors=[];sheets=[]
with sync_playwright() as pw:
    b=pw.chromium.launch(executable_path='/usr/bin/chromium',args=['--no-sandbox'])
    p=b.new_page(viewport={'width':1460,'height':1060},has_touch=True)
    p.on('pageerror',lambda e:errors.append(str(e)))
    p.route('**/*',lambda r:r.fulfill(content_type='text/html',body=html))
    p.goto('http://127.0.0.1/study.html')
    assert not errors,errors
    for i,(page,angle,chart) in enumerate([(0,0,0),(0,45,0),(0,90,1),(1,45,0),(1,90,1),(2,0,0),(2,90,1),(3,0,0),(4,0,0),(5,0,1),(6,0,0),(6,0,1),(1,6,0),(1,7,0)]):
        p.evaluate('([page,angle,chart])=>{Object.assign(v,{page,idx:D.phases.findIndex(x=>x.angle===angle),chart});draw()}',[page,angle,chart])
        assert not errors,errors
        f=out/('section-%02d.pdf'%(i+1));sheets.append(f)
        p.pdf(path=str(f),print_background=True,prefer_css_page_size=True)
        print(f.name,page,angle,chart)
    for f in sheets:
        assert int(subprocess.check_output(['pdfinfo',str(f)],text=True).split('Pages:')[1].split()[0])==1,f
    subprocess.run(['pdfunite',*map(str,sheets),str(out/'Pivot.pdf')],check=True)
    for chart in (1,0):
        p.select_option('#chart',index=chart)
        p.click('#cancel');p.click('#v0')
        fixed=p.evaluate('JSON.stringify([D.author,D.R,D.seat,D.camera,D.eye,D.here,D.post,D.arc,D.u13])')
        for i in range(2):
            for btn,k in [('go',45),('go',90),('reverse',45),('reverse',0)]:
                p.click('#'+btn)
                assert p.evaluate('f.angle')==k
                assert p.evaluate('JSON.stringify([D.author,D.R,D.seat,D.camera,D.eye,D.here,D.post,D.arc,D.u13])')==fixed
        p.click('#go');p.click('#v3');p.select_option('#station',index=5);p.click('#keep')
        orig=p.evaluate('v')
        p.click('#go');p.click('#v4');p.fill('#custom','-0.01871983')
        assert 'arithmetic only' in p.inner_text('#mirror')
        p.click('#cancel');p.click('#back');assert p.evaluate('v')==orig
        p.reload();assert p.evaluate('v')==orig and p.evaluate('document.activeElement.id')=='station'
        p.click('#cancel');assert p.evaluate('f.angle')==0
    runs=p.evaluate("""()=>{
      let count=0
      for(let chart of [0,1])for(let idx=0;idx<D.phases.length;idx++)for(let page=0;page<7;page++){
        Object.assign(v,{chart,idx,page}); draw()
        if(main.innerHTML.includes('NaN')||main.innerHTML.includes('undefined')||document.querySelectorAll('svg').length!==(page===6?0:2)||f.angle!==D.phases[idx].angle)throw Error('render')
        count++
      }
      for(let station=0;station<13;station++)for(let page of [3,6]){
        Object.assign(v,{station,page});draw()
        if(document.querySelector('tr.on td').textContent!=station+20)throw Error('wrong row')
      }
      return count}""")
    p.set_viewport_size({'width':390,'height':915})
    for i in range(7):
        p.tap('#v'+str(i));assert p.evaluate('document.body.scrollWidth<=innerWidth')
    p.focus('#cancel');p.keyboard.press('Enter');p.focus('#go');p.keyboard.press('Enter')
    assert p.evaluate('f.angle')==45
    assert not errors,errors
    print('Passed',runs,'pose/chart/regard combinations, all 13 addresses, 14 single sheets, repeat, cancel, restore, reload, focus, touch and keyboard')
    b.close()
