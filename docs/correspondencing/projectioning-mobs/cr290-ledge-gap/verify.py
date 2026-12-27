"""Rebuild sheet and check sight, inverse, projection, input and print offline."""
import csv,json,sys,re,shutil,subprocess
from pathlib import Path
sys.dont_write_bytecode=True
from sweep import result,D,project,views,axis,close,point,alpha,arc,contact,hmin,exit_h,nearest,rise,pan,eq,sight,V,B,cut,R
from playwright.sync_api import sync_playwright
root=Path(__file__).resolve().parent
out=Path(sys.argv[1] if len(sys.argv)>1 else '.')
data=json.loads(result(out))
html=(root/'plate.md').read_text().split('````html\n')[1].split('\n````')[0]+'\n'
assert json.loads(html.split('const data=')[1].split(',D=data.d')[0])==data
(out/'Ledge.html').write_text(html)
for filename,number in [('Sight',1144),('Approaches',176),('Gallery',32)]:
    assert len(list(csv.DictReader((out/(filename+'.csv')).open())))==number
for q in [V(data['fixed'][k]) for k in ('L','R')]:
    assert not project('Lip',q)[-1]
assert project('Under',V(data['fixed']['R']))[-1][0][2]=='W02'
assert not project('Under',V(data['fixed']['L']))[-1]
assert not project('Lip',point(.65,.24))[-1]
assert not project('Lip',arc(alpha))[-1]
assert project('Lip',rise(1.49))[-1]
assert not project('Under',rise(1.49))[-1]
assert not project('Lip',V([5.,3.,-3.]))[3]
assert not project('Lip',V([3.,3.,-1.]))[3]
close(nearest(rise(contact)),cut[3])
assert contact<hmin<exit_h
close(V(data['fixed']['P']),D['purchase']['A']['held']['point'])
for k in views:
    for q in data['stops']:
        p=V(q['p'])
        x,y,z,inside,hits=project(k,p)
        assert inside
        if k=='Lip':close([x,y,z],[p[0]-3,p[1]-1.8,-1.2-p[2]])
        if hits:
            o=p-z*views[k][1]
            back={label:(a,b) for a,b,label in sight(p,o)}
            for a,b,label in hits:close(back[label],[1-b,1-a])
with sync_playwright() as pw:
    browser=pw.chromium.launch(executable_path=shutil.which('chromium'),args=['--no-sandbox'])
    for mode,width in [('pointer',1440),('keyboard',810),('touch',390)]:
        f=browser.new_page(viewport={'width':width,'height':960},has_touch=mode=='touch',offline=True)
        errors=[]
        f.on('pageerror',lambda e:errors.append(str(e)))
        f.set_content(html)
        def read():return f.locator('#read').inner_text()
        def hit(k):
            el=f.locator('#'+k)
            if mode=='touch':el.tap()
            elif mode=='keyboard':el.press('Enter')
            else:el.click()
            assert el.evaluate('e=>e===document.activeElement'),k
            assert f.evaluate('document.documentElement.scrollWidth<=innerWidth')
        def save(name):
            pdf=out/(name+'.pdf')
            f.pdf(path=pdf,print_background=True,prefer_css_page_size=True)
            assert re.search(r'Pages: +1\b',subprocess.check_output(['pdfinfo',pdf],text=True))
            (out/(name+'.svg')).write_text(f.locator('svg').evaluate('e=>new XMLSerializer().serializeToString(e)'))
        assert f.locator('[role=status]').count()==1 and f.locator('svg').count()==1
        initial=read()
        if mode=='pointer':
            save('Ledge')
            f.evaluate("document.querySelectorAll('details').forEach(d=>d.open=true)")
            (out/'Ledge.txt').write_text('\n\n'.join(f.locator('h1,main>p,#read,.notes>div,details').all_inner_texts())+'\n')
            f.evaluate("document.querySelectorAll('details').forEach(d=>d.open=false)")
        hit('under')
        assert 'R behind W02' in read()
        hit('zoom')
        hit('chart')
        assert '· B ·' in read() and f.locator('#figure.big').count()==1
        for i,pose in enumerate(data['stops']):
            f.select_option('#pose',str(i))
            assert f.evaluate('i')==i
            close(f.evaluate('signed(st[i].p)'),B(pose['p']))
            if i==6:assert 'First contact' in read() and 'O in sight' in read()
            assert f.evaluate("""[...document.querySelectorAll('svg text')].every(t=>{let q=t.getBBox();return q.x>=0&&q.y>=0&&q.x+q.width<=1490&&q.y+q.height<=696})""")
        hit('home')
        assert f.evaluate('i===0&&ch==="A"&&v===0&&!zoom')
        assert read().endswith(initial)
        f.select_option('#pose','4')
        assert 'behind W' in read()
        hit('under')
        assert 'O in sight' in read()
        hit('prev')
        hit('next')
        f.select_option('#pose','6')
        if mode=='pointer':save('Contact')
        hit('chart')
        hit('home')
        assert f.evaluate('i===0&&ch==="A"&&v===0&&!zoom')
        assert not errors,errors
        print(mode,width,browser.version,'passed')
        f.close()
    browser.close()
print('Both starts, first stock, passage refusals, same pose, signed inverse and single-page prints passed')

