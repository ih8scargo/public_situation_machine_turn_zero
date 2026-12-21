"""CR-130. Run from the Bill review root. Requires NumPy, SciPy and Matplotlib."""
import json, csv, subprocess as sp
from pathlib import Path
from itertools import combinations
import numpy as np
from scipy.optimize import linprog
p=Path(__file__).resolve()
hall=p.parent.parent.relative_to(Path.cwd())
rev='ee09d44728ff0ecbb6ffca6828bade6e0b5a2f90'
def get(path,r=rev):return json.loads(sp.check_output(['git','show',r+':'+str(path)]))
def local(k):return json.loads(p.with_name(k+'.json').read_text())
atlas=get(hall/'bill-xx-fitment-atlas/joints.json','417190c2')
cross=get(hall/'bill-xxi-relation-ledger/atlas-crosswalk.json','95720db8')['rows']
assert len(atlas)==len(cross)==65
for j,c in zip(atlas,cross):assert j['id']==c['id'] and j['name']==c['name']
A=lambda q:np.asarray(q,dtype=float)
norm=np.linalg.norm
def eq(a,b):np.testing.assert_allclose(a,b,rtol=0,atol=1e-9)
x,y,z=np.eye(3)
D=A([x,-z,y])
def sign(q):return A(q)@D+[3,5.02,.4]
def gauge(q):
    a,b,c=q
    return [a,b-c,np.sqrt(2)*c]
def source(k):return get('priv/grounding/'+k+'.json')
data=source('eighteenth/configurationings')
story=source('twentieth/encompassing-storybooking')
world=get('docs/architecture/inspectioning/one-working-machine/operating-witness.json')
boxes=world['route']['stock']
rooms=local('ring-xxvi')['rooms']
rr=local('roundabout-xxv')
S=A(local('ring-xxvi')['S'])
G=A(world['datum']['axleFoot'])
def move(q,room):return room['G']+room['scale']*(q-G)@room['basis']
def segment(a,b):
    Q=A([a,b]); delta=b-a
    eq((sign(Q)-[3,5.02,.4])@D.T,Q)
    row=dict(A=Q,B=sign(Q),delta=delta,inverse=-delta,length=norm(delta),ACROSS_UP_OUT=gauge(delta),rooms={})
    for k,r in rooms.items():
        m=move(Q,r)
        eq(G+(m-r['G'])@A(r['basis']).T/r['scale'],Q)
        row['rooms'][k]=dict(m=m,delta=m[1]-m[0])
    return row
def aim(q):
    v=S-q
    return dict(unit=v/norm(v),distance=norm(v),remainingSix=6-norm(v))
result=dict(source=rev,coverage={c['id']:c['relationIds'] for c in cross},
  ownerComparison={k:{f:r[f] for f in ['phase','receiver','basis','G','scale']} for k,r in rooms.items()},
  cards=[],helix=[],survey=[],regard=[],mount=None,load=None)
ids=['III T','III H','X04','S02','X03','X14','S05','X15','III J','S01']
# The existing affine card extrusion is parameterized by center progress and two transverse coordinates.
# All six box inequalities constrain the SAME point. Extremize progress over that convex set.
def clip(c,bounds):
    lo,hi=A(bounds)
    origin,v,u,w=c
    M=A([v,u,w]).T
    sols=[]
    for s in [1,-1]:
        fit=linprog([s,0,0],A_ub=np.vstack([M,-M]),b_ub=np.r_[hi-origin,origin-lo],
                    bounds=[(0,1),(-1,1),(-1,1)],method='highs')
        if fit.status==2:return None
        assert fit.success
        q=origin+M@fit.x
        assert min(np.r_[q-lo,hi-q])>=-1e-9
        sols.append(dict(t=fit.x[0],uv=fit.x[1:],point=q))
    return sols
for i in range(10):
    pair=[next(c for c in data['configuration'] if c['ordinal']==i and c['course']==key) for key in ('here','across')]
    f,g=pair
    assert f['returnTo']==g['id'] and g['returnTo']==f['id']
    paths=A(f['paths'][:5])
    eq(sign(paths),A(g['across'][:5]))
    q=paths[0];a,b=q[0],q[-1];v=b-a
    eq(q,np.linspace(a,b,9))
    corners=paths[1:,0]
    u=(corners[1]-corners[0])/2
    w=(corners[3]-corners[0])/2
    eq([norm(v),norm(u),norm(w)],[.6,.06,.01])
    eq(paths[1:],q[None,:,:]+A([-u-w,u-w,u+w,-u+w])[:,None,:])
    if i:eq(last,paths[:,0])
    last=paths[:,-1]
    intervals={}
    for key,box in boxes.items():
        contact=clip((a,v,u,w),box['bounds'])
        if contact:intervals[key]=contact
    row=segment(a,b)
    row.update(interval=[i,i+1],probe=f['probeInterval'],corners=paths[1:,[0,-1]],basis=A([v/.6,u/.06,w/.01]),
      story=story['entries'][i],joint=ids[i],faces=[{k:c[k] for k in ['id','title','office','object','affordments','source','returnTo','anchoredTurnIndex','permanentStockLength']} for c in pair],
      stock=intervals,aim=[aim(a),aim(b)],assignment=None,phase='prepared Regarding',support=None)
    result['cards'].append(row)
    if intervals:print(i,[(k,[i+t['t'] for t in c]) for k,c in intervals.items()])
# Finite Table test: certify the whole section between first and last possible contact
# by an inner outer-rim disk and a separating radial plane outside the central hole.
row=result['cards'][5];a,b=row['A'];v=b-a
T=A([6,3,-2])
def plan(q):return q[..., [0,2]]
planes={}
for y0 in (2.98,3,3.02):
    starts=row['corners'][:,0]
    ts=(y0-starts[:,1])/v[1]
    planes[str(y0)]=dict(center=5+(y0-a[1])/v[1],corners=5+ts,points=starts+ts[:,None]*v)
ti,tj=[s['t'] for s in row['stock']['cb:table']]
eq([ti,tj],[min(planes['2.98']['corners'])-5,max(planes['3.02']['corners'])-5])
hull=plan(np.vstack([starts+ti*v,starts+tj*v])-T)
rim=1.5*np.cos(np.pi/16)-max(norm(hull,axis=1))
bore=min(-hull[:,0])-.32
assert min(rim,bore)>0
result['table']=dict(planes=planes,rimMargin=rim,boreMargin=bore,contact=[5+ti,5+tj])
print('Table contact',result['table']['contact'])
# The coil is a filed polyline. Preserve every intermediate sample rather than a chord.
coil=A(world['assembly']['coil'])
pitch=coil[0]-coil[96];eq(pitch,y)
def station(i):return coil[96-12*(i%8)]+(i//8)*pitch
for i in range(16):
    j=96-12*(i%8)
    points=coil[j-12:j+1][::-1]+(i//8)*pitch
    eq(points[[0,-1]],[station(i),station(i+1)])
    eq(norm(plan(points-G),axis=1),np.full(13,1.5))
    eq(points[-1,1]-points[0,1],.125)
    row=segment(points[0],points[-1])
    row.update(interval=[i,i+1],samples=[j,j-12],level=i//8,degrees=[45*i,45*(i+1)],
        offsets=np.diff(points,axis=0),developed=sum(norm(v) for v in np.diff(points,axis=0)),
        rays=[aim(q) for q in points],joint='III F',materialTurn=None,footing=None)
    result['helix'].append(row)
eq(station(16)-station(0),2*y)
for j,r in enumerate(rr['rotation'][:9]):
    reverse=rr['rotation'][17-j]
    eq(r['eye'],reverse['eye'])
    for key in ['u','v','n']:eq(r['camera'][key],reverse['camera'][key])
    result['regard'].append(dict(here=r,across=reverse,assignment=None))
for door,archive in zip(source('eighteenth/responsive-registration')['doors'],rr['bearings'],strict=True):
    v=A(door['bearing']);corners=A(door['points'])
    angle=np.degrees(np.arctan2(v[0],v[2]))
    eq(angle,archive['yaw'])
    assert door['id']==archive['id']
    eq(corners[0]+corners[2],corners[1]+corners[3])
    result['survey'].append(dict(id=door['id'],yaw=angle,bearing=v,A=corners,B=sign(corners),
        nextOffset=None,installed=door['installed'],facet=None,card=9))
for i,r in enumerate(result['survey']):
    r['nextOffset']=(result['survey'][(i+1)%8]['yaw']-r['yaw']+180)%360-180
# Closest point on convex envelope of the ten supplied edge endpoints.
# A supporting plane verifies the global minimum without assuming a filled Cage.
reader=local('crossing-xxv')['reader']
cage=next(c for c in reader['cages'] if c['id']=='inscription-letter-18')
edges=A(cage['native']['edges'])
shaft=A(reader['shaft'])
eq(shaft,source('twentieth/twentieth-c-relationings')['tongue']['needle']['shaft'])
q=shaft[0];vertices=edges.reshape(-1,3)
assert max(vertices[:,1])<q[1] and shaft[1,1]>q[1]
def closest(V):
    best=np.inf
    for size in (1,2,3):
        for ids in combinations(range(len(V)),size):
            subset=V[list(ids)]
            span=(subset[1:]-subset[0]).T
            t=np.linalg.lstsq(span,q-subset[0],rcond=None)[0]
            weights=np.r_[1-t.sum(),t]
            if min(weights)<-1e-12:continue
            point=weights@subset
            if norm(q-point)<best:
                best=norm(q-point);answer=point,ids,weights
    return answer
nearest,indices,weights=closest(vertices)
gap=norm(nearest-q);n=(nearest-q)/gap
assert min((vertices-nearest)@n)>-1e-10 and max((shaft-q)@n)<1e-10
eq((sign(vertices)-sign(nearest))@(n@D),(vertices-nearest)@n)
anchor=A(cage['native']['anchor']);normal=A(cage['native']['basis'][2])
t=(anchor-q)@normal/((shaft[1]-q)@normal)
eq(t,-6.470899465);eq(norm(anchor-q),3.563220679768083)
result['shaft']=dict(source=cage['source'],id=cage['id'],ordinal=2,glyph='N',referenceTurn=2,
    anchor=anchor,planeT=t,edges=edges,indices=indices,weights=weights,limit=segment(q,nearest),
    normal=n,signedDistances=(vertices-q)@n,shaft=shaft,actualLoad=None)
print('Envelope',gap,nearest,indices,weights)
result['footings']=[{k:r[k] for k in ['id','phase','station','contact','platform','footprintMargin','support']} for r in world['assembly']['footings']]
pairs=local('pairs-xxvi')
assert [len(pairs['pairs']),sum(int(r['upper']['out']['hit']) for r in pairs['pairs'])]==[49,12]
result['paired']=dict(groups=pairs['groups'],offsets=[segment(A(a['upper']['Q']),A(b['upper']['Q'])) for a,b in zip(pairs['pairs'],pairs['pairs'][1:])])
load=local('load-xxvi')
result['inherited']=dict(opposed=load['opposed'],CUBICAL=load['owners']['alpha'],source='load-xxvi.json',scope='a84775c8 TURN 1 alpha')
assert len(result['cards'])==10 and len(result['survey'])==8

# CardMotor.card_pointer and half_extent. The final .10 is a comparison interval.
accounts={f['id']:f for f in source('twentieth/lawful-relationings')['cards']}
stops=['Seat top cuts prepared section. Select bearing patch before loading Needle.',
'Seated locality. Keep swivel and effective Seat separate. Need load-bearing linkage.',
'Projectioning Cross. Confirm same signed section through both skins.',
'Reliable HERE centerline cut. Need finite aperture at the working seam.',
'WEDGING. Require ordered contact identities and permitted stock clearance.',
'Table annulus. Require supported passage or appointed bearing on the actual rim.',
'Preserve fixed SIX and Camera. Bind actual Needle issuing extent.',
'Bind SEVENTH displacement to elected material and four ordered corners.',
'Bow chord and rise. Require the two loaded endpoints.',
'Perch and doorway. Need elected transverse facet, Eye and footprint.']
for i,row in enumerate(result['cards']):
    a,b=row['A'];pointer=a+(b-a)*5/6
    row.update(half=segment(a,pointer),remainder=segment(pointer,b),guard=stops[i],
        nextCard=i+1 if i<9 else None,facet=None,bearingElection=None,footing=None,
        file=None,predecessor=None,receiverRevision=None,receipt=None)
    for f in row['faces']:
        addr=accounts[f['id']]
        f.update(bearing=addr['bearing'],previous=addr['previous'])
        face=next(c for c in data['configuration'] if c['id']==f['id'])
        delta=A(face['paths'][0][1])-face['paths'][0][0]
        eq(pointer,A(face['paths'][0][0])+.5*delta/norm(delta))
        assert addr['reciprocal']==f['returnTo']
    eq(norm(pointer-b),.1)
# Every seated comparison from a center beyond the finished plane meets Table material.
# Perspective of a straight segment wholly above the cut stays between projected endpoints.
q0=planes['3.02']['center']
def returnCut(q):return S+(q-S)*(3.02-S[1])/(q[1]-S[1])
start=result['cards'][5]['A'][0]+(q0-5)*result['cards'][5]['delta']
eq(start[1],3.02)
ends=A([start,returnCut(result['cards'][-1]['A'][1])])
assert min(-plan(ends-T)[:,0])>.32 and max(norm(plan(ends-T),axis=1))<1.5*np.cos(np.pi/16)
for row in result['cards'][5:]:
    row['sightAtFinished']=returnCut(row['half']['A'][1])
result['table'].update(sightEnvelope=ends,halfTip=result['cards'][5]['half']['A'][1])
# Separate footprints on the 96-sample winding from the material budgets.
for name,o in local('load-xxvi-sources').items():
    length=o['road']['developed']
    result.setdefault('budgets',{})[name]=dict(phase=o['ticks']['forward']['source'],D=length,
        reserved=length/8,retained=length*7/8,acquisition=None)
result['materialScopes']=dict(marks=27,toes=26,letters=25,assignment=None)
for i,h in enumerate(result['helix']):
    h['basis']='native +X,+Y,+Z'
    h['fromSample']=h['samples'][0]
    h['facet']=None
    h['guard']='Prepared comparison, needs elected source, occurrence, phase and support.'
for k in ('cards','helix'):
    for r in result[k]:
        assert max(s['distance'] for s in r.get('aim',r.get('rays')))<=6
# Same ledger, separate reference population. The archived ten panel endpoints are held fixed.
letter=source('eighteenth/civic-registration')['registration']['inscription']['letters']
assert len(letter)==25 and letter[17]['id']==cage['id'] and letter[17]['letter']=='N'
assert all(r['faces'][0]['anchoredTurnIndex'] is None and r['faces'][1]['anchoredTurnIndex'] is None for r in result['cards'])
for i,row in enumerate(result['cards']):
    row['stockScope']=list(boxes)
    row['regarding']=dict(reciprocal=row['faces'][1]['id'],activeUntil='Return or explicit selection',
        nextOrdinal=i+1 if i<9 else None,apron=i==9,slice=i>=8,eligibleFashionControlA=i in [0,2,3,5],
        applicableStoryLines=[2124,2184] if i<=7 else [2188,2328])
    row['consequence']='No debit. A successful RE-STEP requires new authenticated succession.'
    row['preparedFooting']=None
    row['assignment']='Rail address only. No implied NINTH facet, surveyed door or winding.'
    row['orientationReturn']=row['basis'].T
    eq(row['basis']@row['basis'].T,np.eye(3))
    if i==5:
        row['contactAlongPointer']=[.6*ti,.6*tj]
        row['clearAfter']=.5-.6*tj
        assert .6*tj<.5
result['shaft']['comparisonScope']='Archived N18 envelope only. Require same ordered endpoints at read time.'
result['shaft']['control']={'shaftEnd':norm(nearest-shaft[1]),'anchor':norm(anchor-q),
                            'oppositeSign':float((q-nearest)@n)}
for j,r in enumerate(result['regard']):
    r['sameOrderNext']=(j+1)%9
    r['oppositeIndex']=8-j
    r['targetOffset']=A(r['here']['anchor'])-r['here']['eye']
    r['eyeStep']=A(rr['rotation'][(j+1)%9]['eye'])-r['here']['eye']
    r['fileBinding']=None
p.with_suffix('.json').write_text(json.dumps(result,indent=2,default=lambda v:v.tolist(),allow_nan=False)+'\n')
def vec(v):return ' '.join(f'{x:.8f}' for x in v)
with p.with_suffix('.csv').open('w',newline='') as f:
    writer=csv.writer(f,lineterminator='\n')
    writer.writerow(['Source','Interval','Office','Reciprocal','Atlas','A from','A toward','B from','B toward','A offset','Alpha from m','Alpha offset m','Beta from m','Beta offset m','Ordered ACROSS UP OUT','HALF tip A','Finite contact in card units','Return / guard'])
    for key in ['cards','helix']:
        for i,r in enumerate(result[key]):
            faces=r.get('faces')
            owner=[vec(v) for room in r['rooms'].values() for v in (room['m'][0],room['delta'])]
            hits=' | '.join(k+' '+vec([i+c['t'] for c in pair]) for k,pair in r.get('stock',{}).items())
            writer.writerow([faces[0]['id'] if faces else 'HelicalNext.station',str(r['interval']),
                faces[0]['title'] if faces else str(r['degrees'])+' degrees',faces[1]['title'] if faces else str(r['samples'])+' samples',r['joint'],
                *map(vec,[*r['A'],*r['B'],r['delta']]),*owner,vec(r['ACROSS_UP_OUT']),vec(r['half']['A'][1]) if faces else '',hits,r['guard']])
print('Card 5',result['table']['halfTip'],result['cards'][5]['sightAtFinished'],ends)
import matplotlib as mpl
mpl.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Polygon,Circle
mpl.rcParams.update({'svg.hashsalt':'through130','svg.fonttype':'none','font.family':'DejaVu Sans','font.size':10})
navy='#142f45';teal='#007669';red='#b33821';gold='#efc988';paper='#fcfaf3'
fig,axes=plt.subplots(2,2,figsize=(12,9),facecolor=paper)
fig.subplots_adjust(top=.79,bottom=.12,hspace=.35,wspace=.32)
fig.text(.07,.942,'BILL GREEN XXVI     /     XXXVI     /     CR-130',color=teal,weight='bold')
fig.text(.07,.893,'What stands through the interval?',fontsize=24,color=navy,weight='bold')
fig.text(.07,.850,'Prepared rail in navy   •   HALF tips in teal   •   Table stock in ochre   •   Contact in red     /     Units in EX-TENTS',color=navy)
rail=A([r['A'][0] for r in result['cards']]+[result['cards'][-1]['A'][1]])
tips=A([r['half']['A'][1] for r in result['cards']])
for ax,title in zip(axes.flat,['01    Plan   /   X, Z','02    Elevation   /   X, Y','03    Regarding   /   seated Eye slopes','04    Card 5   /   Y against card position']):
    ax.set_facecolor(paper)
    ax.set_title(title,loc='left',weight='bold',color=navy,pad=12)
    ax.spines[['top','right']].set_visible(False)
    ax.tick_params(colors=navy,labelsize=9)
    ax.grid(alpha=.19);ax.set_axisbelow(True)
def path(ax,q):
    ax.plot(*q.T,'o-',color=navy,ms=3,lw=1.6)
a,b,c,d=axes.flat
for ax,j in [(a,2),(b,1)]:
    ax.set_aspect('equal')
    path(ax,rail[:,[0,j]])
    ax.scatter(*tips[:,[0,j]].T,s=24,color=teal,zorder=5)
    ax.plot(*S[[0,j]],marker='*',color=red,ms=11)
    ax.plot(*A([S,tips[5]])[:,[0,j]].T,color=red,ls='--',lw=1.2)
    for i in [3,5,9]:
        ax.annotate(str(i),rail[i,[0,j]],xytext=(-12,7),textcoords='offset points',color=navy)
for radius,color in [(1.5,gold),(.32,paper)]:
    t=np.arange(16)*np.pi/8
    a.add_patch(Polygon(plan(T)+radius*A([np.cos(t),np.sin(t)]).T,fc=color,ec='#b98a48',zorder=1))
a.plot(*plan(ends).T,color=red,lw=4)
a.annotate('Bore',xy=(6,-2),xytext=(5.61,-3.05),color=navy,arrowprops=dict(arrowstyle='->',color=navy))
a.plot(*plan(coil[:97]).T,color=teal,alpha=.55,ls=':')
b.fill_between([4.5,7.5],2.98,3.02,color=gold,edgecolor='#a97130')
b.plot(*A([station(i) for i in range(17)])[:,:2].T,color=teal,ls=':',marker='.',ms=4)
b.text(3.1,-1.48,'Two windings',color=teal)
b.set_ylim(-1.7,5.1)
# Pinhole in fixed Eye +Z, horizontal and vertical slopes.
def project(q):
    v=q-S
    assert np.all(v[:,2]>0)
    return v[:,:2]/v[:,2,None]
for k,r in enumerate(result['survey']):
    if min(A(r['A'])[:,2])>S[2]:c.add_patch(Polygon(project(r['A']),fc=teal,alpha=.09))
c.add_patch(Polygon(project(A([[u,v,-1] for u,v in [(1,1.1),(5,1.1),(5,5.1),(1,5.1)]])),fc=gold,alpha=.35))
path(c,project(rail[2:]))
c.scatter(*project(tips[2:]).T,s=18,color=teal,zorder=4)
c.scatter(*project(tips[[5]]).T,s=54,facecolor='none',edgecolor=red,zorder=5)
c.set(xlim=(-1.25,2.15),ylim=(-.5,2.1))
c.text(-.86,1.43,'Working Wall',color=navy)
c.text(-.86,1.19,'+Z view from S',color=navy)
c.text(-.86,.96,'Cards 2–9',color=navy)
c.text(-.86,.72,'Facing doors',color=teal)
d.axhspan(2.98,3.02,color=gold)
d.axvspan(5+ti,5+tj,color=red,alpha=.13)
for Q in result['cards'][5]['corners']:d.plot([5,6],Q[:,1],lw=1,color=red,alpha=.7)
d.plot([5,6],rail[5:7,1],color=navy,lw=2)
d.plot(5+5/6,tips[5,1],'o',color=teal)
d.text(5.02,3.155,'First   5.36133',color=red)
d.text(5.02,3.115,'Last   5.68050',color=red)
d.text(5.73,2.84,'HALF tip',color=teal)
d.annotate('',xy=(5+5/6,3.095),xytext=(5+5/6,2.87),arrowprops=dict(arrowstyle='->',color=teal))
fig.text(.07,.047,'The prepared section crosses the annulus outside the bore. The red dashed sight line returns from the Card 5 tip to seated TWO.',color=navy)
fig.savefig(p.with_suffix('.svg'),metadata={'Date':None})
svg=p.with_suffix('.svg')
svg.write_text('\n'.join(s.rstrip() for s in svg.read_text().splitlines())+'\n')
