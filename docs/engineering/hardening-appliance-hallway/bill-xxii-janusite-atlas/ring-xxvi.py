"""Rebuild the CR-123 decoder in the repository root using Python, NumPy and Node."""
import json
from pathlib import Path
from subprocess import check_output, run
import numpy as np

base = Path(__file__).resolve().relative_to(Path.cwd()).with_suffix('')
native = 'f9f1c9147e1bd4757aa29c34755435c13409bbd2'
prior = '654c215345a47517455e42f55a3b20eac0ae2c5f'
sources = {}
def read(path, rev=native):
    sources[str(path)] = rev
    return json.loads(check_output(['git','show',f'{rev}:{path}']))

def old(name):
    return read(base.parent/(name+'.json'),prior)

A = lambda q: np.asarray(q,float)
norm = np.linalg.norm
unit = lambda q: q/norm(q)
def eq(a,b):
    np.testing.assert_allclose(a,b,atol=2e-10,rtol=0)

e = 'priv/grounding/eighteenth/'
t = 'priv/grounding/twentieth/'
civic = read(e+'civic-registration.json')
survey = read(e+'responsive-registration.json')
law = read(t+'lawful-relationings.json')
ct = read(t+'twentieth-c-relationings.json')
step = read(t+'continuing-relationings.json')['pivot']['upper']['step']
ins = 'docs/architecture/inspectioning/'
parts = {q['id']:q['paths'] for q in read(ins+'one-working-machine/composition.json')['things']}
stock = read(ins+'machine-atlas/source-world.json')['stock']
house = old('house-xxvi')
seal = old('seal-xxvi')
xxv = old('advisory-xxv')
x,y,z = np.eye(3)
S = A(civic['registration']['eye'])
W = A(ct['seam']['halfSections'][0]['path'][0])
G,P = map(A,[law['groundward'],law['pivot']])
F = P-P[1]*y
foot = S+((W-S)@z)*z
eq(foot-S,2*z)
def frame(q,u,v):
    return A([q-u-v,q+u-v,q+u+v,q-u+v])

def rect(l,r,b,h,d):
    return A([[l,b,d],[r,b,d],[r,h,d],[l,h,d]])

def cut(a,b,face):
    p,q,_,r = A(face)[:4]
    u,v = q-p,r-p
    n = unit(np.cross(u,v))
    den = (b-a)@n
    if abs(den)<1e-12:
        return dict(parallel=True,offset=(a-p)@n)
    k = (p-a)@n/den
    point = a+k*(b-a)
    eq(point,b+(1-k)*(a-b))
    uv = [(point-(p+(u+v)/2))@unit(axis) for axis in (u,v)]
    edges = [norm(axis)/2-abs(h) for axis,h in zip((u,v),uv)]
    state = 'behind' if k < -1e-10 else 'beyond' if k>1+1e-10 else 'outside' if min(edges)<-1e-10 else 'hit'
    return dict(t=k,back=1-k,point=point,uv=uv,margins=edges,state=state)

# Clip in the actual opening plane against the four planes of the finite Eye pyramid.
def visible(opening,receiver):
    poly=list(opening)
    center=receiver.mean(0)
    for a,b in zip(receiver,np.roll(receiver,-1,axis=0)):
        n=np.cross(a-S,b-S)
        n*=np.sign((center-S)@n)
        new=[]
        for p,q in zip(poly,poly[1:]+poly[:1]):
            u,v=(p-S)@n,(q-S)@n
            if u>=0:
                new.append(p)
            if (u>=0)!=(v>=0):
                new.append(p+(q-p)*u/(u-v))
        poly=new
    if not poly:
        return dict(area=0,vertices=[])
    assert min(q[2] for q in poly)>receiver[0,2]
    area=sum(norm(np.cross(p-poly[0],q-poly[0]))/2 for p,q in zip(poly[1:],poly[2:]))
    center=A(poly).mean(0)
    witness=cut(S,center,receiver)
    assert witness['state']=='hit'
    return dict(area=area,vertices=poly,sample=center,incidence=witness)

C=W-2*y
seam=W+(P[1]-W[1])*y
faces=dict(FOUR=frame(C,2*x,-2*y),Near=A(parts['square'][0][:4]),
           upper=frame(seam+2*y,2*x,2*y),lower=frame(seam-2*y,2*x,2*y),
           HERE=frame(W-2*z,2*x,-2*z),Ground=A(law['squares'][0]['boundary'][:4]),
           THERE=A(house['squares']['prepared']),Slate=A(parts['gallery-door'][0][:4]))
eq(faces['FOUR'],house['squares']['monitor'])
for k in ['monitor','glass']:
    (left,low,d),(right,high,d2)=stock['cb:'+k]['bounds']
    faces[k]=rect(left,right,low,high,d)
    faces[k+'Exit']=rect(left,right,low,high,d2)
left,_,front=survey['screens']['perch'][0]
right,crown,_=survey['screens']['perch'][2]
axle=A(stock['cb:square-axle']['bounds'])
width=axle[1,0]-axle[0,0]
low=faces['monitor'][2,1]+2*width
high=crown-width
flat=rect(left+width,axle[0,0]-width,low,high,front)
N=flat.mean(0)
eq(N,[1.97,3.91,-1])
for i in [0,1]:
    faces['Ninth'+str(i)]=rect(axle[0,0],right-3*width,low,high,front+i*width)
faces['flat']=flat
chart=law['chart']
B=A(chart['basis'])
across=lambda q:(A(q)-W)@B+chart['table']
table=A(survey['table']['point'])
eq(across(W)-table,y)
faces['Cross']=A(civic['cross']['paths'][0][:4])
faces['CrossUp']=across(faces['Cross'])
R=dict(sources=sources,S=S,G=G,P=P,F=F,W=W,C=C,foot=foot,N=N,faces=faces,
       table=table,up=across(W),oneUp=parts['one-up'][0],seam=seam,
       cob=civic['registration']['cob'],roof=house['roof'],tube=house['roundabout']['tube'],
       projection=parts['main-projection'][0],hips=civic['registration']['hips'],
       cells=seal['seam']['layering']['cells'],J=seal['seam']['layering']['J'],
       opening=house['roof']['opening'],rows=[],rooms={},fold=[])
limit=len(ct['seam']['halfSections'])
for i in range(-limit,limit+1):
    angle=i*step/limit
    c,s=np.cos(np.radians(angle)),np.sin(np.radians(angle))
    rot=A([[1,0,0],[0,c,s],[0,-s,c]])
    grip=seam+x*2*i/limit
    moved=grip+(faces['upper']-seam)@rot
    eq((moved-grip)@rot.T+seam,faces['upper'])
    R['fold'].append(dict(station=i,angle=angle,grip=grip,upperComparison=moved))

for wedge in civic['wedgings']:
    op=A(wedge['opening'][:4])
    a,b,c,d=op
    mid=(a+c)/2
    u,v=unit(a-b),unit(d-a)
    inward=np.cross(u,v)
    eq([norm(a-b),norm(d-a)],[.84,2.05])
    eq((op-mid)@A([u,v,inward]).T@A([u,v,inward])+mid,op)
    delta=mid-S
    tests={k:cut(S,mid,f) for k,f in faces.items()}
    ref=xxv['monitor'][wedge['id']]
    eq(tests['FOUR']['t'],ref['t'])
    eq(min(tests['FOUR']['margins']),ref['margin'])
    assert ref['state']==tests['FOUR']['state']
    row=dict(id=wedge['id'],center=mid,opening=op,floor=wedge['floor'],basis=[u,v,inward],
             ray=unit(delta),inverse=-unit(delta),length=norm(delta),fromW=norm(mid-W),
             yaw=np.degrees(np.arctan2(delta[0],delta[2])),
             pitch=np.degrees(np.arcsin(delta[1]/norm(delta))),tests=tests,
             own=cut(S,mid,op),fromNinth={k:cut(N,mid,f) for k,f in faces.items()},
             footprint={k:visible(op,faces[k]) for k in ['FOUR','Near','monitor','glass','Slate','upper','Cross']}
                       if min(op[:,2])>front else {})
    R['rows'].append(row)
    print(row['id'],[k for k,h in tests.items() if h.get('state')=='hit'],
          {k:round(h['area'],6) for k,h in row['footprint'].items()})
assert [i+1 for i,r in enumerate(R['rows']) if r['tests']['FOUR']['state']=='hit']==[2,3]
assert [i+1 for i,r in enumerate(R['rows']) if r['fromW']>6]==[5,6,7]
probe=R["rows"][1]["footprint"]["glass"]["sample"]
R["probe"]=dict(point=probe,tests={k:cut(S,probe,f) for k,f in faces.items()})
print("sample",[(k,q["margins"]) for k,q in R["probe"]["tests"].items() if q.get("state")=="hit"])
assert all(R["probe"]["tests"][k]["state"]=="hit" for k in ["Cross","FOUR","Near","monitor","glass","glassExit","Slate"])
for name,owner in house['apertures'].items():
    M=A(owner['basis'])
    scale=owner['scale']
    def place(q):
        return owner['G']+(A(q)-G)@M*scale
    eq(place(S),owner['eye'])
    room=dict(phase=owner['phase'],receiver=owner['receiver'],chair=owner['chair'],
              eye=place(S),G=place(G),basis=M,scale=scale,foot=place(foot),
              glass=owner['corners'],phone=owner['poses']['portrait']['screenCenter'],
              lens=owner['poses']['portrait']['origin'],rows=[])
    for row in R['rows']:
        mid=row['center']
        tests={}
        for key,transform in [('A',place),('B',lambda q:place(across(q)))]:
            hits={}
            for k,f in faces.items():
                h=cut(transform(S),transform(mid),transform(f))
                ref=row['tests'][k]
                if 't' in ref:
                    eq(h['t'],ref['t'])
                    eq(h['margins'],A(ref['margins'])*scale)
                    assert h['state']==ref['state']
                hits[k]=h
            tests[key]=dict(origin=transform(S),center=transform(mid),hits=hits)
        room['rows'].append(dict(charts=tests,glass=cut(place(S),place(mid),owner['corners'])))
    room["probe"]=cut(place(S),place(probe),owner["corners"])
    print(name,room["probe"])
    R['rooms'][name]=room
    print(name,[v['glass']['state'] for v in room['rows']])
    nativeGlass=(A(owner['corners'])-owner['G'])@M.T/scale+G
    for r,j in zip(R['rows'][:3],room['rows']):
        j['area']=visible(r['opening'],nativeGlass)
        j['cornerMargins']=[cut(S,q,nativeGlass)['margins'] for q in r['opening']]
        assert j['area']['area']==0
    eq(nativeGlass.mean(0),G+(A(owner['corners']).mean(0)-owner['G'])@M.T/scale)
    print(name,'highest /02',max(q[1] for q in room['rows'][1]['cornerMargins'])*scale)
R['crossOnTable']=faces['CrossUp']-y
R['galleryToTable']=[]
for row in R['rows']:
    # Unit direction is a diagnostic, not a newly appointed starting point.
    delta=table-row['center']
    R['galleryToTable'].append(dict(delta=delta,length=norm(delta),one=unit(delta),
                                    remainder=norm(delta)-1,back=-unit(delta)))
assert all(q['length']>1 for q in R['galleryToTable'])
for q in R['rows']:
    eq(q['own']['t'],1)
    eq(q['own']['uv'],[0,0])
assert [r['tests']['Cross']['state'] for r in R['rows'][1:3]]==['outside','outside']
R['optics']={}
for key,start in [('eye',S),('lightOrigin',A(R['projection'][0])),('flat',N)]:
    R['optics'][key]=[cut(start,A(R['opening']),faces['Ninth'+str(i)]) for i in (0,1)]
R['longhouse']=ct['direction']['out']
R['pan']=stock['cb:seat']['bounds']
R['risk']={'upper':None,'electedDoor':None,'physicalPairing':None,'TERM':None}
base.with_suffix('.json').write_text(json.dumps(R,default=lambda q:q.tolist(),allow_nan=False,indent=2)+'\n')
run(['node',str(base)+'.mjs'],check=True)
