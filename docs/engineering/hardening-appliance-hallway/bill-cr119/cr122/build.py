"""Run from any directory using Python, NumPy and Matplotlib."""
import json
from pathlib import Path
import numpy as np
import matplotlib as mpl
mpl.use("Agg")
import matplotlib.pyplot as plt

root=Path(__file__).resolve().parent
read=lambda p: json.loads(p.read_text())
d=read(root.parent/'native.json')
v=read(root.parents[1]/'gobbs-cr109/verification.json')['native']
s=v['issuing']
scene={t['id']:t for t in d['scene']['things']}
arr=np.array
norm=np.linalg.norm
unit=lambda x:x/norm(x)
bar=arr(scene['transverse-bar']['shapes'][0]['points'])
C=bar.mean(0)
P=arr(d['pin'])
F,M,T=arr(scene['reciprocal-five']['registration']['reciprocal_five'])
n=unit(F-T)
x=np.eye(3)[0]
u=unit(x-x.dot(n)*n)
wall=M+arr([[-.8,-1],[.8,-1],[.8,1],[-.8,1]])@arr([u,np.cross(n,u)])
Q=arr(s['section'])
screen=arr(s['screen'])
L=arr(s['purchase'])
H=L.mean(0)
assert np.allclose(H,screen.mean(0)) and np.allclose(H,Q.mean(0))
assert np.allclose(L,v['commonPurchase']['boundary']) and v['commonPurchase']['area']==0
def xt(a):
    if isinstance(a,dict):
        if 'xtToXt' in a:return a
        a=a.values()
    elif not isinstance(a,list):return
    return next((z for y in a if (z:=xt(y))),None)
axes=xt(d['optics'])
ink,teal,brown,rose='#182e3e','#007875','#905336','#ba3859'
mpl.rcParams.update({'svg.fonttype':'none','svg.hashsalt':'122','text.color':ink,'font.size':12})
def sheet(i,title,subtitle,titles):
    global fig,num
    num=i
    fig=plt.figure(figsize=(16,9),facecolor='#f8f7f2')
    def text(x,y,t,size=12,c=ink):
        fig.text(x,y,t,fontsize=size,color=c,weight='bold')
    text(.04,.94,f'MACHINE ATLAS    /    F06–S{i}      •      CR–122                                        BILL GREEN XX     /     ENGINEERING',13,teal)
    text(.04,.86,title,29)
    text(.04,.81,subtitle,14)
    out=[]
    for j,t in enumerate(titles):
        a=fig.add_axes([.04+j*.315,.36,.29,.37])
        a.set_aspect('equal',adjustable='datalim')
        a.margins(.18)
        a.tick_params(labelsize=9,colors=ink,length=0)
        for b in a.spines.values():b.set_visible(False)
        a.grid(color='#e3e9e8',lw=.7)
        text(.04+j*.315,.747,t,13)
        out.append(a)
    return out
def draw(a,p,c=teal,ij=(0,1),loop=False,w=2):
    p=arr(p).reshape(-1,3)[:,ij]
    if loop:p=np.vstack([p,p[0]])
    a.plot(*p.T,color=c,lw=w,ls='-' if c==teal else '--',marker='o',ms=4)
def tag(a,p,t,ij=(0,1),offset=(4,6)):
    a.annotate(t,arr(p)[list(ij)],xytext=offset,textcoords='offset points',fontsize=10,weight='bold')
def finish(lines,gap):
    for j,ls in enumerate(lines):
        fig.text(.04+.315*j,.293,ls,va='top',linespacing=1.48,fontsize=12)
    fig.text(.055,.12,str(num),ha='center',weight='bold',color='black',bbox=dict(boxstyle='circle',fc='#ffed00',ec='black',lw=2))
    fig.add_artist(mpl.lines.Line2D([.066,.096],[.126,.126],color='black',lw=1.5))
    fig.text(.103,.118,gap,weight='bold',fontsize=14)
    for j,(label,color) in enumerate([('━━   Registered source',teal),('– –   Prepared comparison',brown),('– –   Adverse or limit',rose),('REVIEW ONLY    /    All holds continue',ink)]):
        fig.text(.04+j*.235,.045,label,color=color,weight='bold',fontsize=11)
    for ext in ['svg','png']:
        fig.savefig(root/f'F06-S{num}.{ext}',dpi=144,metadata={'Date':None} if ext=='svg' else {})
    plt.close(fig)
plan=(0,2)
a,b,c=sheet(1,'Where does FIVE take Purchasing?','World A    /    Independent registrations share coordinates. Only the retained material record carries the particular SEVENTH.',
['01    TWO through THREE    ·    X / Y','02    FOUR toward FIVE    ·    X / Z','03    Retained cut    ·    X / Y'])
draw(a,s['squares'][0],loop=True)
draw(a,bar,w=5)
for key,name,off in [('cob','COB',(6,3)),('projectioning-light','Light',(5,5)),('regarding-eye','Eye',(6,3)),('ninth-perch','NINTH',(5,5)),('table','Table',(-40,6))]:
    p=scene[key]['origin']
    draw(a,p);tag(a,p,name,offset=off)
tag(a,bar[0],'Bar  +X',offset=(0,-16))
draw(b,[T,M,F],ij=plan)
draw(b,wall,brown,plan,True)
for p,t,o in [(T,'III',(-19,-9)),(M,'IV',(4,-13)),(F,'V',(6,5))]:tag(b,p,t,plan,o)
for line in axes.values():draw(b,line,ij=plan)
tag(b,axes['xtToXt'][0],'XT',plan,(-20,-14))
draw(b,d['sweeps'][1]['a'],rose,plan)
tag(b,d['sweeps'][1]['a'][0],'HALF trial',plan)
draw(c,screen,loop=True)
draw(c,Q,loop=True)
draw(c,L,w=4)
draw(c,H);tag(c,H,'½, ½')
tag(c,Q[2],'VII')
finish(['Seam X = 1 … 5 at Y 1.10, Z −1.\nBar spans 1.8 … 4.2 within the seam.\nEye and Light differ by (0, 2, 2).\nNINTH reads through VII toward VI.',
'R59 structural V lies .50 beyond IV.\nDashed Wall is a 1.6 × 2 trial face.\nOptical XT lines each span SIX.\nReserve .01 HERE and .01 ACROSS.',
'A  /  File 02   •   TURN 1   •   carried 0\nScreen and VII share the center.\nCut length 4, bearing area unproved.\nSIX retains calibrated Return.'],
'FIVE   /   Missing signed material contact on the supported face through the common PITTONING.')
