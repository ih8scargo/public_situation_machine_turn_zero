"""Compare finite signed frames from the review checkout. No live material or permissions."""
from pathlib import Path
import json
import subprocess
import numpy as np
from numpy.linalg import norm

root = Path(__file__).resolve().parent
w = json.loads((root/'native.json').read_text())
a = np.asarray
R = a([[1,0,0],[0,0,1],[0,-1,0]])
offset = a([3,5.02,.4])
errors = []


def eq(x,y):
    error = float(np.max(abs(a(x)-a(y))))
    assert error < 1e-8, (x,y)
    errors.append(error)


def unit(v):
    return v/norm(v)


def basis(face):
    p,b,c,d = a(face)
    eq(p+c,b+d)
    u,v = unit(b-p),unit(d-p)
    frame = a([u,v,np.cross(u,v)]).T
    eq(frame.T@frame,np.eye(3))
    eq(np.linalg.det(frame),1)
    return frame


def hit(poly,origin,focus,expected=None):
    p,b,_,d = a(poly)
    ray = a(focus)-origin
    system = np.column_stack((b-p,d-p,-ray))
    if abs(np.linalg.det(system)) < 1e-12:
        assert expected is None
        return None
    u,v,t = np.linalg.solve(system,a(origin)-p)
    margin = min(min(u,1-u)*norm(b-p),min(v,1-v)*norm(d-p))
    if expected:
        eq([u,v,t],[*expected['uv'],expected['parameter']])
        eq(a(origin)+t*ray,expected['point'])
        assert (margin>1e-9)==expected['inside']
    return dict(t=t,uv=[u,v],margin=margin,forward=bool(t>1e-9 and margin>1e-9))


def independent():
    ref='82de8da29c37a1d898b61544a3b6be85a30e16d7'
    path='docs/engineering/hardening-appliance-hallway/gobbs-cr135/witness.json'
    src=json.loads(subprocess.check_output(['git','show',ref+':'+path]))
    left,right=src['a'],src['b']
    assert (left['turn'],right['turn'])==(1,0) and left['term']!=right['term']
    assert right['phase']['office']=='prepared'
    # Native A and native B source arrays are each expressed in World coordinates.
    fa,fb=(a(x['screen']) for x in (left,right))
    p,q=fa.mean(0),fb.mean(0)
    m=basis(fb)@basis(fa).T
    eq(np.linalg.det(m),1)
    eq((fa-p)@m.T+q,fb)
    eq((fb-q)@m+p,fa)
    eq((fa@R.T+offset-offset)@R,fa)
    eq(basis(fa@R.T+offset),R@basis(fa))
    wrong=max(norm((fa-p)@m+q-fb,axis=1))
    mirror=basis(fb)@np.diag([-1,1,1])@basis(fa).T
    eq(np.linalg.det(mirror),-1)
    assert wrong>1
    vii=a(left['seventh'])
    other=a(right['seventh'])
    eq((vii-p)@m.T+q,other)
    # Map for a different reference pair. Compare at the named owner's HERE.
    here_miss=norm(m@(a(left['here'])-p)+q-right['here'])
    assert here_miss>1
    return dict(source=ref,records=[{k:x[k] for k in ('chart','term','turn','phase','here')} for x in (left,right)],
                screen_centers=[p.tolist(),q.tolist()],basis_map=m.tolist(),
                signed_yaw_deg=np.degrees(np.arctan2(m[0,2],m[0,0])),
                reversed_max_error=wrong,here_error=here_miss,
                reliable_error=norm(m@(a(left['road']['fromFrame']['center'])-p)+q-right['road']['fromFrame']['center']),
                authorized_transfer=None)


def inspect_views():
    states=w['states']
    first=states['first']['current']
    assert states['stage']['views']['B']['state']=='unavailable'
    assert states['pending']['current']==first
    assert states['retained']['current']['replay']==first['replay']
    assert states['fresh']['current']['replay']!=first['replay']
    assert states['retained']['current']['revision']==states['fresh']['current']['revision']
    assert states['retained']['current']['road']['registration']==first['road']['registration']
    assert states['fresh']['current']['road']['registration']!=first['road']['registration']
    wedge=first['wedging']['A']
    holes=a(wedge['openings'])@a(wedge['basis'])+wedge['here']
    corners={}
    for l,r in zip(w['corners']['A'],w['corners']['B'],strict=True):
        eq(a(l['signed'])@R.T+offset,r['signed'])
        eq(basis(l['signed']),a(l['basis']).T)
        eq(basis(r['signed']),R@basis(l['signed']))
        samples={}
        for name,uv in [('through',1),('interior',.95)]:
            v=l[name]
            x,y=a(v['eye']),a(v['focus'])
            eq(hit(l['signed'],x,y,v['hit'])['uv'],[uv,uv])
            hit(r['signed'],x@R.T+offset,y@R.T+offset,r[name]['hit'])
            samples[name]=[hit(f,x,y) for f in holes]
        corners[l['id']]=samples
    flat=a(w['corners']['A'][2]['signed'])
    gap=holes[0,:,0].min()-flat[:,0].max()
    eq(gap,.12)
    eq(holes[1]-holes[0],np.tile([0,0,.12],(4,1)))
    eq(basis(flat)[:,2],-basis(holes[0])[:,2])
    courses={}
    for key in ('first','retained','fresh'):
        state=states[key]
        t=state['current']
        assert t['machine']==first['machine'] and t['sacral']==first['sacral']
        path=a(t['road']['path'])
        eq(path[0],first['road']['path'][0])
        eq(norm(np.diff(path,axis=0),axis=1).sum(),t['road']['developed'])
        if key!='first':
            eq(t['pin'],first['tail'])
        for face in t['machine']['sixth']:
            eq(a(face['A']['corners'])@R.T+offset,face['B']['corners'])
            eq(R@a(face['A']['normal']),face['B']['normal'])
        axes=t['collar']
        eq(axes['ytToXt'],axes['xtTowardYt'][::-1])
        eq(a(axes['ytTowardYt'][1])-axes['ytTowardYt'][0],[0,6,0])
        eq(a(axes['xtTowardYt'][1])-axes['xtTowardYt'][0],[0,6,0])
        eq(t['wedging']['A']['openings'],t['wedging']['B']['openings'])
        for opening in t['wedging']['A']['openings']:
            assert opening[0][0]<opening[1][0]
        details={}
        for f,s in state['views'].items():
            view=s['receiver']
            plane=a(view['corners'])
            eq(view['second_xt'],plane[:2])
            eq(basis(plane)[:,2],view['axes']['receipt_normal'])
            eq(basis(plane)[:,0],view['axes']['xt'])
            eq(basis(plane)[:,1],view['axes']['yt'])
            assert len(view['second_xt'])==2
            hits={}
            for name,z in view['approaches'].items():
                x,y=a(z['origin']),a(z['target'])
                wall=hit(plane,x,y,z['screen'])
                vii=hit(s['seventh'],x,y,z['seventh'])
                if f=='B':
                    eq([wall['t'],vii['t']],[1,1])
                    eq(wall['uv']+vii['uv'],[.5]*4)
                    eq(x,next(j['signed'][2] for j in w['corners']['B'] if j['id']==name))
                else:
                    assert wall['margin']<0
                hits[name]=dict(screen=wall,seventh=vii)
            details[f]=hits
        # Orthogonal coordinate comparison only, not a Camera ray.
        bounds={}
        for size,entry in t['apertures'].items():
            p=entry['plane']
            xy=((path-p['center'])@basis(p['corners']))[:,:2]
            margins=p['extent']/2-np.abs(xy).max(axis=1)
            bounds[size]=dict(extent=p['extent'],projected_margins=margins.tolist(),
                              inside=int((margins>1e-9).sum()))
        courses[key]=dict(hits=details,road=bounds)
    return dict(corners=corners,openings_world=holes.tolist(),gap=gap,courses=courses)


def rotation():
    c=w['cloth']
    before,after=c['from'],c['toward']
    f=a(after['basis']).T@a(before['basis'])
    eq(np.linalg.det(f),1)
    eq((a(before['points'])-before['origin'])@f.T+after['origin'],after['points'])
    eq(a(after['points'])@R.T+offset,c['reciprocal'])
    eq(c['recovered'],before['points'])
    eq(c['relativeBearing'],-1.25)
    for side,t in w['transfer'].items():
        m=f if side=='A' else R@f@R.T
        eq(m,a(t['forward_columns']).T)
        eq(m.T,a(t['inverse_columns']).T)
        eq(m@a(t['terminal_basis']).T,a(t['head_basis']).T)
        axis=w['twist']['receiving_axis'][side.lower()]
        eq(t['head'],axis['origin'])
        u,v,n=a(t['head_basis'])
        eq(v,axis['direction'])
        half=2*np.outer(v,v)-np.eye(3)
        eq(half@u,-u)
        eq(half@n,-n)
        eq(half@half,np.eye(3))
        eq(np.linalg.det(half),1)
        marks=w['twist']['midpoint_comparisons'][side]
        for hand,tag in [(1,'positive'),(-1,'negative')]:
            mid=hand*np.cross(v,u)
            eq(mid,marks[tag+'_midpoint'])
            eq(.32*(mid@n),w['gauge']['material_presentation'][side.lower()][tag+'_mark_depth'])
    # Inherited N18/M19 ribbon stations, independent of the ideal receiving axis.
    plus,minus=(w['hands'][h]['trace'] for h in ('1','-1'))
    eq([x['degrees'] for x in plus[::4]],[0,90,180])
    eq([x['degrees'] for x in minus[::4]],[0,-90,-180])
    eq(plus[4]['normal'],-a(minus[4]['normal']))
    eq(plus[-1]['normal'],minus[-1]['normal'])
    origin=a(w['transfer']['A']['head'])
    cloth_origin=a(after['origin'])
    mismatch=norm((np.eye(3)-f)@(origin-cloth_origin))
    assert mismatch>0.01
    return dict(same_linear_different_pivot=mismatch,
                hand_separation=norm(a(plus[4]['left'])-minus[4]['left']),
                applied=w['twist']['applied'])


if __name__=='__main__':
    result=dict(pair=independent(),receiving=inspect_views(),transport=rotation())
    result.update(comparisons=len(errors),max_error=max(errors))
    print(json.dumps(result,indent=2,allow_nan=False))
