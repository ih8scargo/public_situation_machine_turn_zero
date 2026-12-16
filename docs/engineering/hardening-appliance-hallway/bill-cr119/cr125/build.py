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
    a.plot(*p.T,color=color,ls={green:'-',ochre:'--',pink:'-.'}[color],lw=lw,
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
    for key,name,offset in [('eye','Eye',(-30,6)),('light','Light',(5,6)),('here','HERE',(6,-16))]:
        p=proj(r[key]);plot(a,p)
        if not mini:label(a,p,name,offset)
    plot(a,proj([r['here'],r['H']]),ochre)
    plot(a,proj(r['screen']),loop=True)
    plot(a,proj(r['purchase']),lw=3)
    for p,t,o in [(P,'P',(-15,-13)),(cam,'Cam',(-16,5)),(bar[1],'Bar',(2,-14))]:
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
    captions=[f"Eye   {xyz(chart(r['eye'],v))}\nLight   {xyz(chart(r['light'],v))}\nTable camera   {xyz(chart(cam,v))}\nBrown stock uses the AT REST reference."]
    if subject=='F06-S4':
        section(m,r,v)
        titles+=['Ordered VII and Screen']
        captions+=[f"H   {xyz(chart(r['H'],v))}\n+U   {xyz(chart(r['frame'][0],v,True))}\nVertical ends lie ±1.716724 off VII.\nBar to sacral line   2.175 in World."]
        if mutual:
            comparison(c,v)
            titles+=['A and B   /   signed plan at H']
            captions+=['The two FOURs differ by 50.986760°.\nTheir vertical purchase agrees.\nA carries VII. B prepares its own VII.\nNo reciprocal grant follows.']
        else:
            eyeview(c,r)
            titles+=[f'{ship}   /   prepared Eye toward H']
            captions+=['Unit focal distance, local +X to right.\nAimed center lies at UV (.5,.5).\nThe retained Eye and Light miss.\nThis aim changes no ordinary pose.']
        gap='FIVE    /    Loaded contact, support normal and limiting edges in VII • carried Table axis and footing.'
    else:
        gap=technical(subject,m,c,r,v,ship,mutual,titles,captions)
    for j,(title,cap) in enumerate(zip(titles,captions)):
        text(.035+j*.317,.783,title,13,True)
        text(.035+j*.317,.392,cap,11.7)
    text(.035,.273,'A    /    acquired File 02   •   marks 3–10   •   TURN 1   •   carried 0                 B    /    saved TWO   •   TURN 0   •   prepared 0',12,True)
    text(.035,.234,'CR-109 private Hailing   A → B    /    local TERMs sealed, values withheld    /    B received then returned    /    mutual election unproved',11.8)
    text(.035,.197,'VA   +X right, +Y up, +Z depth     •     VB   (X, Z, −Y) + (3, 5.02, .40)     •     ordinary ReceivedHailing data   /   detached technical views',11.5)
    fig.text(.053,.12,str(no),ha='center',weight='bold',color='black',bbox=dict(boxstyle='circle',fc='#ffea00',ec='black',lw=2))
    fig.add_artist(mpl.lines.Line2D([.066,.09],[.126,.126],color='black',lw=1.5))
    text(.098,.139,gap,13.5,True)
    for j,(t,col) in enumerate([('━━   Registered source',green),('– –   Prepared reference',ochre),('···   Adverse or limit',pink),('Review only    /    all holds',ink)]):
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

if __name__=="__main__":
    for k,v in itertools.product(["A","B","MUTUAL"],"AB"):
        render("F06-S4",k,v)
