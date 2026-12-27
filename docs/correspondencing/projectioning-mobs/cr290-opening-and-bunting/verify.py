"""Run with Python 3, Playwright, Chromium and Poppler. No network or appliance required."""
from pathlib import Path
from math import dist, sin, cos, pi, hypot
import json,sys,shutil,subprocess,re
from playwright.sync_api import sync_playwright
root=Path(__file__).resolve().parent
out=Path(sys.argv[1]) if len(sys.argv)>1 else Path.cwd()
out.mkdir(exist_ok=True,parents=True)
D=json.loads((root/'witness.json').read_text())
html=(root/'atlas.md').read_text().split('````html\n')[1].split('\n````')[0]+'\n'
assert __debug__ and json.loads(html.split('const D=',1)[1].split(', links=',1)[0])==D
(out/'Atlas.html').write_text(html)
def close(a,b,e=1e-10):
    assert (dist(a,b) if isinstance(a,(tuple,list)) else abs(a-b))<e,(a,b)
def mix(a,b,t):
    return [x+(y-x)*t for x,y in zip(a,b)]
def B(p):
    x,y,z=p
    return [x+3,z+5.02,.4-y]
def A(p):
    x,y,z=p
    return [x-3,.4-z,y-5.02]
letters=D['letters']
assert ''.join(x['glyph'] for x in letters)=='THEPUBLICSITUATIONMACHINE'
coil=D['coil']
lengths=[dist(a,b) for a,b in zip(coil,coil[1:])]
total=sum(lengths)
close(total,14.214012619926505)
assert len(coil)==145 and max(lengths)-min(lengths)<1e-13
for i,r in enumerate(letters):
    assert r['id']=='inscription-letter-'+str(i+1)
    close(r['interval'],[i/25,(i+1)/25])
    if i:
        for key in ['xyz','placed']:
            close(letters[i-1][key][-1],r[key][0])
    for j,p in enumerate(r['placed']):
        t=144*(i+j/8)/25
        k=min(143,int(t))
        close(p,mix(coil[k],coil[k+1],t-k))
    if i<9:
        for j,p in enumerate(r['xyz']):
            theta=(8*i+j)*pi/144
            close(p,[1.6*sin(theta),0,1.6*(1-cos(theta))])
            close(r['tangents'][j],[cos(theta),0,sin(theta)])
for i,j,l in [(0,3,.837741427),(3,9,1.675482854),(0,9,2.513224280)]:
    length=sum(dist(a,b) for r in letters[i:j] for a,b in zip(r['xyz'],r['xyz'][1:]))
    close(l,length,5e-10)
    print(i+1,j,length)
assert D['eligible']==[2]+7*[0] and len(D['gallery'])==8
assert all(r['installed']=='unbound' and r['id'] in html for r in D['holds']) and len(D['holds'])==5
assert D['gauge']['actual_return']['finite_line'] is D['gauge']['maximum_projectioning_height'] is None
assert [r['inside'] for r in D['boundaries']]==[False,False,True,False,False]
for ch,frame in D['charts'].items():
    sign=B if ch=='B' else lambda p:p
    x=frame['crosswalk']
    u=x['u13']
    close(u['point'],sign(coil[72]))
    assert u['prepared_next']['dense_sample']==72 and u['prepared_next']['index']==2
    close(u['prepared_next']['point'],u['point'])
    close(u['native_return'],coil[72])
    assert u['mounted'] is None
    for t in x['compression_at_u13']:
        close(t['return'],u['point'])
        close(dist(t['current'],t['original']),1.5*(1-t['fraction']))
    n=x['n18']
    assert n['leading']['dense_segment']==[97,98] and n['trailing']['dense_segment']==[103,104]
    close(n['trailing']['point'],n['m19']['point'])
    close(n['leading']['segment_parameter'],.92)
    close(n['trailing']['segment_parameter'],.68)
    c,f,b=frame['rims']
    close(f['rim_center'],b['rim_center'])
    close(dist(f['point'],b['point']),.022277571533675)
    for r in frame['rims']:
        close(r['point'],[x+.5*n for x,n in zip(r['rim_center'],r['ribbon_normal'])])
        close(r['point'],mix(*r['ordered_rim_edge'],.5))
        close(r['point'],sign(r['native_return']))
        close(A(B(r['point'])),r['point'])
        close(B(A(r['point'])),r['point'])
    g=frame['aperture']
    for k,p,a in [('forward',g['approach'],.6),('reverse',g['approach'][::-1],.4)]:
        close(g[k]['parameter'],a)
        close(g[k]['point'],mix(*p,a))
        close(g[k]['point'],sign([15,3,0]))
        close(g[k]['uv'],[.5,.5])
    for i,r in enumerate(frame['lines']):
        close(r['q'],[.075,-.025+i/920,0])
        close(r['distance'],dist([.0375,-.02,0],r['q']))
        close(dist(r['views'][2]['canvas'],r['views'][3]['canvas']),[1.324398,1.336899,1.350093][i],5e-7)
    for i,w in enumerate(frame['walls']):
        assert w['hinge'] is None
        p,q,h=[w['centers'][k] for k in (8,9,13)]
        close(dist(p,h),2**.5*cos(i*pi/12))
        close(dist(p,q)+dist(q,h),2)
        close(dist(p,w['corner'])+dist(w['corner'],h),2**.5)
    for j in D['gallery']:
        assert j['mounted'] is None and len(j['pockets'])==2
        for num,p in enumerate(j['pockets']):
            close(p['inverse_residual'],0)
            assert (not p['optics'][ch]['directedReceiving'])==(j['door'] in ['ROOMING/02','ROOMING/03'] and num==0)
            assert (p['shell_margin']<0)==(j['door']=='ROOMING/04' and num==1)
    for t in frame['traces']:
        assert len(t['cuts'])==7
        for f,r in t['cuts'].values():
            if 'parameter' in f:
                close(f['parameter']+r['parameter'],1)
                close(f['point'],r['point'])
                close(f['point'],mix(t['origin'],t['target'],f['parameter']))
            else: assert f['status']==r['status']=='parallel_or_coplanar'
print('Both charts, 25 Letter intervals, 225 transport samples, 168 directed readings and 16 survey addresses passed')
with sync_playwright() as driver:
    browser=driver.chromium.launch(executable_path=shutil.which('chromium'),args=['--no-sandbox'])
    for mode,width in [('pointer',1350),('keyboard',860),('touch',390)]:
        f=browser.new_page(viewport=dict(width=width,height=990),offline=True,has_touch=mode=='touch')
        f.set_default_timeout(2200)
        errors=[]
        f.on('pageerror',lambda e: errors.append(str(e)))
        f.set_content(html)
        def hit(k):
            loc=f.locator('#'+k)
            if mode=='touch': loc.tap()
            elif mode=='keyboard': loc.press('Enter')
            else: loc.click()
            assert loc.evaluate('el=>document.activeElement===el'),k
        def read(i): return f.locator('#out'+str(i)).text_content()
        def choose(k,v): f.select_option('#'+k,str(v))
        def fits():
            assert f.evaluate('document.documentElement.scrollWidth<=innerWidth')
            assert not f.evaluate("""[...document.querySelectorAll('svg text')].filter(x=>{let a=x.getBBox();return a.x<0||a.y<0||a.x+a.width>1200||a.y+a.height>390}).map(x=>x.textContent)""")
        assert f.locator('svg').count()==8
        fits()
        if mode=='pointer':
            f.pdf(path=out/'Atlas.pdf',print_background=True,prefer_css_page_size=True)
            for i in [1,2,3]: f.locator('#p'+str(i)).screenshot(path=out/('plate'+str(i)+'.png'))
        f.locator('nav a').nth(2).click()
        for ch in 'ABA':
            choose('chart',ch)
            hit('seam')
            assert 'N18' in read(2)
            hit('compress')
            assert 'image' in read(2)
            hit('compress')
            hit('wide')
            assert 'Refused' in read(3)
            hit('turn')
            hit('unturn')
            choose('rot',90)
            hit('wide')
            assert 'clears' in read(3)
            choose('ray','light')
            assert 'No finite' in read(5)
            choose('aim','upper')
            hit('rev')
            fits()
            hit('rev')
            choose('aim','monitor')
            choose('ray','eye')
            assert 'slate' in read(5)
            for p in ['1.336899','1.350093','1.336899','1.324398']:
                hit('next')
                assert p in read(6)
            hit('freeze')
            choose('sense',1)
            assert f.is_disabled('#next') and '0.037831865' in read(6)
            hit('order')
            hit('other')
            hit('fold')
            hit('reset')
            choose('door',4)
            assert 'shell limit' in read(7)
            choose('door',2)
            assert 'optical miss' in read(7) and 'survey' in read(7)
            fits()
        f.wait_for_timeout(240)
        assert f.locator('#say').text_content() and not errors,errors
        f.locator('#p7 .back a').first.click()
        assert f.evaluate('location.hash')=='#p0'
        print(mode,width,browser.version)
        f.close()
    browser.close()
info=subprocess.check_output(['pdfinfo',out/'Atlas.pdf'],text=True)
assert re.search('Pages: +8\\b',info)
print('8 printable plates')

