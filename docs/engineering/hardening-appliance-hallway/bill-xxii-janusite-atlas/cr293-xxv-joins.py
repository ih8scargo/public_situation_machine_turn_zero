"""MIX_ENV=test in compiled a010b4bb7. NumPy. Recorded coordinates below are synthetic and owner-free."""
import os,json,csv,subprocess,math
from pathlib import Path
import numpy as np
out=Path(__file__)
assert os.environ['MIX_ENV']=='test'
assert subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip()=='a010b4bb70c6eff0a57090b5d9be7e40f13acf9a'
probe="""
alias PublicSituationMachineTurnZero.Architecture.{CardMotor,Computatorium,InauguralComingAboard,ResponsiveApproach,OriginatingStanding,CardThreshold,AtRestRoomingSurvey}
faces=for i <- 0..9, s <- ~w(A B) do
 r=CardMotor.nav_regard(i,s)
 nil=r.cob_course
 Map.put(r,:chart,s)
end
rooms=for i <- 1..8 do
 g=CardThreshold.gallery_rotation("ROOMING/0"<>to_string(i))
 r=AtRestRoomingSurvey.read(g)
 true=(is_nil(r.opening)==(i != 1))
 %{id: r.door,centers: Enum.map(g.pockets,& &1.center),angle: g.degrees, forward: r.charts["B"].forward}
end
d=InauguralComingAboard.prepared()
[p1,p2]=InauguralComingAboard.pockets(d)
{:ok,p}=InauguralComingAboard.prospect(d,p1["key"],[0.125,-0.1],ResponsiveApproach.initial())
IO.puts(Jason.encode!([faces,rooms,p1,p2,p["reference"],Computatorium.registration().inscriptions,CardMotor.originating_bar(CardMotor.initial(),"A",nil).bar,OriginatingStanding.read()["pointing"]["outComparison"]]))
"""
faces,rooms,p1,p2,ref,ins,bar,outward=json.loads(subprocess.check_output(['mix','run','--no-start','--no-compile','-e',probe],text=True).splitlines()[-1])
v=np.asarray
norm=np.linalg.norm
def close(a,b):np.testing.assert_allclose(a,b,atol=1e-12,rtol=0)
def unit(a):return a/norm(a)
R=v([[1,0,0],[0,0,1],[0,-1,0]])
O=v([3,5.02,.4])
def B(q):return v(q)@R.T+O
def A(q):return (v(q)-O)@R
def read(p):return json.loads(Path(p+'.json').read_text())
root='docs/architecture/inspectioning/machine-atlas/'
world=read(root+'source-world')
archive=read(root+'third/human/body-witness')['landmarks']
from_csv=out.with_name('cr292-xxv-body.csv')
hips={r['id']:v(json.loads(r['current_A'])) for r in csv.DictReader(from_csv.open()) if r['id'] in ('Lhip','Rhip')}
squares=read('priv/grounding/twentieth/lawful-relationings')['squares']
rows=[]
def add(group,key,q,**kw):
    q=v(q)
    close(A(B(q)),q)
    rows.append(dict(group=group,id=key,A=q,B=B(q),inverse=A(B(q)),mount=None,**kw))
for r in faces:
    p=v(r['path']) if r['chart']=='A' else A(r['path'])
    close(norm(p[1]-p[0]),.6)
    assert r['cob_course'] is None
    add('N',r['card'],p,interval=r['interval'],back=v(r['path'])[::-1],receiver=None)
for i in range(10):
    close(B(faces[2*i]['path']),faces[2*i+1]['path'])
    if i:close(faces[2*i]['path'][0],faces[2*i-2]['path'][1])
rail=v([faces[0]['path'][0],faces[18]['path'][1]])
refs={r['id']:v(r['points']) for r in ins}
for key,q in refs.items():
    add('inscription',key,q,length=norm(q[1]-q[0]))
    if abs(norm(q[1]-q[0])-6)<1e-9:print(key,norm(rail-q,axis=1),norm(rail-q[::-1],axis=1))
print('rail',rail.tolist())
l,r=refs['half-here'],refs['half-across']
close(l[1],r[0]);close((l[1]-l[0])@(r[1]-r[0]),0)
close(norm(r[1]-l[0]),math.sqrt(.5))
H=v(archive['eye'])
P=v(p1['center'])
Q=v(ref['point'])
U,V,N=v(p1['basis'])
close(P,refs['yt-toward-yt'][0])
close(norm(H-P),1.5)
close(Q,P+.0375*U-.02*V)
close(B(Q),[7.137189531670334,2.9988800841060184,-1.21])
close(N,unit(H-P))
for key,p in [('center',P),('pick',Q)]:
    d=unit(p-H)
    human=H+d
    machine=p-.5*d
    gap=norm(machine-human)
    print(key,norm(p-H),gap,math.degrees(math.acos(np.clip(-N@d,-1,1))))
    add('F trial',key,[H,human,machine,p],gap=gap,back=B([p,machine,human,H]))
    for s in 'LR':
        shoulder,wrist,tip=[v(archive[s+k]) for k in ['shoulder','wrist','fingers']]
        k=np.clip((p-wrist)@(tip-wrist)/((tip-wrist)@(tip-wrist)),0,1)
        hand=wrist+k*(tip-wrist)
        print(key,s,.583-norm(p-shoulder),norm(p-hand)-.017)
        add('Hand',key+s,[shoulder,wrist,tip,hand,p],reach_margin=.583-norm(p-shoulder),gap=norm(p-hand)-.017)
line=v([P-.15*U+.08*V,P+.15*U-.08*V])
close(Q,line[0]+.625*(line[1]-line[0]))
print('line',norm(line[1]-line[0]),norm(P-Q))
add('F','pick diameter',line)
add('F','registered transverse',bar['endpoints'])
add('F','working transverse',bar['working']['endpoints'])
add('F','Pointing OUT',outward)
add('F','fixed Eye Bar',[H,H+[0,0,1.3]])
for i,p in enumerate([p1,p2],1):add('prospect',i,p['footprint'],normal=p['basis'][2])
for side in 'LR':
    a,h,k=[v(archive[side+t]) for t in ('ankle','hip','knee')]
    def bend(h):return math.degrees(math.acos((norm(h-a)**2-.52**2-.57**2)/(2*.52*.57)))
    print('bend',side,bend(h),bend(hips[side+'hip']))
    h=hips[side+'hip']
    d=norm(a-h);e=(a-h)/d
    t=(d*d+.52**2-.57**2)/(2*d)
    m=h+t*e
    u=unit(k-m-((k-m)@e)*e)
    for beta in [0,30,-30,180]:
        angle=math.radians(beta)
        knee=m+math.sqrt(.52**2-t*t)*(u*math.cos(angle)+np.cross(e,u)*math.sin(angle))
        close([norm(knee-h),norm(knee-a)],[.52,.57])
        toe=v(archive[side+'toe'])
        add('B knee',side+str(beta),[h,knee,a,toe],angle=beta,gap=min(a[1],toe[1])-.037)
eight,six=[v(world[k]) for k in ['eight','six']]
def rect(x,X,y,z,Z):return v([[x,y,Z],[X,y,Z],[X,y,z],[x,y,z]])
def face(x,X,y,z,Z):return rect(x,X,y,z,Z)[::1 if y==0 else -1]
def normal(q):return unit(np.cross(q[1]-q[0],q[3]-q[0]))
def overlap(q,b):
    return np.prod(np.maximum(0,np.minimum(q.max(0),b[1])-np.maximum(q.min(0),b[0]))[[0,2]])
for name,q in [('HERE',rect(1,5,0,-5,-1)),('NEXT',rect(1,5,0,1,5))]:
    print(name,overlap(q,six),overlap(q,eight))
    add('local FOUR',name,q,six=overlap(q,six),eight=overlap(q,eight))
for name,x,X in [('whole',.5,8.5),('half x-',.5,4.5),('half x+',4.5,8.5)]:
    for y in [0,8]:
        q=face(x,X,y,-6.5,1.5)
        close(normal(B(q)),R@normal(q))
        add('EIGHT comparison',name+str(y),q,normal=normal(q),back=B(q[::-1]))
for sq in squares:add('FOUR duty',sq['id'],sq['boundary'][:4])
# Registered coordinates only. No names, credentials or receipts in the recorded replay.
depth=[{"id":"ROOMING/05","mode":"eye","value":"1","points":[[0,0,0.9670215605502559],[0,0,0.984868815110543]]},{"id":"ROOMING/05","mode":"eye","value":"2","points":[[0,0,0.9670215605502559],[0,0,0.984868815110543]]},{"id":"ROOMING/05","mode":"eye","value":"1","points":[[0,0,0.9670215605502559],[0,0,0.984868815110543]]},{"id":"ROOMING/05","mode":"eye","value":"0","points":[[0,0,0.9670215605502558],[-6.810083137848976e-16,0,0.9848688151105428]]},{"id":"ROOMING/05","mode":"table","value":"1","points":[[-7.038518065734486e-16,-7.038518065734486e-16,0.9923550315176715],[0.2418628454280101,0.3691135719734298,0.9935744907733236]]},{"id":"ROOMING/05","mode":"table","value":"2","points":[[-0.2128658724915348,-0.3865625244923995,0.9922287767796744],[-8.810664786749965e-16,-4.4053323933749823e-16,0.9936798527414578]]},{"id":"ROOMING/05","mode":"table","value":"1","points":[[-7.038518065734486e-16,-7.038518065734486e-16,0.9923550315176715],[0.2418628454280101,0.3691135719734298,0.9935744907733236]]},{"id":"ROOMING/05","mode":"table","value":"0","points":[[-0.3171000415389563,-0.4769667674027239,0.9921434698223685],[-0.1142800867830102,-0.07922265173913168,0.9936693170671393]]},{"id":"ROOMING/01","mode":"eye","value":"1","points":[[0,-3.6638645501464024e-16,0.9670215605502557],[0,-1.702520784462244e-16,0.9848688151105428]]},{"id":"ROOMING/01","mode":"eye","value":"2","points":[[0,0,0.967021560550256],[0,0,0.9848688151105428]]},{"id":"ROOMING/01","mode":"eye","value":"1","points":[[0,-3.6638645501464024e-16,0.9670215605502557],[0,-1.702520784462244e-16,0.9848688151105428]]},{"id":"ROOMING/01","mode":"eye","value":"0","points":[[0,0,0.967021560550256],[0,0,0.9848688151105428]]},{"id":"ROOMING/01","mode":"table","value":"1","points":[[-4.636361947001556e-16,-1.1590904867503892e-15,0.989813761034213],[-0.6214806562530989,-0.7403671814819122,0.9884855455304279]]},{"id":"ROOMING/01","mode":"table","value":"2","points":[[0.9411373001402029,-0.22055011175934724,0.989037938459734],[0,-4.862547605649546e-16,0.9892992167332082]]},{"id":"ROOMING/01","mode":"table","value":"1","points":[[-4.636361947001556e-16,-1.1590904867503892e-15,0.989813761034213],[-0.6214806562530989,-0.7403671814819122,0.9884855455304279]]},{"id":"ROOMING/01","mode":"table","value":"0","points":[[1.126633593326656,-1.3833026071231074,0.9873594104579054],[0.4381934507654115,-0.4670935941537155,0.9889348809577051]]},{"id":"ROOMING/02","mode":"eye","value":"1","points":[[0,-3.6638645501464015e-16,0.9670215605502558],[-6.810083137848975e-16,-1.7025207844622438e-16,0.9848688151105429]]},{"id":"ROOMING/02","mode":"eye","value":"2","points":[[7.327729100292804e-16,0,0.9670215605502557],[0,0,0.9848688151105428]]},{"id":"ROOMING/02","mode":"eye","value":"1","points":[[0,-3.6638645501464015e-16,0.9670215605502558],[-6.810083137848975e-16,-1.7025207844622438e-16,0.9848688151105429]]},{"id":"ROOMING/02","mode":"eye","value":"0","points":[[7.327729100292804e-16,0,0.9670215605502557],[0,0,0.9848688151105428]]},{"id":"ROOMING/02","mode":"table","value":"1","points":[[1.0307894280316077e-15,6.510249019146996e-16,0.9904875700230472],[-0.8571340890260609,-0.11615749974559761,0.9902160375180199]]},{"id":"ROOMING/02","mode":"table","value":"2","points":[[0.7916643235184632,-0.34848100405293453,0.9899020208566582],[1.0524643205606213e-15,-4.209857282242485e-16,0.9907840062120706]]},{"id":"ROOMING/02","mode":"table","value":"1","points":[[1.0307894280316077e-15,6.510249019146996e-16,0.9904875700230472],[-0.8571340890260609,-0.11615749974559761,0.9902160375180199]]},{"id":"ROOMING/02","mode":"table","value":"0","points":[[1.2013050050181193,-0.8247957847373327,0.9889034897383558],[0.453424572365427,-0.21394992870537047,0.9905894984809308]]},{"id":"ROOMING/03","mode":"eye","value":"1","points":[[0,0,0.9670215605502557],[0,0,0.9848688151105428]]},{"id":"ROOMING/03","mode":"eye","value":"2","points":[[7.327729100292809e-16,0,0.9670215605502558],[1.0215124706773468e-15,0,0.9848688151105429]]},{"id":"ROOMING/03","mode":"eye","value":"1","points":[[0,0,0.9670215605502557],[0,0,0.9848688151105428]]},{"id":"ROOMING/03","mode":"eye","value":"0","points":[[7.327729100292809e-16,0,0.9670215605502558],[1.0215124706773468e-15,0,0.9848688151105429]]},{"id":"ROOMING/03","mode":"table","value":"1","points":[[9.553182368062407e-17,4.7765911840312036e-17,0.9916679873461453],[-0.5570394650712379,0.2835498264867063,0.9925206184013411]]},{"id":"ROOMING/03","mode":"table","value":"2","points":[[0.48465284182836915,-0.3947215381191905,0.9913950728228756],[1.4619330291178345e-15,4.3857990873535035e-16,0.9927592720115487]]},{"id":"ROOMING/03","mode":"table","value":"1","points":[[9.553182368062407e-17,4.7765911840312036e-17,0.9916679873461453],[-0.5570394650712379,0.2835498264867063,0.9925206184013411]]},{"id":"ROOMING/03","mode":"table","value":"0","points":[[0.7320464014967599,-0.5613646483083549,0.9910838122813533],[0.267256251886863,-0.10632672062121001,0.992708114775757]]},{"id":"ROOMING/04","mode":"eye","value":"1","points":[[0,-3.663864550146403e-16,0.9670215605502557],[-3.405041568924488e-16,-1.702520784462244e-16,0.9848688151105428]]},{"id":"ROOMING/04","mode":"eye","value":"2","points":[[1.4655458200585612e-15,-3.663864550146403e-16,0.9670215605502557],[3.405041568924488e-16,-1.702520784462244e-16,0.9848688151105428]]},{"id":"ROOMING/04","mode":"eye","value":"1","points":[[0,-3.663864550146403e-16,0.9670215605502557],[-3.405041568924488e-16,-1.702520784462244e-16,0.9848688151105428]]},{"id":"ROOMING/04","mode":"eye","value":"0","points":[[0,-3.663864550146402e-16,0.9670215605502557],[-3.405041568924488e-16,-1.702520784462244e-16,0.9848688151105428]]},{"id":"ROOMING/04","mode":"table","value":"1","points":[[6.98814707135296e-16,2.40217555577758e-16,0.9924123253979509],[-0.19879508064433576,0.37365161265311936,0.9936551865572992]]},{"id":"ROOMING/04","mode":"table","value":"2","points":[[0.17519467479980827,-0.38528150442040954,0.9922969485297175],[-7.263889571098816e-16,-1.452777914219763e-16,0.9937511301396366]]},{"id":"ROOMING/04","mode":"table","value":"1","points":[[6.98814707135296e-16,2.40217555577758e-16,0.9924123253979509],[-0.19879508064433576,0.37365161265311936,0.9936551865572992]]},{"id":"ROOMING/04","mode":"table","value":"0","points":[[0.26068412284265247,-0.470894298227181,0.9922265542833062],[0.09386075130712584,-0.07745725468629923,0.993743145538213]]},{"id":"ROOMING/06","mode":"eye","value":"1","points":[[0,0,0.967021560550256],[-6.810083137848976e-16,0,0.984868815110543]]},{"id":"ROOMING/06","mode":"eye","value":"2","points":[[-7.327729100292803e-16,-3.6638645501464015e-16,0.967021560550256],[-6.810083137848974e-16,-1.7025207844622436e-16,0.9848688151105429]]},{"id":"ROOMING/06","mode":"eye","value":"1","points":[[0,0,0.967021560550256],[-6.810083137848976e-16,0,0.984868815110543]]},{"id":"ROOMING/06","mode":"eye","value":"0","points":[[-3.6638645501464015e-16,-3.6638645501464015e-16,0.967021560550256],[1.7025207844622436e-16,-1.7025207844622436e-16,0.9848688151105429]]},{"id":"ROOMING/06","mode":"table","value":"1","points":[[0,2.982510065583662e-16,0.9913144553900803],[0.6730773373028776,0.2089222770672409,0.9919060503865125]]},{"id":"ROOMING/06","mode":"table","value":"2","points":[[-0.5858553029362575,-0.3917335623445582,0.9909548725610788],[3.574541532183339e-16,1.7872707660916695e-16,0.9922292706929647]]},{"id":"ROOMING/06","mode":"table","value":"1","points":[[0,2.982510065583662e-16,0.9913144553900803],[0.6730773373028776,0.2089222770672409,0.9919060503865125]]},{"id":"ROOMING/06","mode":"table","value":"0","points":[[-0.8905820654131616,-0.6170123483899732,0.9904857012399461],[-0.32780902057024436,-0.12662336538001906,0.9921477187173975]]},{"id":"ROOMING/07","mode":"eye","value":"1","points":[[-3.6638645501464e-16,0,0.9670215605502559],[1.702520784462244e-16,0,0.9848688151105428]]},{"id":"ROOMING/07","mode":"eye","value":"2","points":[[-7.327729100292804e-16,-3.663864550146402e-16,0.9670215605502557],[0,-1.7025207844622438e-16,0.9848688151105429]]},{"id":"ROOMING/07","mode":"eye","value":"1","points":[[-3.6638645501464e-16,0,0.9670215605502559],[1.702520784462244e-16,0,0.9848688151105428]]},{"id":"ROOMING/07","mode":"eye","value":"0","points":[[-3.6638645501464e-16,0,0.9670215605502559],[1.702520784462244e-16,0,0.9848688151105428]]},{"id":"ROOMING/07","mode":"table","value":"1","points":[[-4.364925962664037e-16,1.0912314906660093e-16,0.9904312442100401],[0.8615347210640594,-0.1505004036032924,0.990085341837005]]},{"id":"ROOMING/07","mode":"table","value":"2","points":[[-0.8047155535540811,-0.3425278455130761,0.9898295695554883],[0,-4.258915984124946e-16,0.9906724037540758]]},{"id":"ROOMING/07","mode":"table","value":"1","points":[[-4.364925962664037e-16,1.0912314906660093e-16,0.9904312442100401],[0.8615347210640594,-0.1505004036032924,0.990085341837005]]},{"id":"ROOMING/07","mode":"table","value":"0","points":[[-1.217752433202775,-0.8470687452741542,0.9887844583791219],[-0.46060211954093394,-0.22394441337929719,0.9904671565903925]]},{"id":"ROOMING/08","mode":"eye","value":"1","points":[[-7.3277291002928e-16,-3.6638645501464e-16,0.9670215605502559],[-1.362016627569795e-15,-1.7025207844622438e-16,0.9848688151105429]]},{"id":"ROOMING/08","mode":"eye","value":"2","points":[[-7.327729100292803e-16,0,0.967021560550256],[-1.0215124706773464e-15,0,0.984868815110543]]},{"id":"ROOMING/08","mode":"eye","value":"1","points":[[-7.3277291002928e-16,-3.6638645501464e-16,0.9670215605502559],[-1.362016627569795e-15,-1.7025207844622438e-16,0.9848688151105429]]},{"id":"ROOMING/08","mode":"eye","value":"0","points":[[0,3.6638645501464015e-16,0.967021560550256],[0,1.702520784462244e-16,0.984868815110543]]},{"id":"ROOMING/08","mode":"table","value":"1","points":[[4.674919683218371e-16,-1.1687299208045928e-16,0.9897260469698086],[0.4327466122306986,-0.8763040181395028,0.9882298666777882]]},{"id":"ROOMING/08","mode":"table","value":"2","points":[[-0.9576186027845266,-0.1953073838993226,0.9889269700755329],[-9.91987956118456e-16,4.95993978059228e-16,0.9890776616227789]]},{"id":"ROOMING/08","mode":"table","value":"1","points":[[4.674919683218371e-16,-1.1687299208045928e-16,0.9897260469698086],[0.4327466122306986,-0.8763040181395028,0.9882298666777882]]},{"id":"ROOMING/08","mode":"table","value":"0","points":[[-0.8719595567860335,-1.6081447482465137,0.987136579049227],[-0.34078665913657913,-0.5659664978634555,0.9886826364199447]]}]
assert len(depth)==64
for room in rooms:
    p,q=v(room['centers'])
    close(unit(p-H),unit(q-H))
    close(B([p,q]),room['forward'][1:])
    cases=[t for t in depth if t['id']==room['id']]
    for mode in ['eye','table']:
        assert [t['value'] for t in cases if t['mode']==mode]==['1','2','1','0']
    for t in cases[:4]:close(v(t['points'])[0,:2],v(t['points'])[1,:2])
    raw=v(cases[-1]['points'])
    room['clip']=bool(np.max(abs(raw[0,:2]))>1)
    room['projected']=raw.tolist()
    add('depth',room['id'],[p,q],depths=[norm(p-H),norm(q-H)],trace=cases,clip=room['clip'])
print('clipped',[r['id'] for r in rooms if r['clip']])
with out.with_suffix('.csv').open('w') as file:
    wr=csv.DictWriter(file,dict.fromkeys(k for row in rows for k in row),lineterminator='\n')
    wr.writeheader()
    for row in rows:wr.writerow({k:json.dumps(x,default=lambda t:t.tolist()) if not isinstance(x,str) else x for k,x in row.items()})
svg="""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 980 460" style="font:16px sans-serif;fill:#173d51">
<defs><pattern id="grid" width="40" height="40" patternUnits="userSpaceOnUse"><path d="M40 0H0V40" stroke="#c1d8da" fill="none"/></pattern><pattern id="plan" href="#grid" x="20" y="20"/></defs>
<text x="40" y="25">A • X →   Y ↑   /   section z = −3</text>
<text x="515" y="25">A • Z →   X ↑   /   plan y = 0</text>
<g fill="url(#grid)" stroke="#164461" stroke-width="2">
<rect x="40" y="80" width="320" height="320"/><rect x="80" y="160" width="240" height="240"/>
<rect fill="url(#plan)" x="500" y="60" width="320" height="320"/><rect fill="url(#plan)" x="540" y="100" width="240" height="240"/>
<path d="M200 80V400 M500 220H820" stroke-dasharray="5 5"/>
<path d="M520 400V160H1000V400Z M760 160V400" fill-rule="evenodd" stroke-dasharray="7 4" fill="none" stroke="#bd652b"/>
<path d="M580 360V200H740V360Z M820 360V200H980V360Z M60 400H220" stroke="#038579" fill="#038579" fill-opacity=".12" stroke-width="5"/>
<path d="M140 400V160" stroke-width="5"/><path stroke="#b84723" d="M140 400V330" stroke-width="5"/>
<path stroke="#038579" stroke-width="5" d="M40 80H360M40 400H360"/></g>
<g fill="#bd5423"><circle cx="140" cy="330" r="5"/><text x="151" y="326">1.750 trial</text><circle cx="760" cy="280" r="6"/></g>
<text x="45" y="68">8   ceiling ↓ −Y</text><text x="48" y="425">0   floor ↑ +Y</text>
<text x="150" y="148">Post 6</text><text x="85" y="260">4 × 8</text><text x="235" y="260">4 × 8</text>
<text x="530" y="89">EIGHT</text><text x="555" y="126">fixed SIX</text>
<text x="615" y="260">HERE</text><text x="865" y="260">NEXT</text>
<text x="575" y="315">14 / 16 inside SIX</text><text x="675" y="438">FIFTH • trial at (3,1.75,0)</text>
<text x="505" y="152" fill="#bd5423">centered SIX × 2  →  12 continues off sheet</text>
<text x="40" y="454">RE-STEPPING   ↑ support ?    ↓ receiver ?   /   unplaced</text></svg>"""
out.with_suffix('.svg').write_text(svg)
html="""<!doctype html><meta charset=utf-8><title>Station 31 • Five joins</title>
<style>@page{size:A4 landscape;margin:12mm}body{font:17px/1.4 system-ui;color:#173d51;max-width:990px;margin:auto}section{break-before:page}h1{font-size:32px;margin:7px 0}b,header{color:#00746c}header{letter-spacing:2px;font-weight:bold}table{border-collapse:collapse;width:100%}td,th{padding:7px;text-align:left;border-bottom:1px solid #bdd4d4;font-variant-numeric:tabular-nums}th,output{background:#e4f4f0}button,select{font:inherit;padding:5px}output{display:block;padding:10px}strong{color:#ac401b}</style>
<header>31   /   CR-293     •     01   SIGNED TRIAL     /     AT REST YELLOW</header><h1>One EIGHT, two local FOURs</h1>"""+svg+"""
<p>Native envelope comparison • unit pitch from (.5, 0, −6.5). Dashed SEAM runs +Z at x 4.5. In B, (x+3, z+5.02, .4−y) carries UP to −Z′ and SEAM to +Y′. Return (X−3, .4−Z, Y−5.02).</p>
<b>Post at x 3 • orange FIFTH lies in the plan only. Independent owner frames and loaded faces remain open.</b>
<section><header>31   /   CR-293     •     02   PHONE REPLAY     /     CHART B</header><h1>Two depths on one Eye ray</h1>
<p>Recorded 390 × 844 • world distance from Eye in EX-TENTS. Table columns give projected x,y at Door. A coordinate beyond ±1 clips the center. Select a replay step for both views.</p>
<select id="room" aria-label="Door">"""+''.join('<option>'+r['id']+'</option>' for r in rooms)+"""</select>
<button onclick="show(0)">ONE</button> → <button onclick="show(1)">TWO</button> → <button onclick="show(2)">ONE again</button> → <button onclick="show(3)">Door</button>
<output id="live"></output><table><tr><th>Door</th><th>ONE</th><th>TWO</th><th>Table ONE</th><th>Table TWO</th><th>ONE</th></tr>"""
for r in rooms:
    p,q=r['projected']
    html+=f"""<tr><td>{r['id']}</td><td>1.500000</td><td>3.228035</td><td>{p[0]:+.3f}, {p[1]:+.3f}</td><td>{q[0]:+.3f}, {q[1]:+.3f}</td><td>{'<strong>clipped</strong>' if r['clip'] else 'inside'}</td></tr>"""
html+='''</table><p>ONE → TWO → ONE → Door restored each Camera. BACK restored the original view. Only /01 has a directed FIRST source. This display reads saved projections and never moves either Pocket.</p>
<script>const data='''+json.dumps(depth)+''', room=document.querySelector("select")
function show(i){let a=data.filter(t=>t.id===room.value)
document.querySelector("output").innerText=['ONE • 1.500000','TWO • 3.228035','ONE • 1.500000','Door'][i]+'   /   '+[a[i],a[i+4]].map(t=>t.mode+'  '+t.points.map(p=>p.map(x=>x.toFixed(3)).join(', ')+(p.some(x=>Math.abs(x)>1)?' CLIP':'')).join(' → ')).join('   /   ')}
room.onchange=()=>show(0);show(0)</script></section>
<section><header>31   /   CR-293     •     03   SAME FIRST     /     REVIEW ONLY</header>
<h1>/01 • What the pick can carry</h1>
<table><tr><th>Join</th><th>Retained evidence</th><th>First missing operand</th></tr>
<tr><td>B</td><td>Pan → projected Hip, .040 + .040</td><td>Adopted frame and Foot support</td></tr>
<tr><td>E</td><td>Near / far miss .041360 / .041000</td><td>Two signed ONEs on Glass</td></tr>
<tr><td>F</td><td>Pick at .625 on a .340 diameter</td><td>Common loaded Hand joint</td></tr>
<tr><td>I</td><td>Entry I and discrete E, focus EYE</td><td>Same TERM issuer after PINCH</td></tr>
<tr><td>N</td><td>10 × .600 in A and B</td><td>COB endpoints and common receiver</td></tr></table>
<h2>Human ONE → J ← Machine HALF</h2>
<svg viewBox="0 0 980 95" style="width:100%"><path d="M35 40H635" stroke="#00746c" stroke-width="8"/><path d="M935 40H635" stroke="#b84723" stroke-width="8"/><circle cx="635" cy="40" r="9" fill="#173d51"/><text x="30" y="77">Eye H</text><text x="580" y="77">J at center trial</text><text x="865" y="77">Pocket P</text></svg>
At center both reach J = (3.773957, 1.63, −2.366762). At (+.125, −.100), the ray turns 1.622946° off inward and grows to 1.500601963. <strong>Gap .000601963.</strong> Left and right archived Hand clearances at the pick exceed 1.09. The perpendicular halves retain a .707106781 chord.
<p><b>TEN</b> • A 0 → 9 and B 9 → 0 each refused the course. FIRST survived cancellation and separate SECOND. All five raw values remain NIL. TURN ZERO.</p></section>'''
out.with_suffix('.html').write_text(html)
