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
    # Independent analytic inverse and CR-046 signed intermediate depth checks.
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
        assert max(map(dist,derived,independent)) < 1e-12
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
    return dict(maxResidual=max(residuals), plus=plus, minus=minus, controls=controls,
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
(out/'witness.json').write_text(json.dumps(result,indent=2,allow_nan=False)+'\n')
