"""CR-125. Source readings only. Run with NumPy and Matplotlib."""
from pathlib import Path
import json, itertools, sys
import numpy as np
import matplotlib as mpl
mpl.use("Agg")
import matplotlib.pyplot as plt

out=Path(__file__).resolve().parent
read=lambda p:json.loads((out/p).read_text())
d=read('../native.json')
proof=read('../../gobbs-cr109/verification.json')
join=read('../cr121/witness.json')['joining']
prior=read('../cr122/witness.json')
scene={x['id']:x for x in d['scene']['things']}
arr=np.asarray
norm=np.linalg.norm
unit=lambda p:p/norm(p)
B=arr([[1,0,0],[0,0,1],[0,-1,0]])
b=arr([3,5.02,.4])
def chart(p,v,vec=False):
    return arr(p) if v=='A' else arr(p)@B.T+(0 if vec else b)
def native(p,v,vec=False):
    return arr(p) if v=='A' else (arr(p)-(0 if vec else b))@B
def basis(q):
    u,w=unit(q[1]-q[0]),unit(q[3]-q[0])
    return arr([u,w,np.cross(u,w)])
def side(k):
    r=proof['native'][k]
    def get(p):return native(p,r['chart'])
    z={i:get(r[i]) for i in ('section','purchase','screen','here','squares')}
    q=z['section']
    h=q.mean(0)
    f=basis(q)
    line=h+arr([-2,2])[:,None]*f[0]
    assert np.allclose(line,[(q[0]+q[3])/2,(q[1]+q[2])/2])
    a=z['screen']
    assert np.allclose(line,[(a[0]+a[3])/2,(a[1]+a[2])/2])
    assert np.allclose(h,z['purchase'].mean(0))
    for j,t in r['rays'].items():
        z[j]=get(t['origin'])
        z[j+'Direction']=native(t['direction'],r['chart'],True)
        assert not t['retained']['inside'] and t['toward_purchase']['inside']
    ts=arr([t['hit']['parameter'] for t in r['traces']])
    assert len(ts)==4 and max(ts)<0
    F=arr(scene['reciprocal-five']['origin'])
    return dict(**z,H=h,frame=f,cut=line,localFive=(F-h)@f.T,
                purchaseLocal=(z['purchase']-h)@f.T,phase=r['phase'],turn=r['turn'],
                raysAsRecorded=r['rays'],comparisonChart=r['chart'],t=ts,depth=2+8*ts)
ships=dict(A=side('issuing'),B=side('receiving'))
A,D=ships.values()
assert np.allclose(A['purchase'],D['purchase']) and not np.allclose(A['section'],D['section'])
angle=np.degrees(np.arccos(A['frame'][0]@D['frame'][0]))
assert abs(angle-50.986759909)<1e-8
P=arr(d['pin'])
bar=arr(scene['transverse-bar']['shapes'][0]['points'])
cam=arr(d['optics']['camera'])
xt=d['optics']['prospectiveReturn']
coil=arr(read('../../../../architecture/inspectioning/one-working-machine/operating-witness.json')['assembly']['coil'])
letter=d['leading']
front,back=arr(letter['native']['faces'][:2])
mouth=join['coil_and_preview']['previewMouth']
ink,green,ochre,pink='#132e3d','#007774','#8c522c','#b12e50'
mpl.rcParams.update({'svg.fonttype':'none','svg.hashsalt':'125','text.color':ink,'font.size':11})
def xyz(p):return '('+', '.join(f'{t:.2f}' for t in p)+')'
def axon(p):
    return arr(p)@arr([[.866,-.25],[0,.866],[.5,.433]])
def plot(a,p,color=green,loop=False,lw=2,mark=False):
    p=arr(p).reshape(-1,2)
    if loop:p=np.vstack([p,p[:1]])
    a.plot(*p.T,color=color,ls={green:'-',ochre:'--',pink:(0,(3,2))}[color],lw=lw,
           marker='o' if mark or len(p)==1 else None,ms=4)
def label(a,p,t,off=(4,6)):
    a.annotate(t,p,xytext=off,textcoords='offset points',fontsize=10,weight='bold',
               bbox=dict(fc='white',alpha=.86,ec='none',pad=.5))
def window(a,x,y,r):
    a.set(xlim=(x-r,x+r),ylim=(y-r,y+r),aspect='equal',xticks=[],yticks=[])
    for edge in a.spines.values():edge.set_visible(False)
def local(a,r,v):
    mini=a.get_position().width<.2
    # Local engineering view about the seam. The ordinary pose is read per side.
    proj=lambda p:axon(chart(arr(p)-bar.mean(0),v,True))
    window(a,1,-.6,6.1)
    for q in r['squares']:plot(a,proj(q),lw=1)
    for key in ('seated-human','table'):
        for shape in scene[key]['shapes']:
            if shape['kind']=='line':plot(a,proj(shape['points']),ochre,lw=1.4)
    plot(a,proj(d['world'][0]['faces'][0]),ochre,True)
    plot(a,proj(d['table']['support']['points']),ochre)
    for line in xt.values():plot(a,proj(line),ochre,lw=1)
    plot(a,proj(bar),lw=3)
    plot(a,proj([stages[2][8]]),pink)
    for stage in [stages[0],stages[2]]:plot(a,proj(stage),ochre,lw=1)
    for key,name,offset in [('eye','Eye',(-30,6)),('light','Light',(5,6)),('here','HERE',(15,-22))]:
        p=proj(r[key]);plot(a,p)
        if not mini:label(a,p,name,offset)
    plot(a,proj([r['here'],r['H']]),ochre)
    plot(a,proj(r['screen']),loop=True)
    plot(a,proj(r['purchase']),lw=3)
    for p,t,o in [(P,'P',(-21,-16)),(cam,'Cam',(-16,5)),(bar[1],'Bar',(2,-14))]:
        plot(a,proj(p),ochre)
        if not mini:label(a,proj(p),t,o)
def eyeview(a,r):
    # Local Eye to H comparison, never assign this aim to a live camera.
    look=unit(r['H']-r['eye'])
    x=unit(np.cross([0,1,0],look))
    def project(q):
        p=arr(q)-r['eye']
        assert np.min(p@look)>0
        return (p@arr([x,np.cross(look,x)]).T)/(p@look)[...,None]
    window(a,0,0,2.4)
    for k in ('screen','section'):plot(a,project(r[k]),ochre,True)
    plot(a,project(r['cut']),ochre,lw=3)
    plot(a,project(r['purchase']),ochre)
    label(a,[0,0],'H')
def section(a,r,v):
    proj=lambda q:axon(chart(arr(q)-r['H'],v,True))
    window(a,0,0,3.25)
    for k in ('screen','section'):plot(a,proj(r[k]),loop=True,mark=True)
    plot(a,proj(r['cut']),lw=4)
    plot(a,proj(r['purchase']),lw=3)
    for j,p in enumerate(proj(r['section'])):label(a,p,str(j))
    label(a,[0,0],'H')
    p=proj(r['H']+1.5*r['frame'][2])
    plot(a,[[0,0],p],ochre);label(a,p,'N')
def comparison(a,v):
    window(a,0,0,2.65)
    for ship,r in ships.items():
        p=chart(r['cut']-r['H'],v,True)[:,[0,2 if v=='A' else 1]]
        plot(a,p,mark=True)
        label(a,p[1],ship+'  +U')
    plot(a,[0,0]);label(a,[0,0],'H')
topics={'F06-S4':'FIVE contact and the carried support','D04-S1':'The first CUBICAL receiving face','D04-S2':'Coil terminal and the receiving interval'}
views={}
def render(subject,owner,v):
    mutual=owner=='MUTUAL'
    ship=v if mutual else owner
    r=ships[ship]
    other='B' if ship=='A' else 'A'
    key=f'{subject}-{owner}-V{v}'
    no=list(topics).index(subject)*6+['A','B','MUTUAL'].index(owner)*2+1+int(v=='B')
    fig=plt.figure(figsize=(16,10),facecolor='#f8f7f2')
    def text(x,y,t,size=12,bold=False,c=ink):
        fig.text(x,y,t,fontsize=size,color=c,weight='bold' if bold else 'normal',va='top',linespacing=1.42)
    text(.035,.964,f'CR–125     /     {subject}      •      {owner}  /  V{v}                         MACHINE ATLAS     /     BILL GREEN XX                                            {no:02}   /   18',14,True,green)
    text(.035,.909,topics[subject],27,True)
    text(.035,.845,f'Ship {ship} local Eye   •   chart V{v}   •   '+('mutual inquiry    /    two separate localities, one directed receipt' if mutual else
        ('furnishing Traversaling    /    own HERE toward B' if ship=='A' else 'Traversaling furnishing    /    own HERE receiving from A')),15,True)
    panels=[fig.add_axes([.035+j*.317,.414,.294,.33]) for j in range(3)]
    a,m,c=panels
    if mutual:
        a.set_axis_off()
        for j,(name,own) in enumerate(ships.items()):
            small=fig.add_axes([.036+.148*j,.493,.144,.20])
            local(small,own,v)
            text(.06+.148*j,.72,name+'   /   own HERE',10,True,green)
            text(.043+.148*j,.48,'TURN '+str(own['turn'])+'   •   '+('issued' if name=='A' else 'prepared'),10)
    else:
        local(a,r,v)
    titles=['Separate local apparatus · axons' if mutual else f'{ship}   /   local apparatus · axon']
    captions=[f"Eye   {xyz(chart(r['eye'],v))}\nLight   {xyz(chart(r['light'],v))}\nTable camera   {xyz(chart(cam,v))}\nTrial rim at 90°   •   World Y −.475."]
    if subject=='F06-S4':
        section(m,r,v)
        titles+=['Ordered VII and Screen']
        captions+=[f"H   {xyz(chart(r['H'],v))}\n+U   {xyz(chart(r['frame'][0],v,True))}\nStructural V depth   {r['localFive'][2]:+.6f}\nBar to sacral line   2.175 in World."]
        if mutual:
            comparison(c,v)
            titles+=['A and B   /   signed plan at H']
            captions+=['The two FOURs differ by 50.986760°.\nTheir vertical purchase agrees.\nA carries VII. B prepares its own VII.\nNo reciprocal grant follows.']
        else:
            eyeview(c,r)
            titles+=[f'{ship}   /   prepared Eye toward H']
            captions+=['Unit focal distance, local +X to right.\nAimed center lies at UV (.5,.5).\nThe retained Eye and Light miss.\nThis aim changes no ordinary pose.']
        gap='FIVE    /    Loaded VII foot and limits • carried Table axis. Cross LOCK supplies no mounted pivot.'
        text(.035,.164,'CR-126    /    −50.986760° about +Y through H maps frames. Handle +X • preimage miss 1.846896 • no LOCK angle inferred.',10.6,True)
    else:
        gap=technical(subject,m,c,r,v,ship,mutual,titles,captions)
    for j,(title,cap) in enumerate(zip(titles,captions)):
        text(.035+j*.317,.783,title,13,True)
        text(.035+j*.317,.398,cap,11.4)
    text(.035,.281,'A    /    acquired File 02   •   marks 3–10   •   TURN 1   •   carried 0                 B    /    saved TWO   •   TURN 0   •   prepared 0',12,True)
    text(.035,.241,'CR-109 private Hailing   A → B    /    local TERMs sealed, values withheld    /    B received then returned    /    mutual election unproved',11.8)
    text(.035,.201,'VA   +X right, +Y up, +Z depth     •     VB   (X, Z, −Y) + (3, 5.02, .40)     •     ordinary ReceivedHailing data   /   detached technical views',11.5)
    fig.text(.053,.12,str(no),ha='center',weight='bold',color='black',bbox=dict(boxstyle='circle',fc='#ffea00',ec='black',lw=2))
    fig.add_artist(mpl.lines.Line2D([.066,.09],[.126,.126],color='black',lw=1.5))
    text(.098,.136,gap,13.5,True)
    for j,(t,col) in enumerate([('━━   Registered source',green),('– –   Prepared reference',ochre),('– –   Adverse or limit',pink),('Review only    /    all holds',ink)]):
        text(.035+j*.237,.062,t,11.5,True,col)
    for ext in ['svg','png']:
        fig.savefig(out/f'{key}.{ext}',dpi=130,metadata={'Date':None} if ext=='svg' else {})
    plt.close(fig)
    points={k:chart(r[k],v) for k in ['here','section','screen','purchase','eye','light','H']}
    inverse=max(np.max(abs(native(t,v)-r[k])) for k,t in points.items())
    assert inverse<1e-12
    views[key]=dict(ship=ship,chart=v,counterpart=other,mutualInquiry=mutual,record=ship,
                    cameraReference=chart(cam,v),frame=chart(r['frame'],v,True),inverse=inverse,
                    missing=gap,**points)

# CR-126. Recover the unique proper map from ordered bases.
W=D['frame'].T@A['frame']
Y=arr([0.,1.,0.])
H=A['H']
R=arr(prior['conditional']['first'])
C=bar.mean(0)
turn=lambda p,o,R:o+(p-o)@R.T
def distance(p,o,u):return norm(np.cross(p-o,u))
def bearing(r):
    u=r['frame'][0]
    return np.degrees(np.arctan2(u[0],-u[2]))
def error(x):return norm(x,axis=-1).max()
before=C+R.T@(H-C)
axis=R.T@Y
T=arr(d['table']['structural_table'])
lock=dict(bearings=[bearing(s) for s in ships.values()],map=W,angle=np.degrees(np.arctan2(W[0,2],W[0,0])),
          residuals=norm(A['frame']@W.T-D['frame'],axis=1),
          corners=error(turn(A['section'],H,W)-D['section']),
          vertical=error(turn(A['purchase'],H,W)-D['purchase']),
          preimagePoint=before,preimageDirection=axis,tableDatumDistance=distance(T,before,axis),
          carriedLower=R@(-Y),preimageSacralDistance=distance(P,before,axis),
          wrongOrder=error(turn(turn(A['section'],C,R),H,W)-turn(turn(A['section'],H,W),C,R)))
assert np.allclose(W@Y,Y) and np.isclose(np.linalg.det(W),1)
assert lock['corners']<1e-12 and lock['vertical']<1e-12 and lock['wrongOrder']>1

table=arr(d['room']['table'])
path=arr(d['room']['tablePath'])
stages=[turn(path,table,g) for g in (np.eye(3),R,R@R)]
assert np.isclose(stages[2][8,1],-.475)
lock.update(handlePivot=table,handleAxis=[1,0,0],rim8=[s[8] for s in stages],
            handleLineMiss=distance(table,before,axis),
            handleGroundLevels=[min(s[:,1]) for s in stages],
            carriedDatum=turn(table,C,R),installedAxis=None)
assert abs(distance(turn(table,C,R),H,Y)-lock['handleLineMiss'])<1e-12
# First contact of rim sample 8 with Y=0. Test finite plan by ray parity.
floor=arr(d['room']['floor'])[:,[0,2]]
def crossings(p):
    x,_,z=p
    return [a+(z-c)*(b-a)/(e-c) for (a,c),(b,e) in zip(floor,floor[1:])
            if (c>z)!=(e>z) and a+(z-c)*(b-a)/(e-c)>x]
radius=norm(path[8]-table)
threshold=np.arcsin(table[1]/radius)
hit=table+[0,-table[1],radius*np.cos(threshold)]
assert np.isclose(hit[1],0) and all(len(crossings(p))%2 for p in (hit,stages[1][8],stages[2][8]))
lock.update(rim8PlaneDegrees=np.degrees(threshold),floorHit=hit,positiveXCrossings=[crossings(p) for p in (hit,stages[1][8],stages[2][8])])
# Local, independent negative controls. The real LOCK remains in AtRestRestep.
def matches(x,y):
    return all(np.array_equal(x[k],y[k]) for k in ('section','H','purchase','phase','turn','receiver','source','lock'))
ref={**D,'receiver':'B','source':'saved TWO','lock':'current fixture'}
assert matches(ref,ref.copy())
for k,value in dict(section=A['section'],H=H+[.01,0,0],purchase=D['purchase']+.01,
                    phase=A['phase'],turn=1,receiver='A',source='changed',lock='stale').items():
    assert not matches(ref,{**ref,k:value})
f=basis(front)
g=basis(back)
assert np.allclose(f[2],letter['native']['from']['basis'][0])
assert np.allclose(-g[2],letter['native']['toward']['basis'][0])
for q in (front,back):
    assert np.allclose(norm(np.roll(q,1,axis=0)-q,axis=1),1)
lattice=d['cage_interface'][0]['faces'][1]
assert lattice['office'] is None
face=dict(id=letter['id'],word=letter['word'],interval=letter['interval'],front=front,
          opposed=back,frontFrame=f,opposedFrame=g,opposedCenter=back.mean(0),
          latticeExample=lattice['id'],opposite=lattice['opposite'],mount=None,support=None)
stock=arr(join['finite_stock_uv'])
center=arr(mouth['origin'])
normal=arr(mouth['axis'])
dist=(coil-center)@normal
delta=center-coil[-1]
crossings=np.where(dist[1:]*dist[:-1]<=0)[0]
assert len(coil)==145 and not len(crossings)
last=-dist[-1]/(dist[-1]-dist[-2])
uv=arr([mouth['width'],mouth['up']])@(coil[-1]+last*(coil[-1]-coil[-2])-center)
assert np.allclose(uv,join['coil_and_preview']['lastChordPlaneCoordinates'])
assert np.isclose(norm(delta),3.418533264776)
def clearance(d):return .15-np.max(abs(stock+[d,0]),axis=0)
assert min(clearance(0))>0 and min(clearance(.1))<0
# A positive isolated crossing in local face coordinates. Require positive approach,
# finite t and full ordered footprint. This does not place a receiver in World.
def accepts(z0,z1,frame,section):
    if not np.allclose(frame,f) or z1<=z0 or not (0<=-z0/(z1-z0)<=1):return False
    return np.array_equal(section,stock) and np.max(abs(section))<=.5
assert accepts(-1,1,f,stock)
assert not any([accepts(-2,-1,f,stock),accepts(-1,1,-f,stock),accepts(-1,1,f,stock[::-1]),
                accepts(-1,1,f,stock+[.5,0])])
assert all(t==0 for t in join['prepared_section_48_to_route_section_0']['errors'].values())
theta=np.unwrap(np.arctan2(-(coil[:,2]+3),coil[:,0]-3))
winding=np.degrees(theta[-1]-theta[0])
assert np.isclose(winding,-540) and np.all(np.diff(theta)<0)
test=dict(end=coil[-2:],count=len(coil),degrees=winding,previewDelta=delta,previewDistance=norm(delta),
          terminalMinusMouthNormal=dist[-1],extrapolatedLengths=last,extrapolatedUV=uv,planeCrossings=crossings,
          margins=clearance(0),offsetMargins=clearance(.1),actualReceivingDistance=None,
          prepared48=join['prepared_section_48_to_route_section_0'])
def technical(subject,m,c,r,v,ship,mutual,titles,captions):
    # A signed orientation comparison is possible without translating the face.
    project=lambda p:axon(chart(p,v,True))
    if subject=='D04-S1':
        window(m,0,0,.94)
        plot(m,project(back),loop=True,lw=1.2)
        for i,j in enumerate([0,3,2,1]):
            plot(m,project([front[i],back[j]]),ochre,lw=1)
        plot(m,project(front),loop=True,lw=3,mark=True)
        for i,p in enumerate(project(front)):label(m,p,str(i))
        for i,t in [(2,'N'),(0,'roll')]:
            p=project(.66*f[i])
            plot(m,[[0,0],p],ochre);label(m,p,t)
        titles+=['T   /   ordered local rims','EIGHT   /   lattice comparison']
        captions+=[f"THE   •   T 01   •   address 0 → .04\nN   {xyz(chart(f[2],v,True))}\nRoll   {xyz(chart(f[0],v,True))}\nOrientation only. World origin unknown."]
        window(c,0,0,1.4)
        origin=arr(lattice['origin'])
        for cell in d['cage_interface'][:2]:
            for surface in cell['faces']:
                plot(c,project(arr(surface['corners'])-origin),ochre,True,lw=.85)
        plot(c,project(arr(lattice['corners'])-origin),loop=True,lw=3)
        label(c,[0,0],'X / 1')
        captions+=['EIGHT / face / X / 1 / 0 / 0\nTwo neighbors share one unit boundary.\nSigned Groundward reference only.\nNo letter assignment to this interface.']
        return f'{ship}    /    Survey T rim 0–1–3 in this receiver’s World, with supported side, stock and source identity.'
    window(m,0,0,3.25)
    centerline=arr([3,-.75,-3])
    proj=lambda p:project(arr(p)-centerline)
    plot(m,proj(coil),lw=2)
    plot(m,proj(coil[-2:]),lw=4,mark=True)
    plot(m,proj(mouth['aperture']),ochre,True)
    plot(m,proj([coil[-1],center]),pink)
    label(m,proj(center),'trial mouth')
    label(m,proj(coil[-1]),'/144',(-28,-17))
    titles+=['Full winding   /   detached trial',f'{ship}   /   four trace depths']
    captions+=[f"−540°   •   145 ordered samples\nEnd   {xyz(chart(coil[-1],v))}\nTrial gap 3.418533   •   no crossing\nPrepared /48 meets route 0 separately."]
    c.set_xlim(-2.8,10.6);c.set_ylim(-.9,4.1);c.set_yticks([])
    c.set_xticks([])
    c.axvspan(2,10,color='#e1eeea')
    for j,t in enumerate(r['depth']):
        y=3-j
        plot(c,[[2,y],[10,y]],mark=True)
        plot(c,[[t,y],[2,y]],pink,mark=True)
        label(c,[t,y],f'{j+1}   {t:+.4f}')
    c.text(5.7,3.68,'Selected span   [2, 10]',ha='center',weight='bold',fontsize=10)
    for spine in c.spines.values():spine.set_visible(False)
    captions+=[f"All four fall before the near edge.\nClosest shortage   {2-max(r['depth']):.9f}\nEye and Light miss the finite Screen.\nThe H aim is a separate comparison."]
    return f'{ship}    /    Missing common support and signed terminal-to-recipient transform. Directed receipt grants no transfer.'

if __name__=='__main__':
    for subject,k,v in itertools.product(topics,['A','B','MUTUAL'],'AB'):
        render(subject,k,v)
        item=views[f'{subject}-{k}-V{v}']
        item.update(xt={name:chart(line,v) for name,line in xt.items()},sacralReference=chart(P,v),
                    bar=chart(bar,v),signedCut=chart(ships[item['ship']]['cut'],v))
        if subject=='D04-S1':
            item.update(localFront=chart(front,v,True),localOpposed=chart(back,v,True),
                        localFrame=chart(f,v,True),mounted=None)
        if subject=='D04-S2':
            item.update(terminal=chart(coil[-2:],v),previewDelta=chart(delta,v,True),
                        signedWindingAxis=chart(Y,v,True),actualClearance=None)
            assert np.isclose(norm(item['previewDelta']),norm(delta))
    assert len(views)==18
    for name,r in ships.items():
        data=proof['native']['issuing' if name=='A' else 'receiving']
        # Re-intersect all four actual segments in each locality.
        for trace,t in zip(data['traces'],r['t']):
            p,q=native([trace['from'],trace['toward']],data['chart'])
            actual=(r['H']-p)@r['frame'][2]/((q-p)@r['frame'][2])
            assert abs(actual-t)<1e-12
            assert np.allclose(p+t*(q-p),native(trace['hit']['point'],data['chart']))
        for ray in ('eye','light'):
            screen=r['screen']
            axes=basis(screen)
            origin=r[ray]
            direction=r[ray+'Direction']
            t=(screen[0]-origin)@axes[2]/(direction@axes[2])
            uv=(origin+t*direction-screen[0])@axes[:2].T/4
            retained=data['rays'][ray]['retained']
            assert abs(t-retained['parameter'])<1e-11 and np.allclose(uv,retained['uv'])
    assert np.allclose(native(chart(front,'B',True),'B',True),front)
    assert np.allclose(turn(D['section'],H,W.T),A['section'])
    assert np.isclose(lock['handleGroundLevels'][-1],-.475)
    assert np.isclose(dist[-1],-2.837101059)

    witness=dict(views=views,records=ships,comparison126=lock,civic=face,coil=test,
                 directed=proof['directed']['measured'],mutualGrant=None)
    (out/'witness.json').write_text(json.dumps(witness,default=lambda x:x.tolist(),indent=2)+'\n')
