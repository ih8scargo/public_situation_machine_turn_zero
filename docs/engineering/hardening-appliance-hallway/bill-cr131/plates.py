"""Render the three evidence plates from the measured witness."""
import json
from pathlib import Path
import matplotlib as mpl
mpl.use('Agg')
import matplotlib.pyplot as plt
import numpy as np

root=Path(__file__).resolve().parent
data=json.loads((root/'witness.json').read_text())
ink,green,red,grey,pale='#122c42','#087966','#b33e1e','#506479','#e5eef3'
mpl.rcParams.update({'svg.fonttype':'none','svg.hashsalt':'cr131','text.color':ink,
                     'font.size':11,'axes.edgecolor':pale,'axes.labelcolor':grey,
                     'xtick.color':grey,'ytick.color':grey})


def sheet(no,title,sub):
    f=plt.figure(figsize=(12,6.6))
    f.text(.05,.925,'BILL GREEN XX    /    CR-131     •     '+no+'    /    ISOLATED COMPARISON',color=green,weight='bold')
    f.text(.05,.84,title,fontsize=22,weight='bold')
    f.text(.05,.787,sub,color=grey,fontsize=12)
    return f


def save(f,key,caption):
    f.text(.05,.055,caption,color=grey)
    f.savefig(root/(key+'.svg'),metadata={'Date':None})
    path=root/(key+'.svg')
    path.write_text('\n'.join(line.rstrip() for line in path.read_text().splitlines())+'\n')
    plt.close(f)


r=data['retention']
f=sheet('01','What crosses the reference boundary?',
        'Each filled cell requires a fresh evaluation. Every event also rechecks the current scope.')
ax=f.add_axes([.2,.21,.53,.48])
names=r['changed'][0]
for i,changes in enumerate(r['changed']):
    for j,key in enumerate(names):
        ax.barh(j,.94,left=i-.47,height=.84,color=green if key in changes else pale)
        ax.text(i,j,'read' if key in changes else 'retain',color='white' if key in changes else grey,
                ha='center',va='center',size=10)
ax.set(xticks=range(5),xticklabels=['AT REST','Pulse','Staging','Excursion','TURN 2'],
       yticks=range(8),yticklabels=['Rail • 169','Bar','Glass gap','Registration','Preview','Clock','Wave','Status'],
       ylim=(7.5,-.5),xlim=(-.5,4.5))
ax.tick_params(length=0,pad=8)
ax.xaxis.tick_top()
ax.spines[:].set_visible(False)
for i,c in enumerate(r['selective']['byEvent']):
    ax.text(i,8,f'{c:,} B',ha='center',color=green,weight='bold')
for i,(label,k) in enumerate([('Full','full'),('Retained','selective'),('One loss','lost')]):
    y=.65-i*.18
    f.text(.77,y,label,color=grey)
    f.text(.77,y-.062,f"{r[k]['bytes']:,} B",weight='bold',fontsize=18)
    f.text(.77,y-.105,f"{r[k]['nodes']} evaluations",color=grey)
save(f,'retention','One comparison sequence   /   Compact JSON before transport   /   A missing base requires full recovery under current authority.')

s=data['stage']
f=sheet('02','One Stage, three independent HEREs',
        'Plan view in trial units. The wall stands at z = 0. Each source also has a height, retained in the ray calculation.')
ax=f.add_axes([.06,.17,.55,.55])
for lo,hi,z,label in [(-.45,.45,0,'Wall'),(-.19,.19,1,'Mask'),(-2,2,2,'Ending line')]:
    ax.plot([lo,hi],[z,z],color=ink,lw=4)
    ax.text(lo-.12,z,label,ha='right',va='center',size=10)
ax.plot([-1.4,1.4],[2,2],color='#70cbba',lw=3)
for k,seat in {**s['seats'],'B′':s['moved']}.items():
    ax.scatter(seat[0],seat[2],color=ink,s=44)
    ax.text(seat[0],seat[2]+.44,k,ha='center',weight='bold')
    view=s['newB'] if k=='B′' else s['views'][k]
    for src,row in zip(s['scene']['emitters'],view):
        ok=row['light']=='visible'
        ax.plot([src[0],seat[0]],[0,seat[2]],color=green if ok else red,
                ls='-' if ok else '--',alpha=.85,lw=1.6)
        ax.scatter(src[0],0,color=ink,s=40)
ax.set(ylim=(5.8,-.5),xlim=(-3.7,4),xticks=[],yticks=[])
ax.spines[:].set_visible(False)
f.text(.64,.66,'HERE        Source 1      Source 2',weight='bold')
for i,(k,rows) in enumerate({**s['views'],'B′':s['newB']}.items()):
    y=.59-i*.065
    f.text(.65,y,k,weight='bold')
    for j,row in enumerate(rows):
        f.text(.73+.11*j,y,row['light'],color=green if row['light']=='visible' else red)
f.text(.64,.265,'B moves to B′. Only B needs new rays.\nA and C keep their original views.\nThe dashed paths fail a visual test.\nAcoustic pressure remains unknown.',linespacing=1.5,color=grey)
save(f,'stage','Signed ray checks   /   Two independent emitters   /   Aperture in mint   /   This comparison supplies no installed mounting.')

v=data['voice']
f=sheet('03','One finite Bar, four independent readings',
        'Generated PCM at 48 kHz. The reference changes before the TURN. No Human samples enter the comparison.')
t=np.arange(11520)/48
freq=np.repeat(v['frequencies'],3840)
wave=np.sin(2*np.pi*t/1000*freq)
for i,(label,values,levels) in enumerate([('A turn',[1]*8+[2]*4,[1,2]),('Direction in B',[r['outgoing'][0] for r in v['timeline']],[-1,1]),
                    ('Source Hz',v['frequencies'],[360,1517]),('PCM / 10,500',wave,[-1,1])]):
    ax=f.add_axes([.2,.61-i*.14,.74,.102])
    if i==3:
        ax.plot(t,wave,color=ink,lw=.42)
    else:
        ax.stairs(values,np.linspace(0,240,len(values)+1),baseline=None,color=green,lw=2.5)
    for x in [80,160]:
        ax.axvline(x,color=red,ls='--',lw=1)
    ax.set(xlim=(0,240),yticks=levels,xticks=[] if i<3 else range(0,241,40))
    ax.set_ylim(min(levels)-.2*np.ptp(levels),max(levels)+.2*np.ptp(levels))
    ax.spines[['top','right']].set_visible(False)
    f.text(.05,.65-i*.14,label,weight='bold',size=10)
f.text(.446,.73,'New station',ha='center',color=red)
f.text(.693,.73,'A acquires',ha='center',color=red)
save(f,'voice','Local milliseconds   /   12 × 960 samples   /   B stays at TURN 0   /   The new A occurrence requires fresh scope.')
