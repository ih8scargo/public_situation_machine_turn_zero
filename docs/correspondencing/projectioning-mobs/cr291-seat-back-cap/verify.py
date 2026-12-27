"""Replay the native-derived comparison and print sheets offline. Requires Chromium and Python Playwright."""
import sys,json,subprocess,csv
from pathlib import Path
from playwright.sync_api import sync_playwright
src=Path(__file__).resolve().parent
out=Path(sys.argv[1]).resolve()
subprocess.run([sys.executable,'-B',str(src/'solve.py'),str(out)],check=True)
html=(src/'scope.html').read_text().replace('/*DATA*/',(out/'plate.json').read_text())
(out/'CAP.html').write_text(html)
err=[]
with sync_playwright() as pw:
    browser=pw.chromium.launch(executable_path='/usr/bin/chromium',args=['--no-sandbox'])
    p=browser.new_page(viewport=dict(width=1450,height=1050),has_touch=True)
    p.on('pageerror',lambda e:err.append(str(e)))
    p.route('**/*',lambda r:r.fulfill(content_type='text/html',body=html))
    p.goto('http://127.0.0.1/CAP.html')
    assert not err,err
    def sheet(name,**changes):
        p.evaluate('(s)=>{v={...defaults,...s};draw()}',changes)
        assert not err,err
        assert p.locator('svg').count()==2
        p.pdf(path=str(out/(name+'.pdf')),prefer_css_page_size=True,print_background=True)
        print(name,p.inner_text('#head'))
    sheet('01-FIVE')
    sheet('02-SIX',door=5,pocket=1,chart=1,rev=True)
    sheet('03-UP',trial=2)
    sheet('04-Reaim',trial=3)
    sheet('05-Phases',page=1)
    sheet('06-Sector',page=2)
    sheet('07-Letter',page=3)
    sheet('08-Rims',page=4)
    sheet('09-Trailing',page=4,letter=7,rim=1)
    sheet('10-FOUR',page=5)
    p.click('#tab0')
    for ch in [1,0]:
        p.select_option('#chart',index=ch)
        p.select_option('#door',index=5)
        p.select_option('#pocket',index=1)
        p.select_option('#trial',index=3)
        p.click('#keep')
        x=p.evaluate('[v,D.held]')
        for pair in [('door','trial'),('trial','door'),('pocket','trial'),('trial','pocket')]:
            for k in pair:p.select_option('#'+k,index=0)
            p.click('#back')
            assert p.evaluate('[v,D.held]')==x and p.evaluate('document.activeElement.id')=='trial'
        p.reload()
        assert p.evaluate('[v,D.held]')==x and p.evaluate('document.activeElement.id')=='trial'
        p.click('#withdraw')
        assert p.evaluate('v.trial==0')
        p.click('#reset')
        assert p.evaluate('v.door===4&&v.pocket===0')
        p.click('#back')
        assert p.evaluate('[v,D.held]')==x
    p.set_viewport_size(dict(width=390,height=900))
    for i in range(6):
        p.tap('#tab'+str(i))
        assert p.evaluate('document.body.scrollWidth<=innerWidth')
    p.focus('#tab0')
    p.keyboard.press('Enter')
    assert p.evaluate('v.page')==0
    p.set_viewport_size(dict(width=1450,height=1050))
    actual=p.evaluate("""()=>{
      let a=[]
      for(let chart of [0,1])for(let door=0;door<8;door++)for(let pocket=0;pocket<2;pocket++)for(let trial=0;trial<7;trial++)for(let rev of [false,true]){
        v={...defaults,door,pocket,trial,rev,chart};draw()
        const x=course()
        a.push([door,pocket,trial,chart,rev,x.L,x.hits])
      }
      for(let i=0;i<25;i++)for(let res of [0,1])for(let rim of [1,0]){v={...defaults,page:4,letter:i,res,rim};draw()}
      for(let station=0;station<5;station++){v={...defaults,page:2,station};draw()}
      return a}""")
    rows=list(csv.DictReader((out/'Courses.csv').open()))
    for i,j,m,ch,rev,length,hits in actual:
        subset=[r for r in rows if int(r['door'])==i+1 and int(r['pocket'])==j+1 and r['observer']==['Eye','UP .10','UP .13','Return .13','Return .20','Light','TABLE'][m] and r['chart']=='AB'[ch] and r['thing']]
        assert len(hits)==len(subset)
        for h,r in zip(hits,subset[::-1] if rev else subset):
            assert r['thing']==h['k']
            t=float(r['near']);s=float(r['far'])
            assert max(abs(a-b) for a,b in zip(h['t'],[length-s,length-t] if rev else [t,s]))<1e-9
    assert not err,err
    print('Chromium courses',len(actual),'rim views',100,'five stations and two chart starts passed')
    browser.close()
sheets=sorted(out.glob('[0-9][0-9]-*.pdf'))
assert len(sheets)==10
for f in sheets:
    assert int(subprocess.check_output(['pdfinfo',str(f)],text=True).split('Pages:')[1].split()[0])==1,f
subprocess.run(['pdfunite',*map(str,sheets),str(out/'Through-SIX.pdf')],check=True)
