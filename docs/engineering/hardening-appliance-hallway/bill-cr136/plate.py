"""Render the three CR-136 SVG plates directly from the checked ledgers."""
import os
from pathlib import Path
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle
import sys
sys.dont_write_bytecode = True
import numpy as np
from verify import root, ledger, A, B, H, axis, verify
matplotlib.rcParams.update({'svg.fonttype':'none','svg.hashsalt':'bill136','font.family':'DejaVu Sans',
    'axes.spines.top':False,'axes.spines.right':False,'axes.edgecolor':'#98a5ae','axes.labelcolor':'#36485b',
    'axes.axisbelow':True,'xtick.color':'#36485b','ytick.color':'#36485b','font.size':10})
navy,teal,rust,grey,ice='#132f48','#00756c','#b44825','#526477','#e2f2f0'
verify()


def start(number,title,sub):
    fig=plt.figure(figsize=(14,8),facecolor='#fcfbf7')
    fig.text(.05,.931,'ENGINEERING    /    CR–136      •      '+number+'    /    BILL GREEN XX',fontsize=10,weight='bold',color=teal)
    fig.text(.05,.868,title,fontsize=23,weight='bold',color=navy)
    fig.text(.05,.823,sub,fontsize=12,color=grey)
    return fig


def chart(fig,box,title):
    ax=fig.add_axes(box,facecolor='white')
    ax.set_title(title,loc='left',color=navy,pad=12,weight='bold',fontsize=13)
    ax.grid(color='#e9edf0')
    return ax


def save(fig,name,caption):
    fig.text(.05,.087,caption,fontsize=11,color=navy,weight='bold')
    fig.text(.05,.042,'CR–136   /   defb52e0    •    CR–130  5b985ce6    •    CR–135  82de8da2    •    axis.json + ledger.json     /     Synthetic comparisons only',color=grey,fontsize=9)
    path=root/(name+'.svg')
    fig.savefig(path,metadata={'Date':None})
    path.write_text('\n'.join(l.rstrip() for l in path.read_text().splitlines())+'\n')
    if 'PLATE_PREVIEW' in os.environ:
        fig.savefig(Path(os.environ['PLATE_PREVIEW'])/(name+'.png'),dpi=82)
    plt.close(fig)


def arrow(ax,a,b,color):
    ax.annotate('',xy=b,xytext=a,arrowprops={'arrowstyle':'-|>','lw':2.5,'color':color,'shrinkA':0,'shrinkB':0})


fig=start('01','Which signed line passes through SEVENTH?',
          'The elected HERE comparison preserves both owners. Each arrow runs from the 03 midpoint toward the 12 midpoint.')
ax=chart(fig,[.066,.21,.39,.53],'Plan   /   two independent local VA records')
for s,c,name in [(A,teal,'A1 carried'),(B,rust,'B0 prepared')]:
    pts=np.array(s['seventh']['vertices'])[:,[0,2]]
    ax.fill(*pts.T,alpha=.09,color=c)
    ax.plot(*np.vstack((pts,pts[0])).T,color=c,lw=1)
    ends=np.array(s['section']['ends'])[:,[0,2]]
    arrow(ax,*ends,c)
    ax.text(*(ends[0]+np.array([0,.18])),name+'  −',color=c,fontsize=10,ha='center',va='bottom',weight='bold')
    ax.text(*ends[1],'+',color=c,ha='center',va='top',weight='bold',fontsize=14)
ax.scatter(H[0],H[2],s=50,color=navy,zorder=5)
ax.annotate('H',H[[0,2]],(9,6),textcoords='offset points',color=navy,weight='bold')
ax.set(xlim=(2.3,8.7),ylim=(-3.8,2.1),xlabel='World X',ylabel='World Z',aspect='equal')
ax=chart(fig,[.552,.21,.38,.53],'Section   /   along +U of A')
v,n=A['seventh']['v'][1],A['seventh']['normal'][1]
ax.plot([-2,2],[0,0],color=teal,lw=3)
ax.plot([-2*v,2*v],[-2*n,2*n],color=rust,lw=3)
for p,label,dx,dy,c in [((0,0),'H  •  transverse cut',8,-19,navy),((-2,0),'VII  0 → 1',-14,13,teal),
                        ((-2*v,-2*n),'Screen handle  0 → 1',10,-4,rust),((2*v,2*n),'Screen  +Y',-95,5,rust)]:
    ax.scatter(*p,color=c,s=45,zorder=4)
    ax.annotate(label,p,(dx,dy),textcoords='offset points',color=c,weight='bold')
ax.set(xlim=(-2.5,2.5),ylim=(-2.1,2.1),xlabel='VII   v',ylabel='VII   signed normal depth',aspect='equal')
save(fig,'axis','The handle stays 1.716724496 behind VII. The common vertical touches at H alone. A physical Table attachment remains open.')


fig=start('02','Eight ROOMING bearings from TWO',
          'Ordered World openings use 0 → 1 and 0 → 3. The historical anchors sit on World EIGHT at Eye height 1.63.')
ax=chart(fig,[.059,.21,.385,.53],'World VA   /   plan')
ax.add_patch(Rectangle((.5,-6.5),8,8,fill=False,ec=grey))
origin=np.array([3,-3])
for r in ledger['bearings']:
    p=np.array(r['anchor'])[[0,2]]
    a,b=np.array(r['va']['vertices'])[:2,[0,2]]
    ax.plot(*np.array([origin,p]).T,color='#93a9b3',lw=1.2)
    ax.plot(*np.array([a,b]).T,color=teal,lw=4,solid_capstyle='round')
    ax.text(*(p+np.array([.62,-.6] if r["id"].endswith("05") else [0,.42 if p[1]>0 else -.34])),r['id'][-2:],weight='bold',color=navy,ha='center',va='center',bbox=dict(facecolor='white',edgecolor='none',pad=2))
ax.plot(*np.array(B['screen']['vertices'])[:2,[0,2]].T,color=rust,lw=2)
ax.scatter(*origin,color=navy,zorder=5)
ax.annotate('TWO',origin,(-6,-19),textcoords='offset points',weight='bold')
ax.set(xlim=(-.7,9.7),ylim=(-8.15,2.7),xlabel='World X',ylabel='World Z',aspect='equal')
fig.text(.51,.723,'VA opening normals   /   0.84 × 2.05',weight='bold',fontsize=13,color=navy)
for x,t in zip([.51,.59,.71,.835],['Face','Azimuth','Normal X','Normal Z']):
    fig.text(x,.663,t,color=grey,weight='bold')
for i,r in enumerate(ledger['bearings']):
    x,_,z=r['va']['normal']
    for u,t in zip([.51,.59,.71,.835],[r['id'][-2:],f"{r['degrees']:+11.6f}°",f'{x:+.7f}',f'{z:+.7f}']):
        fig.text(u,.61-i*.049,t,fontfamily='DejaVu Sans Mono',color=teal if i==0 else navy,fontsize=12)
fig.text(.51,.17,'Green segments show the openings. Orange shows B’s Screen.',color=grey)
save(fig,'bearings','ROOMING/01 agrees with B’s Screen normal. All four opening vertices have signed depth +1.371964915 from that Screen.')


fig=start('03','J06   /   two independent finite tests',
          'A selected run has depth 2 to 10. Eye and Light retain their original directions. Each panel tests its own domain.')
ax=chart(fig,[.065,.21,.37,.53],'Material   /   four generators per receiver')
ax.axvspan(0,1,color=ice)
for i,r in enumerate(ledger['generators']):
    x=r['hit']['parameter']
    c=teal if i<4 else rust
    ax.plot([x,0],[i,i],color=c,lw=1.5)
    ax.scatter(x,i,color=c,s=44)
    ax.annotate(f'{x:.6f}',(x,i),(-8,-4),textcoords='offset points',color=c,ha='right',fontsize=10)
ax.set(yticks=range(8),yticklabels=[f'{r["receiver"]}   {r["generator"]}' for r in ledger['generators']],
       xlim=(-.83,1.08),ylim=(7.65,-.65),xlabel='Segment parameter t   /   near = 0, far = 1')
ax.text(.5,3.5,'Selected interval',ha='center',color=teal,weight='bold')
ax=chart(fig,[.524,.21,.415,.53],'Optics   /   signed t at each supporting plane')
ax.axvline(0,color=grey)
for i,r in enumerate(ledger['optics']):
    x=r['hit']['parameter']
    c=teal if i<4 else rust
    ax.plot([0,x],[i,i],color=c,lw=1.5)
    ax.scatter(x,i,color=c,s=44)
    ax.annotate(f'{x:+.6f}',(x,i),(8 if x>0 else -8,-4),textcoords='offset points',color=c,ha='right' if x<0 else 'left')
ax.set(yticks=range(8),yticklabels=[r['source']+' '+r['office'].title()+'  '+r['target'] for r in ledger['optics']],
       xlim=(-17,18),ylim=(7.65,-.65),xlabel='Retained direction   /   negative t lies behind the origin')
save(fig,'j06','All eight material traces reach the face before the run. All eight optical points miss its bounds. Five lie forward.')
