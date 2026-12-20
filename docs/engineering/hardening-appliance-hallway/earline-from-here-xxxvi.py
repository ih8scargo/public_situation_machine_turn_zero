"""Run on one private directory containing points and the browser runs."""
from pathlib import Path
import json, sys
import numpy as np
from PIL import Image
from numpy.linalg import norm

root = Path(sys.argv[1])
data = json.loads((root / 'points').read_text())
def same(actual, expected):
    np.testing.assert_allclose(actual, expected, atol=1e-9, rtol=0)

def chart(v):
    x, y, z = v
    return np.array([x+3, z+5.02, .4-y])

for side, frame in data['frames'].items():
    f = {k: np.array(v) for k, v in frame.items()}
    s,w,q,g,h,p,c,o = (f[k] for k in 'S W Q groundward seat sacral soundCup zero'.split())
    if side == 'B':
        for k,v in f.items():
            same(chart(data['frames']['A'][k]), v)
    else:
        same(data['paths']['xt-to-xt'], [o,g])
        same(data['post'], [g,g+6*(h-g)])
        same(data['cupStock'], [[c]])
        same(data['axis'], [p-[0,p[1],0],p])
        lo,hi = np.array(data['axle']['stock']['bounds'])
        same((lo+hi)[[0,2]]/2,g[[0,2]])
        same(lo[2]-p[2],.115)
        same((data['axle']['bore']-data['axle']['width'])/2,.04)
    same(norm(g-o),1)
    same(norm(np.cross(p-g,h-g)),.175)
    same(norm(w-f['screen']),2)
    n = (w-g)-np.dot(w-g,h-g)*(h-g)
    n /= norm(n)
    t = np.dot(w-h,n)/np.dot(c-h,n)
    same(t,-2/.69)
    same(norm(q-s),6.456073441169417)
    assert norm(s-w)<6 and norm(w-q)<6
    print(side,'Cup plane parameter',t,'direct deficit',norm(q-s)-6)
    for path in [[s,w,q],[q,w,s],[o,g,h],[h,g,o]]:
        u,v = np.diff(path,axis=0)
        same(path[-1]-v-u,path[0])
        print(side,u,v,norm(u),norm(v))

for name in sys.argv[2:]:
    lines = (root/(name+'.log')).read_text().splitlines()
    assert lines[-1]=='fold views returned'
    returns = [json.loads(l[7:]) for l in lines if l.startswith('RETURN ')]
    rows = [json.loads(l.split(' ',1)[1]) for l in lines if '{"witness":' in l]
    assert len(returns)==2 and all(r['exact'] for r in returns)
    print(name,len(rows),sum('problem' in r for r in rows),returns)
    for turn in [0,1]:
        def pixels(k):
            with Image.open(root/name/f'{turn}-{k}.png') as image:
                return image.convert('RGB').tobytes()
        base=pixels('plan')
        print(turn,'pictures differing from plan', [k for k in
              ['front','oblique','transverse','reach2','half2','zoom','wall22','table3']
              if (root/name/f'{turn}-{k}.png').exists() and pixels(k)!=base])

old,new = [json.loads((root/name).read_text()) for name in ['xxv','xxvi']]
floor,ceiling = data['closure'][:2]
for key,rise in [('a',[0,6,0]),('b',[0,0,-6])]:
    low = np.array(floor[key]['corners'])
    high = np.array(ceiling[key]['corners'])
    same(high[::-1]-low,np.tile(rise,(4,1)))
    assert all(norm(v-rise)>1 for v in high-low)

a = {k:np.array(v) for k,v in data['frames']['A'].items()}
p,w,c,g = [a[k] for k in ['sacral','W','screen','groundward']]
def hit(start,end):
    t = -start[1]/(end-start)[1]
    pt = start+t*(end-start)
    print('Floor',t,pt)
    return pt
x,y = hit(w,p),hit(p,c)
same(hit(c,p),y)
foot = np.array(data['axis'][0])
same(min(pt[2] for pt in floor['a']['corners'])-x[2],1/65)
# Check the straight sacral trial through the retained floor coupon.
for level in [.12,.14,.16]:
    point = foot + [0,level,0]
    matches = [i for i,(lo,hi) in enumerate(data['axle']['floor'])
               if np.all(point>=lo) and np.all(point<=hi)]
    assert matches==[2]
same(norm(old['fifthGap']),.54644209445277)
for owner,prior in old['owners'].items():
    now = new['owners'][owner]
    assert prior['receiver']['holding']==now['receiver']
    basis = np.array(prior['basis'])
    scale = prior['scale']
    start = np.array(prior['paths']['viaW'][0])
    same(basis,now['basis'])
    same(scale,now['scale'])
    for key,point in dict(S=a['S'],W=w,Q=a['Q'],P=p,C=c,G=g,F=foot,X=x,Y=y).items():
        placed = start+scale*(point-a['S'])@basis
        same(placed,now['local'][key])
        same((placed-start)@basis.T/scale+a['S'],point)
    same(prior['paths']['viaW'],[now['local'][k] for k in 'SWQWS'])
    print(owner,now['receiver'],'edge excess in metres',scale/65)
