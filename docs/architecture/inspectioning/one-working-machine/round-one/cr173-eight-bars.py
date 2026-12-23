"""From repo root, with Mix dependencies installed. Read-only native geometry."""
import json
import subprocess
from pathlib import Path
from math import sin, cos, radians, dist, sqrt, isclose

file = Path(__file__)
def load(name):
    return json.loads(file.with_name('cr173-'+name+'.json').read_text())

def sub(a,b):
    return [x-y for x,y in zip(a,b,strict=True)]

def dot(a,b):
    return sum(x*y for x,y in zip(a,b,strict=True))

def ab(p):
    x,y,z = p
    i,j,k = x+3,z+5.02,.4-y
    assert dist(p,[i-3,.4-k,j-5.02]) < 1e-12
    return dict(A=p,B=[i,j,k])

def vector(d):
    x,y,z = d
    return dict(A=d,B=[x,z,-y])

def incidence(p,q,corners):
    a,b,c,d = corners
    u,v = sub(b,a),sub(d,a)
    assert dist(sub(c,b),v)<1e-9 and abs(dot(u,v))<1e-9
    n = [u[i-2]*v[i-1]-u[i-1]*v[i-2] for i in range(3)]
    delta = sub(q,p)
    den = dot(n,delta)
    if abs(den)<1e-10:
        return dict(result='coplanar' if abs(dot(n,sub(a,p)))<1e-10 else 'parallel')
    t = dot(n,sub(a,p))/den
    hit = [x+t*y for x,y in zip(p,delta)]
    uv = [dot(sub(hit,a),e)/dot(e,e) for e in (u,v)]
    result = 'HIT' if all(-1e-10<=x<=1+1e-10 for x in [t,*uv]) else 'MISS'
    return dict(result=result,t=t,uv01=uv,extended=ab(hit),signed_cosine=den/sqrt(dot(n,n)*dot(delta,delta)))

native = """
alias PublicSituationMachineTurnZero.Architecture.{EmbodiedRegarding,NinthPerch,Computatorium,CardRelationings}
w=Computatorium.native_world()
IO.puts("ATLAS26" <> Jason.encode!(%{planes: PublicSituationMachineTurnZero.Architecture.ProjectioningManifold.reliable(),a: EmbodiedRegarding.read(0,"monitorPlane",nil,"A"),b: EmbodiedRegarding.read(0,"monitorPlane",nil,"B"),n: NinthPerch.read().optics,eight: w["eight"],fixed: w["fixed"],c: CardRelationings.continuing()}))
"""
data = subprocess.check_output(['mix','run','--no-start','-e',native],text=True)
world = json.loads(data.split('ATLAS26')[-1])
source = 'priv/grounding/twentieth/lawful-relationings.json'
law = json.loads(Path(source).read_text())
collar, pedal = load('pointer-collar'),load('pedal')
doors = json.loads(file.with_name('cr173.json').read_text())['purchase']['rows']
pins = load('loaded-at-rest')['comparisons']['pins']
receiver = pedal['expected_plane']['corners']
assert pedal['after']['plane']==pedal['expected_plane'] and pedal['sequence']==[8,9]
assert receiver==pedal['before']['charts']['A']
def matches(points):
    return points==pedal['before']['charts']['A'] and points==pedal['after']['plane']['corners']
assert not matches([receiver[1],receiver[0],*receiver[2:]])
assert pedal['after']['turn']==1
for k in ('draft_revision','address','pocket'):
    assert pedal['before'][k]==pedal['after'][k]
planes = {k:world['planes'][k]['corners'] for k in ('here','monitor','staging')}
planes['/02'] = receiver
planes['reReferencedPlane'] = world['a']['reReferencedPlane']['corners']
u,v,w = collar['basis']
for side in (-1,1):
    planes[f'Collar W {side}'] = [
        [c+.02*(i*x+j*y+side*z) for c,x,y,z in zip(collar['C']['A'],u,v,w)]
        for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]]
relations = {}
for i,s in enumerate(law['squares']):
    corners = s['boundary'][:4]
    planes[s['id']] = corners
    for j,p in enumerate(corners):
        relations[f'{source}#/squares/{i}/boundary/{j}'] = dict(
            square=s['id'],point=ab(p),center=ab(s['center']),
            delta_from_collar=vector(sub(p,collar['C']['A'])),selection=None)
assert len(relations)==16
cards = []
for i,row in enumerate(law['cards']):
    assert row['reciprocal']==law['cards'][(i+10)%20]['id']
    cards.append(dict(address=f'{source}#/cards/{i}',face=row,
                      common_from=ab(row['from']),common_toward=ab(row['toward'])))
assert len(cards)==20
for k in ('eye','light'):
    a,b = world['a'][k],world['b'][k]
    assert dist(b['origin'],ab(a['origin'])['B'])<1e-12
    assert dist(b['direction'],vector(a['direction'])['B'])<1e-12

def path(p,q):
    delta = sub(q,p)
    forward = {key:incidence(p,q,v) for key,v in planes.items()}
    for key,c in planes.items():
        reverse = incidence(q,p,c)
        signed = incidence(ab(p)['B'],ab(q)['B'],[ab(x)['B'] for x in c])
        assert signed['result']==forward[key]['result']
        if 't' in signed:
            assert isclose(signed['t'],forward[key]['t'],abs_tol=1e-8)
            assert dist(signed['uv01'],forward[key]['uv01'])<1e-7
        assert reverse['result']==forward[key]['result']
        if 't' in reverse:
            assert isclose(reverse['t']+forward[key]['t'],1,abs_tol=1e-8)
    return dict(origin=ab(p),target=ab(q),delta=vector(delta),reverse=vector(sub(p,q)),
                length=dist(p,q),cuts=forward)

bars = {}
low,high = world['eight']
for i,(g,door,pin) in enumerate(zip(collar['gallery'],doors,pins,strict=True)):
    assert g['foot']['A']==pin['A'][0]
    planes['Door'] = door['face']
    t = radians(g['regular'])
    bug = dict(selection=g,post=pin,door=[ab(p) for p in door['face']],
               survey_yaw=door['survey_yaw'],mount=None,installed_direction=None)
    bars[g['id']] = bug
    for label,(x,z) in dict(T=(6,-2),W=(3,-1)).items():
        h = [x-3*sin(t),6,z+3*cos(t)]
        foot = [h[0],3,h[2]]
        assert isclose(dist(h,[x,3,z]),3*sqrt(2))
        if label=='W':
            assert dist(foot,g['table'][1]['A'])<1e-10
        bug[label] = dict(head=ab(h),foot=ab(foot),structural_center=ab([x,3,z]),
                          margins=[min(v-l,u-v) for v,l,u in zip(h,low,high)],
                          toward_door=path(h,door['door']),
                          eye_to_bug=path(world['a']['eye']['origin'],h),
                          light_to_bug=path(world['a']['light']['origin'],h))
    assert dist(sub(bug['W']['head']['A'],bug['T']['head']['A']),[-3,0,1])<1e-10
for label in 'TW':
    points = [b[label]['head']['A'] for b in bars.values()]
    for i,p in enumerate(points):
        assert isclose(dist(p,points[i-1]),6*sin(radians(22.5)))
        assert isclose(dist(p,points[i-4]),6)
    print(label,[k for k,b in bars.items() if min(b[label]['margins'])<0])
    for ray in ('toward_door','eye_to_bug','light_to_bug'):
        print(ray,{s:sum(b[label][ray]['cuts'][s]['result']=='HIT'
                         for b in bars.values()) for s in planes})
del planes['Door']
controls = {}
for name in ('eye','aimed_light','five_control'):
    ray = world['n'][name]
    controls[name] = path(ray['from'],ray['toward'])
    assert ray['through']==(name!='five_control')
for name in ('eye','light'):
    ray = world['a'][name]
    # Diagnostic ten-unit segment along the actual native bearing
    controls[name+'_axis10'] = path(ray['origin'],[x+10*y for x,y in zip(ray['origin'],ray['direction'])])
assert len(bars)==8
atlas = dict(native=world,controls=controls,bugs=bars,relations=relations,cards=cards,
             surfaces={k:[ab(p) for p in v] for k,v in planes.items()},
             collar={k:collar[k] for k in ('C','basis','faces','native_faces','wedges','hips','tip','offset')},
             synthetic=pedal,issued_material=None,cylinder=None,
             A28='cr173-scoop.json',loaded='cr173-loaded-at-rest.json')
file.with_suffix('.json').write_text(json.dumps(atlas,indent=2)+'\n')

# Coordinated orthographic views and an oblique projection of the same stock.
svg = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 990" font-family="sans-serif" fill="#152f40">',
       '<rect width="1200" height="990" fill="#faf7ef"/>']
def label(x,y,s,size=15):
    svg.append(f'<text x="{x}" y="{y}" font-size="{size}">{s}</text>')

label(35,42,'A29    /    EIGHT BAR STANDINGS     •     CR-173    /    XXVI',24)
label(35,72,'Teal   T ring      /      Ochre   W ring      /      Slate   survey      /      Red   beyond EIGHT      /      Violet   ordered 02')
for panel,title in enumerate(['A    PLAN    −X →   +Z ↑','B    PLAN    −X →   +Y ↑',
                              'ELEVATION    −Ax →   +Ay ↑   (−Bz ↑)','VOLUME    A    /    projected stock']):
    cx,cy = 300+600*(panel%2),305+440*(panel//2)
    label(cx-265,cy-190,title,17)
    def view(p):
        x,y,z = sub(p,[4.5,4,-2.5])
        if panel==1:
            x,z,_ = sub(ab(p)['B'],[7.5,2.52,-3.6])
        a,b = [(-x,z),(-x,z),(-x,y),(-.88*x+.51*z,y+.28*x+.42*z)][panel]
        scale = 37 if panel<3 else 23
        return cx+scale*a,cy-scale*b
    def line(ps,color,width=1):
        pts = ' '.join('%.2f,%.2f'%view(p) for p in ps)
        svg.append(f'<polyline points="{pts}" stroke="{color}" fill="none" stroke-width="{width}"/>')
    def mark(p,color,r):
        x,y = view(p)
        svg.append(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{color}"/>')
    for x in (low[0],high[0]):
        for y in (0,8):
            line([[x,y,z] for z in (-6.5,1.5)],'#bbc3bb')
    for z in (-6.5,1.5):
        line([[x,y,z] for x,y in [(.5,0),(8.5,0),(8.5,8),(.5,8),(.5,0)]],'#bbc3bb')
    line(receiver+[receiver[0]],'#8e58b3',2)
    line(world['fixed']['post'],'#29425a',3)
    for b in bars.values():
        line(b['post']['A'],'#899397')
        line([p['A'] for p in b['door']],'#556576',2)
    for k,color in [('W','#bf781c'),('T','#007774')]:
        heads = [b[k]['head']['A'] for b in bars.values()]
        if panel!=2:
            line(heads+[heads[0]],color,1.5)
        for i,b in enumerate(bars.values()):
            row = b[k]
            p = heads[i]
            line([row['structural_center']['A'],row['foot']['A'],p],color,1.6)
            mark(p,'#bd3222' if min(row['margins'])<0 else color,5)
            if panel<2:
                x,y = view(p)
                label(x+7,y-5,k+str(i+1),12)
    for p in (world['a']['eye']['origin'],world['a']['light']['origin'],collar['C']['A']):
        mark(p,'#152f40',3)
label(35,965,'Structural feet 3   /   heads 6     •     Dots at Eye, Light and Collar     •     Candidate geometry only     /     AT REST YELLOW')
file.with_suffix('.svg').write_text('\n'.join(svg+['</svg>'])+'\n')
