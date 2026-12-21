"""Run with Python, NumPy, SciPy and an ee09d447 Mix test build. See through-xxv.md."""
from pathlib import Path
import json, subprocess, math
import numpy as np

native='ee09d44728ff0ecbb6ffca6828bade6e0b5a2f90'
bill='51ef5d50f0b30f036a17e55f22f6a4c9af5942e1'
folder='docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/'
ins='docs/architecture/inspectioning/one-working-machine/'
def raw(path,rev=native):
    return subprocess.check_output(['git','show',rev+':'+path],cwd=Path(__file__).resolve().parent)
def read(path):
    return json.loads(raw(path))
def old(name):
    return json.loads(raw(folder+name+'.json',bill))
def eq(a,b):
    np.testing.assert_allclose(a,b,atol=1e-9,rtol=0)
A=np.array
norm=np.linalg.norm
X,Y,Z=np.eye(3)
chart=read('priv/grounding/twentieth/lawful-relationings.json')['chart']
B=A(chart['basis'])
def b(p):
    return (p-chart['native'])@B+chart['table']
def oag(v):
    x,y,z=v
    q=A([x,y-z,math.sqrt(2)*z])
    eq(q@A([X,Y,(Y+Z)/math.sqrt(2)]),v)
    return q
source=read(ins+'operating-witness.json')
route=source['route']
from scipy.spatial import ConvexHull
from scipy.optimize import linprog
from itertools import chain
config=read('priv/grounding/eighteenth/configurationings.json')['configuration']
law=read('priv/grounding/twentieth/lawful-relationings.json')
world=read('docs/architecture/geometry/diagrams/co-building-v7-witness.json')
rooms=old('house-xxvi')['apertures']
rounds=old('roundabout-xxv')
out=dict(native=native,atlas=bill,rail=[],coil=[],bearings=rounds['bearings'],facetBinding=rounds['facetBinding'])
def recover(q):
    return (q-chart['table'])@B.T+chart['native']
def interval(p,q):
    pair=A([p,q])
    delta=q-p
    result=dict(A=pair,B=b(pair),offsetB=delta@B,inverseB=-delta@B,oag=oag(delta),extent=norm(delta))
    for name,r in rooms.items():
        axes=B.T@r['basis']
        loc=r['G']+r['scale']*(b(pair)-b(A([3,0,-3])))@axes
        eq(recover((loc-r['G'])@axes.T/r['scale']+b(A([3,0,-3]))),pair)
        result[name]=dict(points=loc,offset=loc[1]-loc[0])
    return result
cells=[]
for part in world['parts']:
    mesh=part['source_mesh']
    v=A(mesh['vertices'])
    if len(v)<4:continue
    for j,faces in enumerate(mesh['convex_cells'] or [mesh['faces']]):
        pts=v[sorted(set(chain.from_iterable(faces)))]
        if np.linalg.matrix_rank(pts-pts[0])<3:continue
        h=ConvexHull(pts).equations
        cells.append((part['id'],j,pts.min(0),pts.max(0),h))
def contacts(paths):
    # Coordinates are card fraction, signed half-width fraction and half-thickness fraction.
    p=paths[0,0]
    step=paths[0,-1]-p
    u=(paths[2,0]-paths[1,0])/2
    v=(paths[4,0]-paths[1,0])/2
    eq([norm(u),norm(v),norm(step)],[.06,.01,.6])
    eq(paths[:,0],p+A([0*X,-u-v,u-v,u+v,-u+v]))
    eq(paths,paths[:,:1]+np.linspace(0,1,9)[None,:,None]*step)
    frame=A([step,u,v])
    result=[]
    for key,j,lo,hi,h in cells:
        if (hi<paths.min((0,1))-1e-10).any() or (lo>paths.max((0,1))+1e-10).any():continue
        M=h[:,:3]@frame.T
        rhs=-h[:,3]-h[:,:3]@p
        def limits(w):
            solutions=[]
            for sign in (1,-1):
                t=linprog(sign*X,A_ub=M,b_ub=rhs,bounds=[(0,1),(-w,w),(-w,w)],method='highs')
                if t.status==2:return None
                assert t.success
                solutions.append(t.x)
            return A(solutions)
        hit=limits(1)
        if hit is None:continue
        center=limits(0)
        points=p+hit@frame
        result.append(dict(stock=key,cell=j,profile=hit,points=points,returnB=b(points[::-1]),
                     center=None if center is None else center[:,0]))
    return result
for i in range(10):
    a,c=config[i],config[i+10]
    assert a['returnTo']==c['id'] and c['returnTo']==a['id']
    for path,back in zip(a['paths'],c['across']):eq(b(A(path)),back)
    paths=A(a['paths'][:5])
    if i:eq(prev,paths[:,0])
    prev=paths[:,-1]
    hits=contacts(paths)
    print(i,[(q['stock'],q['cell'],q['profile'][:,0].round(6)) for q in hits][:6])
    row=interval(paths[0,0],paths[0,-1])
    row.update(bounds=a['boundary'],probe=a['probeInterval'],contacts=hits,faces=[],facet=None,winding=None,receipt=a['anchoredTurnIndex'])
    for face in [a,c]:
        ref=next(r for r in law['cards'] if r['id']==face['id'])
        row['faces'].append(dict(id=face['id'],title=face['title'],source=face['source'],standing=face['standing'],
            **{k:ref[k] for k in ('bearing','thing','office','poses','previous','reciprocal')}))
    out['rail'].append(row)
# Independently solve skin crossings from the high end, using all four filed corners.
for i,heights in [(0,[1.1]),(5,[2.98,3.02])]:
    paths=A(config[i]['paths'][:5])
    dy=paths[0,-1,1]-paths[0,0,1]
    q=out['rail'][i]['contacts'][0]
    times=[]
    for height in heights:
        reverse=(paths[:,-1,1]-height)/dy
        forward=1-reverse
        times.append(forward)
        for j,t in enumerate(forward):
            eq((b(paths[j,-1])-reverse[j]*((paths[j,-1]-paths[j,0])@B))[2],.4-height)
    eq(q['profile'][:,0],[0 if i==0 else min(times[0]),max(times[-1])])
    q.update(card=i+q['profile'][:,0],probe=.6*(i+q['profile'][:,0]),reverseLocal=1-q['profile'][::-1,0],
        skinTimes=times,fullSectionFitsBetweenSkins=False)
assert [h['stock'] for row in out['rail'] for h in row['contacts']]==['cb:seat','cb:table']
coil=A(source['assembly']['coil'])
pitch=coil[0]-coil[96]
p=lambda i:coil[96-12*(i%8)]+(i//8)*pitch
for i in range(16):
    q=interval(p(i),p(i+1))
    eq(p(i+1)[1]-p(i)[1],.125)
    eq(norm((p(i)-[3,0,-3])[[0,2]]),1.5)
    q.update(bounds=[i,i+1],degrees=[45*i,45*(i+1)],windings=[i/8,(i+1)/8],
             sourceIndex=[96-12*(i%8),96-12*(i%8+1)],lift=i//8,facet=None,materialTurn=None)
    out['coil'].append(q)
eq(p(16)-p(0),2*Y)
pairs=old('twelve-xxv')['pairs']
out['paired']=[[r['index'],s['index'],bool(r['out']),bool(s['out'])] for r,s in pairs]
print('paired',np.sum(A(out['paired'])[:,2:],axis=0))
out['orbit']=[dict(id=r['id'],angle=r['angle_about_plus_Y'],eye=r['eye'],facet=None) for r in rounds['rotation']]
import sys,tempfile,os
native_test=r'''
[definitions, _] = String.split(File.read!(hd(System.argv())), "\nalias PublicSituationMachineTurnZero.Architecture.{AtRestScene,", parts: 2)
Code.compile_string(definitions)
alias PublicSituationMachineTurnZero.Architecture.{AtRestOnOn, Computatorium, AtRestSuccessor, AtRestRestep, SeatedWedging, AtRestInscriptioning, HelicalNext, NativeNeedleLoading, ZeroethIssuing, FurnishingSurface, SameMaterialSource, AtRestFitment, AtRestTableGauge, TraversalingPurchase}
alias PublicSituationMachineTurnZero.Grounding.AuthoredOrigin
course = HelicalNext.reference().roundabout
cages = AtRestInscriptioning.cages(course,"B")
result = for name <- ~w(alpha beta), into: %{} do
  f = %{"id"=>name,"revision"=>name<>"-rev"}
  open = fn cards ->
    {:ok, origin} = AuthoredOrigin.prepare(cards,name,"synthetic","personal",nil,fn ["garden"],^f -> {:ok,f} end)
    {:ok,bound} = AuthoredOrigin.bind(LockXXVI.open(cards),origin,name<>Integer.to_string(cards["sequence"]))
    bound
  end
  one = open.(LockXXVI.ready(name))
  stage = one |> LockXXVI.cmd("appoint_needle_from", %{"preceding"=>1}) |> LockXXVI.draft(name,"ONMO",1)
  two = open.(stage)
  frame = fn c -> Map.take(AtRestSuccessor.read(c,"personal"),[:recorded_landing,:opening,:prior_turn,:ceiling,:prior_boundary_b]) end
  frames = Enum.map([one,stage,two],frame)
  true = frame.(one).recorded_landing == frame.(stage).recorded_landing
  cards = LockXXVI.draft(two,name,"ONMO",2)
  issued = ZeroethIssuing.read(cards,"personal",name,fn ["garden"],^f,_ -> {:ok,f} end)
  %{turn: turn,binding: %{turn: 2,pocket: "rooming:pretend/01/pocketing/02"}} = SameMaterialSource.read(cards)
  appointment = get_in(turn, ~w(reciprocalSuccession needleFrom appointment))
  %{} = reservation = SameMaterialSource.reserve(FurnishingSurface.read(cards)["authoredMarks"])
  %{} = checked = issued["B"]
  true = checked.current_file.turn == 2
  %{} = cross = ZeroethIssuing.read(cards,"personal","other",fn _,_,_ -> :error end)
  0 = map_size(cross)
  ticks = for {d,s} <- [{"forward",1},{"reverse",-1}], into: %{} do
    scope = AtRestTableGauge.treadmill_course(cards,"personal",d)
    dt = scope.tick_seconds
    acc = s * scope.settings.working
    args = %{"distance" => scope.drive.distance+acc*dt*dt/2, "velocity"=>acc*dt, "reverse"=>scope.drive.reverse}
    tick = AtRestTableGauge.treadmill_tick(scope,args)
    nil = AtRestTableGauge.treadmill_tick(scope,Map.put(args,"distance",args["distance"]+0.01))
    nil = tick.station_arrival
    {d,%{source: scope.source, origin: scope.road_pose.origin, tangent: scope.road_pose.tangent, displacement: tick.displacement_components, point: tick.road_point, arrival: tick.station_arrival}}
  end
  sides = for side <- ~w(A B), into: %{} do
  cages = AtRestInscriptioning.cages(course,side)
  binding = %{chart: side,receiver: [name,"garden",7],standing: 2,issuing: issued[side],path: ["garden"],file: f}
  read = NativeNeedleLoading.read(cards,"personal",binding,cages)
  w = AtRestRestep.read(cards,"personal",nil,binding.receiver).wedging
  %{binding: %{phase: "filed"}} = w
  selected = for mark <- read.marks do
    cage = Enum.find(cages,&(&1["letter"] == mark["mark"]))
    election = %{"identity"=>mark["identity"],"ordinal"=>mark["address"],"cage_face"=>cage["id"],"cage_index"=>cage["index"],"source"=>Jason.decode!(Jason.encode!(read.source))}
    on = Map.put(binding,:occurrence,election)
    hit = NativeNeedleLoading.read(cards,"personal",on,cages)
    "prospective-authenticated-Needle-Loading" = hit.standing
    nil = hit.registered_extent
    nil = hit.material_transfer
    nil = hit.issuing
    for {holding,test} <- [{"foreign",on},{"personal",%{on | receiver: [name,"garden",8]}},{"personal",%{on | file: Map.put(f,"revision","stale")}},{"personal",%{on | occurrence: Map.put(election,"ordinal",if(mark["address"]==1,do: 4,else: 1))}},{"personal",%{on | occurrence: Map.put(election,"cage_index",-1)}}] do
      %{standing: "refused"} = NativeNeedleLoading.read(cards,holding,test,cages)
    end
    ^hit = NativeNeedleLoading.read(cards,"personal",on,cages)
    %{load: nil,support: nil,consequential_turn: nil} = p = SeatedWedging.pointing(hit,w)
    nil = SeatedWedging.pointing(put_in(hit.source.receiver_revision,[name,"garden",8]),w)
    ^p = SeatedWedging.pointing(hit,w)
    Map.merge(p,%{face: hit.cage_face,ordinal: mark["address"]})
  end
  {side,%{wedging: Map.take(w,[:binding,:charts,:support,:reference,:pointingable,:comparison]),source: read.source, reservation: reservation, appointment: Map.take(appointment,~w(reference reciprocal nativeShaft address aperture)), selected: selected, prepared: issued[side].opening.receiver}}
  end
  poses = for i <- -5..5, j <- -5..5 do
    q = AtRestOnOn.wall_registration(Computatorium.reference(),i,j,sides["A"].wedging.charts["A"].corners,[3,1.63,-3])
    nil = q.registration.width
    nil = q.registration.station_arrival
    %{l: i,r: j,corners: q.corners,inverse: q.inverse,margins: q.registration.margins}
  end
  {name,Map.merge(sides,%{frames: frames,ticks: ticks,poses: poses})}
end
data = %{files: result,half: AtRestTableGauge.signed_half(),shaft: TraversalingPurchase.medium()["needle"],cages: cages,reserved: AtRestFitment.reservations()}
File.write!(List.last(System.argv()), Jason.encode!(data))
'''
root=Path(sys.argv[1]).resolve()
assert subprocess.check_output(['git','rev-parse','HEAD'],cwd=root,text=True).strip()==native
subprocess.run(['git','diff','--exit-code','HEAD','--','lib','priv'],cwd=root,check=True)
with tempfile.TemporaryDirectory() as tmp:
    path=Path(tmp)
    (path/'read.exs').write_text(native_test)
    (path/'fixture.exs').write_bytes(raw(folder+'lock-xxvi.exs',bill))
    subprocess.run(['mix','run','--no-start','--no-compile',path/'read.exs',path/'fixture.exs',path/'data'],
                   cwd=root,check=True,env=dict(os.environ,MIX_ENV='test'))
    data=json.loads((path/'data').read_text())
out['readings']=data
for name,d in data['files'].items():
    a,c=d['A'],d['B']
    w=a['wedging']
    assert w==c['wedging'] and a['source']==c['source']
    binding=w['binding']
    frames=d['frames']
    assert [f['prior_turn'] for f in frames]==[1,1,2]
    assert [f['opening']['eligible_native'] for f in frames]==[False,False,True]
    for f in frames:
        assert f['recorded_landing'] is None and f['opening']['mounted_entry'] is None
        eq(b(A(f['opening']['a'])),f['opening']['b'])
    for k,v in w['charts']['A'].items():eq(b(A(v)),w['charts']['B'][k])
    H=A(w['pointingable']['point'])
    eq(H,w['charts']['A']['center'])
    S=A([3,1.63,-3])
    for aa,bb in zip(a['selected'],c['selected']):
        for key in ['turn','reference','occasion','mark','face','ordinal']:assert aa[key]==bb[key]
        eq(b(A(aa['nearest'])),bb['nearest'])
        eq(A(aa['delta'])@B,bb['delta'])
        eq(b(A(aa['second_xt'])),bb['second_xt'])
        eq(aa['gap'],bb['gap'])
        eq(aa['parameter'],0)
        assert aa['crossing']['shaft_parameter']<0
        if aa['ordinal']==2:eq(aa['gap'],3.563220679768083)
    assert a['selected'][0]['mark']!=a['selected'][3]['mark']
    assert not any(w['support'].values())
    for pose in d['poses']:
        eq(pose['inverse'],w['charts']['A']['corners'])
        v=A(pose['corners'])
        pose['spans']=[norm(v[1]-v[0]),norm(v[2]-v[3])]
        pose['onBar']=bool(min(pose['margins'])>=-1e-9)
        pose['B']=b(v)
        assert bool(np.allclose(pose['spans'],4,atol=1e-9,rtol=0))==(pose['l']==pose['r'])
    assert sum(q['onBar'] for q in d['poses'])==49
    for mode,tick in d['ticks'].items():
        for key in ['turn','holding','file','authored_revision']:assert tick['source'][key]==a['source'][key]
        m=A(tick['displacement']['world'])
        eq(norm(m),1/32000)
        eq(oag(m),[tick['displacement']['ordered'][k] for k in ['across','up_by','out_by']])
        eq(A(tick['origin'])+m,tick['point']['a'])
        eq(b(A(tick['origin'])),A(tick['point']['b'])-m@B)
        assert tick['arrival'] is None
    prior=old('load-xxvi')['owners'][name]
    eq(H+320*A(d['ticks']['reverse']['displacement']['world']),prior['here'][0])
    d['comparisons']={k:interval(*A(prior[k])) for k in ['here','there','through']}
    cob,C,s=A(prior['loadCourse'])
    eq(S,s)
    W=A(w['charts']['A']['first'][1])
    d['aims']={}
    for label,origin in [('H',H),('W',W),('C',C),('FIVE',A(w['charts']['A']['fifth'])),('COB',cob)]:
        d['aims'][label]=dict(**interval(origin,S),budget=6-norm(S-origin))
    print(name,[(k,round(v['budget'],6)) for k,v in d['aims'].items()])
    print([q['spans'] for q in d['poses'] if q['l']==-3 and q['r']==3])
    sections=old('load-xxvi-sources')[name]['charts']
    centers=A([q['center'] for q in sections['A']['halves']])
    eq(C,centers[1])
    d['halves']=[interval(u,v) for u,v in zip(centers,centers[1:])]
    for u,v in zip(sections['A']['halves'],sections['B']['halves']):
        eq(b(A(u['vertices'])),v['vertices'])
    eq([q['extent'] for q in d['halves']],[.5,.5])
    eq(d['comparisons']['through']['extent'],.02*math.sqrt(2))
    for side in ['here','there']:eq(d['comparisons'][side]['extent'],.01)
    # Continuous finite ray clips, bounded by the nearer of S and SIX.
    for aim in d['aims'].values():
        p,s=aim['A']
        ray=(s-p)/norm(s-p)
        cuts=[]
        for key,j,lo,hi,h in cells:
            left,right=0,min(6,aim['extent'])
            if (hi<np.minimum(p,s)).any() or (lo>np.maximum(p,s)).any():continue
            for n in h:
                rate=n[:3]@ray
                gap=-n[3]-n[:3]@p
                if rate>1e-10:right=min(right,gap/rate)
                elif rate< -1e-10:left=max(left,gap/rate)
                elif gap< -1e-10:left=right+1;break
            if left<=right+1e-10:
                cuts.append(dict(stock=key,cell=j,distance=[left,right],returnB=b(p+A([[right],[left]])*ray)))
        aim['cuts']=cuts
        if name=='beta':print(aim['budget'],[(w['stock'],np.round(w['distance'],5)) for w in cuts][:5])
    cuts=sorted(d['aims']['H']['cuts'],key=lambda q:q['distance'][0])
    assert [q['stock'] for q in cuts]==['cb:xt-pipe','cb:road','cb:xt-pipe']
    assert cuts[0]['distance'][1]<cuts[1]['distance'][0]<cuts[1]['distance'][1]<cuts[2]['distance'][0]
    direction=(S-H)/norm(S-H)
    center=H+np.mean(cuts[1]['distance'])*direction
    eq(center,[4.63,1.63,-3+1.63*9/11])
    road,pipe=[next(t for t in world['parts'] if t['id']==k) for k in ('cb:road','cb:xt-pipe')]
    eq(road['width'],.24)
    eq(pipe['inner_radius'],.035)
    shift=center-A([4.63,1.63,-1.65])
    # Coplanar axial stations. The ribbon extends beyond both sides of the octagonal bore.
    eq(shift[:2],[0,0])
    assert norm(shift)<pipe['inner_radius']*math.cos(math.pi/8)
    assert road['width']/2>pipe['outer_radius']
    eq(cuts[1]['distance'][1]-cuts[1]['distance'][0],.02*math.sqrt(2)/abs(direction[0]))
    for hit in cuts:
        dist=A(hit['distance'])
        hit['fromS']=norm(S-H)-dist[::-1]
        eq(b(S-hit['fromS'][:,None]*direction),hit['returnB'])
    d['gallery']=dict(crossing=interval(center,S),offset=shift,
        overhangEachSide=road['width']/2-pipe['inner_radius'],roadMount=None)
assert sum(i[2] for i in out['paired'])==12
out['cells']=len(cells)
out['sourcePaths']=dict(rail='priv/grounding/eighteenth/configurationings.json',
    faces='priv/grounding/twentieth/lawful-relationings.json',coil=ins+'operating-witness.json',
    meshes='docs/architecture/geometry/diagrams/co-building-v7-witness.json',
    bearings=folder+'roundabout-xxv.json',paired=folder+'twelve-xxv.json')
for row in out['rail']:
    i=row['bounds'][0]
    row.update(profile=[.12,.02],prepared=True,footing=None,materialOccurrence=None,
        nextOrdinal=i+1 if i<9 else None,returnOrdinal=i,
        bearingOptions=[r['id'] for r in rounds['bearings'] if r['card']==i],
        passage='stock intersection' if row['contacts'] else 'no tested stock intersection',
        registeredContact=None,remainingProbe=6-row['probe'][1])
for r in out['coil']:
    r.update(office='prepared axle recurrence',profile='12 source segments per station',receipt=None)
for file in data['files'].values():
    for pose in file['poses']:
        del pose['inverse']
        pose['widthElection']=None
    for key in ['A','B']:
        assert file[key]['source']['receiver_revision']==file[key]['wedging']['binding']['receiver_revision']
        assert file[key]['source']['authored_revision']==file[key]['wedging']['binding']['term']
stem='through-xxv.'
Path(stem+'json').write_text(json.dumps(out,sort_keys=True,indent=2,default=lambda x:x.tolist())+'\n')
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="960" height="665" viewBox="0 0 960 665">',
     '<rect width="960" height="665" fill="#faf8ef"/><g font-family="DejaVu Sans" fill="#183447">']
def label(x,y,t,size=16):
    svg.append(f'<text x="{x}" y="{y}" font-size="{size}">{t}</text>')
label(44,48,'XXV    /    What stands through the returning profile?',28)
label(44,82,'Card fraction increases to the right. Read from right to left for the return from B.')
for i,y in [(0,140),(5,308)]:
    row=out['rail'][i]
    hit=row['contacts'][0]
    label(44,y,f"{i} → {i+1}    /    "+hit['stock']+'    ·    '+row['faces'][1]['title'],20)
    for j,(title,values,color) in enumerate([('Full profile',hit['profile'][:,0],'#b4492a'),('Centerline',hit['center'],'#0e736e')]):
        yy=y+36+40*j
        label(44,yy+6,title)
        x1,x2=190+490*values
        svg.append(f'<path d="M190 {yy}H680" stroke="#d3d8d4" stroke-width="12"/><path d="M{x1} {yy}H{x2}" stroke="{color}" stroke-width="14" stroke-linecap="round"/>')
        label(708,yy+6,f'{i+values[0]:.6f} – {max(0,i+values[1]):.6f}')
    for j in range(5):label(185+122.5*j,y+111,f'{i+j/4:g}',13)
label(44,474,'H → S    /    signed aim through the November workshop stock',20)
for i,(hit,title) in enumerate(zip(cuts,['XT pipe','Gallery ribbon','XT pipe'])):
    left,right=hit['distance']
    x=80+(left-1.04)*6000
    x2=80+(right-1.04)*6000
    label(x,522,title)
    svg.append(f'<path d="M{x} 544H{x2}" stroke="{["#0e736e","#b4492a","#0e736e"][i]}" stroke-width="14"/>')
    label(x-2,579,f'{left:.5f} – {right:.5f}',14)
label(44,633,'CR-130    •    Filed .12 × .02 profile    /    intersection bounds only    /    permission to bear remains open',15)
Path(stem+'svg').write_text('\n'.join(svg+['</g></svg>'])+'\n')
