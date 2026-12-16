"""Plot the native readout with the seated Human's left on the page left."""
import json
from pathlib import Path
import matplotlib as mpl
mpl.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle, Polygon

root=Path(__file__).parent
w=json.loads((root/'witness.json').read_text())
a=w['a']
world=json.loads(Path('docs/architecture/inspectioning/one-working-machine/operating-witness.json').read_text())
(x0,bottom,z0),(x1,top,z1)=world['route']['stock']['cb:seat']['bounds']
(xl,yl,zl),(xh,yh,zh)=a['axle']
ink,green,red,grey,pale='#122c42','#087966','#b33e1e','#536779','#dbe9f1'
mpl.rcParams.update({'svg.fonttype':'none','svg.hashsalt':'bill134','text.color':ink,'font.size':10,
                     'axes.labelcolor':grey,'xtick.color':grey,'ytick.color':grey,'axes.edgecolor':pale})
fig=plt.figure(figsize=(13,7.5))
fig.text(.06,.94,'CR-134     /     BILL GREEN XX       •       SIGNED WORLD A       /       NATIVE EXTENTS',color=green,weight='bold')
fig.text(.06,.865,'The XT tunnel reservation and the sacral pin',fontsize=23,weight='bold')
fig.text(.06,.818,'The Seat stays fixed. Hip landmarks move about the sacral pin. Dashed lines show comparisons only.',size=12,color=grey)
plan=fig.add_axes([.065,.20,.425,.51])
side=fig.add_axes([.565,.20,.36,.51])
fig.text(.065,.747,'01    Seat plan   /   +X toward XT, −Z rearward',size=13,weight='bold')
fig.text(.565,.747,'02    Side projection   /   looking along X',size=13,weight='bold')
plan.add_patch(Rectangle((x0,z0),x1-x0,z1-z0,facecolor='#f4f8fa',edgecolor=ink))
for pts in w['patches'].values():
    plan.add_patch(Polygon([(x,z) for x,y,z in pts],facecolor=pale,edgecolor=grey,linestyle=':'))
for k,corner,neutral in [('left','xt','Lhip'),('right','yt','Rhip')]:
    x,y,z=a[k]
    c=a[corner]
    q=w['neutral'][neutral]
    plan.plot([x,c[0]],[z,c[2]],ls='--',color=grey,lw=1)
    plan.scatter(q[0],q[2],marker='x',color=grey,zorder=4)
    plan.scatter(x,z,color=ink,zorder=5,s=40)
    plan.scatter(c[0],c[2],color=green,s=60,zorder=5)
    plan.text(c[0],z0-.027,corner.upper(),ha='center',color=green,weight='bold')
    plan.text(x,z+.143,k+' hip',ha='center',weight='bold')
pin=a['from']
plan.scatter(pin[0],pin[2],marker='D',s=52,color=red,zorder=5)
plan.annotate('',xy=(x1,z0),xytext=(pin[0],pin[2]),arrowprops=dict(arrowstyle='->',color=green,lw=2))
plan.text(3.0,-3.135,'Sacral',ha='center',color=red,weight='bold')
plan.plot([3,3],[z1,pin[2]],color=red,ls=':',lw=1.3)
plan.text(2.98,-2.83,'¾ depth',color=red)
plan.text(3.175,-3.2625,f"{w['offset_length']:.6f}",rotation=-26,va='center',backgroundcolor='#f4f8fa',ha='center',color=green)
plan.set(xlim=(x1+.07,x0-.07),ylim=(z1+.04,z0-.08),xlabel='World X    •    XT is positive u',ylabel='World Z')
side.add_patch(Rectangle((z0,bottom),z1-z0,top-bottom,facecolor=pale,edgecolor=ink))
side.add_patch(Rectangle((zl,yl),zh-zl,yh-yl,facecolor=pale,edgecolor=ink))
side.plot([pin[2],a['foot'][2]],[pin[1],a['foot'][1]],ls='--',color=red,lw=1.1)
side.text(-2.9,.47,'Square axle',weight='bold')
side.text(-2.9,.37,'0 → 0.94',color=grey)
for p,label,col,dx,dy in [(a['xt'],'XT',green,-18,15),(pin,'Sacral',red,0,18),
    (a['seat'],'ONE',ink,35,-18),(a['foot'],'Foot',ink,26,0),
    (w['zeros'][0]['lower'],'Lower ZERO',ink,19,-8),(w['zeros'][0]['upper'],'Eye',ink,-38,5)]:
    side.scatter(p[2],p[1],color=col,s=40,zorder=5)
    side.annotate(label,(p[2],p[1]),xytext=(dx,dy),textcoords='offset points',color=col,weight='bold')
side.text(-3.4,.77,'0.10 stock gap',color=red)
side.annotate('',xy=(-3.03,.99),xytext=(-3.23,.82),arrowprops=dict(arrowstyle='->',color=red))
side.set(xlim=(-3.45,-2.54),ylim=(-.08,1.79),xlabel='World Z    •    rear to front',ylabel='World Y')
for ax in [plan,side]:
    if ax is plan: ax.set_aspect('equal',adjustable='box')
    ax.set_axisbelow(True)
    ax.grid(color=pale,lw=.6)
fig.text(.06,.075,'Filled circles show civic hips in plan. Crosses and shaded patches preserve the older synthetic witness. No loaded contact is inferred.',color=grey)
fig.text(.06,.035,'Seat-local offset   (+0.350, +0.175, 0)          World A   (+0.350, 0, −0.175)          Reciprocal B   (+0.350, −0.175, 0)',weight='bold')
path=root/'plan-section.svg'
fig.savefig(path,metadata={'Date':None})
path.write_text('\n'.join(row.rstrip() for row in path.read_text().splitlines())+'\n')
