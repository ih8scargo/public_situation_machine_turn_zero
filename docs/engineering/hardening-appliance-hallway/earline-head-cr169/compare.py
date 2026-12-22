"""Reproduce the CR-169 detached joins and adverse controls from a native read."""
import argparse
import json
import math
import re
from pathlib import Path

EPS = 1e-9
SOURCE = 'docs/architecture/geometry/source-archive/one_cubical_doorway-v13.ex.txt'
PADDING = .015


def add(a, b):
    return [x + y for x, y in zip(a, b)]


def sub(a, b):
    return [x - y for x, y in zip(a, b)]


def scale(a, k):
    return [x * k for x in a]


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def norm(a):
    return math.sqrt(dot(a, a))


def unit(a):
    return scale(a, 1 / norm(a))


def chart_b(q):
    x, y, z = q
    return [x + 3, z + 5.02, .4 - y]


def chart_a(q):
    x, y, z = q
    return [x - 3, .4 - z, y - 5.02]


def vector_b(q):
    x, y, z = q
    return [x, z, -y]


def sweep(start, end, stock, padding=0):
    """Clip the directed segment to each finite box, preserving entry and exit."""
    d = sub(end, start)
    hits = []
    for name, (low, high) in stock.items():
        t0, t1 = 0, 1
        for p, v, lo, hi in zip(start, d, low, high):
            lo, hi = lo - padding, hi + padding
            if abs(v) < EPS:
                if not lo - EPS <= p <= hi + EPS:
                    break
                continue
            a, b = sorted(((lo - p) / v, (hi - p) / v))
            t0, t1 = max(t0, a), min(t1, b)
            if t0 > t1 + EPS:
                break
        else:
            hits.append(dict(stock=name, t=[t0, t1], entry=add(start, scale(d, t0)),
                             exit=add(start, scale(d, t1))))
    return sorted(hits, key=lambda row: row["t"][0])


def coordinates(face, point):
    a, b, _, d = face
    u, v = (sub(q, a) for q in (b, d))
    delta = sub(point, a)
    return [dot(delta, q) / dot(q, q) for q in (u, v)]


def signed_route(points):
    reciprocal = list(map(chart_b, points))
    returned = list(map(chart_a, reciprocal))
    error = max(norm(sub(p, q)) for p, q in zip(points, returned))
    return dict(A=points, B=reciprocal, returned=returned, reverse=points[::-1],
                reverseB=reciprocal[::-1], residual=error,
                length=sum(norm(sub(a,b)) for a,b in zip(points, points[1:])))


def angle(direction):
    return math.degrees(math.atan2(direction[2], direction[0]))


def angle_delta(a, b):
    return (b - a + 180) % 360 - 180


def box_stock(root, native):
    archive = (root / SOURCE).read_text()
    section = archive.split('    ptc =', 1)[1].split('    mounts =', 1)[0]
    bounds = [list(map(json.loads, pair)) for pair in re.findall(r'box\((\[[^\]]+\]), (\[[^\]]+\])\)', section)]
    assert len(bounds) == 10
    names = ('cabinet left bar', 'cabinet right bar', 'cabinet rear bar', 'cabinet floor left',
             'cabinet floor right', 'cabinet floor rear', 'cabinet floor fore',
             'cabinet roof left', 'cabinet roof right', 'cabinet roof rear')
    supports = {f'cabinet mount {x}/{z}': [[x,.85,z],[x+.04,1.04,z+.04]]
                for x in (2.68,3.28) for z in (-3.30,-2.72)}
    selected = {**dict(zip(names, bounds)), **supports,
                'Pan':native['stock']['cb:seat'], 'Seat-back':native['stock']['cb:seat-back'],
                'square Axle':native['stock']['cb:square-axle']}
    return selected


def trace_room(door, wedge, foreign, signed, rings, center, fifth, projection, stock, u3):
    # The surveyed bearing meets its own finite Door plane. Its actual intersection
    # is then carried vertically to the native post at the same horizontal station.
    start, direction, face = door['threshold'], door['bearing'], wedge['face']
    assert norm(sub(door['points'][0],face[0])) < EPS
    denom = dot(direction,wedge['normal'])
    t = dot(sub(face[0],start),wedge['normal']) / denom
    hit = add(start, scale(direction,t))
    uv = coordinates(face, hit)
    assert t > 0 and all(EPS < x < 1-EPS for x in uv)
    a, b = face[:2]
    edge_lengths = [norm(sub(b,a)), norm(sub(face[3],a))]
    edge_margin = min(min(x,1-x)*extent for x,extent in zip(uv,edge_lengths))
    _, _, floor, post, roof, midpoint = wedge['points']
    assert norm(sub([hit[0],0,hit[2]], floor)) < EPS
    portal_top=[hit[0],face[3][1],hit[2]]
    assert norm(sub(post,[hit[0],post[1],hit[2]])) < EPS
    # All eight output axes are measured even when the first unknown support prevents a physical join.
    route = signed_route([start,hit,portal_top,post,roof])
    direct = sub(fifth,roof)
    bearings = [angle_delta(angle(direction), angle(sub(base,center))) for base, _ in rings]
    gaps = [norm(sub(post,base)) for base,_ in rings]
    which = min(range(len(gaps)),key=gaps.__getitem__)
    other0, other1 = foreign['face'][:2]
    foreign_t = dot(sub(other0,start),foreign['normal']) / dot(direction,foreign['normal'])
    foreign_uv = coordinates(foreign['face'], add(start,scale(direction,foreign_t)))
    assert foreign_t < 0 or any(not -EPS <= f <= 1+EPS for f in foreign_uv)
    wrong_hand_t = dot(sub(a,start),wedge['normal']) / dot(scale(direction,-1),wedge['normal'])
    assert math.isclose(wrong_hand_t,-t)
    assert max(norm(sub(chart_b(x),y)) for x,y in zip(wedge['points'],signed['points'])) < EPS
    # Detached seat-local U3 rotation to the surveyed azimuth, about the registered G.
    # Historical world U3 remains fixed and this trial does not move the Pan or stock.
    yaw = math.atan2(direction[0], direction[2])
    def rotated(p, signed_yaw=yaw):
        x,y,z=sub(p,center)
        return add(center,[x*math.cos(signed_yaw)+z*math.sin(signed_yaw), y, -x*math.sin(signed_yaw)+z*math.cos(signed_yaw)])
    rotated_u3 = list(map(rotated,u3))
    original = [rotated(p,-yaw) for p in rotated_u3]
    assert max(norm(sub(p,q)) for p,q in zip(original,u3)) < EPS
    stock_hits = sweep(*rotated_u3,stock,PADDING)
    direct_inward = sweep(start,u3[1],stock,PADDING)
    # Drive vertically from the Door into THREE and then EIGHT only as a signed
    # geometric continuation; the open support interval starts at the Door top.
    return dict(
        address=door['id'], source=wedge['source'], threshold=start, doorCorners=face,
        ordinaryBearing=direction, azimuth=angle(direction),
        firstUnderDoor=hit, forwardDistance=t, inverseDistance=-t, inside=uv, finiteMargin=edge_margin,
        doorToPostGap=post[1]-portal_top[1], doorToPostEndpoint=post, ringFootGap=gaps[which],
        nearestRingIndex=which, ringAzimuthDelta=bearings[which], allRingGaps=gaps,
        roofToFifthResidualA=direct, roofToFifthResidualB=vector_b(direct),
        reverseFifthToRoofA=scale(direct,-1), roofToFifthDistance=norm(direct),
        nativeDoorTargetToFifth=sub(fifth,midpoint), bellowsPostFootGap=norm(sub(floor,projection['post'][0])),
        route=route, roofEndpoint=roof,
        developedRise=norm(sub(roof,post)),
        wrongDoor=dict(id=foreign['id'], parameter=foreign_t, uv=foreign_uv),
        wrongHandForward=wrong_hand_t,
        rotatedU3=dict(route=signed_route(rotated_u3), hits=stock_hits, yaw=math.degrees(yaw), inverse=original),
        doorTowardFixedTarget=dict(route=signed_route([start,u3[1]]), hits=direct_inward),
        predecessorSupport=None, mountedPurchasing=None,
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('native', type=Path)
    parser.add_argument('native_root', type=Path)
    parser.add_argument('output', type=Path)
    args = parser.parse_args()
    native = json.loads(args.native.read_text())
    a, b = (native['charts'][chart]['gallery'] for chart in ('A','B'))
    stock = box_stock(args.native_root,native)
    u3 = [[3.08,1.45,-2.10],[3.08,.67,-2.82]]
    vertical = [[3.08,1.45,-2.82],u3[1]]
    eye = native['initial']['body']['eye']['origin']
    axle_target = [3,.94,-3]
    u3_hits = sweep(*u3,stock,PADDING)
    vertical_hits = sweep(*vertical,stock,PADDING)
    eye_hits = sweep(eye,axle_target,stock)
    assert not u3_hits and vertical_hits[0]['stock']=='Pan' and eye_hits[0]['stock']=='Pan'
    assert math.isclose(vertical_hits[0]['t'][0],.4294871794871795)
    rings = a['ring']['rises']
    assert norm(sub(rings[0][0],rings[-1][0])) < EPS and len(rings)==9
    fifth = native['prepared_fifth']
    assert norm(sub(fifth,a['projection']['fifth']))<EPS
    rows = [trace_room(door,wedge,a['wedgings'][(i+1)%8],signed,rings[:-1],a['origin'],fifth,
                       a['projection'],stock,u3)
            for i,(door,wedge,signed) in enumerate(zip(native['door_rows'],a['wedgings'],b['wedgings']))]
    assert min(row['ringFootGap'] for row in rows) > 1
    h=native['harbor']
    mouth=native['mouthing']
    seat_back = sweep(*h['gauge']['section'],{'Seat-back':stock['Seat-back']})[0]
    assert all(math.isclose(x,y,abs_tol=EPS) for x,y in zip(seat_back['t'],h['gauge']['seat_back']))
    assert mouth['charts']['A']['regarding']['available'] and mouth['charts']['B']['regarding']['available']
    assert not mouth['charts']['A']['passage']['closed_light']['inside']
    valve=native['valve']
    mixing=[valve['route']['origin'],valve['flap']['site'],valve['route']['toward']]
    forward=sweep(mixing[0],mixing[1],{'Pan':stock['Pan']})[0]
    reverse=sweep(mixing[2],mixing[0],{'Pan':stock['Pan']})[0]
    assert math.isclose(forward['entry'][1],1.04) and math.isclose(reverse['entry'][1],1.10)
    K=[3,1.10,-1]
    G=a['origin']
    P=native['medium']['sacral']
    assert norm(sub(add(K,[0,0,-2.175]),P))<EPS
    diameter=[[3,y,-1] for y in (3.10,2.4,1.10,.40,0,-.90)]
    moves={str(d):signed_route([add(p,[0,0,-d]) for p in diameter]) for d in (0,2,2.175)}
    assert norm(sub(moves['2']['A'][4],G))<EPS
    # Explicitly withhold the source link from an elected Door to the native Harbor camera.
    result = dict(
        source={'print':'cfb7da216f0abc11dd1d13d75ca4d5a1024f0c90','blob':'38d5292757f99a185a2bdfe74b9600534275e573',
                'executable':'277d9cbadd44247c5246e97564394be628b4db94','cabinet':SOURCE,
                'priorSeat':'b34245247ae1a41409dac46bd29b63837d3a3283','priorHarbor':'27ef012bb66181ec1409034faaea7bb6c62fe06a'},
        fixed=native['initial'], selection=native['selection'], rows=rows,
        physicalParentSupport=None, ring=dict(rises=rings[:-1], returnA=rings[-1], helical=a['ring']['helical'],
                                selectedCorrespondence=None, source=a['ring']['source']),
        fifth=dict(A=fifth,B=chart_b(fifth),r59ReferenceA=h['r59'][0],bellows=a['projection']),
        seat=dict(stock=stock, mixingDrawn=native['mixing'], U3=signed_route(u3), U3Hits=u3_hits,
                  U3SurveyEntry=sweep(*u3,{'survey':[[2.60,.12,-3.40],[3.40,.85,-2.60]]})[0], vertical=signed_route(vertical),
                  verticalHits=vertical_hits, eyeAxle=signed_route([eye,axle_target]), eyeAxleHits=eye_hits,
                  survey=[[2.60,.12,-3.40],[3.40,.85,-2.60]],gaugePadding=PADDING,
                  mixing=signed_route(mixing), forwardPan=forward, reversePan=reverse, closure=valve['interval'],
                  margin=valve['native_margin'], reliefComparison=valve['relieved_margin'],
                  stationSection=valve['station_section'], valveOutline=valve['flap']['outline'],
                  actuation=valve['installed_actuation'], heelAndHips=a['hips'], medium=native['medium'],
                  needleA=native['charts']['A']['needle']['comparisons'],
                  needleB=native['charts']['B']['needle']['comparisons'],
                  fourMedia=['OUTER','INT-STAGED','INT-DOWN-UNDER','RETURN-FASHIONED']),
        harbor=dict(source=h, available=mouth, phaseReads=native["harbor_reads"], independentSeatBack=seat_back, selectedDoorCamera=None,
                    nativeSquareView='R59 finite face coordinates on a square sheet; installed image transform open'),
        reciprocal=dict(diameter=moves, K=K, G=G, P=P, seated=native['initial']['seat'],
                        nearerGFromCollarExtension=2.4, secondGroundwardOffset=.175,
                        directedComparisonIsElected=False))
    args.output.write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n')


if __name__ == '__main__':
    main()
