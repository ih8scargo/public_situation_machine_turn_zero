"""Offline check of source, controls and single-sheet print."""
from pathlib import Path
import csv,sys,json,shutil,re,subprocess
sys.dont_write_bytecode=True
from gallery import calc,compact,close,doors,D,V,norm
from playwright.sync_api import sync_playwright
root=Path(__file__).resolve().parent
out=Path(sys.argv[1] if len(sys.argv)>1 else '.')
data=calc(out)
html=(root/'plate.md').read_text().split('````html\n')[1].split('\n````')[0]+'\n'
assert html.split('const D=')[1].split(',G=D.doors')[0]==compact(data)
(out/'Gallery.html').write_text(html)
for name,n in [('Controls',48),('Corners',240),('Return',144),('Display',60),('Cameras',48),('Sweep',12)]:
    assert len(list(csv.DictReader((out/(name+'.csv')).open())))==n
for door in doors:
    reg=door['own_aperture']['table_camera']['A']
    assert reg['state']=='registered' and reg['installation']['receipt'] is None
    assert reg['id']=='invariant-table-camera'
    close(reg['mount']['origin'],D['camera'])
    assert norm(V(reg['mount']['origin'])-D['light'])>3.95
    for p in door['pockets']:
        close(p['inverse_residual'],0.)
        for side in 'AB':
            assert p['optics'][side]['directedReceiving']==(p['optics'][side]['projection']['receiving']['signed']<0)
            assert p['table_camera'][side]['aimed']['ray']['state']=='finite_hit'
with sync_playwright() as pw:
    b=pw.chromium.launch(executable_path=shutil.which('chromium'),args=['--no-sandbox'])
    for mode,width in [('pointer',1440),('keyboard',800),('touch',390)]:
        f=b.new_page(offline=True,has_touch=mode=='touch',viewport={'width':width,'height':955})
        f.set_default_timeout(4000)
        errors=[]
        f.on('pageerror',lambda e:errors.append(str(e)))
        f.set_content(html)
        def status():return f.locator('#read').inner_text()
        def hit(id):
            el=f.locator('#'+id)
            if mode=='touch':el.tap()
            elif mode=='keyboard':el.press('Enter')
            else:el.click()
            assert el.evaluate('e=>e===document.activeElement'),id
        def choose(id,i):
            f.locator('#'+id).select_option(index=i)
        def save(name):
            path=out/(name+'.pdf')
            f.pdf(path=path,print_background=True,prefer_css_page_size=True)
            assert re.search(r'Pages: +1\b',subprocess.check_output(['pdfinfo',path],text=True))
            (out/(name+'.svg')).write_text(f.locator('svg').evaluate('s=>new XMLSerializer().serializeToString(s)'))
        assert 'Door 02' in status() and f.locator('[role=status]').count()==1
        if mode=='pointer':
            save('Gallery')
            f.evaluate("document.querySelectorAll('details').forEach(d=>d.open=true);plot()")
            (out/'Gallery.txt').write_text('\n\n'.join(f.locator('h1,main>p,#read,.notes>div,details').all_inner_texts())+'\n')
            f.evaluate("document.querySelectorAll('details').forEach(d=>d.open=false)")
        choose('target',1)
        assert 'wrong side' in status()
        hit('swap')
        assert '0.00000000' in status() and 'mismatch' in status()
        hit('swap')
        choose('target',2)
        assert 'Monitor cuts earlier' in status()
        choose('ray',1)
        hit('chart')
        hit('zoom')
        hit('record')
        before=f.evaluate('JSON.stringify(a)')
        hit('home')
        hit('return')
        assert f.evaluate('JSON.stringify(a)')==before
        hit('home')
        for direction in [list(range(8)),list(reversed(range(8)))]:
            for k in direction:
                choose('door',k)
                assert f.evaluate('i=>a.i===i',k)
                assert f.evaluate("document.documentElement.scrollWidth<=innerWidth")
                assert f.evaluate("""[...document.querySelectorAll('svg text')].every(t=>{let r=t.getBBox();return r.x>=0&&r.y>=0&&r.x+r.width<=1510&&r.y+r.height<=780})""")
            hit('chart')
        choose('door',6)
        choose('ray',2)
        assert 'miss at u' in status()
        if mode=='pointer':save('Seven')
        hit('home')
        f.locator('#pixel summary').click()
        f.wait_for_function("document.getElementById('plot').clientWidth>0")
        f.evaluate('plot()')
        def display():return f.locator('#snap').inner_text()
        assert '1.232135' in display() and '1.324398' in display()
        hit('scale')
        assert '0.662199' in display()
        hit('fold')
        assert '1.324398' in display()
        choose('step',2)
        assert '0.037606339' in display()
        hit('scale')
        f.set_viewport_size({'width':620,'height':850})
        f.wait_for_function("document.getElementById('snap').textContent.includes('552 CSS')")
        assert '0.037606339' in display()
        assert not errors,errors
        print(mode,width,b.version,'passed')
        f.close()
    b.close()
print('All offline checks passed')

