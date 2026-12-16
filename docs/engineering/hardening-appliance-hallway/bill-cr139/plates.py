"""Render checked synthetic sources, including the signs and limited domains."""
from pathlib import Path
import json
import os
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle, Circle
p=Path(__file__).resolve().parent
m=json.loads((p/'matrix.json').read_text())
s=json.loads((p/'native.json').read_text())
navy,grey,blue,rust,green,cream='#102d47','#526478','#246ba3','#b04122','#007369','#faf9f3'
plt.rcParams.update({'svg.fonttype':'none','svg.hashsalt':'bill139','font.family':'DejaVu Sans',
    'axes.spines.top':False,'axes.spines.right':False,'axes.edgecolor':'#a1afba','axes.labelcolor':grey,
    'axes.axisbelow':True,'xtick.color':grey,'ytick.color':grey,'font.size':10})


def start(i,title,sub):
    f=plt.figure(figsize=(15,9),facecolor=cream)
    f.text(.05,.934,'BILL GREEN XX    /    CR–139     •     '+i,weight='bold',color=green)
    f.text(.05,.871,title,weight='bold',color=navy,fontsize=24)
    f.text(.05,.824,sub,color=grey,fontsize=12)
    return f


def axes(f,rect,title):
    ax=f.add_axes(rect)
    ax.grid(color='#e6edf2')
    ax.set_title(title,loc='left',pad=11,color=navy,weight='bold',fontsize=13)
    return ax


def save(f,key,footer):
    f.text(.05,.093,footer,color=navy,weight='bold',fontsize=11)
    f.text(.05,.044,'Source    /    CR–137   41bf43fc      •      CR–136   48db954d     •     CR–139   native.json + matrix.json     /     Signed comparisons only',color=grey)
    out=p/(key+'.svg')
    f.savefig(out,metadata={'Date':None})
    out.write_text('\n'.join(t.rstrip() for t in out.read_text().splitlines())+'\n')
    if 'PREVIEW' in os.environ:
        f.savefig(Path(os.environ['PREVIEW'])/(key+'.png'),dpi=83)
    plt.close(f)


def arrow(ax,p,q,c):
    ax.annotate('',xy=q,xytext=p,arrowprops=dict(arrowstyle='-|>',color=c,lw=1.8,shrinkA=0,shrinkB=0))


f=start('01    /    SIGNED PLAN','Eight directions from TWO',
        'An aimed horizontal ray meets its own opening at 4.6 extents. Arrival resets yaw. The registered Eye keeps its own +Z direction.')
ax=axes(f,[.052,.204,.392,.53],'World VA   /   sight and finite openings')
ax.add_patch(Rectangle((.5,-6.5),8,8,fill=False,edgecolor=grey))
eye=np.array([3,-3])
for r in (1.5,3):
    ax.add_patch(Circle(eye,r,fill=False,edgecolor='#a3b7c4',ls='--'))
for i,(a,b) in enumerate(zip(m['rooms'],s['rooms'])):
    edge=np.array(a['anchor'])[[0,2]]
    normal=np.array(a['va'][2])[[0,2]]
    color=rust if a['anchor_minus_opening']<0 else green
    ax.plot(*np.array([eye,edge]).T,ls=':',color=grey)
    arrow(ax,eye,eye+4.6*normal,color)
    ax.plot(*np.array(b['face'])[:2,[0,2]].T,color=color,lw=4,solid_capstyle='round')
    ax.scatter(*edge,color=navy,s=20,zorder=4)
    dx,dy=[(6,5),(6,6),(-13,5),(-11,8),(6,-14),(6,-13),(5,-13),(4,6)][i]
    ax.annotate(f'{i+1:02d}',edge,(dx,dy),textcoords='offset points',color=navy,weight='bold')
arrow(ax,eye,eye+[0,2.5],blue)
ax.text(3.11,-.53,'Eye',color=blue,weight='bold')
ax.scatter(*eye,s=38,color=navy,zorder=4)
ax.text(2.84,-3.49,'TWO',ha='right',color=navy,weight='bold')
ax.set(aspect='equal',xlim=(-2.35,9.7),ylim=(-8,2.6),xlabel='X',ylabel='Z')
f.text(.482,.73,'Local VA   /   signed degrees and reference lengths',color=navy,weight='bold',fontsize=13)
cols=[.482,.529,.635,.725,.827,.903]
for x,t in zip(cols,['Face','Yaw','Next Δ','Across Δ','Chord','Arc']):
    f.text(x,.674,t,weight='bold',color=grey)
for i,r in enumerate(m['rooms']):
    vals=[f'{i+1:02d}',f"{r['yaw']:+9.4f}",f"{r['next']['delta']:+8.4f}",f"{r['across']['delta']:+9.4f}",f"{r['across']['chord']:.4f}",f"{r['across']['signed_arc']:+.4f}"]
    for x,v in zip(cols,vals):
        f.text(x,.621-.045*i,v,color=rust if r['anchor_minus_opening']<0 else navy,fontfamily='DejaVu Sans Mono',fontsize=11)
f.text(.482,.225,'Across pairs 01 ↔ 05, 02 ↔ 06, 03 ↔ 07, 04 ↔ 08 use the radius 3 circle.',color=grey)
f.text(.482,.18,'Orange marks faces beyond their perimeter anchor. Dots are the anchors.',color=rust)
save(f,'plan','The eight adjacent turns sum to −360°. None of the four ordinal pairs is antipodal from the off-center Eye.')


f=start('02    /    SECTIONS','FOUR projects. RE-STEP changes the record. NINTH regards.',
        'Separate coordinate systems preserve the Wall view, the acquired Screen and the signed station recurrence.')
ax=axes(f,[.062,.453,.257,.285],'FOUR   /   Wall UV')
ax.add_patch(Rectangle((0,0),1,1,facecolor='#e0f1ed',edgecolor=green,lw=1.7))
w=s['charts']['A']['bearings']['four']
for i,ring in enumerate(w['rims']):
    pts=np.array([x['uv'] for x in ring])
    ax.plot(*pts.T,color=blue if i<2 else rust,lw=1.2)
    inside=np.array([x['inside'] for x in ring])
    ax.scatter(*pts[inside].T,s=12,color=green,zorder=3)
for k in ['structural','finished']:
    ax.scatter(*w[k]['uv'],s=27,color=navy,zorder=5)
ax.set(xlabel='Wall u',ylabel='Wall v')
ax=axes(f,[.385,.453,.256,.285],'NINTH   /   acquired Screen')
for i,(q,c) in enumerate(zip(m['synthetic_sections'],[green,blue])):
    lo,hi=q['screen_y']
    ax.add_patch(Rectangle((i-.305,lo),.61,hi-lo,facecolor=c,alpha=.86))
    ax.text(i,1.365,'Area %.6f'%q['area'],ha='center',fontsize=10,color=c,weight='bold')
ax.axhline(1.63,color=navy,ls='--')
ax.text(.5,1.66,'H  •  simultaneous at t = 1',ha='center',color=navy)
ax.set(xlim=(-.5,1.5),ylim=(1.31,1.74),xticks=[0,1],xticklabels=['A1','A2'],ylabel='World Y   /   detail')
ax=axes(f,[.706,.453,.244,.285],'Helix   /   signed progression')
q=np.arange(17)
ax.axhspan(-1.5,0,facecolor='#e0f1ed')
ax.plot(q,-1+q/8,color=navy,lw=1)
ax.scatter(q,-1+q/8,c=[green]*9+[rust]*8,zorder=3)
ax.set(xlim=(-1,17),ylim=(-1.56,1.25),xlabel='Prepared index',ylabel='World Y',xticks=[0,4,8,12,16])
ax.text(2,-1.37,'Retained Gallery heights',color=green)
for x,t,lines in [(.062,'Prospective view',['The two centers project within the Wall.','Rim samples inside, including closure,','are 8, 33, 6 and 33 of 33.','The same view precedes acquisition.']),
                  (.385,'Conditional finite result',['The colored bands span the full width','of the synthetic Screen. The selected','rays meet VII first. The signed downward','rail direction misses its finite face.']),
                  (.706,'Separate gauge',['Indices 0–8 recover samples 96–0.','The Road has 0.273512 extent above','its chord. No station has been assigned','to that gauge by this comparison.'])]:
    f.text(x,.333,t,weight='bold',color=navy,fontsize=12)
    for j,line in enumerate(lines):
        f.text(x,.29-j*.035,line,color=grey,fontsize=10.5)
save(f,'section','A finite prospective projection supplies no material passage. The post-RE-STEP calculation requires the current signed purchase.')
