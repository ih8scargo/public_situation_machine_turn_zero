"""Station 26. Run python verify.py [output_directory] with assertions enabled."""
from collections import Counter, defaultdict
import json, math as m, shutil, sys
from pathlib import Path

root=Path(__file__).resolve().parent
out=Path(sys.argv[1]) if len(sys.argv)>1 else Path.cwd()
out.mkdir(exist_ok=True,parents=True)
D=json.loads((root/'witness.json').read_text())
A,B=(D['charts'][i] for i in 'AB')
assert __debug__ and D['owner_refusal'] and D['receipt'] is None
assert D['cell']=='EIGHT/3/1/4' and [D['held_chart'],D['trial_chart']]==['B','A']
def sub(a,b): return [x-y for x,y in zip(a,b)]
def add(a,b): return [x+y for x,y in zip(a,b)]
def mul(s,a): return [s*x for x in a]
def dot(a,b): return sum(x*y for x,y in zip(a,b))
def unit(a): return mul(1/m.hypot(*a),a)
def cross(a,b):
    return [a[i-2]*b[i-1]-a[i-1]*b[i-2] for i in range(3)]
def close(a,b,tol=1e-10):
    e=m.dist(a,b) if isinstance(a,(list,tuple)) else abs(a-b)
    assert e<tol,(a,b,e)
    return e
def transform(a):
    x,y,z=a
    return [x+3,z+5.02,.4-y]
def rotate(p,angle):
    a=m.radians(angle)
    k=unit([1,-1,0])
    x=sub(p,[0,4,0])
    y=add(mul(m.cos(a),x),mul(m.sin(a),cross(k,x)))
    return add([0,4,0],add(y,mul(dot(k,x)*(1-m.cos(a)),k)))
def center(i): return [i%4+.5,i//4+.5,0]
def number(i): return 1+i%4+4*(3-i//4)
def vertex(k): return [*map(int,k.split('/')[1:]),0]
def measure(p,q):
    x,y=p
    a,b=q
    return [(m.degrees(m.atan2(-y,x))+m.degrees(m.atan2(-b,a)))/2,
            -.080-.150*b/a,m.dist(p,q),m.hypot(37*(x-a)+14*(y-b),27*(y-b))]
def cut(face,p,q,v):
    a,b,c,d=face
    n=unit(cross(sub(b,a),sub(d,a)))
    direction=sub(q,p)
    den=dot(n,direction)
    if abs(den)<1e-12:
        assert v['status']=='parallel_or_coplanar'
        return
    t=dot(n,sub(a,p))/den
    h=add(p,mul(t,direction))
    close(t,v['parameter'])
    close(h,v['point'])
    uv=[dot(sub(h,a),sub(x,a))/m.dist(a,x)**2 for x in [b,d]]
    close(uv,v['uv'])
    gaps=[dot(n,cross(sub(y,x),sub(h,x))) for x,y in zip(face,[b,c,d,a])]
    inside=min(gaps)>1e-9
    assert inside==v['inside']
    status=('behind_origin' if t < -1e-9 else 'outside_face' if not inside
            else 'at_origin' if abs(t)<1e-9 else 'at_target' if abs(t-1)<1e-9
            else 'outside_segment' if t>1 else 'finite_prepared_cut')
    assert status==v['status'],(status,v)
def cuts(face,p,q,v):
    cut(face,p,q,v[0])
    cut(face,q,p,v[1])
    if 'parameter' in v[0]: close(v[0]['parameter']+v[1]['parameter'],1)
close(D['depths'],[.390,.395])
assert [x['inside'] for x in D['boundary']]==[False,False,True,False,False]
for v in D['boundary']:
    cut([[0,0,0],[1,0,0],[1,1,0],[0,1,0]],v['uv']+[1],v['uv']+[-1],v)
P=[.0375,-.020]
close(m.hypot(*P),.0425)
close(m.hypot(37*P[0]+14*P[1],27*P[1]),1.232135,5e-7)
targets=[[23.253718,-.03,.037831865,1.324398],[22.878439,-.032173913,.037703606,1.336899],[22.5,-.034347826,.037606339,1.350093]]
record={'status':'PRETEND','cells':{},'poses':{},'angles':{}}
for index,chart in enumerate((A,B)):
    name='AB'[index]
    for wi,w in enumerate(chart['walls']):
        angle=w['deg']
        assert angle==30*wi and w['hinge'] is None
        points={v['id']:v['point'] for v in w['vertices']}
        assert len(points)==25 and len(set(w['edges']))==40 and len(w['cells'])==16
        orig=w['origin']
        basis=w['basis']
        close(w['axis'],unit(sub(basis[0],basis[1])))
        errors=[]
        def check(p,s):
            moving=sum(p)>4
            uvw=[dot(sub(s,orig),k) for k in basis]
            close(uvw,rotate(p,angle if moving else 0))
            errors.append(close(p,rotate(uvw,-angle if moving else 0)))
        for k,s in points.items():
            check(vertex(k),s)
        for v,b in zip(A['walls'][wi]['vertices'],B['walls'][wi]['vertices']):
            close(transform(v['point']),b['point'])
        assert len([k for k in points if sum(vertex(k))==4])==5
        owners=defaultdict(list)
        sizes=Counter()
        for i,c in enumerate(w['cells']):
            p=center(i)
            key=c['id']
            assert key==f'square/{i%4}/{i//4}'
            check(p,c['center'])
            close(transform(A['walls'][wi]['cells'][i]['center']),B['walls'][wi]['cells'][i]['center'])
            assert c['side']==('split' if sum(p)==4 else 'moving' if sum(p)>4 else 'fixed')
            vs=c['vertices']
            assert len(vs)==len(c['edges'])==4
            for x,y,edge in zip(vs,vs[1:]+vs[:1],c['edges']):
                close(m.dist(points[x],points[y]),1)
                assert edge=='edge/'+'/'.join(sorted([x,y]))
                owners[edge].append(key)
            for f in c['patches']:
                ps=[points[k] for k in f['ordered_vertices']]
                sizes[len(ps)]+=1
                normal=unit(cross(sub(ps[1],ps[0]),sub(ps[-1],ps[0])))
                close(normal,f['normal'])
                close(normal,basis[2] if f['side']=='fixed' else sub(mul(m.cos(m.radians(angle)),basis[2]),mul(m.sin(m.radians(angle)),unit(add(*basis[:2])))))
            record['cells'][key]=dict(number=number(i),contrary=i+1,local=p,side=c['side'],mirror=number(15-i//4-4*(i%4)))
        assert sizes=={3:8,4:12}
        assert set(owners)==set(w['edges']) and Counter(map(len,owners.values()))=={1:16,2:24}
        record['shared_and_perimeter']=owners
        x,s,y=[w['cells'][i]['center'] for i in [8,9,13]]
        k=points['vertex/1/3']
        close(m.dist(x,s)+m.dist(s,y),2)
        close(m.dist(x,k)+m.dist(k,y),m.sqrt(2))
        close(m.dist(x,y),m.sqrt(2)*m.cos(m.radians(angle/2)))
        record['poses'][name+str(angle)]=dict(max_inverse=max(errors),through_six=[x,s,y],corner=k,chord=m.dist(x,y))
    card=chart['card']
    close(card['trial']['wrong_mate_residual'],targets[0][2],5e-10)
    close(card['residual'],0)
    for p,loc in [(card['point'],P),(card['trial']['point'],[.075,-.025]),(chart['alt']['trial']['point'],[.069,-.021])]:
        close([dot(sub(p,card['reference']),b) for b in card['face']['basis']],loc+[0])
    close(chart['alt']['line_comparison']['bisector'],22.5)
    close(chart['alt']['trial']['wrong_mate_residual'],.031515869,5e-10)
    for j,row in enumerate(chart['lines']):
        q=[.075,-.025+j/920]
        close(q+[0],row['q'])
        vals=measure(P,q)
        l=row['line']
        close(vals[:3],[l['bisector'],l['held']-l['preview'],row['distance']])
        for value,target,eps in zip(vals,targets[j],[5e-7,5e-10,5e-10,5e-7]): close(value,target,eps)
        for i,v in enumerate(row['views']):
            p=add([2,2,0],(q if i%2 else P)+[0])
            a=v['angle']
            u,r,z=v['point']
            close(rotate(p,a),v['point'])
            x,y=v['canvas']
            rr=(174-y-140*z)/27
            close(rotate([(x-304-14*rr)/37,rr,z],-a),p)
            assert 0<=x<552 and 0<=y<212
        record['angles'][str(row['t'])]=dict(values=vals,down_flat_up=[m.dist(a['canvas'],b['canvas']) for a,b in zip(row['views'][::2],row['views'][1::2])])
    assert len(chart['traces'])==6 and len(chart['faces'])==7
    for ray in chart['traces']:
        for face,vs in ray['cuts'].items():
            cuts(chart['faces'][face],ray['origin'],ray['target'],vs)
    for side in chart['sides']:
        cuts(side['face'],side['origin'],card['point'],side['p'])
        assert all(r[1:]==[v['status'] for v in side['p']] for r in side['targets'])
for i in range(16):
    u,v,z=center(i)
    close(rotate(center(i),180),[4-v,4-u,0])
    close(rotate(rotate(center(i),180),180),center(i))
print(record['poses']['A30'],record['angles'])
(out/'wall.json').write_text(json.dumps(record,indent=2)+'\n')

from playwright.sync_api import sync_playwright
html=(root/'study.md').read_text().split('````html\n',1)[1].split('\n````',1)[0]+'\n'
assert json.loads(html.split('const D=',1)[1].split(', $=',1)[0])==D
(out/'FIVE-through-SIX.html').write_text(html)
with sync_playwright() as driver:
    browser=driver.chromium.launch(executable_path=shutil.which('chromium'),args=['--no-sandbox'])
    for mode,width in [('pointer',1260),('keyboard',840),('touch',390)]:
        f=browser.new_page(viewport=dict(width=width,height=960),has_touch=mode=='touch',offline=True)
        f.set_default_timeout(2300)
        errors=[]
        f.on('pageerror',lambda x:errors.append(str(x)))
        f.set_content(html)
        def hit(k):
            loc=f.locator('#'+k)
            if mode=='touch': loc.tap()
            elif mode=='keyboard':
                loc.press('Enter')
                assert loc.evaluate('el=>el===document.activeElement'),k
            else: loc.click()
        def select(k,index): f.select_option('#'+k,index=index)
        def read(k): return f.locator('#'+k).text_content()
        def value(k): return float(read(k).split(' ')[0].replace('°','').replace('−','-'))
        def fits(): assert f.evaluate('document.documentElement.scrollWidth<=innerWidth')
        fits()
        for ch in [0,1]:
            select('chart',ch)
            assert f.input_value('#optchart')=='AB'[ch]
            hit('flat')
            assert f.locator('[data-n]').count()==16
            initial=read('cellInfo')
            hit('fold')
            close(value('chord'),1.366025)
            assert '(1.5, 2.5)' in read('what') and '(1, 3)' in read('what')
            if mode=='pointer' and not ch: f.locator('#wall').screenshot(path=out/'Wall.png')
            for i in range(16):
                select('cell',i)
                assert f'square/{i%4}/{i//4}' in read('cellInfo')
            select('cell',9)
            hit('other')
            hit('undo')
            assert initial==read('cellInfo') and 'Returned' in read('pose')
            hit('mirror')
            close(value('chord'),0)
            assert '5 / 2' in read('drawing')
            select('order',1)
            assert '9 → 10 → 14' in read('reason')
            hit('try')
            assert 'refused' in read('refusal')
            hit('wallReset')
            hit('base')
            for j in (0,1,2,1,0):
                if j or f.input_value('#slider')=='150': hit('next')
                close([value(k) for k in ('ang','edge','gd','sd')],targets[j])
            assert f.input_value('#slider')=='200'
            hit('one')
            if mode=='pointer' and not ch: f.locator('#bars').screenshot(path=out/'Bars.png')
            hit('hold')
            assert f.is_disabled('#slider') and f.is_disabled('#one')
            for ind in [1,2,3,0]:
                select('sense',ind)
                if ind<3: close(value('sd'),record['angles']['1']['down_flat_up'][[1,2,0][ind]],5e-7)
                close(value('gd'),.037606339)
            select('view',1)
            close(value('sd'),37*value('gd'),1e-6)
            hit('optreset')
            hit('hold')
            f.locator('#bars summary').first.click()
            hit('alt')
            close(value('gd'),.031515869)
            close(value('ang'),22.5)
            hit('alt')
            f.locator('#bars summary').first.click()
            hit('base')
            hit('across')
            assert 'at origin' in read('side')
            hit('reverse')
            assert 'at target' in read('side')
            hit('reverse')
            hit('within')
            assert 'outside face' in read('side')
            select('ray',0)
            select('aim',0)
            assert 'monitor near' in read('rayout')
            select('ray',1)
            assert 'parallel or coplanar' in read('cuts')
            hit('find')
            if ch==0: f.locator('#light summary').first.click()
            for i in range(5):
                select('probe',i)
                assert ('Admitted' in read('hit'))==(i==2)
            fits()
        f.locator('details').evaluate_all('els=>els.forEach(e=>e.open=true)')
        fits()
        f.wait_for_timeout(220)
        assert read('voice') and not errors,errors
        print(mode,width,'passed',browser.version)
        f.close()
    browser.close()

