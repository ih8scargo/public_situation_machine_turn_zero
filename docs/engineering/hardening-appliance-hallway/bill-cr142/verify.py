"""Bill XX. Recompute the signed sections from the isolated native exports.
Run in this review checkout with Python, NumPy, Node and optionally Matplotlib.
Numerical assertions check reproduction only. They grant no contact tolerance.
"""
from pathlib import Path
import json, subprocess, sys
import numpy as np
from numpy.linalg import norm, det
from math import sin, cos, pi, sqrt, radians, degrees, atan2
root=Path(__file__).resolve().parent
read=lambda path: json.loads((root/path).read_text())
s=read('native.json')
old=read('../bill-ordered/native.json')
cam=read('../bill-cr139/native.json')
cage=read('../bill-ordered/matrix.json')['coiling']['sections']
a=np.asarray
unit=lambda x:x/norm(x)
errors=[]
def eq(x,y):
    err=float(np.max(abs(a(x)-a(y))))
    assert err<1e-9,(x,y,err)
    errors.append(err)

Q=a([[1,0,0],[0,0,1],[0,-1,0]])
b=a([3,5.02,.4])
B=lambda x:a(x)@Q.T+b
inv=lambda x:(a(x)-b)@Q
eq(det(Q),1)
def basis(x,y):
    u=unit(x)
    n=unit(np.cross(u,y))
    return np.stack([u,np.cross(n,u),n])
def segment(p,q,x):
    d=q-p
    t=max(0,min(1,(x-p)@d/(d@d)))
    return float(norm(p+t*d-x)),float(t)

def stations():
    result=[]
    for i,(x,y) in enumerate(zip(s['helix']['A']['stations'],s['helix']['B']['stations'])):
        k=i*pi/4
        p=a([3+1.5*cos(k),i/8-1,-3-1.5*sin(k)])
        u=a([cos(k),0,-sin(k)])
        v=unit(a([-1.5*sin(k),1/(2*pi),-1.5*cos(k)]))
        F=basis(u,v)
        assert x['ordinal']==i%8 and x['sample']==96-12*(i%8)
        eq(x['degrees'],45*i)
        eq(p,x['point']['regarded'])
        eq(p,y['point']['inverse'])
        eq(B(p),y['point']['regarded'])
        eq(F,x['basis'])
        eq(F@Q.T,y['basis'])
        eq(unit(p-cam['eye']),x['ray'])
        j=96-12*i
        if j>=0: eq(p,old['station_points'][i])
        if i>=8: eq(p-a(result[i-8]['point']),[0,1,0])
        result.append(dict(i=i,j=j if j>=0 else None,point=p.tolist(),bearing=45*i,
                           tangent=v.tolist(),local_sample=x['sample'],level=i//8))
    assert len(result)==17 and s['helix']['A']['gauge_station_binding'] is None
    return result

def cards(st):
    rows=[]
    table=['# Signed Card × reciprocal facing register','',
    '[Continuity Return](README.md) · [Full-precision frames](matrix.json) · [Native accounts, original sources and path vertices](native.json)',
    '', 'IDs share the prefix `eighteenth:configuration/`. Coordinates use the indicated chart. U follows the path. V points from the first long edge to the returning edge. N = U × V. The account keeps its sacral reference in A. The last column is the nearest of the 17 prepared points to the bounded center segment, with its distance. It is a diagnostic only.','',
    '| ID | Encompassing office | Bearing | FROM → TOWARD | Return to | Closest i · gap |',
    '|---|---|---|---|---|---|']
    fmt=lambda p:'('+', '.join(f'{v:.6f}' for v in p)+')'
    for j,r in enumerate(s['cards']):
        i=j%10
        d=r['direction']
        p,q=a(d['from']),a(d['toward'])
        face=a(r['face'])
        eq(face[0],face[-1])
        u=unit(q-p)
        v=face[-2]-face[0]
        F=basis(u,v)
        eq(F[0],d['tangent'])
        eq(det(F),1)
        eq(norm(q-p),.6)
        eq(norm(v),.12)
        eq(r['head'],p if j<10 else inv(p))
        eq(a(r['pointer'])-r['head'],.5*(u if j<10 else u@Q))
        eq(r['account']['from'],[3,1.10,-3.175])
        if i>0: eq(p,rows[-1]['toward'])
        if j>=10:
            eq(inv(face),a(s['cards'][i]['face'])-.02*a(rows[i]['basis'][2]))
            eq(F@Q,rows[i]['basis'])
        A,D=(p,q) if j<10 else (inv(p),inv(q))
        assert min(A[1],D[1])>1 and min((face if j<10 else inv(face))[:,1])>1
        gap,t,k=min((*segment(A,D,a(z['point'])),z['i']) for z in st)
        assert gap>0
        name=r['card'].split('/')[-2]+'/'+str(i)
        other='/'.join(r['native_return_to'].split('/')[-2:])
        rows.append(dict(id=name,origin=p.tolist(),toward=q.tolist(),basis=F.tolist(),
                         nearest_point=k,segment_parameter=t,gap=gap,appointed_station=None))
        table.append(f"| {name} | {r['title']} | {r['account']['bearing']} | {fmt(p)} → {fmt(q)} | {other} | {k} · {gap:.6f} |")
    assert len(rows)==20
    (root/'cards.md').write_text('\n'.join(table)+'\n')
    return rows

def bearings():
    rooms=cam['rooms']
    angles=[]
    out=[]
    for room in rooms:
        theta=radians(room['degrees'])
        d=a([sin(theta),0,cos(theta)])
        F=basis(a([cos(theta),0,-sin(theta)]),a([0,1,0]))
        eq(F[2],d)
        face=a(room['face'])
        center=face.mean(axis=0)
        eq((face-center)@d,np.zeros(4))
        eq(abs((face-center)@F[0]),.42)
        eq(abs((face-center)@F[1]),1.025)
        eq(unit(a(room['first'])-cam['eye']),d)
        out.append(dict(id=room['id'],eye=cam['eye'],toward=room['first'],basis=F.tolist(),
                        face=room['face'],center=center.tolist(),yaw=room['degrees']))
    for i in range(4):
        angles.append(abs((out[i]['yaw']-out[i+4]['yaw']+180)%360-180))
    return dict(rooms=out,opposites=angles)


def footings():
    f=s['footings']
    pin=1/(2*pi)
    def arc(k):
        t=pi*k/48
        return a([.85*cos(t),-.55-k/96,.85*sin(t)])
    bands=[]
    for row in f['signed_intervals']:
        i,j=row['first'],row['last']
        d=arc(j)-arc(i)
        eq(row['from']['point'],arc(i))
        eq(row['toward']['point'],arc(j))
        eq(row['developed'],(j-i)*pi/48*np.hypot(.85,pin))
        eq(row['chord'],norm(d))
        assert d[1]<0
        bands.append(dict(interval=[i,j],delta=d.tolist(),curvature=.85/(.85**2+pin**2)))
    for i,v in enumerate(f['reverse']):
        eq(v['origin'],arc(144-18*i))
        assert not v['acquired']
        if i:
            last=a(f['reverse'][i-1]['origin'])
            eq((last+v['origin'])/2,f['intervals'][i-1]['chord_midpoint'])
    # Differentiate the two trial centerlines independently of the continuous arc.
    trials=[]
    for i,(row,slot) in enumerate(zip(f['filed_trials'],f['footings']),1):
        A=a(row['corners_A'])
        eq(A.mean(axis=0),row['center_A'])
        eq(B(A),row['corners_B'])
        eq(inv(row['corners_B']),A)
        for h in 'AB':
            p,q,_,z=a(row['corners_'+h])
            eq(norm(q-p),.25)
            eq(unit(np.cross(q-p,z-p)),row['ordered_normal_'+h])
        assert row['mounted_support'] is None and not slot['acquired'] and not slot['awake']
        assert slot['station']==12*i and row['phase_degrees']==-45
        depth=3*(1-2**(-i))
        t=np.arange(33)*pi/16
        points=np.stack([3+.75*np.sin(t),3-depth*(1-np.cos(t))/2,.75*(1-np.cos(t))],axis=1)
        trial=slot['trial']
        eq(points,trial['points'])
        eq(points[:,1].min(),trial['minimum_center_height'])
        length=norm(np.diff(points,axis=0),axis=1).sum()
        eq(length,trial['material_length'])
        major=np.hypot(.75,depth/2)
        trials.append(dict(depth=depth,length=length,curvature_range=[.75/major**2,major/.75**2]))
    assert f['interference']['reason']=='occupied_common_aperture_contact'
    # Distinct historical innerRibbon deployment at progress 1, terminalRise 0.
    # Use only the source's own interval accounting in this PRETEND comparison.
    historical=[]
    phase=0
    for i,tr in enumerate(reversed(trials)):
        y0,y1=[3-2.9*2**(-k) for k in [i,i+1]]
        step=sqrt(tr['length']**2-(y1-y0)**2)/.75
        pitch=(y1-y0)/step
        historical.append(dict(slot=2-i,heights=[y0,y1],radians=[phase,phase+step],
                               curvature=.75/(.75**2+pitch**2)))
        phase+=step
    return dict(arc=bands,trials=trials,inner_ribbon=historical)

def hips():
    rest,moved=s['poses']['A']
    O=a(rest['sacral'])
    l,r=[a(rest['hips'][k]) for k in ('left','right')]
    eq(norm(r-l),.35)
    angle=radians(18)
    R=a([[cos(angle),0,-sin(angle)],[0,1,0],[sin(angle),0,cos(angle)]])
    eq(rest['axis'],[0,-1,0])
    swing=lambda x:(a(x)-O)@R.T+O
    for k in ['seat','sacral']:
        eq(rest[k],moved[k])
    for k in ['left','right']:
        eq(swing(rest['hips'][k]),moved['hips'][k])
    eq(swing(rest['eye']['origin']),moved['eye']['origin'])
    eq(swing(rest['hipRegistration']['cup']),moved['hipRegistration']['cup'])
    for i,part in enumerate(rest['hipSections']):
        vertices=a([O,l+i*(r-l)/3,l+(i+1)*(r-l)/3,O])
        eq(vertices,part['vertices'])
        eq(swing(vertices),moved['hipSections'][i]['vertices'])
        eq(B(swing(vertices)),s['poses']['B'][1]['hipSections'][i]['vertices'])
    mixed=[norm(swing(l)-r),norm(l-swing(r))]
    assert min(abs(a(mixed)-.35))>0
    assert s['cushion']['support_minimum']<0
    return dict(single_endpoint_counterfactual_spans=mixed,delta=(swing([l,r])-[l,r]).tolist(),
                cup_displacement=norm(swing(old['cup'])-old['cup']))

def cups():
    cloth=a(old['sail'])
    p,q,_,z=cloth
    E=a([q-p,z-p])
    gram=E@E.T
    eq(gram,np.diag([.96**2,.22**2]))
    eq(basis(*E),np.eye(3))
    assert det(a([[0,1,0],[1,0,0],[0,0,1]]))<0
    rows={}
    for key,row in s['collars']['A'].items():
        t=row['cupToCollar']
        R=a(t['collarBasis']).T@a(t['cupBasis'])
        eq(R.T@R,np.eye(3))
        eq(det(R),1)
        w=(cloth-t['cup'])@R.T+t['collar']
        eq(w,t['transported'])
        eq((w-t['collar'])@R+t['cup'],cloth)
        eq(B(w),s['collars']['B'][key]['cupToCollar']['transported'])
        eq(row['ytToXt'],row['xtTowardYt'][::-1])
        eq(np.diff(row['ytTowardYt'],axis=0),np.diff(row['xtTowardYt'],axis=0))
        eq(t['signedDegrees'],degrees(atan2(R[0,2],R[2,2])))
        trial=s['course'][key]['turn']
        eq(t['signedDegrees'],50.7105931375+trial['bearing'])
        # In the same chart, test the two actual finite polygons. One-sided
        # depth bounds prove disjointness even without an edge intersection.
        plane=old['states']['fresh' if key=='whole' else key]['current']['received']
        depths=(w-plane['center'])@a(plane['basis'])[2]
        eq(depths,np.full(4,depths[0]))
        assert abs(depths[0])>0
        rows[key]=dict(rotation=R.tolist(),signed_screen_depth=depths.tolist())
    caps=[v for k,v in cage.items() if k.startswith('inscription-letter-')]
    for cap in caps:
        edges=a(cap['edges'])
        eq(edges@edges.T,np.eye(2))
        eq(unit(np.cross(*edges)),cap['normal'])
    assert len(caps)==50
    finite={}
    for k in ['XT','YT','a/square/0','a/square/1','inscription-letter-1/entry']:
        x=cage[k]
        e=a(x['edges'])
        g=e@e.T
        assert norm(g-gram)>0 and norm(g-gram[::-1,::-1])>0
        depths=(cloth-x['p'])@x['normal']
        finite[k]=dict(gram=g.tolist(),depths=depths.tolist())
    return dict(cloth_from_sacral=(cloth-s['poses']['A'][0]['sacral']).tolist(),
                gram=gram.tolist(),sections=finite,transport=rows)

def framing():
    for h in 'ab':
        c,f=[row[h] for row in s['offices'][1:3]]
        eq(c['center'],f['center'])
        eq(c['corners'],f['corners'][::-1])
        eq(c['normal'],-a(f['normal']))
    for row in s['offices']:
        eq(B(row['a']['corners']),row['b']['corners'])
    before=s['course']['retained']
    after=s['course']['whole']
    both=after['turn']['wholeFraming']['footingEvidence']
    assert [r['ordinaryMaterial'] for r in both]==[s['course'][k]['receipt']['material'] for k in ['first','retained']]
    assert [r['station'] for r in both]==[12,24]
    assert s['course']['ordinary']['receipt']==after['receipt']
    for h in 'AB':
        eq(before['signed'][h]['frame']['ceiling'],after['signed'][h]['frame']['floor'])
        eq(before['signed'][h]['tail']['current']['tail'],after['signed'][h]['tail']['pin'])
    pts=old['states']['fresh']['current']['apertures']
    areas={}
    for k,v in pts.items():
        corners=a(v['outline'])
        areas[k]=abs(det(a([corners[1]-corners[0],corners[-1]-corners[0]])))
        eq(v['plane']['basis'],np.diag([1,-1,-1]))
    eq(areas['footing']/areas['whole'],9/16)
    for k in ['first','retained','fresh']:
        assert old['states'][k]['current']['machine']['sixth']==old['states']['first']['current']['machine']['sixth']
    return dict(display_area=areas,body_clearance_datum=s['reference']['A']['cob'][1])


def finite_cuts():
    # Clip each of the two nonparallel rectangles on their common line.
    def span(p,e,x,d):
        local=(x-p)@e.T/np.sum(e**2,axis=1)
        slope=d@e.T/np.sum(e**2,axis=1)
        lo,hi=-np.inf,np.inf
        for u,v in zip(local,slope):
            if v==0:
                if u<0 or u>1: return None
                continue
            left,right=sorted([-u/v,(1-u)/v])
            lo=max(lo,left)
            hi=min(hi,right)
        return [float(lo),float(hi)] if hi>=lo else None
    out={}
    tests={'source':old['sail']}
    for k in ('first','fresh'):
        tests[k]=s['collars']['A'][k]['cupToCollar']['transported']
    for name,corners in tests.items():
        p,q,_,z=a(corners)
        E=a([q-p,z-p])
        n=basis(*E)[2]
        rows=[]
        for key,cap in cage.items():
            if not key.startswith('inscription-letter-'):continue
            P,F,N=map(a,[cap['p'],cap['edges'],cap['normal']])
            d=unit(np.cross(n,N))
            x=np.linalg.solve([n,N,d],[p@n,P@N,0])
            eq(x@n,p@n)
            eq(x@N,P@N)
            A,D=span(p,E,x,d),span(P,F,x,d)
            overlap=A and D and [max(A[0],D[0]),min(A[1],D[1])]
            hit=bool(overlap and overlap[1]>=overlap[0])
            rail=(p-P)@N
            step=E[0]@N
            u=-rail/step if step!=0 else None
            uv=(p+u*E[0]-P)@F.T if u is not None else None
            crossed=bool(u is not None and 0<=u<=1 and min(uv)>=0 and max(uv)<=1)
            rows.append(dict(cap=key,cloth=A,cage=D,hit=hit,rail_hit=crossed,
                             endpoints=[(x+t*d).tolist() for t in overlap] if hit else []))
        out[name]=rows
    return out


def independent():
    path='docs/engineering/hardening-appliance-hallway/gobbs-cr135/witness.json'
    pair=json.loads(subprocess.check_output(['git','-C',str(root),'show','82de8da29c37a1d898b61544a3b6be85a30e16d7:'+path]))
    x,y=pair['a'],pair['b']
    assert x['turn']==1 and y['turn']==0 and x['term']!=y['term']
    assert y['phase']['office']=='prepared' and pair['visitingRail'] is None
    def frame(r):
        p,q,_,z=a(r['screen'])
        return a(r['screen']).mean(axis=0),basis(q-p,z-p)
    p,F=frame(x)
    q,G=frame(y)
    R=G.T@F
    eq(det(R),1)
    original=a(x['seventh'])
    target=(original-p)@R.T+q
    eq((target-q)@R+p,original)
    eq(target,y['seventh'])
    eq((a(x['screen'])-p)@R.T+q,y['screen'])
    uvw=(target-q)@G.T
    cuts=[]
    for l,r in zip(uvw,np.roll(uvw,-1,axis=0)):
        if l[2]*r[2]<0:
            pt=l+(r-l)*l[2]/(l[2]-r[2])
            cuts.append(pt)
    # Reconstruct the exact symmetric endpoints from the authored half-span.
    assert len(cuts)==2
    eq(sorted(v[0] for v in cuts),[-2,2])
    eq([v[1:] for v in cuts],np.zeros((2,2)))
    endpoints=[q-2*G[0],q+2*G[0]]
    eq(endpoints,[y['screen'][0]+2*G[1],y['screen'][1]+2*G[1]])
    return dict(phase=y['phase']['office'],rotation=R.tolist(),receiver_basis=G.tolist(),
                screen=y['screen'],transformed_seventh=target.tolist(),
                common_segment=a(endpoints).tolist(),area=0,authority=False)


def projection():
    eye=a(cam['eye'])
    light=a(s['helix']['A']['independent_light']['a'])
    offset=light-eye
    eq(offset,[0,2,2])
    records={}
    surfaces={}
    def square(key,points):
        p,q,_,z=a(points)
        surfaces[key]=(p,q-p,z-p)
    for key in ('first','fresh'):
        c=old['states'][key]['current']
        square(key+' Screen',c['received']['corners'])
        square(key+' VII',c['replay']['carried'])
    square('footprint',old['pocketings'][1]['footprint'])
    square('source Cloth',old['sail'])
    for name in ('first','fresh'):
        square(name+' Cloth',s['collars']['A'][name]['cupToCollar']['transported'])
    for k,v in cage.items():
        if k.startswith('inscription-letter-'):
            surfaces[k]=(a(v['p']),*a(v['edges']))
    for room in cam['rooms']:
        square(room['id'],room['face'])
    for i in range(9,17):
        # Exact cardinal zeros avoid treating trigonometric roundoff as an incidence.
        h=sqrt(.5)
        co,si=[(1,0),(h,h),(0,1),(-h,h),(-1,0),(-h,-h),(0,-1),(h,-h)][i%8]
        point=a([3+1.5*co,i/8-1,-3-1.5*si])
        d=point-eye
        pair=cam['charts']['A']['zero']['paired_extent']['stations'][i]
        eq(pair['ray_target'],point)
        eq(pair['offset_target'],point+offset)
        eq(pair['same_target_optical_extent'],norm(point-light))
        eq(pair['regarding_extent'],norm(d))
        eq(pair['offset_extent'],norm(d))
        Y=s['helix']['B']['stations']
        eq(Y[i]['ray'],Q@unit(d))
        eq(a(Y[i]['point']['regarded'])-Y[i-8]['point']['regarded'],[0,0,-1])
        dots=[unit(d)@a(row['basis'])[2] for row in bearings()['rooms']]
        checks={}
        for origin_name,o in [('Eye',eye),('Light offset',light)]:
            cuts={}
            for k,(p,u,v) in surfaces.items():
                normal=np.cross(u,v)
                incidence=normal@d
                if incidence==0:
                    cuts[k]=dict(parallel=True,coplanar=bool(normal@(p-o)==0))
                    continue
                t=(normal@(p-o))/incidence
                loc=o+t*d-p
                uv=a([loc@u/(u@u),loc@v/(v@v)])
                margin=min(min(uv[0],1-uv[0])*norm(u),min(uv[1],1-uv[1])*norm(v))
                hit=bool(0<=t<=1 and margin>=0)
                row=dict(t=t,margin=margin,finite=hit)
                if hit:
                    z=o+t*d
                    eq(z,p+uv[0]*u+uv[1]*v)
                    # Independent reciprocal solve from the far endpoint, reversed.
                    m=Q@np.column_stack((u,v,d))
                    recovered=np.linalg.solve(m,B(o+d)-B(p))
                    eq(recovered,[*uv,1-t])
                    row.update(point=z.tolist(),uv=uv.tolist(),b=B(z).tolist(),
                               reverse=recovered[2],incidence=unit(normal)@unit(d))
                cuts[k]=row
            checks[origin_name]=cuts
        records[i]=dict(a=point.tolist(),b=B(point).tolist(),direction=unit(d).tolist(),
                        translated=(point+offset).tolist(),same_target_extent=norm(point-light),
                        closest_camera_degrees=degrees(np.arccos(max(dots))),cuts=checks)
    for i,row in records.items():
        assert not any(v.get('finite') for v in row['cuts']['Eye'].values())
        hits=[k for k,v in row['cuts']['Light offset'].items() if v.get('finite')]
        assert len(hits)==(4 if i in [9,10] else 0)
        assert not any(k.endswith(('Screen','Cloth','footprint')) for k in hits)
    return records


def story(st):
    # Reuse the native historical modules in place. Two distinct Pocketing elections.
    src=r"""
import * as m from './model.mjs'
import * as f from './restep.mjs'
import {readFileSync} from 'node:fs'
const docs=Object.fromEntries(Object.entries(m.sources).map(([key,p])=>[key,JSON.parse(readFileSync(p))]))
const g=m.prepare(docs,{minLevel:-2})
const a=f.composedAtRest(m.start(),g)
const p=m.pocket(g,0)
const start=m.appoint(m.choosePocket(m.comeAboard(a),p),p)
const add=(x,t,text)=>f.acquireFooting(f.stageFooting(m.fashion(m.takeNeedle(x,t),text),g))
const one=add(start,p,'ROOM')
function make(mode){
 const x=f.createInnerPocket(one,g,mode)
 const two=add(x,x.grounding[x.view.pocket],'SECOND')
 const ready=f.qualifyEntry(f.witnessPassage(f.inspectCeiling(two)))
 const next=f.stepFrame(ready,g)
 return {two,ready,next}
}
const output={}
for(const mode of ['within','adjacent']){
 const {two,ready,next}=make(mode)
 const foot=ready.framework.footings
 const step=x=>f.stepFrame(x,g).framework.frameIndex
 const mutate=fn=>{ const r=structuredClone(ready); fn(r.framework); return step(r) }
 const result={
   one:step(one),unconfirmed:step(two),qualified:step(ready),
   reverse:mutate(v=>v.footings.reverse()),
   parent:mutate(v=>v.footings[1].parent='other'),
   stale:mutate(v=>v.footings[0].revision++),
   material:mutate(v=>v.footings[1].material='other'),
   borrowed:mutate(v=>v.entry=make(mode==='within'?'adjacent':'within').ready.framework.entry),
   endpoint:mutate(v=>v.footings[1].extent.interimTail.point[0]++),
   absent:mutate(v=>v.passage.confirmed=false)
 }
 const h=next.framework.history[0]
 output[mode]={result,foot,relation:two.grounding[foot[1].pocket],from:h.from,toward:h.toward,closure:h.entry.closure,entry:h.registers.entry,
   slots:h.registers.sourceSlots,frame:h.registers.current.frame,next:next.framework.registers.current.frame,
   aperture:h.registers.aperture,feed:h.ribbon.feed.margins,actual:h.actualAcquired,receipt:h.receipt,
   boundary:h.ribbon.bands.map(v=>({id:v.id,first:v.sections[0],last:v.sections.at(-1),angle:v.angle,curvatureRadius:v.curvatureRadius}))}
}
output.rooms=Array.from({length:17},(_,i)=>{
 const x=m.addressAt(g,i)
 return {room:x.key,source:x.source.id,angle:x.source.angle,eye:x.eye,point:x.helicalPoint,local:x.phaseIndex,support:x.support}
})
console.log(JSON.stringify(output))
"""
    path='./docs/architecture/inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/'
    results=json.loads(subprocess.check_output(['node','--input-type=module'],cwd=root.parents[3],
                     input=src.replace("from './","from '"+path),text=True))
    for i,row in enumerate(results['rooms']):
        eq(row['point'],st[i]['point'])
        eq(row['eye'],a(cam['eye'])+[0,i/8,0])
        eq(row['angle'],cam['rooms'][i%8]['degrees'])
        assert row['source']==cam['rooms'][i%8]['id']
    for mode in ['within','adjacent']:
        x=results[mode]
        assert x['result']==dict(one=0,unconfirmed=0,qualified=1,reverse=0,parent=1,
                                 stale=0,material=0,borrowed=0,endpoint=1,absent=0)
        u,v=x['foot']
        assert u['term']!=v['term'] and u['pocket']!=v['pocket']
        assert (u['material']==v['material'])==(mode=='within')
        assert x['relation']['parent' if mode=='within' else 'adjacentTo']==u['pocket']
        assert x['actual'] is False and x['receipt'] is None
        eq(x['feed'],[.01,.05])
        eq(a(x['next']['origin'])-x['frame']['origin'],[0,1,1])
        for idx,foot in enumerate([u,v]):
            e=foot['extent']
            eq(a(e['head']['point'])+a(e['signedRay'])*e['length'],e['interimTail']['point'])
            eq(x['slots'][idx]['contact'],s['footings']['filed_trials'][idx]['center_A'])
            for key in ['head','interimTail']:
                e[key]['chartB']=B(e[key]['point']).tolist()
        for row in x['boundary']:
            f=x['frame']
            for end in ['first','last']:
                local=a(row[end]['corners'])
                world=local@a([f['right'],f['up'],f['out']])+f['origin']
                row[end]['world']=world.tolist()
                row[end]['chartB']=B(world).tolist()
                eq(inv(B(world)),world)
        eq(x['boundary'][0]['last']['world'],x['boundary'][1]['first']['world'])
    return results

def run():
    st=stations()
    rays=projection()
    hits=rays[10]['cuts']['Light offset']
    p,q=[hits['inscription-letter-4/'+k] for k in ['exit','entry']]
    assert p['t']<q['t'] and p['incidence']>0>q['incidence']
    for first,second in [(3,4),(4,5)]:
        x,y=[f'inscription-letter-{first}/exit',f'inscription-letter-{second}/entry']
        eq(cage[x]['p'],cage[y]['p'])
        eq(cage[x]['edges'],cage[y]['edges'][::-1])
        eq(hits[x]['point'],hits[y]['point'])
    gap=norm(a(p['point'])-q['point'])
    result=dict(story=story(st),stations=st,cards=cards(st),cameras=bearings(),feet=footings(),
                hips=hips(),cups=cups(),framing=framing(),paired=independent(),
                cloth_intersections=finite_cuts(),projection=rays,reverse_P_chord=gap)
    assert not any(r['hit'] or r['rail_hit'] for rows in result['cloth_intersections'].values() for r in rows)
    result.update(numeric_comparisons=len(errors),max_error=max(errors))
    if "--draw" in sys.argv: draw(result)
    print(json.dumps(result,indent=2,allow_nan=False))

def draw(m):
    import matplotlib as mpl
    mpl.use('Agg')
    import matplotlib.pyplot as plt
    mpl.rcParams.update({'svg.hashsalt':'cr142','font.family':'DejaVu Sans','font.size':10})
    ink='#152D43'
    teal='#007E76'
    orange='#BC4D25'
    faint='#D8E1E8'
    gray='#466074'
    def sheet(num,title,heads,notes):
        fig=plt.figure(figsize=(15,7.6),facecolor='#F8FAFA')
        fig.text(.045,.934,'BILL GREEN XX    /    CR-142     •     '+num,weight='bold',color=teal,fontsize=11)
        fig.text(.045,.852,title,fontsize=24,weight='bold',color=ink)
        axes=[]
        for j,(header,note) in enumerate(zip(heads,notes)):
            x=.045+.318*j
            fig.text(x,.77,header,weight='bold',fontsize=14,color=ink)
            ax=fig.add_axes([x+.023,.273,.244,.438])
            axes.append(ax)
            ax.tick_params(colors=gray,labelsize=9)
            for side in ax.spines.values(): side.set_color(faint)
            ax.grid(color=faint,linewidth=.65)
            ax.set_axisbelow(True)
            fig.text(x,.135,note,linespacing=1.55,color=ink,fontsize=11)
        fig.text(.045,.042,'A WORLD    /    SOURCE EXTENTS      •      Finite comparisons only. No loaded support, passage or independent acquisition.',color=gray,fontsize=10)
        return fig,axes
    def save(fig,name):
        fig.savefig(root/(name+'.svg'),metadata={'Date':None})
        path=root/(name+'.svg')
        path.write_text('\n'.join(x.rstrip() for x in path.read_text().splitlines())+'\n')
        if '--preview' in sys.argv: fig.savefig(Path.cwd()/(name+'.png'),dpi=79)
        plt.close(fig)
    def line(ax,points,c,proj=(0,2),**kw):
        xy=a(points)[:,proj]
        ax.plot(*xy.T,color=c,**kw)
    fig,(ax,bx,cx)=sheet('01   /   PLAN','Three readings from the same signed coordinates',
        ['01    Eye TWO  ·  X / Z','02    Card and station  ·  X / Y','03    Sacral frame  ·  X / Z'],
        ['Eight directed bearings at the fixed Eye.\nBars mark actual Door widths in plan.\nOpposite numbers are not antipodal.',
         'The ten Card segments rise from the sacral PIN.\nPrepared stations 0, 8 and 16 repeat bearing.\nThe vertical displacement survives each turn.',
         'Teal gives the seated thirds. Orange shows\nthe 18° common pose. The short Cloth Rail\nstays in its filed position for comparison.'])
    for i,row in enumerate(m['cameras']['rooms']):
        p=a(row['eye'])
        t=a(row['center'])
        line(ax,[p,t],gray,lw=1.3)
        line(ax,row['face'][:2],teal,lw=4)
        ax.text(*(p+.76*(t-p))[[0,2]],str(i+1),ha='center',va='center',weight='bold',color=ink,bbox=dict(fc='white',ec='none',pad=1))
    ax.scatter(3,-3,c=orange,zorder=5)
    ax.axis('equal')
    pts=[r['origin'] for r in m['cards'][:10]]+[m['cards'][9]['toward']]
    line(bx,pts,ink,(0,1),marker='o',ms=4)
    for i in [0,4,9]: bx.annotate('Card '+str(i),pts[i][:2],xytext=(-45,6),textcoords='offset points',color=ink)
    for r in m['stations']:
        x,y,_=r['point']
        c=orange if r['i']>8 else teal
        bx.scatter(x,y,color=c,s=22)
        if r['i']%4==0: bx.text(x+.12,y-.06,str(r['i']),color=c)
    bx.set(xlim=(1,7.1),ylim=(-1.3,4.9))
    for row,c in zip(s['poses']['A'],[teal,orange]):
        for t in row['hipSections']: line(cx,t['vertices'],c,lw=1.4)
        cup=a(row['hipRegistration']['cup'])
        line(cx,[row['sacral'],cup],c,ls='--')
        cx.scatter(*cup[[0,2]],c=c,s=34)
    line(cx,old['sail'][:2],ink,lw=3)
    cx.scatter(3,-3,c=ink,s=15)
    for x,y,t in [(2.57,-3.45,'Cloth Rail'),(3.05,-3.72,'Cup'),(3.04,-3.00,'Seat'),(3.05,-3.21,'PIN')]:
        cx.text(x,y,t,color=ink)
    cx.set(xlim=(2.46,3.54),ylim=(-3.8,-2.91),aspect='equal')
    save(fig,'plan')
    fig,(ax,bx,cx)=sheet('02   /   SECTION','What changes at a confirmed whole entry',
        ['01    SIX  ·  X / Y','02    /12 and /24  ·  X / Z','03    Station 10  ·  Z / Y'],
        ['The same boundary at Y = 6 has opposite\nface normals. Only the admitted whole branch\nmoves the next Floor to that boundary.',
         'Two prepared squares of side 0.25.\nEach winds from +X toward +Z with normal −Y.\nNeither supplies a loaded Footing.',
         'The matched Light offset crosses P in reverse.\nIts two cuts span 0.198521 in the X = 3 plane.\nThis section gives no mounted passage.'])
    for y,label,c in [(0,'Floor',ink),(6,'Ceiling / next Floor',orange),(12,'Next Ceiling',ink)]:
        ax.plot([0,6],[y,y],lw=3,c=c)
        ax.text(3,y+.31,label,color=c,ha='center',weight='bold')
    for x,dy,c in [(2,-1.5,orange),(5.4,1.5,teal)]:
        ax.arrow(x,6,0,dy,color=c,head_width=.17,length_includes_head=True)
    ax.scatter(6,4,c=teal)
    ax.text(5.65,3.85,'COB',ha='right',color=teal)
    ax.set(xlim=(-.5,6.5),ylim=(-1,13.3),yticks=[0,3,6,9,12])
    for j,row in enumerate(s['footings']['filed_trials']):
        c=[teal,orange][j]
        pts=a(row['corners_A'])[:,[0,2]]
        bx.fill(*pts.T,color=c,alpha=.11)
        bx.plot(*np.vstack([pts,pts[0]]).T,c=c,lw=2)
        bx.annotate('',xy=pts[1],xytext=pts[0],arrowprops=dict(arrowstyle='->',color=c,lw=2))
        x,y,z=row['center_A']
        bx.text(x,z,f'/{12*(j+1)}\nY {y:.5f}',color=c,ha='center',va='center',weight='bold')
    bx.set(xlim=(4.09,4.69),ylim=(-1.42,-.88),aspect='equal')
    r=m['projection'][10]
    l=a([3,3.63,-1])
    line(cx,[l,r['translated']],gray,(2,1),lw=2)
    for k,c,off in [('exit',orange,(-7,22)),('entry',teal,(-86,-16))]:
        v=r['cuts']['Light offset']['inscription-letter-4/'+k]
        x,y,z=v['point']
        cx.scatter(z,y,c=c,s=62,zorder=4)
        cx.annotate('P '+k,(z,y),xytext=off,textcoords='offset points',color=c,weight='bold')
    cx.set(xlim=(-2.62,-2.03),ylim=(2.16,2.71),aspect='equal')
    cx.annotate('',xy=(-2.15,2.45),xytext=(-2.07,2.524),arrowprops=dict(arrowstyle='->',color=ink))
    save(fig,'sections')

if __name__=='__main__':
    run()
