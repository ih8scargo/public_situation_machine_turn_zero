"""Run from a Git checkout with the archived commits and NumPy.
Optional argument is the stdout of tail.exs run at 1c419e18.
Otherwise use the frozen native observations in witness.json.
"""
import json, subprocess, sys
from pathlib import Path
import numpy as np

root=Path(__file__).resolve().parent
read=lambda p:json.loads((root/p).read_text())
out=root/'witness.json'
capture=(json.loads(Path(sys.argv[1]).read_text().split('CR128=')[-1]) if len(sys.argv)>1
         else read('witness.json')['capture'])
v=json.loads(subprocess.check_output(['git','show','f4ddbdb41f667e551c711345a9c759c237495dae:docs/engineering/hardening-appliance-hallway/gobbs-cr124/verification.json']))
atlas=read('../bill-cr119/cr125/witness.json')
d=read('../bill-cr119/native.json')
arr=np.asarray
norm=np.linalg.norm
unit=lambda p:p/norm(p)
R=arr([[1,0,0],[0,0,1],[0,-1,0]])
b=arr([3,5.02,.4])
B=lambda p:arr(p)@R.T+b
inv=lambda p:(arr(p)-b)@R
def axes(q):
    u,w=unit(q[1]-q[0]),unit(q[3]-q[0])
    assert abs(u@w)<1e-10
    return arr([u,w,np.cross(u,w)])

def face(corners):
    q=arr(corners)
    return dict(origin=q[0],frame=axes(q),limits=[norm(q[1]-q[0]),norm(q[3]-q[0])])

def disk(center,frame,inner,outer):
    return dict(origin=arr(center),frame=arr(frame),radii=[inner,outer])

def reciprocal(a):
    return dict(a,origin=B(a['origin']),frame=a['frame']@R.T)

def hit(a,o,l):
    u,w,n=a['frame']
    delta=a['origin']-o
    den=n@l
    if abs(den)<1e-11:
        return dict(relation='in plane' if abs(delta@n)<1e-10 else 'parallel')
    t=delta@n/den
    p=o+t*l
    uv=(p-a['origin'])@arr([u,w]).T
    if 'limits' in a:
        uv=uv/a['limits']
        margin=min(min(uv),1-max(uv))
    else:
        low,high=a['radii']
        margin=min(norm(uv)-low,high-norm(uv)) if low else high-norm(uv)
    return dict(t=t,den=den,point=p,uv=uv,margin=margin,
                domain=bool(margin>=-1e-10),forward=bool(t>1e-10 and margin>=-1e-10))

def signed_hits(faces,o,l):
    answers={}
    for k,a in faces.items():
        x=hit(a,o,l)
        y=hit(reciprocal(a),B(o),R@l)
        if 't' in x:
            assert np.allclose(x['uv'],y['uv']) and abs(x['t']-y['t'])<1e-9
            assert norm(inv(y['point'])-x['point'])<1e-9
        else: assert x==y
        answers[k]=x
    return answers

controls={k:face(q) for k,q in capture['plates'].items()}
controls.update(monitorSkin=face(d['world'][0]['faces'][0]),glass=face(d['world'][1]['faces'][0]),
                reliableMonitor=face(d['reliable']['monitor']['corners']))
perch=d['perch']
for k,q in zip(['front','rear','eighth'],[*perch['aperture'],perch['eighth']]):
    controls[k]=face(q)
t=capture['table']
X,Y,Z=np.eye(3)
controls['registeredTop']=disk([t['center'][0],t['top'],t['center'][2]],[X,-Z,Y],t['bore'],t['radius'])
table=capture['tableProjection']
for k,field in [('room01','path'),('handle90','handlePath')]:
    q=arr(table[field])
    o=arr(table['pivot'])
    u,w=unit(q[0]-o),unit(q[8]-o)
    controls[k]=disk(o,[u,w,np.cross(u,w)],0,norm(q[0]-o))
assert np.allclose(controls['handle90']['frame'][2],-Z)
# Preserve the two independently supplied records, including the signs of both local axes.
local={}
for name,ship in [('issuing','A'),('receiving','B')]:
    s=v['native'][name]
    point=inv if s['chart']=='B' else arr
    vector=lambda p:arr(p)@R if s['chart']=='B' else arr(p)
    H=point(s['incidence']['center'])
    Q=point(s['section'])
    screen=point(s['screen'])
    basis=axes(Q)
    assert np.allclose(Q,atlas['records'][ship]['section'])
    assert np.allclose(H,screen.mean(0)) and np.allclose(H,Q.mean(0))
    faces={**controls,'screen':face(screen),'VII':face(Q),
           'upper':face(point(s['squares'][0])),'lower':face(point(s['squares'][1]))}
    rays={}
    for kind,ray in s['rays'].items():
        o,l=point(ray['origin']),vector(ray['direction'])
        actual=signed_hits(faces,o,l)
        aimed=signed_hits(faces,o,H-o)
        assert abs(actual['screen']['t']-ray['retained']['parameter'])<1e-9
        assert not actual['screen']['domain']
        assert np.allclose(aimed['screen']['uv'],[.5,.5]) and np.isclose(aimed['screen']['t'],1)
        assert aimed['VII']['forward'] and np.allclose(aimed['VII']['point'],H)
        # Distance of the forward ray to the finite vertical common purchase.
        p,q=point(s['purchase'])
        edge=q-p
        candidates=[]
        t0,u0=np.linalg.lstsq(np.column_stack([l,-edge]),p-o,rcond=None)[0]
        if t0>=0 and 0<=u0<=1:candidates.append((t0,u0))
        candidates += [(max(0,(p+j*edge-o)@l/(l@l)),j) for j in [0,1]]
        candidates += [(0,np.clip((o-p)@edge/(edge@edge),0,1))]
        dist,tmin,umin=min((norm(o+t*l-p-j*edge),t,j) for t,j in candidates)
        assert dist>0
        rays[kind]=dict(origin=o,direction=l,localDirection=basis@l,retained=actual,aimed=aimed,
                        verticalMinimum=[dist,tmin,umin],angleToH=np.degrees(np.arccos(unit(l)@unit(H-o))))
    assert rays['eye']['retained']['monitor']['forward']
    assert abs(rays['light']['retained']['monitor']['t'])<1e-10
    assert not rays['light']['retained']['two']['domain']
    # Proper chart for a local read of the civic cap. No grant or World attachment.
    head=capture['headControls'][name]
    cap=arr(head['leadingCap'])
    uvn=(cap-H)@basis.T
    assert np.allclose(uvn@basis+H,cap)
    assert min(map(min,head['capRimMargins']))<0
    local[ship]=dict(phase=s['phase'],turn=s['turn'],H=H,here=point(s['here']),frame=basis,
                     screen=screen,section=Q,capInVII=uvn,rays=rays,
                     faces={k:a for k,a in faces.items() if k not in controls})
a,c=local.values()
W=c['frame'].T@a['frame']
assert np.allclose(a['H'],c['H']) and not np.allclose(a['section'],c['section'])
assert np.allclose((a['section']-a['H'])@W.T+c['H'],c['section'])
assert np.allclose(B(a['H']),v['native']['issuing_in_b']['center'])
assert not np.allclose(v['native']['issuing_in_b']['u'],v['native']['receiving']['incidence']['u'])
for k in ['eye','light']:
    assert np.allclose(a['rays'][k]['direction'],c['rays'][k]['direction'])
    assert not np.allclose(W@a['rays'][k]['direction'],c['rays'][k]['direction'])
# Native aimed EIGHTH control is its own phase.
openings={}
for k in ('eye','aimed_light'):
    r=perch['optics'][k]
    o=arr(r['from'])
    hits=signed_hits(controls,o,arr(r['toward'])-o)
    openings[k]=[hits[key] for key in ['front','rear','eighth']]
    assert all(h['domain'] and abs(h['t']-prior['parameter'])<1e-10 for h,prior in zip(openings[k],r['hits']))
# Numerical equality alone cannot stand in for same-source succession.
first,last=capture['turns']
assert first['predecessor']['tail'] is None and capture['zeroTail']['origin'] is None
assert first['term']!=last['term'] and first['file']==last['file']
assert first['extent']==24 and last['extent']==27
assert first['road']['path']==last['road']['path'] and first['road']['registration']!=last['road']['registration']
assert first['tail']['A']['point']==last['pin']==last['purchase']['charts']['A']['from']
assert last['source']==dict(turn=1,material=first['material'],revision=first['term'])
assert last['pin']!=last['road']['path'][0]
for r in [first,last]:
    ta,tb=r['tail']['A'],r['tail']['B']
    assert np.allclose(B(ta['point']),tb['point']) and np.allclose(R@ta['direction'],tb['direction'])
    path=arr(r['road']['path'])
    assert np.isclose(norm(np.diff(path,axis=0),axis=1).sum(),r['road']['developed'])
    assert np.allclose(arr(r['cap']).mean(0),path[0])
    assert r['seventh']['inverse']<1e-10
    origin=arr(ta['point'])-.01*arr(ta['direction'])
    r['terminalHundredth']=[origin,B(origin)]
    r['capFrame']=axes(arr(r['cap']))
assert first['sixth']==last['sixth'] and not np.allclose(first['seventh']['carried'],last['seventh']['carried'])
assert all(v['authorityControls'][0]['controls'].values()) and v['authorityControls'][1]['separateAnswer']
checks=[item for run in v['receipt'] for item in run['layouts']]
assert all(item['exactReturn'] and item['turns']==[1,0] and item['noMaterial'] for item in checks)
assert v['held']['turn']==0 and v['held']['acquired'] is None and v['held']['initialPulse']!=v['held']['finalPulse']
assert v['isolated']['repeatSafe'] and v['isolated']['reconstructedReceipt']
assert v['secondTurn']['refusedAfterNewPoint'] and v['secondTurn']['unchangedOnRegard']
# The digital address test uses both recipient-local sections, never a new grant.
seam={}
for s in [-2.01,-2,-.01,0,.01,2,2.01]:
    pts=[]
    for z in local.values():
        q=z['H']+s*Y
        face0=z['faces']['screen']
        uv=(q-face0['origin'])@face0['frame'][:2].T/face0['limits']
        depth=(q-z['H'])@z['frame'][2]
        assert np.isclose(depth,.8583622481510413*s)
        assert bool(np.all((uv>=-1e-10)&(uv<=1+1e-10)))==(abs(s)<=2)
        assert bool(abs(depth)<1e-10)==(s==0)
        pts.append(dict(screenUV=uv,depth=depth))
    seam[str(s)]=pts
# Resolve the actual ordered 32-edge handle outline, not just its radius.
outline=arr(table['handlePath'])
edges=np.diff(outline,axis=0)
assert np.allclose(outline[0],outline[-1])
for z in local.values():
    for k,ray in z['rays'].items():
        contact=ray['retained']['handle90']
        margins=np.cross(edges,contact['point']-outline[:-1])@(-Z)/norm(edges,axis=1)
        contact['polygonMargin']=min(margins)
        assert (min(margins)>0)==(k=='eye')
    eye=z['rays']['eye']
    assert 0<eye['retained']['monitor']['t']<eye['retained']['handle90']['t']
    assert not eye['aimed']['monitor']['domain']
    assert z['rays']['light']['retained']['rear']['forward']
    assert not z['rays']['light']['retained']['monitor']['forward']
# Exercise the pinned observer without a browser or any live writer.
clock=subprocess.check_output(['git','show',v['executable']+':assets/js/at-rest-score.js'],text=True)
clock_test="""
import assert from 'node:assert/strict'
let now=100
const performance={now:()=>now}
const c=Object.assign(Object.create(OperatorClock.prototype),{
  ms:250, reading:{},display:{},pattern:'Xx.',origin:100,field:()=>({})
})
const before={scope:'A',standing:{turn:0}}
const event=(n,s='A')=>({scope:s,restep:{acquired:{turn:n}}})
c.observe(before,event(0))
c.observe(before,event(2))
assert.equal(c.previous,undefined)
c.observe(before,event(1))
assert.equal(c.previous,100)
now=725
c.observe({scope:'A',standing:{turn:1}},event(2))
assert.match(c.reading.textContent,/2.50 pulses/)
c.observe(before,event(1,'B'))
assert.equal(c.previous,null)
assert.equal(c.ms,null)
assert.equal(before.standing.turn,0)
"""
subprocess.run(['node','--input-type=module'],input=clock+clock_test,text=True,check=True)

result=dict(seam=seam,capture=capture,commonVA=controls,local=local,rotation=W,openEighth= openings,
            receiptLayouts=len(checks),pulseControl=v['held'],refusals=v['authorityControls'][0]['controls'])
out.write_text(json.dumps(result,default=lambda x:x.tolist(),indent=2,sort_keys=True,ensure_ascii=False)+'\n')
