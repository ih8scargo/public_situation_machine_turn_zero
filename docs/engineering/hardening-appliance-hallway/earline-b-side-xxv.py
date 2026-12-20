"""Run from the native root with regenerated pivot JSON and Bill's signed lesson JSON."""
import json
import sys
from itertools import product
from math import dist
from pathlib import Path

def read(path):
    return json.loads(Path(path).read_text())

def sub(a, b):
    return [x-y for x,y in zip(a,b,strict=True)]

def dot(a, b):
    return sum(x*y for x,y in zip(a,b,strict=True))

def classify(t):
    return 'before' if t < 0 else 'after' if t > 1 else 'through'

pivot, lesson = map(read, sys.argv[1:3])
assert (pivot['opening'], pivot['current']) == (1,2)
assert len({row['registration'] for row in pivot['variants']}) == 4
for row in pivot['variants']:
    a,b,c,d = row['screen']
    u,v = sub(b,a),sub(d,a)
    n = row['bearing']['normal']
    assert max(abs(dot(n,w)) for w in (u,v,sub(c,a),sub(row['tail'],a))) < 1e-10
    assert abs(dot(u,v)) < 1e-10
    gaps = [dot(n,sub(a,p)) for p in pivot['cloth_in_B']]
    assert len(gaps)==4 and min(gaps)>0
    assert dist(gaps,row['cloth_plane_distances']) < 1e-10
    # The trace intersects the SEVENTH section, independently of the Screen.
    a,b,c,d = row["section"]
    u,v = sub(b,a),sub(d,a)
    n = [u[i-2]*v[i-1]-u[i-1]*v[i-2] for i in range(3)]
    assert abs(dot(u,v)) < 1e-10
    sides = []
    for tr in row['traces']:
        p,q = tr['from'],tr['toward']
        w = sub(q,p)
        t = dot(n,sub(a,p))/dot(n,w)
        assert abs(t-tr['hit']['parameter']) < 1e-10
        hit = [x+t*y for x,y in zip(p,w)]
        assert dist(hit,tr['hit']['point']) < 1e-10
        assert all(0<=dot(sub(hit,a),axis)<=dot(axis,axis) for axis in (u,v)) == tr['hit']['inside']
        sides.append(classify(t))
        # Reverse the same finite segment as a control. No new acquisition.
        back = dot(n,sub(a,q))/dot(n,sub(p,q))
        assert abs(t+back-1)<1e-10
        assert classify(back)==('after' if t<0 else 'through')
    assert sides == ['through','through','before','before']
    assert row['mounted'] is None
    print(row['input'],sides,min(gaps))
base = 'priv/grounding/twentieth/'
eye = read(base+'lawful-relationings.json')['piece']['fittings']['human-bearing'][0][0]
camera = read(base+'twentieth-c-relationings.json')['tongue']['cup']['centers']['camera']
bounds = read('docs/architecture/inspectioning/machine-atlas/source-world.json')['stock']['cb:seat']['bounds']
for who in ['teacher','student']:
    rec = lesson[who]['signed']['A']['receiver']
    signed = [dot(sub(p,rec['origin']),rec['basis'][2]) for p in [camera,eye,*product(*zip(*bounds))]]
    assert len(signed)==10 and max(signed)<0
    print(who,'Camera, Eye, pan range',*signed[:2],min(signed[2:]),max(signed[2:]))

# Optional third argument writes an augmented copy outside the native checkout.
if len(sys.argv) == 4:
    src = Path("test/gobbs_retained_fifth_test.exs").read_text()
    marker = "    preview = fn patch ->"
    assert src.count(marker) == 1
    extra = """
    surface = PublicSituationMachineTurnZero.Architecture.FurnishingSurface
    ribbon = PublicSituationMachineTurnZero.Architecture.RibbonSection
    road = surface.road_registration(surface.ordinary_proposal(s.draft))
    source = state.subject.source
    assert source == ribbon.identity(road)
    assert state.subject.section == hd(ribbon.section(road)["native"]["faces"])
    assert [0, 0.04] == source["sourceInterval"]
    assert [0, road["developed"] * 0.04] == source["developedInterval"]
    IO.inspect({road["developed"], source["developedInterval"], state.subject.file, state.subject.turn})
    for changed <- [put_in(state, [:subject, :file, "revision"], "foreign"),
                    put_in(state, [:subject, :source, "roadRegistration"], "other"),
                    put_in(state, [:subject, :turn], 0),
                    put_in(state, [:subject, :section], nil)] do
      assert {:error, _} = AtRestOnOn.preview_pair(changed, 7, s.draft, @holding, data)
    end
"""
    with Path(sys.argv[3]).open('x') as dst:
        dst.write(src.replace(marker, extra+marker))
