from pathlib import Path
import json, subprocess, math
import numpy as np

native='a84775c88b0f8630e149a62ee234061ad1bc8dc0'
bill='019659ccd1912ea094f9e559242fb29c23f97b79'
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
rows=source['assembly']['ribbon']+route['ribbon']
mix,rail,tail=[next(t for t in rows if t['id']==name) for name in
               ['Mixing · UPSTANDING','RAIL coupling approach','Tail at Table receiving address']]
pivot=read('priv/grounding/twentieth/continuing-relationings.json')['pivot']
def rot(key):
    axis=A(pivot[key]['axis'])
    a=math.radians(pivot[key]['step'])
    return np.eye(3)*math.cos(a)+np.cross(axis,np.eye(3))*math.sin(a)+np.outer(axis,axis)*(1-math.cos(a))
L,U=rot('lower'),rot('upper')
out=dict(native=native,atlas=bill,sections={},installedFold=None)
for section in [mix,rail,tail]:
    origin=A(section['point'])
    up=A(section['up'])
    corners=A(section['vertices'])-origin
    eq(corners@up,[-.01,-.01,.01,.01])
    offsets=A([[-.01],[.01]])*up
    hits=origin+offsets
    eq((b(hits)-b(origin))@B.T,offsets)
    eq(offsets@L@U@U.T@L.T,offsets)
    out['sections'][section['id']]=dict(B=b(hits),returnB=-offsets@B,
        OAG=[oag(v) for v in offsets],afterPivots=offsets@L@U@B)
a=A(mix['vertices'])-mix['point']
d=A(rail['vertices'])-rail['point']
eq(a@L@U@U.T@L.T,a)
out['cornerMiss']=norm(a@L@U-d,axis=1)
out['wrongOrder']=norm(a@L@U@L.T@U.T-a,axis=1)
print(out['cornerMiss'],out['wrongOrder'])
start=A(tail['point'])
end=A(route['cobAtTable'])
eq(end-start,Y)
eq(start[1]-.01,route['table']['top'])
half=A([start,(start+end)/2,end])
out['comparison']=dict(lineB=b(half),inverse=np.diff(b(half)[::-1],axis=0),rim=route['tableRim'])
print(out['comparison'])
# Lower FOUR, anchored on the Waistband. Compare oriented normal projections.
K=A([3,1.1,-1])
def pitch(k):
    t=math.radians(9*k)
    c,s=math.cos(t),math.sin(t)
    return A([[1,0,0],[0,c,s],[0,-s,c]])
folds={}
for k in [-3,-1,0,1,3]:
    def mark(i):
        p=K+2*np.sign(i)*X if i else K
        return p+.4*i*X-4*Y@pitch(i)
    delta=mark(k)-mark(-k)
    n=Z@pitch(-k)
    height=delta@n
    eq(height,-4*math.sin(math.radians(18*k)))
    eq((mark(k)-K-.4*k*X)@pitch(k).T,-4*Y+2*np.sign(k)*X)
    folds[k]=dict(signed=height,normalB=n@B,footVector=height*n,corner=mark(k))
out['folds']=folds
eq(folds[3]['signed']-folds[1]['signed'],-2)
for name in ['footVector','corner']:
    change=folds[3][name]-folds[1][name]
    out[name]=dict(deltaB=change@B,OAG=oag(change),length=norm(change))
    print(name,out[name])
# Pass a compiled, clean native worktree. All cards and File resolvers are synthetic.
import sys,tempfile,os
native_test=r'''
[definitions, _] = String.split(File.read!(hd(System.argv())), "\nalias PublicSituationMachineTurnZero.Architecture.{AtRestScene,", parts: 2)
Code.compile_string(definitions)
alias PublicSituationMachineTurnZero.Architecture.{AtRestInscriptioning, HelicalNext, NativeNeedleLoading, ZeroethIssuing, FurnishingSurface, SameMaterialSource, AtRestFitment, AtRestTableGauge, TraversalingPurchase}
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
  two = one |> LockXXVI.cmd("appoint_needle_from", %{"preceding"=>1}) |> LockXXVI.draft(name,"ONMO",1) |> open.()
  cards = LockXXVI.draft(two,name,"ONMO",2)
  issued = ZeroethIssuing.read(cards,"personal",name,fn ["garden"],^f,_ -> {:ok,f} end)
  %{turn: turn,binding: %{turn: 2,pocket: "rooming:pretend/01/pocketing/02"}} = SameMaterialSource.read(cards)
  appointment = get_in(turn, ~w(reciprocalSuccession needleFrom appointment))
  %{} = reservation = SameMaterialSource.reserve(FurnishingSurface.read(cards)["authoredMarks"])
  %{} = checked = issued["B"]
  true = checked.current_file.turn == 2
  %{} = cross = ZeroethIssuing.read(cards,"personal","other",fn _,_,_ -> :error end)
  0 = map_size(cross)
  binding = %{chart: "B",receiver: [name,"garden",7],standing: 2,issuing: issued["B"],path: ["garden"],file: f}
  read = NativeNeedleLoading.read(cards,"personal",binding,cages)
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
    Map.take(hit,[:mark,:cage_face,:cage_index,:shaft_comparison,:registered_extent,:refusal])
  end
  {name,%{source: read.source, reservation: reservation, appointment: Map.take(appointment,~w(reference reciprocal nativeShaft address aperture)), selected: selected, prepared: issued["B"].opening.receiver}}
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
out['reader']=data
eq(data['half']['extent'],-.5)
assert data['reserved']==dict(here=.01,over_across=.01)
shaft=A(data['shaft'])
cages={r['id']:r for r in data['cages']}
rooms=old('house-xxvi')['apertures']
for name,file in data['files'].items():
    src=file['source']
    assert src['receiver_revision']==[name,'garden',7] and src['file']['id']==name
    assert src['turn']==2 and src['preceding_turn']==1 and src['holding']=='personal'
    assert file['reservation']['extent']==4
    marks=file['selected']
    assert len(set(m['mark']['identity'] for m in marks))==4
    assert marks[0]['cage_face']==marks[3]['cage_face']
    ap=file['appointment']
    eq(ap['nativeShaft'],shaft)
    H=A(ap['reference'])
    S=A([3,1.63,-3])
    aim=A([-11,0,-9])/math.sqrt(202)
    eq(H+norm(S-H)*aim,S)
    eq(aim@B,A([-11,-9,0])/math.sqrt(202))
    file["six"]=dict(length=norm(S-H),remaining=6-norm(S-H),bearingB=aim@B,OAG=oag(S-H))
    eq(b(H),ap['reciprocal'])
    eq(b(H),file['prepared']['center'])
    # Independent placement controls, never substitute the old phase for this election.
    room=rooms[name]
    axes=B.T@room['basis']
    G=b(A([3,0,-3]))
    def place(p):
        return room['G']+room['scale']*(b(p)-G)@axes
    def back(loc):
        return ((loc-room['G'])@axes.T/room['scale']+G-chart['table'])@B.T+chart['native']
    support=np.vstack([shaft,H,half,route['tableRim'],mix['vertices'],rail['vertices']])
    eq(back(place(support)),support)
    file['towardCenterOAG']=oag(H-shaft[1])
    for m in marks:
        cage=cages[m['cage_face']]
        contact=m['shaft_comparison']
        eq(contact['shaft'],b(shaft))
        crossing=contact['crossing']
        t=crossing['shaft_parameter']
        assert t<0 and not crossing['inside_filed_segment'] and m['registered_extent'] is None
        pt=shaft[0]+t*(shaft[1]-shaft[0])
        eq(b(pt),crossing['point'])
        normal=A(cage['native']['basis'][2])
        eq((pt-cage['native']['anchor'])@normal,0)
        edges=A(cage['native']['edges']).reshape(-1,3)
        eq(back(place(edges)),edges)
        m["sixGapY"]=S[1]-edges[:,1].max()
        assert m["sixGapY"]>1.8924
        gap=edges[:,0].min()-shaft[:,0].max()
        assert gap>1.416
        eq(((place(edges)-place(shaft[0]))@(X@B@axes)).min(),gap*room['scale'])
        m['separationX']=gap
        m['backToPlaneOAG']=oag(pt-shaft[0])
        print(name,m['mark']['address'],t,gap)
assert data['files']['alpha']['source']['pointer']!=data['files']['beta']['source']['pointer']
stem='crossing-xxv.'
Path(stem+'json').write_text(json.dumps(out,sort_keys=True,indent=2,default=lambda x:x.tolist())+'\n')
# Orthographic view in B, with one common scale.
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="940" height="520" viewBox="0 0 940 520">',
     '<rect width="940" height="520" fill="#faf7ee"/><g fill="#193449" font-family="DejaVu Sans">']
def label(x,y,t,size=16):
    svg.append(f'<text x="{x}" y="{y}" font-size="{size}">{t}</text>')
def view(p):
    x,y,z=b(p)
    return 110+135*(x-5),112+135*(4.2-y)
def line(seq,color,width=2):
    q=' '.join('%.3f,%.3f'%view(p) for p in seq)
    svg.append(f'<polyline points="{q}" stroke="{color}" stroke-width="{width}" fill="none"/>')
label(42,45,'XXV    /    Seated B     •     Where can the filed shaft reach?',26)
label(42,79,'Projection on B X and Y    /    +X right, +Y up    /    shaft runs into depth at one projected point')
for key,cage in cages.items():
    edges=A(cage['native']['edges'])
    color={'O':'#a34127','N':'#137273','M':'#5b5190'}[cage['letter']]
    for e in edges:
        line(e,color)
    for j in (0,1):
        line(edges[:,j],color)
    x,y=view(edges[-1,0])
    label(x+6,y,cage['letter'],18)
x,y=view(shaft[0])
line([shaft[0],shaft[0]+1.416544116*X],'#456578')
svg.append(f'<circle cx="{x}" cy="{y}" r="6"/>')
label(x-52,y-19,'Needle')
label(x+60,y-12,'X gap ≥ 1.416544')
label(686,150,'Plane parameters',19)
for i,m in enumerate(marks):
    label(687,194+33*i,'%d    %s      %.6f'%(i+1,m['mark']['mark'],m['shaft_comparison']['crossing']['shaft_parameter']))
label(686,356,'Filed interval   [0, 1]')
label(686,390,'All four fall behind it.')
label(42,495,'CR-129    /    ONMO    •    both O selections address face 17    •    distinct authored identities')
Path(stem+'svg').write_text('\n'.join(svg+['</g></svg>'])+'\n')
