"""From the repository root with Python 3, NumPy and Node 24. Writes JSON to stdout."""
import json
import math
import subprocess
import xml.etree.ElementTree as ET
from pathlib import Path

import numpy as np

atlas = '1658f3de3d36a23268c67e0e1ddfe239ae9c590c'
native = 'a9d6f7dfdb819356e623acc0d8ada9173b3fbb11'
base = Path(__file__).resolve().parent.relative_to(Path.cwd())


def read(commit, path):
    return subprocess.check_output(['git', 'show', f'{commit}:{path}'], text=True)


data = json.loads(read(atlas, base / 'house-xxvi.json'))
out = dict(atlas=atlas, native=native, rooms={}, monitor={}, plates={})
for plate in ['rooms', 'frame', 'roof', 'motion', 'views', 'sweep', 'devices']:
    root = ET.fromstring(read(atlas, base / f'house-xxvi-{plate}.svg'))
    sizes = [float(t.attrib['font-size']) for t in root.findall('.//{*}text')]
    out['plates'][plate] = dict(width=int(root.get('width')), smallest=min(sizes),
                                 at390=min(sizes)*390/int(root.get('width')))

for row in data['wedges']:
    s = np.array([3, 1.63, -3])
    direction = np.array(row['center']) - s
    t = 2 / direction[2]
    x, y, z = s + t * direction
    margin = min(x-1, 5-x, y+1.6, 2.4-y)
    state = 'behind' if t < 0 else 'beyond' if t > 1 else 'hit' if margin >= 0 else 'outside'
    out['monitor'][row['id']] = dict(t=t, planeXY=[x,y], margin=margin, state=state)
assert [r['state'] for r in out['monitor'].values()].count('hit') == 2

cases = []
rows = []
for key, a in data['apertures'].items():
    eye, chair, mark, glass = map(np.array, (a['eye'], a['chair'], a['glassHit'], a['corners']))
    u, v, n = np.array(a['basis'])
    center = np.array(a['poses']['portrait']['screenCenter'])
    t = (center-eye) @ n / ((mark-eye) @ n)
    offset = (center-eye-t*(mark-eye)) * 1000
    assert np.allclose(offset, 59*v)
    down = glass[0]-glass[3]
    d = np.linalg.norm(down)*t*1000
    stroke = 54/600*d
    sweep = a['orderedSweep']
    assert sweep[:9] == sweep[9:][::-1]
    room = dict(eyeMinusChairMM=((eye-chair)*1000).tolist(), inversePairs=9,
                startLimitDeg=math.degrees(math.asin(35/59)),
                endLimitDeg=math.degrees(math.asin(35/(59+stroke))),
                down54mm=stroke, probes=[])
    out['rooms'][key] = room
    for roll in [0, 32, 33, 34, 36, 37, 90, 180, -90]:
        angle = math.radians(roll)
        right = math.cos(angle)*u + math.sin(angle)*v
        up = math.cos(angle)*v - math.sin(angle)*u
        phone = [center + i*.035*right + j*.07*up for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]]
        for fraction in [0, .09, -.09]:
            delta = -offset + fraction*d*down/np.linalg.norm(down)
            clearance = min(35-abs(delta@right),70-abs(delta@up))
            row = dict(roll=roll, fractionDown=fraction, edgeMM=clearance)
            room['probes'].append(row)
            rows.append(row)
            cases.append([eye, mark+fraction*down, glass, phone])

module = read(native, 'assets/js/at-rest-wall.js')
driver = '\nconsole.log(JSON.stringify(' + json.dumps(cases, default=lambda x:x.tolist()) + '.map(c=>gestureBearing(...c))))'
results = json.loads(subprocess.check_output(['node','--input-type=module'],input=module+driver,text=True))
assert len(results) == len(rows) == 54
for r, result in zip(rows, results):
    assert ('down' in result) == (r['edgeMM'] > 0)
    r['native'] = result.get('direction', 'withheld')
print(json.dumps(out, ensure_ascii=False, indent=2))
