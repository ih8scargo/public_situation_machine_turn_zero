"""Replay F21 and locate the limiting contact in the fixed TABLE slab."""
import json
from math import dist, hypot, isclose
from pathlib import Path

def read(name):
    return json.loads(Path(__file__).with_name('cr173-'+name+'.json').read_text())

f = read('two-purchases')
c = read('loaded-at-rest')['comparisons']
m = read('one-handle')['motion']
assert c['wrist']['mounted_joint'] is None and m['actual_owned_TURN'] is None
assert all(x['common_occurrence'] is None for x in c['marks'])
p, q = f['table']['pointer'], f['table']['bore']
low, high = f['table']['faces']
radius = f['table']['radius']
assert high == q[1] and isclose(high-low, .04)
for key in ('push', 'pull'):
    a = m['states'][key]['native']['A']
    print(key, a['held'], a['degrees'], 'minimum reach to Q', dist(a['held'],q))
five = c['FIVE']['A'][0]
for name, point in [('Q',q), ('FIVE',five)]:
    print(name,'relative to fixed SIX 27..24',
          [[round(x-y,9) for x,y in zip(point,s)] for s in c['fixed_SIX']['A']])
for key, r, expected in [('direct',.05,.067442999), ('direct',.12,-.002557001),
                         ('normal',.05,.27), ('normal',.12,.20), ('offset',.05,-.03)]:
    trial = f['alternatives'][key]
    route = trial['route']['A']
    assert route[0] == p and trial['inverse']['B'] == trial['route']['B'][::-1]
    for b, a in zip(trial['inverse']['B'],route[::-1],strict=True):
        assert dist([b[0]-3,.40-b[2],b[1]-5.02],a) < 1e-9
    start,end = route[-2:]
    def margin(y):
        t = (y-start[1])/(end[1]-start[1])
        assert 0 <= t <= 1
        x,_,z = [a+t*(b-a) for a,b in zip(start,end)]
        return radius-r-hypot(x-q[0],z-q[2])
    assert isclose(margin(low),expected,abs_tol=1e-9)
    print(key,r,'lower, upper, after reserve',margin(low),margin(high),margin(low)-.01)
    if key == 'direct' and r == .12:
        slope = hypot(q[0]-p[0],q[2]-p[2])/(high-p[1])
        for gap in (0,.01):
            y = high-(radius-r-gap)/slope
            assert low < y < high and abs(margin(y)-gap)<1e-9
            print('reverse boundary',gap,y,'depth from underside',y-low)
        print('max r with reserve',radius-slope*(high-low)-.01)

# Fixed lookup trial. Inspect the sealed source in place without copying owner data.
from subprocess import check_output
source = ('be048dbd57ed0d0ad301832daef332292db33f0f:docs/engineering/'
          'hardening-appliance-hallway/gobbs-groundward-standing/cr173-two-purchases-evidence.json')
packet = json.loads(check_output(['git','show',source]))['after']
assert packet['build'] == '4ec6ac095d5aec6af525903234438cd02fb6e546'
for row in packet['rows']:
    a, b = row['seated'],row['locked']
    assert a['turn'] == b['turn'] == 0 and not a['lock'] and b['lock']
    assert a['prepared']['pocket'] == b['prospect']['pocket']
    assert b['prospect']['address'] == [0,0] and b['receiverOrdinal'] == 3
    assert not b['nativeReceipt'] and not row['direct']['lock']
    assert row['returned']['lock'] and not row['unlocked']['lock']
    assert row['withdrawn']['prospect'] is None
    print(row['viewport'], b.keys())
