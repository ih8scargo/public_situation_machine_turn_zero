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
door={x['id']:A(x['faces']) for x in read('docs/architecture/inspectioning/machine-atlas/third/conjoint/layering-zero')['pieces'] if x['id'].startswith('gallery-door:1:')}
jamb=door['gallery-door:1:principal'][0]
floor=door['gallery-door:1:ground']
G=square.mean(0)
F=P*[1,0,1]
civic=read('priv/grounding/eighteenth/civic-registration')
targets=A([A(w['opening'][:4]).mean(0) for w in civic['wedgings']])
faces={k:A(export[k]['corners']) for k in ('monitor','here','staging')}
faces.update({k:A(ct['paths'][k][0][:4]) for k in ('c-monitor','c-pane-near')})
faces.update(ground=square,principal=jamb)
faces.update({row["id"]:A(row["boundary"][:4]) for row in law["squares"]})
def cut(s,q,face):
    a,b,c,d=face
    same(c,b+d-a)
    e,f=b-a,d-a
    normal=unit(np.cross(e,f))
    u,v,t=np.linalg.solve(np.stack([e,f,s-q],axis=1),s-a)
    hit=s+t*(q-s)
    same(hit,a+u*e+v*f)
    return t,hit,A([min(u,1-u)*norm(e),min(v,1-v)*norm(f)]),A([s-a,q-a])@normal
for name,row in [('native',dict(basis=np.eye(3),scale=1,local={'G':G})),*rooms.items()]:
    basis=A(row['basis'])
    scale=row['scale']
    origin=A(row['local']['G'])
    def place(q):
        out=origin+scale*(A(q)-G)@basis
        same(G+(out-origin)@basis.T/scale,q)
        return out
    emit(frame=name,scale=scale,anchors=place([S,W,P,F,G]),faces={k:place(v) for k,v in faces.items()})
    for k,face in faces.items():
        passing=[]
        for i,q in enumerate(targets,1):
            t,h,m,sign=cut(S,q,face)
            for a,b,r in [(S,q,t),(q,S,1-t)]:
                tr,hr,mr,sr=cut(place(a),place(b),place(face))
                same(tr,r)
                same(hr,place(h))
                same(mr,scale*m)
                same(sr,scale*np.linalg.det(basis)*(sign if a is S else sign[::-1]))
            if 0<=t<=1 and min(m)>=0:passing.append(i)
            emit(frame=name,face=k,index=i,start=place(S),target=place(q),hit=place(h),
                 t=t,reverse=1-t,margin=scale*m,signed=scale*np.linalg.det(basis)*sign,
                 ranges=scale*A([norm(q-S),norm(q-W)]))
        if k=='monitor':assert passing==[2,3]
