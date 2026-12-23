"""A30. Offline comparisons only. Python 3.10+ with the adjacent sealed Atlas."""
import ast
import json
from math import atan2, cos, degrees, dist, isclose, radians, sin, sqrt
from pathlib import Path

file = Path(__file__)
def read(name):
    return json.loads(file.with_name(name+'.json').read_text())

# Reuse only the pure A29 point, vector and finite rectangle procedures.
tree = ast.parse(file.with_name('cr173-eight-bars.py').read_text())
tree.body = [n for n in tree.body if isinstance(n,ast.FunctionDef)
             and n.name in ('ab','vector','dot','sub','incidence')]
exec(compile(tree,'A29','exec'))

prior = read('head-tail-evidence')
atlas = read('cr173-eight-bars')
one = prior['one']
g,z,s,w = [one[k] for k in ('ground','zero','seat','monitor_landmark')]
xt = sub(g,z)
assert xt==one['groundward_xt'] and dot(xt,sub(s,g))==0
def fold(p,o,angle):
    x,y,d = sub(p,o)
    a = radians(angle)
    return [o[0]+x,o[1]+y*cos(a)-d*sin(a),o[2]+y*sin(a)+d*cos(a)]

tests = {}
for name,origin,angle,expected in [('G',g,-90,0),('opposite',g,90,2),
                                   ('W',w,-90,4.418144407)]:
    end = fold(z,origin,angle)
    assert dist(fold(end,origin,-angle),z)<1e-12
    assert abs(dist(end,s)-expected)<1e-9
    tests[name] = dict(endpoint=ab(end),miss=dist(end,s))

seam = one['seam_hinge']
axis = sub(seam[1],seam[0])
assert axis==[4,0,0]
here = atlas['native']['planes']['here']['corners']
faces = {k:[p['A'] for p in v] for k,v in atlas['surfaces'].items()}
faces.update({'Near/'+k:v for k,v in prior['near']['faces'].items()})
for pose in one['seam_poses']:
    angle = pose['angle']
    square = [fold(p,w,angle) for p in here]
    assert square[:2]==seam and all(dist(p,q)<1e-10 for p,q in zip(square,pose['A']))
    assert dot(axis,sub(square[3],square[0]))==0
    faces[str(angle)] = square
assert all(dist(p,q)<1e-10 for p,q in zip(faces['-90'],faces['monitor']))
rays = {}
for k,trial in atlas['controls'].items():
    p,q = trial['origin']['A'],trial['target']['A']
    cuts = {}
    for name,c in faces.items():
        hit = incidence(p,q,c)
        back = incidence(q,p,c)
        other = incidence(ab(p)['B'],ab(q)['B'],[ab(x)['B'] for x in c])
        assert hit['result']==other['result']==back['result']
        if 't' in hit:
            assert abs(hit['t']+back['t']-1)<1e-9
            assert abs(hit['t']-other['t'])<1e-9
            assert dist(hit['uv01'],other['uv01'])<1e-8
        cuts[name]=hit
    rays[k]=dict(origin=ab(p),target=ab(q),cuts=cuts)
    print(k,[n for n,h in cuts.items() if h['result']=='HIT'])
eye = rays['eye_axis10']['origin']['A']
limit = degrees(atan2(w[1]-eye[1],w[2]-eye[2]))
for offset in (-.001,0,.001):
    square = [fold(p,w,-limit-offset) for p in here]
    cut = incidence(eye,rays['eye_axis10']['target']['A'],square)
    assert (cut['result']=='HIT')==(offset>=0)
assert isclose(dist(w,prior['contacts']['previous']['C2_nearest_frame_point']),1.3)
assert dist(g,prior['circle']['intersection_line_point'])-1.5==.5
assert prior['circle']['common_disk_section'] is None

# Documentary comparator, with no mutation of cards or authority to issue.
receipt = atlas['synthetic']
before,after = receipt['before'],receipt['after']
assert after['turn']==before['preceding']+1 and receipt['sequence']==[8,9]
assert all(before[k]==after[k] for k in ('address','pocket','draft_revision'))
for side in 'AB':
    assert before['charts'][side]==after['signed_corners'][side]
for a,b in zip(*[after['signed_corners'][k] for k in 'AB'],strict=True):
    assert dist(ab(a)['B'],b)<1e-10
key = [receipt['term'],receipt['source'],before['pocket'],before['draft_revision'],
       before['preceding'],after['turn'],receipt['sequence'],after['signed_corners']]
def pair(role,i):
    return [role,i,key,seam,faces[str(-45*i)]]
expected = [pair(r,i) for i in (1,2) for r in ('Head','Tail')]
def complete(rows):
    return rows==expected
from copy import deepcopy
cases = dict(leading=expected[::-1],empty=[],head_only=expected[:1],
             skipped=expected[2:],duplicate=expected+expected[-1:],
             intervening=[expected[i] for i in (0,2,1,3)])
for label in ('foreign','stale','ordered','XT','YT'):
    rows = deepcopy(expected)
    tail = rows[-1]
    if label=='foreign': tail[2][1]['id']='other'
    if label=='stale': tail[2][4]-=1
    if label=='ordered': tail[2][-1]['B'].reverse()
    if label=='XT': tail[3][0][0]+=.01
    if label=='YT': tail[4]=faces['0']
    cases[label]=rows
assert complete(deepcopy(expected)) and not any(map(complete,cases.values()))
print(limit,tests)
result = dict(source='12d3678249dbca46c084e4e367c5eaba2fde0c53',
              sleeve=vector(xt),fold=tests,seam=[ab(p) for p in seam],
              surfaces={k:[ab(p) for p in v] for k,v in faces.items()},
              rays=rays,eye_limit=limit,illustrative_phases=expected,
              refused_examples=list(cases),canonical_fixture='cr173-pedal.json',
              installed_xt=None,actual_ward=None,ordinary_metered_debit=None)

import subprocess
archive = ('d6a17a028c4d68dcda963274ef3db690079e3afb:docs/engineering/'
           'hardening-appliance-hallway/gobbs-groundward-standing/cr173-bars-evidence.json')
served = json.loads(subprocess.check_output(['git','show',archive]))
assert served['candidate']=='6508c4d3191e3f9fb8485ee9f16c20ca93fc9b32'
result.update(archive=archive,served=served['candidate'],rows={})
for profile in ('isolated','empty','held'):
    trial = served[profile]
    assert trial['build']==served['candidate'] and len(trial['rows'])==3
    for row in trial['rows']:
        positive = int(profile=='isolated')
        start,end = row['sequence']
        assert row['turn']==end-start==positive and row['reload']
        assert row['expected']['corners']==after['signed_corners']['A']
        if positive:
            assert row['acquired']==row['expected'] and row['duplicateRefused']
            e = row['extent']
            assert e['opening']==e['issued']==e['turn']==1
            assert e['remaining']==e['carried']==0 and e['physicalPayout'] is None
            assert e['unit']=='EX-TENT' and e['office']=='new-aperture'
        else:
            assert row['acquired'] is None and row.get('extent') is None
        result['rows'][profile+'/'+row['mode']] = [start,end,row.get('extent')]
assert len(result['rows'])==9
file.with_suffix('.json').write_text(json.dumps(result,indent=2)+'\n')

# Common sagittal section at A x=3, equivalent B x=6.
svg = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 960 610" font-family="sans-serif" font-size="16" fill="#10314a">',
       '<rect width="960" height="610" fill="#fffaf1"/>']
def label(x,y,t,size=16):
    svg.append(f'<text x="{x}" y="{y}" font-size="{size}">{t}</text>')
def screen(p):
    return 80+100*(p[2]+5),405-100*p[1]
def line(points,color,width=2):
    pts=' '.join('%.3f,%.3f'%screen(p) for p in points)
    svg.append(f'<polyline points="{pts}" stroke="{color}" stroke-width="{width}" fill="none"/>')
label(36,40,'A30    /    ONE YT    •    Two independent references',26)
label(36,71,'Section Ax = 3   /   Bx = 6      •      right +Az, +By      •      up +Ay, −Bz      •      grid 1 EX-TENT')
for j in range(-5,0):
    line([[3,-1.6,j],[3,3,j]],'#dfded6',1)
for j in range(-1,4):
    line([[3,j,-5],[3,j,-1]],'#dfded6',1)
for angle in (0,-45,-90):
    line([w,fold([3,2.4,-5],w,angle)],'#087766',4)
line([fold([3,2.4,-5],w,-i) for i in range(91)],'#087766')
line([z,g,s],'#b4571c',4)
line([fold(z,g,-i) for i in range(91)],'#b4571c')
line([eye,[3,1.63,-1]],'#344a9a',3)
line([[3,1.75,-1.034],[3,3.05,-1.034]],'#c22851',5)
for point,name,dx,dy in [(w,'W',10,0),(g,'G',-20,26),(z,'ZERO',5,25),(s,'ONE',-48,7),(eye,'Eye',-36,3)]:
    x,y=screen(point)
    svg.append(f'<circle cx="{x}" cy="{y}" r="5"/>')
    label(x+dx,y+dy,name)
for i,t in enumerate(['W  /  fixed seam along +X','Green   YT from HERE to Monitor','0°, −45°, −90° about the seam','Blue   native forward Eye','Red   Near glass, missed by .12','','G  /  Groundward comparison','Ochre   detached −90° fold','Opposite sign misses by 2','Substitute W and miss by 4.418144407','','Light is oblique and omitted here.','See the signed 3D cuts in the ledger.']):
    label(550,131+i*32,t,19 if i in (0,6) else 16)
label(36,595,'CR-174    /    XXVI      •      Geometric comparison only      •      AT REST YELLOW')
file.with_suffix('.svg').write_text('\n'.join(svg+['</svg>'])+'\n')
