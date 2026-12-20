"""Native root. Supply Elixir export path. JSON lines retain finite corners and directed readings."""
import json, sys, subprocess, re
from pathlib import Path
import numpy as np
from numpy.linalg import norm
A=np.asarray
def same(a,b):
    np.testing.assert_allclose(a,b,atol=1e-9,rtol=0)
def emit(**fields):
    print(json.dumps(fields,default=lambda a:a.tolist()))
def read(path):
    return json.loads(Path(path+'.json').read_text())
def unit(v):
    return v/norm(v)
export=json.loads(Path(sys.argv[1]).read_text())
rooms=json.loads(subprocess.check_output(['git','show','cdda751431afcd7702fb767620fe5560ff08b957:docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/ground-xxvi.json']))['owners']
root='priv/grounding/twentieth/'
law=read(root+'lawful-relationings')
ct=read(root+'twentieth-c-relationings')
S=A(read(root+'continuing-relationings')['wedging']['eye'])
W=A(read('priv/grounding/eighteenth/civic-registration')['cross']['point'])
P=A(law['pivot'])
square=A(law['squares'][0]['boundary'][:4])
G=square.mean(0)
same(G,[3,0,-3])
axes=A([export['basis'][k] for k in ['across','up','out']])
same(axes[1:],A([ct['direction'][k]['bearing'] for k in ['up','out']]))
def measure(label,start,end,face,frame):
    a,b,_,d=face
    v=end-start
    e,f=b-a,d-a
    u,w,t=np.linalg.solve(np.stack([e,f,-v],axis=1),start-a)
    point=start+t*v
    same(point,a+u*e+w*f)
    same(point-t*v,start)
    margins=A([min(u,1-u)*norm(e),min(w,1-w)*norm(f)])
    normal=unit(np.cross(e,f))
    angle=np.degrees(np.arcsin(np.clip(unit(v)@normal,-1,1)))
    coords=np.linalg.solve(frame.T,v)
    same(coords@frame,v)
    emit(course=label,start=start,end=end,direction=unit(v),extent=norm(v),across_up_out=coords,
         corners=face,basis=[unit(e),unit(f),normal],incidenceDegrees=angle,t=t,uv=[u,w],
         hit=point,edgeMargins=margins,forward=bool(t>=0),finite=bool(min(margins)>=0))
    return t,point,margins
door={x['id']:A(x['faces']) for x in read('docs/architecture/inspectioning/machine-atlas/third/conjoint/layering-zero')['pieces'] if x['id'].startswith('gallery-door:1:')}
jamb=door['gallery-door:1:principal'][0]
floor=door['gallery-door:1:ground']
same(jamb[:,1].min()-floor[:,:,1].max(),.64)
source=Path('lib/public_situation_machine_turn_zero/workshop/one_cubical_doorway.ex').read_text()
pieces=[A(json.loads('['+p+']')) for p in re.findall(r'box\((\[[^\n]*?\])\)',source.split('ptc =')[1].split('mounts =')[0])]
same(pieces[3:7],export['axle']['floor'])
def clip(pair,box):
    a,b=pair
    lo,hi=box
    left,right=0.,1.
    for pos,delta,l,h in zip(a,b-a,lo,hi):
        if abs(delta)<1e-12:
            if not l<=pos<=h:return
        else:
            x,y=sorted(((l-pos)/delta,(h-pos)/delta))
            left,right=max(x,left),min(y,right)
    if left<right:return left,right,a+left*(b-a),a+right*(b-a)
F=P*[1,0,1]
cuts={i:clip([P,F],p) for i,p in enumerate(pieces) if clip([P,F],p)}
assert set(cuts)=={5,9}
emit(cabinet=cuts,door=jamb,ground=floor)
for name,row in [('native',dict(basis=np.eye(3),scale=1,local={'G':G})),*rooms.items()]:
    basis=A(row['basis'])
    scale=row['scale']
    origin=A(row['local']['G'])
    def place(q):
        out=origin+scale*(A(q)-G)@basis
        same(G+(out-origin)@basis.T/scale,q)
        return out
    emit(room=name,origin=origin,footprint=place(square),seam=place([P,*cuts[9][2:],*cuts[5][2:],F]),door=place(jamb),cylinder=place(export['cylinder']))
    for section in ct['bellows']:
        q=A(section['reference'])
        emit(room=name,degrees=section['angle'])
        for kind in ['section','opening']:
            face=place(section[kind][:4])
            def test(label,a,b):
                return measure(label+' '+kind,place(a),place(b),face,axes@basis)
            t,p,m=test('S-W',S,W)
            r,h,n=test('W-S',W,S)
            same(t+r,1)
            same(p,h)
            same(m,n)
            if kind=='opening':
                assert (min(m)>=0)==(section['angle']<24)
                j,k,l=test('reference-S',q,S)
                same(k,face.mean(0))
                same(l,scale*A([.09,.07]))
                emit(centerMinusFixed=k-p)
stock=A(export['axle']['stock']['bounds'])
def hits(paths):
    for i,path in enumerate(paths):
        for j,pair in enumerate(zip(path,path[1:])):
            cut=clip(pair,stock)
            if cut:emit(path=i,segment=j,interval=cut[:2],length=norm(cut[3]-cut[2]))
for deg in [90,135]:
    c,s=np.cos(np.radians(deg)),np.sin(np.radians(deg))
    emit(upper=deg)
    hits([P+(A(p)-P)@A([[1,0,0],[0,c,s],[0,-s,c]]) for p in law['piece']['upper']])
for pose in export['poses']:
    emit(table=pose['tilt'],center=pose['center'])
    hits(A(pose['rims']))
# Finite Gallery datum under the principal jamb. Never silently extend to the missing floor cells.
j=jamb.mean(0)
foot=j.copy()
foot[1]=floor[0,0,1]
for idx,face in enumerate(floor):
    edge=np.roll(face,-1,axis=0)-face
    tests=np.cross(edge,foot-face)[:,1]
    if min(tests)>=-1e-10 or max(tests)<=1e-10:
        emit(jambProjection=foot,cell=idx)
d=foot-F
emit(footToGallery=d,back=-d,axleToSacral=F-G,cylinderMinusF=A(export['cylinder']).mean(0)-F)
# Bound independent of upper-face yaw or pairing, conditional on purchasing inside FOUR.
emit(minimumMaximumPlanRun=(np.hypot(8,4)-np.hypot(4,4))/2)
edge=floor[3,1:3]
same(edge,floor[4,[0,3]])
same(foot,edge[1]+(edge[0]-edge[1])/9)
same(norm(foot-edge[1]),.02)
same(norm(foot-edge[0]),.16)
same(min(jamb[:,1])-foot[1],.64)
for name,row in rooms.items():
    B=A(row['basis'])
    s=row['scale']
    target=A(row['local']['G'])+s*(foot-G)@B
    delta=s*(foot-F)@B
    same(target-delta,row['local']['F'])
    emit(room=name,footToEdge=delta,edgeToFoot=-delta,target=target)
same(A(export['cylinder']).mean(0)-F,[0,.5215,.5662123658896592])
