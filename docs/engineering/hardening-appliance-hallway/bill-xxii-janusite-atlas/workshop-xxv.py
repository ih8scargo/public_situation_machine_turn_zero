"""Signed Workshop comparison. All positions come from XXIV's retained fixture."""
import json
from math import dist, hypot, isclose
from itertools import product
from pathlib import Path

out = Path(__file__).with_suffix('.svg')
d = json.loads((out.parent/'reciprocal-workshop/workshop-b-fitment-witness.json').read_text())
w, m, c = d['workshop_overlay'], d['moving_leaf_addendum'], d['chart']
stock, face = w['offered_vertices_B'], w['elected_B_SEVENTH']
axis = m['material_axis']['B_from']
assert m['material_axis']['B_direction'] == [0,0,1]
assert m['screen_reference_axis']['B_direction'] == [1,0,0]
assert len(stock)==8 and len(face)==4 and not any(d['operative'].values())

def apply(matrix,p):
    return [sum(x*y for x,y in zip(row,p)) for row in matrix]

def world(p):
    return apply(c['inverse'],[x-t for x,t in zip(p,c['offset'])])

def chart(p):
    return [x+t for x,t in zip(apply(c['R'],p),c['offset'])]

for p,q in zip(stock,w['offered_vertices_A']):
    assert dist(world(p),q)<1e-12
for p in stock+face:
    assert dist(chart(world(p)),p)<1e-12

def radius(p):
    return dist(p[:2],axis[:2])

xmin = min(p[0] for p in stock)
gap = xmin-max(p[0] for p in face)
inner = xmin-axis[0]
outer = max(map(radius,face))
assert gap>0 and inner>outer
# Support line in (radius, z). Radius is convex over the whole face.
low,high = sorted(set(p[2] for p in face))
def bound(z):
    return max(radius(p) for p in face if p[2]==z)
slope = (bound(high)-bound(low))/(high-low)
assert slope>0
ceiling = max(radius(p)-slope*p[2] for p in face)
floor = inner-slope*max(p[2] for p in stock)
clearance = (floor-ceiling)/hypot(1,slope)
assert clearance>inner-outer
print('X gap, stock radial floor, face maximum, radial gap, slope, normal gap')
print(gap,inner,outer,inner-outer,slope,clearance)

leaf = w['v13_leaf']
assert leaf['axis_B']==[0,0,-1]
zmax = leaf['conservative_envelope']['B'][1][2]
print('leaf to stock and face axial bounds',min(p[2] for p in stock)-zmax,min(p[2] for p in face)-zmax)
assert zmax < min(p[2] for p in stock+face)
assert isclose(w['v13_aligned_bore']['axle_side_clearance'],.04)
for row in d['steering']['level_zero']:
    i=row['ordinal']
    assert isclose(row['rise_u'],i/8) and row['angle_Cylinder_deg']==45*i
    print(i, row['surveyed_door_bearing_deg'])

def hull(points):
    pts = sorted(set(points))
    def half(seq):
        result=[]
        for x,y in seq:
            while len(result)>1:
                (a,b),(u,v)=result[-2:]
                if (u-a)*(y-b)>(v-b)*(x-a): break
                result.pop()
            result.append((x,y))
        return result
    return half(pts)[:-1]+half(reversed(pts))[:-1]

ink,teal,gold,pink,gray='#f5f7ff','#58d8c3','#ffd173','#ff9292','#93afce'
s=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 865"><rect width="1200" height="865" fill="#102033"/><g font-family="sans-serif">']
def label(x,y,msg,color=ink,size=17):
    s.append(f'<text x="{x}" y="{y}" fill="{color}" font-size="{size}">{msg}</text>')
label(38,44,'XXV   /   Workshop     •     B [3,9] and the retained SEVENTH',ink,26)
for i,(name,color) in enumerate([('Stock',gold),('SEVENTH',teal),('Leaf sweep box',pink),('Table outrigger',gray)]):
    label(40+i*230,80,name,color)
label(955,80,'×  Material axis')
for j,(title,k) in enumerate([('A   /   X, Z',2),('B   /   X′, Y′',1),('A   /   X, Y',1),('B   /   X′, Z′',2)]):
    left,top=38+585*(j%2),105+313*(j//2)
    label(left,top+22,title+'    ·    '+('plan' if j<2 else 'elevation'))
    def project(p):
        v=p if j%2 else world(p)
        return (left+25+39*(p[0]-5),top+175-39*(v[k]-(3.5 if j==1 else -1.52 if j==0 else 3 if j==2 else -2.6)))
    for pts,col in [(list(product(*zip(*w['parts']['table-outrigger']['bounds']['B']))),gray),
                    (list(product(*zip(*leaf['conservative_envelope']['B']))),pink),
                    (face,teal),(stock,gold)]:
        poly=' '.join(f'{x:.3f},{y:.3f}' for x,y in hull(map(project,pts)))
        s.append(f'<polygon points="{poly}" stroke="{col}" stroke-width="2" fill="{col}" fill-opacity=".16"/>')
    if j<2:
        x,y=project(axis)
        label(x-7,y+6,'×',ink,23)
    x,y=project(leaf['pivot_B'])
    s.append(f'<circle cx="{x}" cy="{y}" r="4" fill="{pink}"/>')
label(40,753,'39 px/u    •    positive second coordinate up    •    pink dot = historical hinge    •    common World and signed B')
label(40,795,f'Pure material-axis rotation    /    separation ≥ {clearance:.6f} u (rounded)     •     pure screen-axis rotation    /    X′ gap {gap:.6f} u',gold)
label(40,832,'Independent controls only. Moving attachment, authorized purchase and loaded clearance remain open.',gray)
out.write_text('\n'.join(s+['</g></svg>'])+'\n')
