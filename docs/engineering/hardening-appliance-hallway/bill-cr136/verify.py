"""Independent CR-136 checks. Run from repository root with Python and NumPy."""
from pathlib import Path
import json
import numpy as np

root = Path(__file__).resolve().parent
arr, norm = np.array, np.linalg.norm
axis, ledger = (json.loads((root / f'{k}.json').read_text()) for k in ('axis', 'ledger'))
A, B = ledger['sides']
Y = arr([0., 1., 0.])
H = arr(A['screen']['center'])
R = arr([[1,0,0],[0,0,1],[0,-1,0]])
offset = arr([3,5.02,.4])
errors = []


def equal(x, y):
    err = float(np.max(np.abs(arr(x)-arr(y))))
    assert err < 1e-9, (x,y)
    errors.append(err)


def basis(f):
    return arr([f[k] for k in ('u','v','normal')]).T


def frame(f):
    a,b,c,d = arr(f['vertices'])
    equal(b+d-a,c)
    U,V = (b-a)/norm(b-a), (d-a)/norm(d-a)
    F = np.stack([U,V,np.cross(U,V)],axis=1)
    equal(F,basis(f))
    equal(F.T@F,np.eye(3))
    equal(np.linalg.det(F),1)
    equal((a+c)/2,f['center'])
    return F


def incidence(face, origin, direction, hit):
    # Solve in the finite edge basis without normal-ratio division.
    a,b,_,d = arr(face['vertices'])
    u,v,t = np.linalg.solve(np.column_stack([b-a,d-a,-direction]),origin-a)
    equal([u,v,t],hit['uv']+[hit['parameter']])
    equal(origin+t*direction,hit['point'])
    assert bool(0<u<1 and 0<v<1)==hit['inside']
    return t


def rotate(n, angle):
    x,y,z = n
    S = arr([[0,-z,y],[z,0,-x],[-y,x,0]])
    return np.eye(3)+np.sin(angle)*S+(1-np.cos(angle))*(S@S)


def verify():
    for i,r in enumerate(ledger['bearings'],1):
        assert r['id']==f'ROOMING/{i:02d}'
        F = frame(r['va'])
        equal(R@F,frame(r['vb']))
        equal(arr(r['va']['vertices'])@R.T+offset,r['vb']['vertices'])
        d = arr(r['anchor'])-[3,1.63,-3]
        equal(F[:,2],d/norm(d))
        equal(np.degrees(np.arctan2(d[0],d[2])),r['degrees'])
    equal(frame(A['reliable']),frame(B['reliable']))
    equal(A['reliable']['center'],B['reliable']['center'])
    gap = (arr(ledger['bearings'][0]['va']['vertices'])-H)@B['screen']['normal']
    equal(gap,ledger['opening_minus_screen'])
    assert min(gap)>1.37
    for s in (A,B):
        F = frame(s['seventh'])
        equal(F[:,0],frame(s['screen'])[:,0])
        equal(F[:,2]@Y,.8583622481510416)
        equal(s['seventh']['center'],H)
        equal((arr(s['section']['ends'])-H)@F,[[-2,0,0],[2,0,0]])
        equal((arr(s['screen']['vertices'][:2])-H)@F[:,2],-1.716724496302083)
    W = basis(B['seventh'])@basis(A['seventh']).T
    equal(W@Y,Y)
    equal((arr(A['section']['ends'])-H)@W.T+H,B['section']['ends'])
    assert norm(W-np.eye(3))>1
    for x in ledger['optics']:
        s = A if x['receiver']=='A' else B
        f = s['screen' if x['target']=='screen' else 'seventh']
        t = incidence(f,arr(x['origin']),arr(x['direction']),x['hit'])
        assert not x['hit']['inside'] and x['forward']==(t>0)
    for l,r in zip(ledger['generators'][:4],ledger['generators'][4:],strict=True):
        equal(l['near'],r['near'])
        equal(l['far'],r['far'])
        for x,s in ((l,A),(r,B)):
            origin = arr(x['near'])
            t = incidence(s['seventh'],origin,arr(x['far'])-origin,x['hit'])
            assert x['hit']['inside'] and t<0
            equal(x['depth'],2+8*t)
    for a,b in zip(axis['acquired'][::2],axis['acquired'][1::2],strict=True):
        F = basis(a['frame'])
        equal(R@F,basis(b['frame']))
        equal(F.T@F,np.eye(3))
        for key in ('section','centered_footing_trial','screen_handle','carried_edge'):
            for x,y in zip(a[key],b[key],strict=True):
                p = arr(x['point'])
                equal(R@p+offset,y['point'])
                equal(R.T@(arr(y['point'])-offset),p)
                equal(F.T@(p-H),x['local'])
                equal(x['local'],y['local'])
                equal(H+F@x['local'],p)
        # Prove source midpoint transport for these uncoupled fractions.
        q = arr(a['source_local'])
        mids = (q[:2]+q[3:1:-1])/2
        equal(mids,[[-2,0,0],[2,0,0]])
        equal(mids@arr(a['axes_va'])+H,[v['point'] for v in a['section']])
    C = arr(axis['bar']).mean(0)
    pivot = axis['pivots']
    X = arr(pivot['upper']['axis'])
    Q = rotate(X,np.radians(pivot['upper']['step']))
    original = arr(axis['table'])+np.outer([-1.5,1.5],axis['axis'])
    carried = C+(original-C)@Q.T
    local = (carried-H)@basis(A['seventh'])
    assert np.min(local[:,2])>0 or np.max(local[:,2])<0
    bore = axis['bore']
    shaft = arr(axis['bore_stations'][::-1])-[bore['bore'],0,0]
    equal(shaft[:,1],[bore['underside'],bore['top']])
    equal(shaft.mean(0),axis['table'])
    bore_trials = []
    for points in (shaft,C+(shaft-C)@Q.T):
        u,v=(points-H)@basis(A['seventh'])
        parameter = -u[2]/(v[2]-u[2])
        hit = u+parameter*(v-u)
        equal(hit[2],0)
        assert not 0<=parameter<=1
        bore_trials.append(dict(ends=points.tolist(),local=[u.tolist(),v.tolist()],
            t=parameter,plane_local=hit.tolist(),finite_face=bool(max(abs(hit[:2]))<=2)))
    # The point and membership in VII admit a continuum even at zero depth.
    for tangent in (A['section']['u'], A['section']['v']):
        equal(np.dot(tangent,A['section']['normal']),0)
    required = C+(arr(A['section']['ends'])-C)@Q
    equal(C+(required-C)@Q.T,A['section']['ends'])
    # Conditional ordered control. W is an observed frame comparison.
    corners = arr(A['seventh']['vertices'])
    first = lambda p: C+(p-C)@Q.T
    second = lambda p: H+(p-H)@W.T
    ordered = second(first(corners))
    wrong = first(second(corners))
    equal(C+(H+(ordered-H)@W-C)@Q,corners)
    displacement = norm(ordered-wrong,axis=1).max()
    assert displacement>1
    return dict(bore_trials=bore_trials,max_residual=max(errors),comparisons=len(errors),opening_gap=gap.tolist(),
                bar_preimage=required.tolist(),bar_control=carried.tolist(),
                bar_control_in_A_VII=local.tolist(),order_error=displacement,
                frame_angle=np.degrees(np.arctan2(W[0,2],W[0,0])),
                optical_misses=8,generator_misses=8,bearings=8,mount=None)


if __name__=='__main__':
    print(json.dumps(verify(),indent=2))
