"""Replay the native-derived comparison and print sheets offline. Requires Chromium and Python Playwright."""
import sys,json,subprocess,csv
from pathlib import Path
from playwright.sync_api import sync_playwright
src=Path(__file__).resolve().parent
out=Path(sys.argv[1]).resolve()
subprocess.run([sys.executable,'-B',str(src/'solve.py'),str(out)],check=True)
html=(src/'scope.html').read_text().replace('/*DATA*/',(out/'plate.json').read_text())
(out/'Hundredth.html').write_text(html)
err=[]
with sync_playwright() as pw:
    browser=pw.chromium.launch(executable_path='/usr/bin/chromium',args=['--no-sandbox'])
    p=browser.new_page(viewport=dict(width=1450,height=1050),has_touch=True)
    p.on('pageerror',lambda e:err.append(str(e)))
    p.route('**/*',lambda r:r.fulfill(content_type='text/html',body=html))
    p.goto('http://127.0.0.1/Hundredth.html')
    assert not err,err
    def sheet(name,**changes):
        p.evaluate('(s)=>{v={...defaults,...s};draw()}',changes)
        assert not err,err
        assert p.locator('svg').count()==2
        p.pdf(path=str(out/(name+'.pdf')),prefer_css_page_size=True,print_background=True)
        print(name,p.inner_text('#head'))
    sheet('19-Seam',page=14)
    sheet('13-Seat',page=9)
    sheet('14-Upper',page=10,level=2,chart=1)
    sheet('15-W',page=11)
    sheet('16-Trial',page=11,pitch=1)
    sheet('17-Pipe',page=12)
    sheet('18-Count',page=13,chart=1)
    sheet('01-Normal',stage=1)
    sheet('02-Oblique',stage=1,method=1,chart=1)
    sheet('03-Upper',page=1,door=0)
    sheet('04-SIX',page=1,rev=True,pocket=1)
    sheet('05-Raising',page=2)
    sheet('06-NINTH',page=3,confirm=True,stage=1)
    sheet('07-Fold',page=4)
    sheet('08-Closure',page=5)
    sheet('09-Sector',page=6)
    sheet('10-Letter',page=7)
    sheet('11-Leading',page=8)
    sheet('12-Trailing',page=8,rim=1)
    p.click('#reset')
    for ch in [1,0]:
        p.click('#tab3')
        p.select_option('#chart',index=ch)
        p.select_option('#door',index=0)
        p.select_option('#method',index=1)
        p.select_option('#depth',index=3)
        p.click('#screen')
        p.click('#resolve')
        p.click('#keep')
        x=p.evaluate('[v,D.held,selected()]')
        for pair in [('door','method'),('method','door')]:
            for k in pair:p.select_option('#'+k,index=int(k=='door'))
            p.click('#renew')
            p.click('#back')
            assert p.evaluate('[v,D.held,selected()]')==x and p.evaluate('document.activeElement.id')=='resolve'
        p.reload()
        assert p.evaluate('[v,D.held,selected()]')==x and p.evaluate('document.activeElement.id')=='resolve'
        p.click('#withdraw')
        assert p.evaluate('!v.confirm&&v.stage===0')
        p.click('#reset')
        assert p.evaluate('v.door===1&&v.pocket===0')
        p.click('#back')
        assert p.evaluate('[v,D.held,selected()]')==x
        p.click('#reset')
    p.set_viewport_size(dict(width=390,height=900))
    for i in range(15):
        p.tap('#tab'+str(i))
        assert p.evaluate('document.body.scrollWidth<=innerWidth')
    p.focus('#tab0')
    p.keyboard.press('Enter')
    assert p.evaluate('v.page')==0
    p.set_viewport_size(dict(width=1450,height=1050))
    actual=p.evaluate("""()=>{
      let a=[]
      for(let chart of [0,1])for(let door of [0,1])for(let pocket of [0,1]){
        for(let trial=0;trial<8;trial++)for(let rev of [false,true]){
          v={...defaults,page:1,door,pocket,trial,rev,chart};draw()
          let t=D.clearance[16*v.door+8*v.pocket+v.trial];if(document.querySelector('tr.pick td').textContent!==t.trial)throw Error('trial mismatch')
          a.push([door,pocket,trial,t.clearance,t.v,t.hit])
        }
        for(let method of [0,1]){
          v={...defaults,door,pocket,method,chart};draw()
          let x=JSON.stringify([selected(),D.held])
          for(let i=0;i<6;i++){
            $('resolve').click();$('resolve').click()
            if(selected()!==curr().end)throw Error('endpoint')
            $('renew').click();$('renew').click()
            if(JSON.stringify([selected(),D.held])!==x)throw Error('drift')
          }
        }
        for(let depth=0;depth<5;depth++)for(let page of [2,3]){v={...defaults,door,pocket,page,depth,chart,confirm:true};draw()}
      }
      for(let angle=0;angle<4;angle++){v={...defaults,page:4,angle};draw()}
      for(let i=0;i<25;i++)for(let res of [0,1])for(let rim of [1,0]){v={...defaults,page:8,letter:i,res,rim};draw()}
      for(let station=0;station<5;station++){v={...defaults,page:6,station};draw()}
      for(let chart of [0,1])for(let pipe=0;pipe<13;pipe++)for(let rev of [true,false]){v={...defaults,page:12,chart,pipe,rev};draw();if(document.querySelector('tr.pick td').textContent!=pipe+20)throw Error('address')}
      for(let chart of [0,1])for(let page of [9,10,11,13,14])for(let pitch=0;pitch<3;pitch++){v={...defaults,chart,page,pitch,level:pitch};draw()}
      return a}""")
    rows=list(csv.DictReader((out/'Clearance.csv').open()))
    for i,j,m,g,h,f in actual:
        r=rows[16*i+8*j+m]
        assert abs(float(r['clearance'])-g)<1e-10 and abs(float(r['v'])-h)<1e-10 and r['hit']==f
    assert not err,err
    print('Chromium courses',len(actual),'rim views',100,'five stations, 52 pipe reads and two chart starts passed')
    browser.close()
sheets=sorted(out.glob('[0-9][0-9]-*.pdf'))
assert len(sheets)==19
for f in sheets:
    assert int(subprocess.check_output(['pdfinfo',str(f)],text=True).split('Pages:')[1].split()[0])==1,f
subprocess.run(['pdfunite',*map(str,sheets),str(out/'From-39-to-38.pdf')],check=True)
