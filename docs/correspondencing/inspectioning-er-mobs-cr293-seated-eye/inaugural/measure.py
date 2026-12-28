"""Run from the repository root. All raster assignments below are trials."""
import json
from pathlib import Path
from math import dist, sqrt

here = Path(__file__).parent
data = json.loads((here/'controls.json').read_text())
stock = json.loads(Path('docs/architecture/inspectioning/machine-atlas/source-world.json').read_text())['stock']
glass, monitor = [stock['cb:'+key]['bounds'] for key in ('glass','monitor')]
assert glass == [[2.2,1.75,-1.034],[3.8,3.05,-1.025]]
assert monitor == [[1.8,1.5,-1.01],[4.2,3.3,-.99]]
probe = data['native']
assert probe['foreign'] == probe['outside'] == 'refused'
assert probe['back']['finitePoint'] is None
assert probe['viewport']['uv'] == probe['otherFace']['uv'] == [.5,.5]
assert probe['origin']['uv'] != [.5,.5]
assert [s['second'] for s in probe['states']] == [False]*3+[True]*2
assert all(s['turn'] is None for s in probe['states'])

def pair(x,y,z):
    b = [x+3,z+5.02,.4-y]
    inv = [b[0]-3,.4-b[2],b[1]-5.02]
    assert dist(inv,[x,y,z]) < 1e-12
    return dict(A=[x,y,z],B=b,inverse=inv)

def hit(start,v,z):
    t = (z-start[2])/v[2]
    p = [a+t*b for a,b in zip(start,v)]
    return dict(t=t,**pair(*p),insideGlassXY=2.2<=p[0]<=3.8 and 1.75<=p[1]<=3.05)

eye = probe['touch']['bodilyEye']
planes = [-1.034,-1.025,-1.01,-1,-.99]
incidents = [hit(eye,[0,.77,1.99],z) for z in planes]
checks = {}
for row in data['browser']:
    if 'screen' not in row:
        continue
    w,h = row['screen']['buffer']
    r = row['presentation']
    checks[row['input']] = rec = dict(fullFaceTrialPitch=[2.4/w,1.8/h],
        decimalSpanInRows=.09*h/1.8, indexSpanInRows=32-23, actualPixel=None)
    assert row['occasion']==1 and row['repeat'] and not row['bar']
    if r['finitePoint']:
        ray = r['rayA']
        hits = [hit(ray['origin'],ray['direction'],z) for z in planes]
        for key in ('A','B'):
            p = hits[2][key]
            assert dist(p,r['finitePoint'][key])<1e-9
            assert ', '.join(f'{x:.6f}' for x in p) in row['displayed']
        rec.update(planes=hits)
    else:
        assert row['mode'] in ('keyboard-or-assistive','touch-control')

q=1.10/sqrt(2)
out=dict(planes=planes,eyeToHereFace=incidents,throughGlass=dist(*[h['A'] for h in incidents[:2]]),
         plusNineTrials=[pair(3,2.4,z+.009) for z in planes],folderTransform=None,
         screen=checks,complement=[1.10-q,q],recoveredSum=(1.10-q)+q,
         firstBarBinding=None,actualReturningLight=None,turnTrim=None)
(here/'geometry.json').write_text(json.dumps(out,indent=2)+'\n')
