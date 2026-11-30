"""Read pinned specimens, check signed comparisons, and reproduce static plates."""
import json
import runpy
from itertools import combinations
from math import atan2, degrees, dist, hypot, sqrt
from pathlib import Path

HERE = Path(__file__).resolve().parent
THIRD = HERE.parent
BASE = runpy.run_path(str(THIRD / 'ninth-plates/build.py'))
Plate, NATIVE, HELD, TRIAL, STOP, MUTED = (
    BASE[k] for k in ('Plate', 'NATIVE', 'HELD', 'TRIAL', 'STOP', 'MUTED')
)


def read(path):
    return json.loads((HERE / path).read_text())


def vec(a, b):
    return [y - x for x, y in zip(a, b)]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def cross(a, b):
    x, y, z = a
    u, v, w = b
    return [y * w - z * v, z * u - x * w, x * v - y * u]


def unit(v):
    length = sqrt(dot(v, v))
    return [x / length for x in v]


def hit_plane(a, b, z):
    t = (z - a[2]) / (b[2] - a[2])
    return [p + t * v for p, v in zip(a, vec(a, b))], t


def pair_lengths(points):
    return [dist(a, b) for a, b in combinations(points, 2)]


def compare():
    w = read('../../source-world.json')
    j = read('../joints-witness.json')
    cloth = read('../standing-witness.json')
    actual = read('standing-probe.json')
    cap = read('../perch-plates/measurements.json')
    repeat = read('../human/body-witness.json')
    eye = w['eye']
    door = j['exchange']['door']
    center = door['origin']
    assert j['seam']['ray'] == [eye, center]
    assert actual['world'] == w['world'] == j['world']
    center_error = dist(center, actual['slateCenter'])
    assert center_error > .75
    local_delta = [dot(vec(center, actual['slateCenter']), door[k]) for k in ('u', 'v', 'n')]
    assert abs(local_delta[1]) > door['half_spans'][1]
    direction = unit(vec(eye, center))
    monitor = j['stock']['cb:monitor']
    glass = j['stock']['cb:glass']
    glass_hit, t = hit_plane(eye, center, glass[0][2])
    assert 1 < t and all(glass[0][k] <= glass_hit[k] <= glass[1][k] for k in (0, 1))
    assert center[2] < monitor[0][2]  # Eye→Slate stops before monitor; extension reaches it.
    monitor_hit, monitor_parameter = hit_plane(eye, center, monitor[0][2])
    assert monitor_parameter > 1 and all(monitor[0][k] <= monitor_hit[k] <= monitor[1][k] for k in (0, 1))
    margins = {
        'axisAligned': [half - .5 for half in door['half_spans']],
        'inPlane45': [half - sqrt(2)/2 for half in door['half_spans']],
        'bodyDiagonalVerticalHeightExcess': sqrt(3) - 2*door['half_spans'][1],
    }
    assert min(margins['inPlane45']) > 0 and margins['bodyDiagonalVerticalHeightExcess'] > 0
    poses = cloth['poses']
    baseline, one_bend, steering, pitching, return_ = poses[:5]
    assert one_bend['purchase'] == return_['purchase'] == steering['purchase'] == pitching['purchase']
    for other in (steering, pitching):
        assert max(abs(a-b) for a, b in zip(pair_lengths(baseline['cloth']), pair_lengths(other['cloth']))) < 1e-12
        assert abs(dist(*baseline['connector']) - dist(*other['connector'])) < 1e-12
    assert pitching['hinge'] == baseline['hinge']
    assert dist(pitching['cloth'][2], baseline['cloth'][2]) > .04
    assert steering['hinge'] != baseline['hinge']
    hall = read('hall-return.json')['return']['center_and_edges']
    return_rows = list(hall.values())
    assert len({r[0] for r in return_rows}) == 1
    assert len({r[1] for r in return_rows}) == 3
    rail = actual['inscription']
    assert len(set(rail['ids'])) == 25
    assert rail['ids'][17:19] == ['inscription-letter-18', 'inscription-letter-19']
    n, m = rail['n'], rail['m']
    _, foot, seat = w['fixed']['zero_one']
    assert dist(foot, seat) == 1
    origin = one_bend['purchase'][0]
    assert dist(eye, origin) > .5
    assert repeat['landmarks']['eye'] == repeat['reciprocalLandmarks']['eye'] == eye
    table = cap['table']['center']
    bridge = cap['bearings']['priorBridge']
    shell_four = cloth['fourTrial']
    widths = {name: [b-a for a, b in zip(*bounds)][:2] for name,bounds in [('monitor',monitor),('glass',glass)]}
    widths['slate'] = [v*2 for v in door['half_spans']]
    return {
        'world': w['world'], 'seat': seat, 'eye': eye, 'foot': foot,
        'slateOpeningCenter': center, 'reducerFirstFaceCentroid': actual['slateCenter'],
        'apertureChartReducerDelta': local_delta, 'centerSeparation': center_error,
        'eyeToSlateDirection': direction,
        'eyeToSlateElevation': degrees(atan2(direction[1], hypot(direction[0], direction[2]))),
        'paneDimensions': widths, 'projectedUnitLetter': margins,
        'glassFiniteFirstFacePoint': glass_hit, 'monitorFiniteFirstFaceExtension': monitor_hit,
        'detachedOneBend': one_bend['purchase'], 'bendStartToEye': dist(eye, origin),
        'cloth': {'connector': dist(*baseline['connector']),
                  'independentOffHingeMove': dist(pitching['cloth'][2],baseline['cloth'][2]),
                  'fixedPurchaseAcrossFourPoses': True,
                  'railNMCenterChord': dist(n,m)},
        'table': {'center': table, 'appointedUpProjector': [table[0],table[1]+3,table[2]],
                  'rayTrialDirection': [0,-1,0]},
        'half': {'fourZ': [row[2] for row in shell_four], 'threeZ': [-4,-1],
                 'endBands': [[-4.5,-4],[-1,-.5]], 'bridgeGapZ': [bridge['toward'][2],-1],
                 'underSeatValveZ': [row[2] for row in j['axle']['portal']],
                 'nearestZClearance': -1.5-j['axle']['portal'][1][2]},
        'hallReturnCenterAndFirstEdge': {name: values[:2] for name,values in hall.items()},
        'valve': {'finiteEdge': j['axle']['route'][1], 'planeMiss': j['axle']['crossing'],
                  'portalPerSideMargin': j['axle']['clearance'],
                  'solidPanOverlapY': vec(*j['axle']['panOverlap'])[1]},
    }


class InheritancePlate(Plate):
    def write(self, name):
        (HERE / f'{self.letter.lower()}-{name}.svg').write_text('\n'.join(self.parts + ['</g></svg>', '']))

    def notes(self, x, y, rows, spacing=92):
        for i, (title, detail, color) in enumerate(rows):
            baseline = y + i*spacing
            self.text(x,baseline,title,color,16,bold=True)
            for n,line in enumerate(detail,1):
                self.text(x,baseline+n*20,line,size=13)


def apparatus(m):
    p=InheritancePlate('A','The Human, the source Ray and the held aperture',
        'World YZ comparison · signed source geometry and a separate historical ONE-bend specimen')
    p.panel(40,130,548,492,'Section · +Z right, +Y up')
    p.panel(603,130,477,492,'Retained offices and measured differences')
    def q(v):
        return 283+181*(v[2]+2.3),550-113*v[1]
    p.line([q([3,0,z]) for z in (-3.4,-.9)],MUTED)
    p.line([q(m[k]) for k in ('foot','seat','eye')],NATIVE,width=3)
    p.line([q(m['eye']),q(m['slateOpeningCenter'])],HELD,width=3,arrow=True)
    p.line([q(m['slateOpeningCenter']),q(m['monitorFiniteFirstFaceExtension'])],STOP,width=2)
    p.line([q(v) for v in m['detachedOneBend']],TRIAL,dash=True,width=2)
    for key,label,dx,dy,color in (
        ('eye','Eye TWO',-75,-11,NATIVE),('seat','Seat ONE',-75,9,NATIVE),
        ('slateOpeningCenter','Opening target',-112,20,HELD),('reducerFirstFaceCentroid','Reducer first face',-150,-9,STOP)):
        x,y=q(m[key])
        p.dot((x,y),color,5)
        p.text(x+dx,y+dy,label,color,13)
    p.notes(625,195,[
        ('Human apparatus',('Seated yaw carries body; Head Regarding is particular.',
           'PRETEND A/B retains the Seat and Ground datum.'),NATIVE),
        ('Regarding precedes Slate engagement',('Standing reducer accepts a hold from clean state.',
           'A common HEAD → Ray → Slate dependency is unprotected.'),STOP),
        ('Aperture center and Slate first face',('Source opening (3, 2.40, −1.035).',
           'First-face centroid differs by .766444 extent.'),HELD),
        ('Existing ONE-bend comparison',('Amber specimen starts at the retained Cloth connector.',
           'It does not share the numerical Eye origin.'),TRIAL),
    ])
    p.footer('The bounded ray stops at the aperture. Its extension reaches Glass and the native monitor. Optical admission needs a separate witness.',
             'The aperture, issuing origin and center target require one persisted registration through Hold, release and qualified securing.')
    p.write('human-ray-and-slate')


def succession(actual):
    p=InheritancePlate('B','The spindle and the inherited handle',
        'Ordered offices across three discrete TURNs · straightened explanation alongside native bounded replay')
    p.panel(40,130,1040,320,'Human-appointed dependency order · same originating spindle')
    for i in range(3):
        y=199+i*82
        p.text(62,y,f'TURN {i+1}  ·  '+('ON spindle' if i==0 else 'FROM spindle'),HELD,15,bold=True)
        for x,label,color in ((329,'XT TO XT · nearer hand',NATIVE),(591,'new XT TOWARD YT',HELD),(847,'YT TOWARD YT · issuing',TRIAL)):
            p.text(x,y-8,label,color,13)
            p.line([(x,y+10),(x+195,y+10)],color,width=2.5,arrow=True)
        p.dot((818,y+10),TRIAL,6)
        p.text(815,y+34,'cursor terminal / UN-VANISHING',TRIAL,12,align='end')
        if i<2:
            p.line([(687,y+17),(687,y+38),(390,y+38),(390,y+76)],MUTED,dash=True,arrow=True)
    p.panel(40,467,1040,154,'Executable bounded specimens')
    p.text(63,529,'Same center-square and spindle through 1 → 2 → 3 feed extents.',NATIVE,14)
    p.text(63,554,'Woven replay 0 → 1.358380 → 2.716761. Two turns, exact shared parameter and material ID.',HELD,14)
    nav=actual['nav']
    p.text(63,579,f"Same-turn NAV issue keeps all {nav['prefixCount']} samples, then adds {nav['resultCount']-nav['prefixCount']}.",TRIAL,14)
    plot=lambda v:(960+57*v[0],550-53*v[2])
    curved=actual['woven']['curve']
    for a,b,color in ((0,16,NATIVE),(16,32,HELD)):
        p.line([plot(v) for v in curved[a:b+1]],color,width=2.5,arrow=True)
    for i in [0,16,32]:
        p.dot(plot(curved[i]),NATIVE,4)
    p.text(794,596,'Two source TURNs · XZ plan',MUTED,12)
    p.footer('Third TURN in the upper diagram is a dependency description. The curved replay’s third attempt is refused by its two-TURN bound.',
             'Prior extent inheritance and the actual next Landinging are both required. The cursor supplies the issuing address, with no automatic new length.')
    p.write('spindle-and-continuity')


def letter(actual):
    p=InheritancePlate('C','One letter, its WEDGING and the curved rail',
        'One inspected allocation through v15 · separate historical ROOM-toes and THE PUBLIC SITUATION MACHINE charts')
    p.panel(40,130,476,480,'Executable v15 · doorway:letter-R')
    p.panel(533,130,547,480,'Separate bounded source charts')
    points=actual['letter']['arc']
    center=points[len(points)//2]
    def q(v):
        return 266+(v[0]-center[0])*152+(v[2]-center[2])*36,308-(v[1]-center[1])*150+(v[2]-center[2])*80
    p.line([q(v) for v in points],HELD,width=3,arrow=True)
    for edge in actual['letter']['curvedEnvelopeEdges']:
        p.line([q(v) for v in edge],MUTED,width=1,dash=True)
    for face in actual['letter']['representativeFaces']:
        p.line([q(v) for v in [*face,face[0]]],NATIVE,width=.9,fill='#126c6920')
    p.dot(q(center),HELD,5)
    p.text(65,461,'ROOM/wedge-1 · source allocation 1 × 1 × 1',HELD,15,bold=True)
    p.text(65,488,'Curved position and inverse retain source parameters.',size=13)
    p.text(65,511,'Compact reservation clears; a full unit in the insert refuses.',STOP,13)
    p.text(65,547,'No acquired receipt or installed PINNING follows.',size=13)
    p.notes(555,195,[
        ('Historical ROOM',('Two distinct Toe addresses bound the finite wedge.',
           'The upper carriage loop is distinct from Stitching.'),NATIVE),
        ('Source inscription',('THE / PUBLIC / SITUATION / MACHINE · 3 / 6 / 9 / 7.',
           'N18 → M19 retains the original identity and order.',
           'Both half-rolls retain the same source centerline.'),HELD),
        ('Aperture profile',('1.80 × 1.50 fits an aligned unit orthographic section.',
           'Body diagonal vertical exceeds height by .232051.',
           'Finite stock and signed passage still control fit.'),STOP),
        ('Gate to a future join',('Bind the same letter and Toe addresses at the Cage',
           'and measured LONGHOUSE receiver before securing.'),TRIAL),
    ])
    p.footer('Curved v15 vertices are derived from a retained source mesh; scope is a projection chart and a detached reservation/fit test.',
             'Mapping a particular v15 letter to the native 25-letter chart, and transferring through the mounted Cage, remain YELLOW.')
    p.write('letter-and-wedging')


def cloth_and_valve(m):
    p=InheritancePlate('D','The Sail Cloth and the limits of a shared mount',
        'Standing Cloth comparisons and the HALF-extent negative on one signed World basis')
    p.panel(40,130,540,477,'Cloth · World section, with depth offset for reading')
    p.panel(596,130,484,477,'Held evidence and competing dependencies')
    poses=read('../standing-witness.json')['poses']
    def q(v):
        return (263+270*(v[0]-3)+100*(v[2]+3.4),420-196*(v[1]-1.6)+55*(v[2]+3.4))
    for pose,color,caption,where in ((poses[0],NATIVE,'Inherited Cloth',(64,232)),
          (poses[2],HELD,'Common +30° Steering',(64,502)),
          (poses[3],TRIAL,'Independent +25° about lower edge',(64,276))):
        pts=pose['cloth']
        p.line([q(v) for v in [*pts,pts[0]]],color,width=2.7)
        p.line([q(v) for v in pose['connector']],color,dash=True,width=2)
        p.text(*where,caption,color,13,bold=True)
    p.notes(617,195,[
        ('A retained local geometric dependency',('Common turn preserves connector and Cloth chords.',
           'Independent Cloth rotates about the fixed lower edge.',
           'The ordered purchase survives both comparisons.'),NATIVE),
        ('Competing curvature accounts',('Furnishes · inherits · lies along a separate curvature.',
           'The RailRecovery centerline stands independently.',
           'No surveyed cloth-to-rail mapping or drive was found.'),HELD),
        ('HALF and Valve',('Bridge gap −1.50…−1.00; near FOUR end −1.00…−.50.',
           'Detached portal ends at −2.87 along this section.',
           'A .025 OPEN margin leaves the pan refusal in place.'),STOP),
        ('First deciding witness',('Retain one shared authored subject and measure',
           'whether the rail curve changes under Cloth PITTONING.'),TRIAL),
    ])
    p.footer('World depth is drawn obliquely in the left panel. A rigid pose preserving lengths supplies no mechanical attachment.',
             'The signed Valve and HALF comparisons retain their actual registries. Equal numerical lengths do not furnish a joint.')
    p.write('cloth-and-held-fit')


def main():
    data=compare()
    actual=read('standing-probe.json')
    apparatus(data)
    succession(actual)
    letter(actual)
    cloth_and_valve(data)
    (HERE/'geometrical-readbacks.json').write_text(json.dumps(data,indent=2)+'\n')


if __name__ == '__main__':
    main()
