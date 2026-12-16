"""CR-131. Run from repository root with the sealed git objects and existing Three r184."""
import json, math, subprocess, timeit, tracemalloc, statistics, hashlib
from pathlib import Path
from math import dist, sin, cos, pi, sqrt
import numpy as np

out = Path(__file__).resolve().parent
exe = '1e3246383f1f7a20af8aa6f237b556468edb5659'
seal = '5b985ce63fd4786dc02e66fdfa9c083ad2497249'
sources = {}


def read(path, ref=exe):
    raw = subprocess.check_output(['git', 'show', ref + ':' + path])
    sources[path] = dict(commit=ref, sha256=hashlib.sha256(raw).hexdigest())
    return json.loads(raw)


def pack(obj):
    return json.dumps(obj, sort_keys=True, separators=(',', ':'), allow_nan=False).encode()


g = read('docs/engineering/hardening-appliance-hallway/gobbs-cr130/verification.json', seal)
assert g['executable'] == exe
n, paired = g['native'], g['paired']
a, b = n['issuing'], n['receiving']
course = paired['course']
prev, curr = course['previous'], course['current']
assert paired['turnsAfter'] == [2, 0] and paired['formerGrantRefused']
assert a['turn'] == 1 and b['turn'] == 0 and b['phase']['office'] == 'prepared'
assert course['pin'] == prev['tail'] == course['purchase_from'] == curr['tail']
assert course['same_path'] and not course['same_registration']
assert (prev['extent'], curr['extent']) == (24, 27)
assert not n['optical_course']['same_forward_address'] and n['mounted'] is None
ground = 'priv/grounding/'
atlas = 'docs/architecture/inspectioning/'
law = read(ground+'twentieth/lawful-relationings.json')
chart = law['chart']
rail = read(atlas+'machine-atlas/third/rail-source.json')['samples']
things = read(ground+'eighteenth/configurationings.json')['things']
guide = read(ground+'twentieth/twentieth-c-relationings.json')['seam']['halfSections'][0]['path'][0]
glass = {r['id']: r['paths'][0] for r in read(atlas+'one-working-machine/composition.json')['things']
         if r['id'] in ['glass-reference', 'glass-particular']}
bar = [[x, y+law['pivot'][1]-guide[1], z] for x,y,z in things['bar']['paths'][0]]
R = np.array(chart['basis']).T
T = np.array(chart['table']) - R @ chart['native']
assert np.linalg.det(R) == 1


def point(p):
    return (R @ p + T).tolist()


def signed():
    f, target = a['incidence'], n['issuing_in_b']
    residuals = [dist(point(f['center']), target['center'])]
    residuals.extend(dist(R @ f[k],target[k]) for k in ('u','v','normal'))
    residuals.extend(dist(point(p),q) for p,q in zip(f['ends'], target['ends'], strict=True))
    residuals.extend(dist(p,R.T @ (point(p)-T)) for p in f['ends'])
    assert max(residuals) < 1e-12
    # Independent CR-046 signed intermediate depth checks.
    # Local right-handed U,V,N. Positive rotation about V maps N to U.
    def hand(angle):
        t = angle*pi/180
        return [sin(t),0,cos(t)], -.32*sin(t)
    plus, minus = hand(90), hand(-90)
    assert plus[1] == -.32 and minus[1] == .32 and dist(hand(180)[0],hand(-180)[0]) < 1e-12
    key = dict(material='A1', phase=a['phase'], recipient='B', order=n['optical_course']['order'])
    origin = np.array(f['center'])
    axis = np.array(f['u'])
    def assess(scope, axis_read, mid_depth, independent, available=True):
        if scope != key:
            return 'held: scope/order'
        if not available:
            return 'held: underdetermined'
        # Trusted original A, independent endpoints in B and signed intermediate.
        recovered = R.T @ np.subtract(*independent[::-1]) / f['length']
        if dist(recovered,axis)>1e-12 or abs(mid_depth-plus[1])>1e-12:
            return 'held: conflicting witnesses'
        if dist(axis_read,axis)<1e-12:
            return 'retain'
        if dist(axis_read,-axis)>1e-12:
            return 'held: unclassified'
        derived = [point(origin+i*axis*f['length']/2) for i in (-1,1)]
        if max(map(dist,derived,independent)) >= 1e-12:
            return 'held: translated witness'
        return 'rebuild derived sign from A'
    ends = target['ends']
    controls = {k:assess({**key,k:v},axis,plus[1],ends) for k,v in
                dict(material='foreign', phase=b['phase'], recipient='C',order=key['order'][::-1]).items()}
    controls.update(correct=assess(key,axis,plus[1],ends), sign=assess(key,-axis,plus[1],ends),
                    multiple=assess(key,-axis,minus[1],ends[::-1]),
                    ambiguous=assess(key,-axis,plus[1],ends,False))
    assert controls['sign'].startswith('rebuild') and controls['correct']=='retain'
    assert sum(v.startswith('held') for v in controls.values())==6
    three = json.loads(subprocess.check_output(['node',out/'three.cjs'],input=pack(
        dict(a=f,b=target,eye=a['rays']['eye']['origin']))))
    across=np.array([-1.,1.,0])/sqrt(2)
    roll=np.ones(3)/sqrt(3)
    half=2*np.outer(roll,roll)-np.eye(3)
    body=np.diag([-1,1,-1])
    assert dist(R@across,[-1/sqrt(2),0,-1/sqrt(2)])<1e-12
    assert dist(half@across,-across)<1e-12 and dist(half@roll,roll)<1e-12
    assert dist(body@across,half@across)>1
    assert not three['rows'][1]['inside'] and three['rows'][0]['inside']
    return dict(overAcrossB=(R@across).tolist(),halfRollB=(R@roll).tolist(),
                distinctHalfTurns=dist(body@across,half@across),maxResidual=max(residuals), plus=plus, minus=minus, controls=controls,
                centerInB=target['center'], ownBaxisGap=dist(target['u'],b['incidence']['u']),
                barA=bar, barImage=list(map(point,bar)), camera=three)


result = dict(sources=sources, signed=signed())

# Controlled sequence of comparisons, never a replay of an acquisition.
# Each source is assumed immutable within its local revision. No shared cache.
def retention():
    fixed = dict(rail=rail, chart=chart, bar=bar, ref=glass['glass-reference'])
    baseline = dict(fixed=fixed, phase=prev, receiver=b['phase'], pulse=0,
                    pending=None, path=glass['glass-reference'], sample=0,
                    authority=['local-A','B',1,'comparison'])
    states = [baseline]
    for change in [dict(pulse=1,sample=850),dict(pending=g['prospective']['staged']),
                   dict(path=glass['glass-particular'],sample=-10010),
                   dict(phase=curr,pending=None,authority=['local-A','B',2,'held'])]:
        states.append({**states[-1],**change})
    assert states[2]['phase']==prev and states[2]['pending']['state']=='prospective'
    def line(fixed):
        return [[r['id'],r['distance'],point(r['point'])] for r in fixed['rail']]
    def gap(fixed,path):
        return [[point(q),dist(p,q)] for p,q in zip(fixed['ref'],path,strict=True)]
    def mount(fixed,phase):
        return dict(here=point(phase['here']),pin=point(phase['tail']),extent=phase['extent'],
                    occurrence=phase['turn'],phase=phase['phase'])
    jobs = dict(rail=(['fixed'],line),bar=(['fixed'],lambda f:list(map(point,f['bar']))),
                excursion=(['fixed','path'],gap),registration=(['fixed','phase'],mount),
                preview=(['pending','phase'],lambda x,y:[x,y['turn']]),
                clock=(['pulse'],int),wave=(['sample'],int),
                status=(['authority','receiver','phase'],lambda x,y,z:[x,y,z['turn']]))
    def validate(s):
        who,to,turn,scope=s['authority']
        if (who,to,turn,scope)!=('local-A','B',s['phase']['turn'],
                                 'comparison' if s['phase']==prev else 'held') or s['receiver']!=b['phase']:
            raise ValueError('stale or wrong receiver')
    def sweep(selective, lost=False):
        cache, log = {}, []
        for i,s in enumerate(states):
            validate(s)
            if lost and i==3:
                cache.clear()
            delta={}
            for name,(keys,fn) in jobs.items():
                args=tuple(s[k] for k in keys)
                if selective and name in cache and cache[name][0]==args:
                    continue
                value=fn(*args)
                cache[name]=(args,value)
                delta[name]=value
            log.append((list(delta),pack(dict(sequence=i,values=delta))))
        return log
    try:
        validate({**states[-1], 'authority':baseline['authority']})
    except ValueError:
        pass
    else:
        raise AssertionError('stale accepted')
    def replay(log):
        result={}
        for i,(_,data) in enumerate(log):
            row=json.loads(data)
            assert i==row['sequence']
            result.update(row['values'])
            yield pack(result)
    full,delta,fallback = [sweep(False),sweep(True),sweep(True,True)]
    assert list(replay(full)) == list(replay(delta)) == list(replay(fallback))
    assert [k for k,_ in delta][3]==['excursion','wave']
    def measure(fn):
        times=timeit.repeat(fn,number=40,repeat=7)
        tracemalloc.start()
        fn()
        peak=tracemalloc.get_traced_memory()[1]
        tracemalloc.stop()
        return dict(medianUs=round(statistics.median(times)*25000,2),peakPythonBytes=peak)
    def cost(log,fn):
        return dict(nodes=sum(len(k) for k,_ in log),bytes=sum(len(v) for _,v in log),
                    byEvent=[len(v) for _,v in log],**measure(fn))
    return dict(railSamples=len(rail), events=['rest','pulse','stage','particular','turn'],
                changed=[k for k,_ in delta],full=cost(full,lambda:sweep(False)),
                selective=cost(delta,lambda:sweep(True)), lost=cost(fallback,lambda:sweep(True,True)),
                validationAlone=measure(lambda:[validate(s) for s in states]),
                stale='refused',equal=True,glassGaps=[r[1] for r in gap(fixed,states[3]['path'])])


result['retention']=retention()


def unit(v):
    length=np.linalg.norm(v)
    if length<=1e-12:
        raise ValueError('no direction')
    return v/length


def ffmpeg(data,*args):
    return subprocess.check_output(['ffmpeg','-nostdin','-v','error',*args,'pipe:1'],input=data)


def stage():
    # Local synthetic theatre with the source widths as gauges only.
    wall, apron = [things[k]['paths'][0] for k in ('wall','apron')]
    w,h = dist(wall[0],wall[1]),dist(wall[1],wall[2])
    width=dist(apron[0],apron[1])
    scene=dict(wall=[w,h,0],line=[-width/2,width/2,2],emitters=[[-.26,.52,0],[.24,.4,0]],
               mask=[-.19,.19,1],aperture=[-1.4,1.4,0,1])
    seats=dict(A=[-1.5,.55,5],B=[0,.65,4],C=[3.5,.6,5])
    def view(here):
        rows=[]
        for src in scene['emitters']:
            vector=np.subtract(here,src)
            depth=float(vector[2])
            if depth<=2 or abs(src[0])>w/2 or not 0<=src[1]<=h:
                raise ValueError('outside wall or behind ending line')
            x,y,z=src+vector*2/depth
            xm=src[0]+vector[0]/depth
            reason=('outside' if abs(x)>1.4 or not 0<=y<=1 else
                    'occluded' if abs(xm)<=.19 else 'visible')
            rows.append(dict(crossing=[x,y,z],maskX=xm,light=reason,sight=(-unit(vector)).tolist(),
                             depth=depth,image=[-vector[0]/depth,-vector[1]/depth],
                             soundOut=unit(vector).tolist(),range=float(np.linalg.norm(vector)),
                             pressure=None))
        return rows
    try:
        view([0,0,1])
    except ValueError:
        pass
    else:
        raise AssertionError('invalid depth')
    views={k:view(v) for k,v in seats.items()}
    moved=[1.6,.65,4]
    revised={**views,'B':view(moved)}
    assert revised=={k:view(v) for k,v in {**seats,'B':moved}.items()}
    assert [k for k in views if revised[k]!=views[k]]==['B']
    assert {r['light'] for row in views.values() for r in row}=={'outside','visible','occluded'}
    # A deterministic 32 by 16 luma marker for each visible point. Neutral chroma.
    def frame(rows):
        pixels=np.full((16,32),16,dtype=np.uint8)
        for row in rows:
            if row['light']=='visible':
                x,y=row['image']
                pixels[int(8-12*y),int(16+12*x)]=220
        return pixels.tobytes()+bytes([128])*256
    raw=frame(views['B'])+frame(revised['B'])
    assert raw[:768]!=raw[768:]
    encoded=ffmpeg(raw,'-f','rawvideo','-pix_fmt','yuv420p','-s','32x16','-r','25','-i','pipe:0',
                   '-c:v','libvpx','-threads','1','-b:v','64k','-f','ivf')
    decoded=ffmpeg(encoded,'-f','ivf','-i','pipe:0','-pix_fmt','yuv420p','-f','rawvideo')
    assert len(decoded)==len(raw)
    def availability(points,pressure):
        return ('view' if points else 'hold unseen view',
                'measured' if pressure is not None else 'hold pressure')
    flat,missing=availability(None,None)
    assert flat=='hold unseen view' and missing=='hold pressure'
    assert availability(scene['emitters'],None)==('view',missing)
    return dict(scene=scene,seats=seats,views=views,moved=moved,newB=revised['B'],
                sharedBytes=len(pack(scene))+len(pack(seats)),copiesBytes=sum(
                    len(pack(scene))+len(pack({k:v})) for k,v in seats.items()),
                changedBytes=len(pack({'B':moved})),vp8=dict(raw=len(raw),ivf=len(encoded),
                    decoded=len(decoded),changedBytes=sum(i!=j for i,j in zip(raw,decoded))),
                flatOnly=flat,unmeasuredAcoustics=missing)


def predictor(samples,learn):
    # Predict y[n] from previous two samples. Update only after exact recovery.
    def run(values,decode):
        a,b,k=0,0,1.
        for value in values:
            p=round(k*a-b) if learn else a
            x=p+value if decode else value
            error=x-p
            if learn:
                k=max(-2.,min(2.,k+.25*error*a/(a*a+1e6)))
            a,b=x,a
            yield x if decode else error
    residual=list(run(samples,False))
    assert list(run(residual,True))==samples
    # Exp-Golomb order zero length for zigzag mapped signed errors.
    return dict(bits=sum(2*((2*abs(e)-(e<0)+1).bit_length()-1)+1 for e in residual),
                maxError=max(map(abs,residual)),exact=True)


def voice():
    # All signals generated here. Four 20 ms buffers per section.
    blocks=[]
    for i in range(12):
        freq=[360,1517,420][i//4]
        blocks.append([round(10500*sin(2*pi*freq*(960*i+j)/48000)) for j in range(960)])
    samples=sum(blocks,[])
    stereo=np.array(samples)
    diff=np.roll(stereo,9)//4
    assert np.array_equal(stereo*2,(stereo+diff)+(stereo-diff)) and np.any(diff)
    raw=stereo.astype('<i2').tobytes()
    opus=ffmpeg(raw,'-f','s16le','-ar','48000','-ac','1','-i','pipe:0','-c:a','libopus',
                '-application','audio','-frame_duration','20','-b:a','32000','-f','ogg')
    recovered=np.frombuffer(ffmpeg(opus,'-i','pipe:0','-ar','48000','-ac','1','-f','s16le'),'<i2')
    assert len(recovered)==len(samples)
    # A and B elect their own station on the same reference in local charts.
    def station(line,u):
        if not 0<=u<=1:
            raise ValueError('beyond bar')
        return (np.array(line[0])+u*np.subtract(line[1],line[0])).tolist()
    bars=[bar,list(map(point,bar))]
    timeline=[]
    for i in range(12):
        turn=1 if i<8 else 2
        ref=0 if i<4 else 1
        start=point(station(bars[0],[.25,.925][ref]))
        end=station(bars[1],.85)
        timeline.append(dict(turns=[turn,0],reference=ref,pcm=i*960,stationInB=start,
                             receiver=end,outgoing=unit(np.subtract(end,start)).tolist(),
                             separation=dist(start,end),stream='synthetic-1',grant=turn))
    assert len({r['stream'] for r in timeline})==1 and timeline[4]['turns']==timeline[3]['turns']
    assert timeline[8]['turns']!=timeline[7]['turns'] and timeline[8]['reference']==timeline[7]['reference']
    assert dist(timeline[3]['outgoing'],timeline[4]['outgoing'])>1.99
    try:
        station(bar,1.01)
    except ValueError:
        pass
    else:
        raise AssertionError('unbounded bar')
    return dict(timeline=timeline,rawBytes=len(raw),oggBytes=len(opus),decodedSamples=len(recovered),
                rmse=float(np.mean((recovered-stereo)**2)**.5),fixed=predictor(samples,False),
                adaptive=predictor(samples,True),reset=predictor(samples[-3840:],True),
                monoCollision=True,frequencies=[360,1517,420])


def authority():
    # Synthetic, no tokens or persistent state. Separate local elections at both ends.
    def readout(src,to,send=True,receive=True,device=True,expiry=5,now=1,selected=True,present=True,
                returned=False,valid=True,revision=1,medium='voice'):
        if returned or not send or not receive or not device or not valid or not present:
            state='held'
        elif now>=expiry:
            state='expired'
        else:
            state='active' if selected else 'available'
        return dict(source=src,recipient=to,medium=medium,revision=revision,state=state)
    def ab(**kw):
        return readout('A','B',**kw)
    ba=readout('B','A',receive=False)
    case=dict(preview=ab(selected=False),elected=ab(),sendOff=ab(send=False),reverse=ba,video=ab(medium='video',receive=False),
              expired=ab(now=5),lost=ab(present=False),deviceOff=ab(device=False),
              stale=ab(valid=False),returned=ab(returned=True),replacement=ab(revision=2,receive=False),
              fresh=ab(revision=2))
    assert [r['state'] for r in case.values()]==['available','active','held','held','held','expired',
                                                'held','held','held','held','held','active']
    assert ba==readout('B','A',receive=False)
    return case


def gallery():
    coil=read(atlas+'one-working-machine/operating-witness.json')['assembly']['coil']
    assert len(coil)==145 and len(rail)==169
    calculated=[[3+1.5*cos(i*pi/48),-i/96,-3+1.5*sin(i*pi/48)] for i in range(145)]
    error=max(map(dist,coil,calculated))
    def registered(rows):
        return len(rows)==len(rail) and all(
            row==ref and dist(row['point'],[z+.4,y+1.31,-x-2.62])<1e-9 and
            dist(R.T@(point(row['point'])-T),row['point'])<1e-9
            for ref,row in zip(rail,rows) for x,y,z in [row['source']])
    assert error<1e-12 and registered(rail) and not registered(rail[::-1])
    def helix(radius):
        pitch=1/(2*pi)
        return dict(length=3*pi*math.hypot(radius,pitch),
                    curvature=radius/(radius**2+pitch**2))
    return dict(analyticReference=helix(.85),placedTrace=helix(1.5),placedError=error,
                railInverse=max(dist(R.T@(point(r['point'])-T),r['point']) for r in rail),
                terminalGap=dist(rail[-1]['point'],coil[-1]),reversedRail='held')


result.update(gallery=gallery(),stage=stage(),voice=voice(),scope=authority())
(out/'witness.json').write_text(json.dumps(result,indent=2,allow_nan=False)+'\n')
