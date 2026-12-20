"""At repository root, Python 3 with NumPy and Node 24. Prints evidence only."""
import json
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

import numpy as np

native = '308797dcc710d8fc67f826a3ec72331436018f93'
bill = '298655a34bf7dccad8d82a93014886f6270f319b'
folder = Path(__file__).resolve().parent.relative_to(Path.cwd())
worldfile = 'docs/architecture/inspectioning/machine-atlas/source-world.json'
civicfile = 'priv/grounding/eighteenth/civic-registration.json'
chartfile = 'priv/grounding/twentieth/lawful-relationings.json'


def read(path, revision=native):
    return subprocess.check_output(['git','show',f'{revision}:{path}'])


def atlas(name):
    return json.loads(read(folder / (name+'-xxvi.json'),bill))


def eq(a,b):
    np.testing.assert_allclose(a,b,rtol=0,atol=1e-9)


world, civic, chart = [json.loads(read(p)) for p in (worldfile,civicfile,chartfile)]
near, seal, house = map(atlas,['near','seal','house'])
S = np.array(civic['registration']['eye'])
eq(S,world['eye'])
W,P,G,F = [np.array(seal['points'][k]) for k in 'WPGF']
ground = np.array(seal['purchases']['ground'][:4])
eq(ground.mean(0),G)
eq(ground,house['squares']['groundedHere'])
D = np.mean(world['six'],axis=0)
D[1] = 0
radius = np.ptp(world['six'],axis=0)[0]/2
eq(radius,3)
eq(np.abs(ground-G),np.tile([2,0,2],(4,1)))
t = W[1]/(W[1]-P[1])
X = W+t*(P-W)
eq(X,seal['points']['X'])
eq(X+(1-1/t)*(W-X),P)
B = np.array(chart['chart']['basis'])
eq(B@B.T,np.eye(3))
out = dict(native=native,atlas=bill,G=G,disk=D,X=X,WPparameter=t,XWparameterP=1-1/t,
           trials={},rooms={},signedBounds={})
# An axis-parallel FOUR inside the disk cannot reach below this z.
low = D[2]-np.sqrt(radius**2-2**2)
out['signedBounds'] = dict(minZ=low,shortfall=low-X[2],
    leastRadiusToCoverX=np.hypot(2,D[2]-X[2]),Xdisk=radius-np.linalg.norm(X-D))
assert low>X[2] and out['signedBounds']['Xdisk']>0
for name,center in [('fixed',G),('concentric',D),('furthestRear',[D[0],0,low+2]),
                    ('touchX',[D[0],0,X[2]+2])]:
    delta = np.array(center)-G
    corners = ground+delta
    eq(corners-delta,ground)
    row = dict(delta=delta,inverse=-delta,chartB=delta@B,
               diskMargins=radius-np.linalg.norm(corners-D,axis=1),
               squareMargins={k:2-np.max(abs(q-center)) for k,q in [('X',X),('F',F),('G',G)]})
    eq(row['chartB']@B.T,delta)
    out['trials'][name]=row

for key,room in house['apertures'].items():
    scale,origin,U = room['scale'],np.array(room['G']),np.array(room['basis'])
    def place(q):
        return origin+scale*(q-G)@U
    def back(q):
        return G+(q-origin)@U.T/scale
    eq(place(S),room['eye'])
    eq(back(place(X)),X)
    shift=place(D)-origin
    eq(back(place(ground)+shift)-shift@U.T/scale,ground)
    eq(place(X)+(1-1/t)*(place(W)-place(X)),place(P))
    pane=np.array(room['corners'])
    n=U[2]
    results={}
    for name,points in [('opening02',civic['wedgings'][1]['opening'][:4]),
                        ('opening03',civic['wedgings'][2]['opening'][:4]),
                        ('common02',near['rows'][1]['common'])]:
        pts=np.array(points)
        eye=place(S)
        rays=place(pts)-eye
        forward=((pane[0]-eye)@n)/(rays@n)
        reverse=((pane[0]-place(pts))@n)/(-rays@n)
        eq(forward+reverse,1)
        assert np.all((forward>0)&(forward<1))
        cuts=eye+forward[:,None]*rays
        eq(cuts,place(pts)-reverse[:,None]*rays)
        eq(back(place(pts)-rays),np.tile(S,(len(pts),1)))
        heights=1000*((cuts-pane[0])@U[1])
        assert max(heights)<0
        results[name]=dict(forward=forward,reverse=reverse,aboveSillMM=heights,bestMM=max(heights))
    out['rooms'][key]=dict(shiftMetres=shift,inverseMetres=-shift,
        fixedX=place(X),inverseX=back(place(X)),cuts=results,
        diskBoundShortfallMM=1000*(low-X[2])*scale)

# Replay the unchanged isolated decoder tests with their own relative fixture paths.
test='test/js/gobbs_xxxvi_test.mjs'
module='assets/js/at-rest-decoder.js'
with TemporaryDirectory() as root:
    for path in [test,module,civicfile,worldfile]:
        dst=Path(root)/path
        dst.parent.mkdir(exist_ok=True,parents=True)
        dst.write_bytes(read(path))
    run=subprocess.check_output(['node','--test','--test-reporter=tap',test],cwd=root,text=True)
    out['tests']=[line for line in run.splitlines() if line.startswith('ok ')]
    assert len(out['tests'])==5
    driver="""
import {parkedBearing,recoverBearing,claspReceipt,showDetent} from './assets/js/at-rest-decoder.js'
""" + 'const prepared=' + read(test).decode().split('const prepared=',1)[1].split('test("',1)[0] + """
const arch={focus:'gallery',stage:1,receiverIndex:2,source:{},aspect:'eye',side:'A'}
const park=parkedBearing(before,arch)
arch.stage=6
const copy=recoverBearing(park,structuredClone(before),arch)
const original=recoverBearing(park,before,arch)
const log=[]
const el={dataset:{},set textContent(v){log.push(v)}}
for (let i=0;i<3;i++) showDetent(el,claspReceipt(before,params,{context:next},next))
console.log(JSON.stringify({copy,original,stage:arch.stage,afterReceipt:recoverBearing(park,next,arch),log}))
"""
    check=json.loads(subprocess.check_output(['node','--input-type=module'],input=driver,text=True,cwd=root))
    assert check['original'] and check['stage']==1 and not check['copy'] and not check['afterReceipt']
    assert len(check['log'])==1
    out['isolated']=check
coilfile='docs/architecture/inspectioning/one-working-machine/operating-witness.json'
later='0473c4b450f943c3791a15ba793ce7d572a9fd3c'
for path in [coilfile,worldfile,civicfile,chartfile,module,test]:
    assert read(path)==read(path,later)
out['identicalInputsAt']=later
coil=np.array(json.loads(read(coilfile))['assembly']['coil'])
seat=np.array(world['stock']['cb:seat']['bounds'])


def interval(a,b):
    lo,hi=0.,1.
    for i,step in enumerate(b-a):
        if abs(step)<1e-12:
            if not seat[0,i]<=a[i]<=seat[1,i]:
                return None
        else:
            x,y=sorted((seat[:,i]-a[i])/step)
            lo,hi=max(lo,x),min(hi,y)
    return [lo,hi] if lo<=hi else None


out['pairs']=[]
for i in range(49):
    eq(coil[i]-coil[i+96],[0,1,0])
    pair=[]
    for idx in [i,i+96]:
        q=coil[idx]
        seatCut=interval(S,q)
        if seatCut is not None:
            eq(interval(q,S),1-np.array(seatCut[::-1]))
        cuts={}
        for label,height in [('lower',1.1),('ground',0),('raised',2.4)]:
            t=(height-S[1])/(q[1]-S[1])
            inv=(height-q[1])/(S[1]-q[1])
            point=S+t*(q-S)
            eq(t+inv,1)
            eq(point,q+inv*(S-q))
            for r in house['apertures'].values():
                def local(p):
                    return r['G']+r['scale']*(p-G)@r['basis']
                eq(local(S)+t*(local(q)-local(S)),local(point))
            cuts[label]=dict(t=t,inverse=inv,point=point,margin=2-max(abs((point-G)[[0,2]])))
        pair.append(dict(index=idx,Q=q,seat=seatCut,cuts=cuts))
    out['pairs'].append(pair)
out['contactIndices']=[[pair[k]['index'] for pair in out['pairs'] if pair[k]['seat']] for k in (0,1)]
print(json.dumps(out,default=lambda a:a.tolist(),ensure_ascii=False,indent=2))
