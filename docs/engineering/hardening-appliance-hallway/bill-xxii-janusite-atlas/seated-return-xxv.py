from pathlib import Path
import json, subprocess, math
import numpy as np

native='a84775c88b0f8630e149a62ee234061ad1bc8dc0'
bill='e6cf964e9d40bbc820c2948f06e9c255c8adad12'
folder='docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/'
ins='docs/architecture/inspectioning/one-working-machine/'
def raw(path,rev=native):
    return subprocess.check_output(['git','show',rev+':'+path],cwd=Path(__file__).resolve().parent)
def read(path):
    return json.loads(raw(path))
def old(name):
    return json.loads(raw(folder+name+'.json',bill))
def eq(a,b):
    np.testing.assert_allclose(a,b,atol=1e-9,rtol=0)
A=np.array
norm=np.linalg.norm
X,Y,Z=np.eye(3)
reg=read('priv/grounding/nineteenth-registration.json')
arrival=read('priv/grounding/eighteenth/direct-arrival.json')
from itertools import combinations
from scipy.spatial import ConvexHull
lib='lib/public_situation_machine_turn_zero/'
src=raw(lib+'workshop/co_building.ex').decode()
for s in ['@zero [3, 0, -2]','@one [3, 1, -3]','G.prism([@zero, [3, 0, -3], @one], 0.04)',
          'G.prism([@zero, [3, 0, -3], [2, 0, -3]], 0.04)','G.clip([1, 1, 0], 3)',
          'G.clip([-1, -1, 0], -3)','G.rotate_z(&1, [2.92, 0.16, -2], -s.wedge)']:
    assert s in src
assert src.count('G.translate([-0.08, 0.16, 0])')>=2
rest=raw(lib+'architecture/at_rest_restep.ex').decode()
assert all(s in rest for s in ['"face" => "A"','^held <- command','if(synthetic?()'])
seal=old('seal-xxvi')
house=old('house-xxvi')
G,S,P,F,W,Z0=[A(seal['points'][k]) for k in 'GSPFWZ']
off=A([-.08,.16,0])
O=Z0+off
# In pivot coordinates z in [-1,0]. Each row is n.p <= d.
def planes(*args):
    return A([list(n)+[d] for n,d in args])
depth=planes((Z,0),(-Z,1))
first=np.vstack([depth,planes((X,.02),(-X,.02),(-Y,0),(Y+Z,0),(-X-Y,0))])
second=np.vstack([depth,planes((Y,.02),(-Y,.02),(X,0),(-X+Z,0),(X+Y,0))])
def box(pair):
    lo,hi=A(pair)-O
    return np.vstack([np.c_[np.eye(3),hi],np.c_[-np.eye(3),-lo]])
def vertices(h):
    triples=h[list(combinations(range(len(h)),3))]
    t=triples[abs(np.linalg.det(triples[:,:,:3]))>1e-11]
    pts=np.linalg.solve(t[:,:,:3],t[:,:,3:])[:,:,0]
    valid=pts[(pts@h[:,:3].T<=h[:,3]+1e-10).all(axis=1)]
    return np.unique(valid.round(12),axis=0)
def cut(a,b):
    v=vertices(np.vstack([a,b]))
    rank=int(np.linalg.matrix_rank(v-v[0],tol=1e-10)) if len(v) else -1
    return dict(dim=rank,volume=ConvexHull(v).volume if rank==3 else 0,
                bounds=[v.min(0)+O,v.max(0)+O] if len(v) else None)
targets={str(i):box(pair) for i,pair in enumerate(seal['seam']['floor'])}
targets['axle']=box(seal['seam']['axle'])
fixed={k:cut(first,b) for k,b in targets.items()}
targets['first']=first
def rotation(deg):
    c,s=math.cos(math.radians(deg)),math.sin(math.radians(deg))
    return A([[c,-s,0],[s,c,0],[0,0,1]])
stock=vertices(second)
assert len(stock)==8
sweep=[]
for deg in range(91):
    R=rotation(deg)
    turned=np.c_[second[:,:3]@R,second[:,3]]
    sweep.append({k:cut(turned,b) for k,b in targets.items()})
for row in [fixed,sweep[0],sweep[45],sweep[89],sweep[90]]:
    print({k:(v['dim'],v['volume']) for k,v in row.items()})
assert fixed['3']['dim']==fixed['axle']['dim']==sweep[0]['first']['dim']==2
assert all(r['first']['dim']==3 for r in sweep[1:])
assert all(r['axle']['dim']==-1 and r['3']['dim']==r['0']['dim']==3 for r in sweep[:-1])
assert sweep[90]['axle']['dim']==sweep[90]['3']['dim']==2
eq(sum(sweep[0][k]['volume'] for k in '0123'),.0022)
eq(sweep[-1]['first']['volume'],.01960266666666667)
chart=read('priv/grounding/twentieth/lawful-relationings.json')['chart']
B=A(chart['basis'])
def across(p):
    return (p-W)@B+chart['table']
eq(W,chart['native'])
eq(B@B.T,np.eye(3))
eq(across(O),[5.92,3.02,.24])
sq=house['squares']
ground=A(sq['groundedHere'])
stage=A(sq['stage'])
eq(ground+2.4*Y,sq['reliableHere'])
# Rotate the rearward run -Z onto the rising Stage run, preserving the front edge.
c=1/math.sqrt(2)
T=A([[1,0,0],[0,-c,c],[0,-c,-c]])
eq((ground+2.4*Y-W)@T+W,stage)
eq((stage-W)@T.T+W-2.4*Y,ground)
gauge=old('lock-xxv')['gauge']
eye=A(gauge['section'][0])
eq(S,arrival['eye'])
eq(S+(eye-S)*A([[34],[40]])/49,gauge['cuts'][::-1])
marks=W+A([[-1.2],[1.2]])*X
K=A(old('wall-xxv')['seam']).mean(0)
eq(W-1.3*Y,K)
plane=reg['planes'][1]
V=A(plane['v'])
C=A(plane['center'])
uv=(marks-C)@V
eq(C+uv[:,None]*V+(marks-W),marks)
eq(C+V+(uv-1)[:,None]*V+(marks-W),marks)
eq((P-F)*(.16/1.1)+F,seal['seam']['PtoF'][0]['point'])
out=dict(native=native,atlas=bill,first=fixed,second=sweep,owners={},pivotB=across(O),
         Vaddresses=[uv,uv-1],operativeMount=None,A04=gauge['arrival'])
points=np.vstack([stage,ground,P,F,S,O,eye,gauge['cuts'],marks,marks-1.3*Y,K,C,C+V,
                  vertices(first)+O,stock+O,seal['seam']['PtoF'][0]['point']])
for key,r in house['apertures'].items():
    assert r['phase']['file']['id']==key
    scale=r['scale']
    axes=A(r['basis'])
    basis=B.T@axes
    def room(q):
        return r['G']+scale*(q-across(G))@basis
    eq(room(across(S)),r['eye'])
    eq(room(across(points)),r['G']+scale*(points-G)@axes)
    trials=[]
    for deg in range(91):
        R=rotation(deg)
        RB=B.T@R@B
        q=across(O)+stock@B@RB
        loc=room(q)
        eq(loc,r['G']+scale*(O+stock@R-G)@axes)
        returned=(loc-r['G'])@basis.T/scale+across(G)
        original=(returned-across(O))@RB.T@B.T+O-off
        eq(original,stock+Z0)
        wrong=(returned-across(Z0))@RB.T@B.T+Z0-off
        miss=norm(wrong-original,axis=1)
        eq(miss,2*norm(off)*math.sin(math.radians(deg/2)))
        trials.append([deg,norm(original-stock-Z0,axis=1).max(),miss.max()])
    out['owners'][key]=dict(phase=r['phase'],receiver=r['receiver'],scale=scale,
        samples=trials,eye=room(across(S)),OAGreturn=room(across(A(gauge['cuts'][::-1]))),
        bar=room(across(marks-1.3*Y)),floor=room(across(ground)),stage=room(across(stage)),
        axlePatch=room(across(A(fixed['axle']['bounds']))))
    print(key,np.max(trials,axis=0))
    cuts=[]
    for k in (-1,0,1):
        c,s=math.cos(math.radians(9*k)),math.sin(math.radians(9*k))
        R=A([[1,0,0],[0,c,s],[0,-s,c]])
        base=room(across(K+.4*k*X))
        normal=Z@R@B@basis
        signed=(room(across(marks))-base)@normal/scale
        eq(signed,-1.3*s)
        eq((room(across(marks-1.3*Y))-base)@normal,0)
        cuts.append([k,signed])
    out['owners'][key]['wallDistances']=cuts
stem='seated-return-xxv.'
# Pull the solid inequalities back to the finite triangle's (rear,sacral) simplex.
def section(h,rear):
    M=A([rear-Z0,P-Z0])
    L=np.vstack([np.c_[h[:,:3]@M.T,h[:,3]+h[:,:3]@off],[-1,0,0],[0,-1,0],[1,1,1]])
    uv=[]
    for i,j in combinations(L,2):
        mat=A([i[:2],j[:2]])
        if abs(np.linalg.det(mat))<1e-11:
            continue
        q=np.linalg.solve(mat,[i[2],j[2]])
        if (L[:,:2]@q<=L[:,2]+1e-10).all():
            uv.append(q)
    if not uv:
        return None
    hull=ConvexHull(A(uv))
    weights=A(uv)[hull.vertices]
    return dict(weights=weights,points=Z0+weights@M,area=hull.volume*norm(np.cross(*M)))
out['seatSections']={}
for side,x in [('XT',3.35),('YT',2.65)]:
    rear=A([x,1.04,-3.35])
    series=[]
    for deg in range(91):
        series.append(section(np.c_[second[:,:3]@rotation(deg),second[:,3]],rear))
    out['seatSections'][side]=dict(first=section(first,rear),second=series)
    print(side,section(first,rear),[i for i,q in enumerate(series) if q],series[-1])
# Verify support polygons independently after each owner placement.
xt,yt=out['seatSections'].values()
assert xt['first'] is None and not any(xt['second'])
assert [i for i,p in enumerate(yt['second']) if p]==list(range(72,91))
for q in [yt['first']]+yt['second'][72:]:
    for r in house['apertures'].values():
        axes=A(r['basis'])
        basis=B.T@axes
        scale=r['scale']
        poly=room(across(q['points']))
        area=norm(np.cross(poly-poly[0],np.roll(poly,-1,axis=0)-poly[0]).sum(0))/2
        eq(area,q['area']*scale**2)
Path(stem+'json').write_text(json.dumps(out,indent=2,default=lambda x:x.tolist())+'\n')
# Plot both measured volumes on separate linear scales.
svg=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 940 475" width="940" height="475">',
     '<rect width="940" height="475" fill="#f7f5ed"/><g font-family="DejaVu Sans" fill="#18384b">']
def label(x,y,t,size=16):
    svg.append(f'<text x="{x}" y="{y}" font-size="{size}">{t}</text>')
label(38,46,'XXV    /    What touches when the second WEDGE turns?',27)
label(38,80,'Finite overlap in cubic units   ·   fixed first XT   ·   separate vertical scales   ·   91 trial positions')
for i,(keys,title,cap,color) in enumerate([('03','Two floor pieces',.0022,'#12786b'),(['first'],'First WEDGE',.020,'#bc5032')]):
    x=92+450*i
    label(x,135,title,21)
    for j in (0,.5,1):
        y=350-176*j
        svg.append(f'<path d="M{x} {y}h360" stroke="#b9c7c4"/>')
        label(x-62,y+4,f'{cap*j:.4f}',13)
        label(x+360*j-6,375,str(int(90*j))+'°')
    pts=' '.join(f'{x+4*j},{350-176*sum(row[k]["volume"] for k in keys)/cap:.3f}' for j,row in enumerate(sweep))
    svg.append(f'<polyline points="{pts}" fill="none" stroke="{color}" stroke-width="4"/>')
label(38,419,'At 90° the second XT meets the axle face. It shares 0.019603 cubic units with the first XT.',18)
label(38,451,'CR-128    /    TOWARD HERE     •     comparison in the existing placement     •     installed support open',15)
Path(stem+'svg').write_text('\n'.join(svg+['</g></svg>'])+'\n')
