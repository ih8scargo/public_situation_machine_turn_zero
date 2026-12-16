"""CR-139 independent geometry. Run from the Bill review checkout with NumPy."""
import json
from pathlib import Path
import subprocess
import numpy as np
from numpy.linalg import norm

root = Path(__file__).resolve().parent
data = json.loads((root/'native.json').read_text())
hall = 'docs/engineering/hardening-appliance-hallway/'
a = np.array
R = a([[1,0,0],[0,0,1],[0,-1,0]])
offset = a([3,5.02,.4])
errors = []


def at(commit, path):
    return json.loads(subprocess.check_output(['git','show',commit+':'+path]))


def eq(x,y):
    e = abs(a(x)-a(y)).max()
    assert e < 1e-8, (x,y)
    errors.append(float(e))


def unit(d):
    return d/norm(d)


def signed(x):
    return (x+180)%360-180


def angles(d):
    x,y,z=d
    return [np.degrees(np.arctan2(x,z)),np.degrees(np.arctan2(y,np.hypot(x,z)))]


def frame(face):
    p,b,c,d=a(face)
    eq(p+c,b+d)
    u,v=unit(b-p),unit(d-p)
    F=a([u,v,np.cross(u,v)])
    eq(F@F.T,np.eye(3))
    return F


def ray(face,p,d):
    p0,p1,_,p3=a(face)
    D=np.column_stack([p1-p0,p3-p0,-d])
    if abs(np.linalg.det(D))<1e-12:
        return None
    u,v,t=np.linalg.solve(D,p-p0)
    return dict(t=t,uv=[u,v],inside=bool(0<u<1 and 0<v<1),point=(p+t*d).tolist())


def check_hit(face,p,d,hit):
    test=ray(face,p,d)
    if test is None:
        assert hit is None
        return
    eq(test['uv'],hit['uv'])
    eq(test['t'],hit['parameter'])
    eq(test['point'],hit['point'])
    assert test['inside']==hit['inside']


def cut(polygon,f):
    out=[]
    for p,q in zip(polygon,polygon[1:]+polygon[:1]):
        x,y=f(p),f(q)
        if x>=0:
            out.append(p)
        if (x>=0)!=(y>=0):
            out.append(p+(q-p)*x/(x-y))
    return out


def finite(origin,section,screen,receipt):
    # Clip in the target plane. Inverse transit k = 1/t is affine there.
    # The VII coordinate of the crossing times k is affine too.
    o=a(origin)
    p,b,_,d=a(section)
    u,v,n=frame(section)
    k=lambda q: n@(q-o)/(n@(p-o))
    poly=cut(list(a(screen)),lambda q:k(q)-1-1e-9)
    for axis,w in ((u,norm(b-p)),(v,norm(d-p))):
        h=lambda q: (axis@(o-p))*k(q)+axis@(q-o)
        poly=cut(poly,h)
        poly=cut(poly,lambda q:w*k(q)-h(q))
    area=norm(sum(np.cross(x,y) for x,y in zip(poly,poly[1:]+poly[:1])))/2
    eq(area,receipt['area'])
    for pt in poly:
        eq(min(norm(pt-r) for r in receipt['polygon']),0)
    aim=a(receipt['endpoint']['point'])
    check_hit(section,o,aim-o,receipt['transit'])
    check_hit(screen,o,aim-o,receipt['endpoint'])
    t=receipt['transit']['parameter']
    assert 0<t<1
    eq(ray(section,aim,o-aim)['t'],1-t)
    return dict(area=area,screen_y=[min(q[1] for q in poly),max(q[1] for q in poly)],
                transit=t,aim=aim.tolist(),yaw_elevation=angles(aim-o))


def verify():
    errors.clear()
    prior=at('48db954d146a7977ae0e02d34e8f430590ff80e1',hall+'bill-cr136/ledger.json')
    third=at(data['checkpoint'],'docs/architecture/inspectioning/machine-atlas/third/measurements.json')['reinspection']['roomings']
    agent=data['charts']['A']
    vb=data['charts']['B']
    eye=a(data['eye'])
    light=a(data['light'])
    rows=[]
    sides=prior['sides']
    for i,(s,h,b) in enumerate(zip(data['rooms'],third,prior['bearings'],strict=True)):
        assert s['id']==h['id']==b['id']
        eq(s['face'],b['va']['vertices'])
        F=frame(s['face'])
        u,v,n=F
        eq(F@R.T,frame(b['vb']['vertices']))
        eq(n,unit(a(h['edge'])-eye))
        eq(s['aligned']['basis']['reading'],n)
        eq(s['aligned']['basis']['transverse'],u)
        eq(a([s['first'],s['threshold']]),eye+np.outer([1.5,3],n))
        eq(s['degrees'],angles(n)[0])
        check_hit(s['face'],eye,n,s['conditional'])
        eq(s['conditional']['uv'],[.5,1.63/2.05])
        eq(s['pixels'],[[284.46,310.602],[315.54,310.602],[315.54,238.5445],[284.46,238.5445]])
        # X/Z reading and the orthographic projection kernel are distinct.
        kernel=unit(.95*n-.49*v)
        eq(.95*kernel[1]+.49*(kernel@n),0)
        assert s['arrival']['yaw']==0 and s['return']['yaw']==s['aligned']['yaw']
        assert bool(s['earlier'])==(i==0)
        j=(i+4)%8
        steps={}
        for kind,idx in [('next',(i+1)%8),('across',j)]:
            q=data['rooms'][idx]
            deg=signed(q['degrees']-s['degrees'])
            rad=np.radians(deg)
            chord=norm(a(q['threshold'])-s['threshold'])
            eq(chord,6*np.sin(abs(rad)/2))
            steps[kind]=dict(id=q['id'],delta=deg,chord=chord,signed_arc=3*rad,
                anchor_distance=norm(a(h['edge'])-third[idx]['edge']))
        rays=[]
        for r in agent['bearings']['rays']:
            hit=ray(s['face'],a(r['origin']),a(r['direction']))
            assert not hit or not hit['inside'] or hit['t']<0
            rays.append(hit)
        matches=[]
        for rec in sides:
            for kind in ['screen','seventh']:
                f=rec[kind]
                if norm(a(f['normal'])-n)<1e-9:
                    gap=(a(s['face'])-f['origin'])@n
                    eq(gap,1.371964914980172)
                    matches.append([rec['owner'],kind,gap[0]])
        assert bool(matches)==(i==0)
        rows.append(dict(id=s['id'],anchor=h['edge'],anchor_minus_opening=h['limit']-4.6,
          yaw=s['degrees'],elevation=0,va=F.tolist(),vb=(F@R.T).tolist(),
          normal_projection_kernel=kernel.tolist(),ray_controls=rays,matching_normals=matches,
          registered_tuple=None,visitor_attachment=None,**steps))
    eq(sum(x['next']['delta'] for x in rows),-360)
    for i in range(4):
        eq(rows[i]['across']['delta'],-rows[i+4]['across']['delta'])
    assert len(prior['optics'])==len(prior['generators'])==8
    lookup={x['owner']:x for x in sides}
    for x in prior['optics']:
        face=lookup[x['receiver']]['screen' if x['target']=='screen' else 'seventh']['vertices']
        check_hit(face,a(x['origin']),a(x['direction']),x['hit'])
        assert not x['hit']['inside']
    for x in prior['generators']:
        face=lookup[x['receiver']]['seventh']['vertices']
        check_hit(face,a(x['near']),a(x['far'])-x['near'],x['hit'])
        assert x['hit']['inside'] and x['hit']['parameter']<0
    ninth=a(data['ninth']['from'])
    scans=agent['scans']
    fixed=next(x for x in scans if x['available'])
    assert [x['station'] for x in scans if x['available']]==[5]
    eq(fixed['camera'],[6,6,-2])
    fixed_angles=angles(a(fixed['image']['point'])-fixed['camera'])
    sections=[]
    for s in data['synthetic']:
        v=s['views']['A']
        b=s['views']['B']
        for key in ['screen','seventh','ninth','tail','here','pin']:
            eq(a(v[key])@R.T+offset,b[key])
        eq(v['through']['area'],b['through']['area'])
        sections.append(finite(ninth,v['seventh'],v['screen'],v['through']))
        check_hit(v['seventh'],ninth,a(v['rail_direction']),v['rail_seventh'])
        check_hit(v['seventh'],ninth,a(v['tail'])-ninth,v['to_terminal'])
        eq(v['to_terminal']['parameter'],1)
        path=a(s['road'])
        length=norm(np.diff(path,axis=0),axis=1).sum()
        chord=norm(path[-1]-path[0])
        for f,g in zip([0,.5,1],s['gauge'],strict=True):
            eq(g['available'],length-chord)
            eq(g['entered'],f*(length-chord))
            eq(norm(np.diff(g['cobPath'],axis=0),axis=1).sum(),chord+g['entered'])
        eq(s['machine']['zeroB'],R@a(s['machine']['zeroA'])+offset)
        assert s['same_term'] and s['same_road'] and s['extent']==s['ordered']
    atlas=[finite(ninth,s['seventh']['vertices'],s['screen']['vertices'],data['atlas'][s['owner'].lower()]['through']) for s in sides]
    assert [s['turn'] for s in sides]==[1,0]
    bearing=agent['bearings']
    wall=bearing['four']
    eq(a(wall['wall'])@R.T+offset,vb['bearings']['four']['wall'])
    eq((a(wall['wall'])-wall['center'])@frame(wall['crossing'])[2],wall['wall_depths'])
    assert max(wall['wall_depths']+[wall['xt_depth']])<0
    for name in ['actual','pretend']:
        line=bearing[name]
        eq(norm(a(line['world'])),line['extent'])
        eq(angles(line['world'])[1],line['elevation'])
        eq(R@a(line['world']),vb['bearings'][name]['vector'])
        for face in ['crossing','wall']:
            check_hit(wall[face],a(line['from']),a(line['world']),wall[name][face])
            assert not wall[name][face]['inside']
    counts=[]
    for rim,hits in zip(bearing['table'],wall['rims'],strict=True):
        for p,hit in zip(rim,hits,strict=True):
            check_hit(wall['wall'],a(wall['center']),a(p)-wall['center'],hit)
        counts.append(sum(h['inside'] and h['parameter']>0 for h in hits))
    assert counts==[8,33,6,33]
    paired=agent['zero']['paired_extent']
    delta=light-eye
    eq(delta,paired['offset'])
    eq(R@delta,vb['zero']['paired_extent']['offset'])
    steps=[]
    for i,(s,b,z) in enumerate(zip(agent['stations'],vb['stations'],paired['stations'],strict=True)):
        t=i*np.pi/4
        p=a([3+1.5*np.cos(t),-1+i/8,-3-1.5*np.sin(t)])
        tangent=unit(a([-1.5*np.sin(t),1/(2*np.pi),-1.5*np.cos(t)]))
        eq(p,s['point']['a'])
        eq(tangent,s['basis'][1])
        eq(a(s['basis'])@R.T,b['basis'])
        eq(p,z['ray_target'])
        eq(p+delta,z['offset_target'])
        eq(norm(p-eye),norm(p+delta-light))
        eq((p+delta)-light,p-eye)
        idx=96-12*i
        if idx>=0:
            eq(data['gallery'][idx],p)
        else:
            assert min(norm(a(data['gallery'])-p,axis=1))>.1
        steps.append(dict(station=i,retained_index=idx if idx>=0 else None,
                      yaw_elevation=angles(p-eye),same_target_difference=norm(p-light)-norm(p-eye)))
    eq(np.diff([x['ray_target'] for x in paired['stations']],axis=0),
       np.diff([x['offset_target'] for x in paired['stations']],axis=0))
    assert max(abs(x['same_target_difference']) for x in steps)>2
    return dict(rooms=rows,fixed_yaw_elevation=fixed_angles,synthetic_sections=sections,
                atlas_sections=atlas,rim_counts=counts,road=dict(developed=length,chord=chord,available=length-chord),
                stations=steps,checks=len(errors),max_error=max(errors))


if __name__=='__main__':
    print(json.dumps(verify(),indent=2,allow_nan=False))
