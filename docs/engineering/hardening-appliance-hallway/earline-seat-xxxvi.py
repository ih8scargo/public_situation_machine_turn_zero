"""CR-126. Run from repo root. CSV on stdout, summary on stderr."""
import csv, json, subprocess, sys
from math import pi,sin,cos
import numpy as np
A=np.asarray
def report(*args): print(*args,file=sys.stderr)
def same(x,y): np.testing.assert_allclose(x,y,atol=1e-9,rtol=0)
def read(rev,path): return subprocess.check_output(['git','show',rev+':'+path+'.json'])
def input_at(path):
    raw=read('308797dcc710d8fc67f826a3ec72331436018f93',path)
    assert raw==read('0473c4b450f943c3791a15ba793ce7d572a9fd3c',path)
    assert raw==read('6ab8454d87e24908e6cf30dc1e35dfe83d16f112',path)
    return json.loads(raw)
base='docs/architecture/inspectioning/'
atlas='docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/'
assembly=input_at(base+'one-working-machine/operating-witness')['assembly']
points=A(assembly['coil'])
box=A(input_at(base+'machine-atlas/source-world')['stock']['cb:seat']['bounds'])
S=A(input_at('priv/grounding/twentieth/continuing-relationings')['wedging']['eye'])
owners=json.loads(read('654c215345a47517455e42f55a3b20eac0ae2c5f',atlas+'house-xxvi'))['apertures']
G=S*[1,0,1]
same(S,[3,1.63,-3])
same(box,[[2.65,1.04,-3.35],[3.35,1.10,-2.65]])
def coil(i):
    return G+[1.5*cos(pi*i/48),-i/96,1.5*sin(pi*i/48)]
same(points,[coil(i) for i in range(145)])
# Order corners by signed direction. Keep the limiting plane even for an empty cut.
def clip(a,b,bounds):
    lo,hi=[(0.,'start')],[(1.,'end')]
    for k,d in enumerate(b-a):
        if abs(d)<1e-12:
            assert bounds[0,k]<=a[k]<=bounds[1,k]
            continue
        pair=sorted(((bounds[j,k]-a[k])/d,'XYZ'[k]+'-+'[j]) for j in range(2))
        lo.append(pair[0]); hi.append(pair[1])
    def faces(values,t):
        return t,'&'.join(sorted(label for z,label in values if abs(z-t)<1e-12))
    return faces(lo,max(lo)[0]),faces(hi,min(hi)[0])
def margin(q):
    d=S[1]-q[1]
    return .35-.53*max(abs(q[0]-S[0]),abs(q[2]-S[2]))/d
def crossing(fn,i):
    l,r=float(i),float(i+1)
    assert fn(l)*fn(r)<0
    for _ in range(48):
        mid=(l+r)/2
        if fn(mid)*fn(l)>0:l=mid
        else:r=mid
    return (l+r)/2
rows=[]
for i in range(49):
    same(points[i]-points[i+96],[0,1,0])
    for idx in (i,i+96):
        q=points[idx]
        (l,start),(r,stop)=clip(S,q,box)
        (u,back),(v,finish)=clip(q,S,box)
        same([u,v],[1-r,1-l])
        assert (start,stop)==(finish,back)
        hit=l<=r
        assert hit==(margin(q)>=0)
        same(l,.53/(S[1]-q[1]))
        assert start=='Y+'
        for o in owners.values():
            B=A(o['basis'])
            def loc(p):return o['G']+o['scale']*(p-G)@B
            same(loc(S),o['eye'])
            bounds=np.sort(loc(box),axis=0)
            for a,b,z in ((S,q,[l,r]),(q,S,[u,v])):
                same([t for t,_ in clip(loc(a),loc(b),bounds)],z)
                for t in z:
                    same(loc(a+t*(b-a)),loc(a)+t*(loc(b)-loc(a)))
                    same(G+(loc(a+t*(b-a))-o['G'])@B.T/o['scale'],a+t*(b-a))
        rows.append([i,idx,3.75*i,*q,margin(q),'HIT' if hit else 'MISS',l,r,start,stop,u,v,back,finish,
                     np.linalg.norm(q-S)*max(0,r-l)])
# Fixed endpoints bound every line segment along Z, including the reciprocal direction.
front=max(max(q[5] for q in rows),S[2])
gaps=[min(A(pad['platform'])[:,2])-front for pad in assembly['footings']]
same(gaps,[.16,.285,.06533008588991,.285])
report('platform gaps',gaps)
for row in rows:
    t=row[8]
    x,y,z=S+t*(A(row[3:6])-S)
    assert 0<t<1 and 1<x<5 and -5<z<-1
    same(y,1.10)
# Read the prior witness only after independent classification.
prior=json.loads(read('f8b37e6742d70684e1fa01ad50d442b0f526cd8f',atlas+'closure-xxv'))['pairs']
for n,row in enumerate(rows):
    old=prior[n//2][n%2]
    assert old['index']==row[1]
    same(row[3:6],old['Q'])
    if row[7]=='HIT':same(row[8:10],old['seat'])
    else:assert old['seat'] is None
for level in [0,1]:
    layer=rows[level::2]
    hits=[q[0] for q in layer if q[7]=='HIT']
    report('hits',level,hits)
    for face in ['X+','X+&Z+','X-','Y-','Z+']:
        report('exit',face,[q[0] for q in layer if q[7]=='HIT' and q[11]==face])
    report('smallest absolute top margin',min((abs(q[6]),q[1]) for q in layer))
    report('sum of separate lengths',sum(q[-1] for q in layer))
    for i in range(48):
        if layer[i][7]==layer[i+1][7]:continue
        j=i+level*96
        ideal=crossing(lambda x:margin(coil(x)),j)
        chord=crossing(lambda x:margin(points[j]+(x-j)*(points[j+1]-points[j])),j)
        report('edge',i,'endpoint margins',layer[i][6],layer[i+1][6],'helix',ideal,ideal*3.75,'chord index',chord)
assert rows[24][11]=='X+&Z+'
assert all(q[11]=='Y-' and q[7]=='HIT' for q in rows[1::2])
assert [q[1] for q in rows[::2] if q[7]=='HIT']==[11,12,13,*range(33,42)]
if sys.argv[1:]==['--native']:
    # Run only under actual Rod custody, in the compiled candidate root.
    head=subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()
    assert head in ('0473c4b450f943c3791a15ba793ce7d572a9fd3c','6ab8454d87e24908e6cf30dc1e35dfe83d16f112')
    expr="""
    alias PublicSituationMachineTurnZero.Architecture.{HelicalNext,AtRestRecursive,AtRestScene,SeatEqualization}
    h=HelicalNext.reference()
    a=AtRestRecursive.atlas(Map.new(AtRestScene.read().things, &{&1.id, &1}))
    air=SeatEqualization.read(%{})["airCourse"]
    nil=air["occupiedDisplacement"]
    IO.puts(Jason.encode!(%{points: Enum.map(h.roundabout.spatial, & &1.a), eye: h.eye,
      circles: Enum.map(a.circles, &[&1.label, &1.radius]),
      first: hd(h.stations).point, pairs: Map.get(a,:pairs), pan: air["seatPan"], cushion: air["cushionTrial"]}))
    """
    export=json.loads(subprocess.check_output(['mix','run','--no-start','--no-compile','-e',expr]))
    if head.startswith("6ab8454d"):
        pairs=export['pairs']
        same(pairs['bounds'],box)
        assert pairs['prepared_zero']==pairs['stride']==96 and len(pairs['rows'])==49
        chart=input_at("priv/grounding/twentieth/lawful-relationings")['chart']
        def check(obj,x):
            same(obj['a'],x)
            same(obj['b'],chart['table']+(x-chart['native'])@A(chart['basis']))
        check(pairs['eye'],S)
        for k,c in enumerate(rows):
            item=pairs['rows'][k//2][('upper','lower')[k%2]]
            q=points[c[1]]
            check(item,q)
            assert item['index']==c[1] and item['hit']==(c[7]=='HIT')
            for name,x,y,start,plane in [('forward',S,q,8,10),('reverse',q,S,12,14)]:
                cuts=item[name]
                if not item['hit']:
                    assert cuts is None
                    continue
                assert len(cuts)==2
                for i,cut in enumerate(cuts):
                    same(cut['t'],c[start+i])
                    check(cut,x+c[start+i]*(y-x))
                    assert '&'.join(f[1]+f[0].replace('−','-') for f in cut['faces'])==c[plane+i]
        report('98 signed native rows and chart coordinates passed')
    same(export['pan'],box)
    report('native',export['circles'])
    shared=[]
    for i,q in enumerate(points[:49]):
        (l,_),(r,_)=clip(S,q,A(export['cushion']))
        assert l<r
        if abs(r-rows[2*i][8])<1e-10:shared.append(i)
    report('49 upper cuts on cushion trial, common interface',shared)
    for idx in [12,36]:
        report('same dot',idx,[(q[1],q[8],q[9],q[11]) for q in rows[2*idx:2*idx+2]])
    same(export['eye'],S)
    same(export['first'],points[96])
    same(export['points'],points)
    assert len(export['circles'])==5
assert rows[0][7]=='MISS' and rows[1][7]=='HIT'
writer=csv.writer(sys.stdout,lineterminator='\n')
writer.writerow('pair placed plan_deg x y z top_margin class forward_low forward_high low_plane high_plane reverse_low reverse_high reverse_low_plane reverse_high_plane chord_in_box'.split())
writer.writerows(rows)
