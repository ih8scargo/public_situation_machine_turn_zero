"""Four static plates, with data from native.exs and solve.py. No live controls."""
import json, math, sys
from html import escape
from pathlib import Path
import numpy as np
from scipy.spatial import ConvexHull
root=Path(__file__).resolve().parent
out=root if len(sys.argv)==1 else Path(sys.argv[1])
w,r=[json.loads((root/f).read_text()) for f in ('witness.json','dial.json')]
a=np.array
c=a(w['centers']);s=a(w['sections']);h=c[24]
ink='#112f3b'; grey='#46616b'; bg='#f6f5ef';teal='#007469'; blue='#2755a1';gold='#ad5906';red='#b03731';lt='#d7dfdc';white='#ffffff'
def hue(i):return [grey,grey,blue,blue,ink,teal,gold,blue][min(i//4,7)]
def text(x,y,label,sz=20,fill=ink,weight=400,anchor='start',mono=False):
    font='DejaVu Sans Mono' if mono else 'DejaVu Sans'
    put(f'<text x="{x}" y="{y}" font-family="{font}, sans-serif" fill="{fill}" font-weight="{weight}" font-size="{sz}" text-anchor="{anchor}">{escape(str(label))}</text>')
def tag(x,y,v,col=grey):text(x,y,v,16,col,700)
def rect(x,y,W,H,fill=white):
    put(f'<rect x="{x}" y="{y}" width="{W}" height="{H}" rx="10" fill="{fill}"/>')
def path(points,col=ink,lw=2,fill='none',alpha=1,dash='none'):
    coords=' '.join(f'{x:.4f},{y:.4f}' for x,y in points)
    put(f'<polyline points="{coords}" fill="{fill}" fill-opacity="{alpha}" stroke="{col}" stroke-width="{lw}" stroke-linejoin="round" stroke-linecap="round" stroke-dasharray="{dash}"/>')
def line(x,y,u,v,col=lt,lw=2):path([(x,y),(u,v)],col,lw)
def dot(pt,col=ink,rad=6,fill=white,sw=3):
    x,y=pt;put(f'<circle cx="{x}" cy="{y}" r="{rad}" stroke="{col}" fill="{fill}" stroke-width="{sw}"/>')
def start(n,ttl,sub):
    global o,put
    o=[];put=o.append
    put(f'<svg xmlns="http://www.w3.org/2000/svg" width="1440" height="960" viewBox="0 0 1440 960" role="img"><title>{escape(ttl)}</title><desc>{escape(sub)}</desc>')
    rect(0,0,1440,960,bg);rect(40,30,54,49,ink)
    text(67,64,f'0{n}',24,white,700,'middle')
    text(114,68,ttl,39,ink,700)
    text(42,113,sub,20,grey)
    tag(1170,48,'CR–292   /   STATION 26')
    tag(1170,74,'PROJECTIONING-ER MOBS',teal)
def finish(name):
    tag(44,854,'NATIVE   /   11.25°')
    tag(44,887,'INSET X   /   0°')
    for i in range(33):
        x=240+i*35.8;col=hue(i)
        text(x,854,i,16,col,700,'middle',True)
        if i<32:line(x,865,x+35.8,865,col,3)
        if i%4==0:dot((x,865),col,3)
        rec=r['stations'][i]
        text(x,887,round(rec['insetA'][0]),14,grey if rec['insideCanvas'] else red,400,'middle',True)
    text(44,927,'AT REST YELLOW     /     PRETEND     /     TURN ZERO',16,gold,700)
    text(1390,927,'Inset X rounded   /   0–19 extrapolated   /   red beyond 440   /   c957846d4',16,grey,400,'end')
    put('</svg>')
    (out/(name+'.svg')).write_text('\n'.join(o)+'\n')
def stock(arr,fn,col,alpha=.14):
    for lo,hi in zip(arr,arr[1:]):
        pts=a([fn(q) for q in np.vstack((lo[:8],hi[:8]))])
        poly=pts[ConvexHull(pts).vertices]
        path([*poly,poly[0]],col,1,col,alpha)
def xy(center,scale,p):
    return center+scale*a([p[0],-p[2]])
start(1,'One dial, 33 addresses','Read clockwise from A +Z (B +Y). Each colored run is four steps. The historical approach and exit have their own addresses.')
rect(40,142,714,675);rect(776,142,624,675)
o1=a([396,477])
def plan(p):return xy(o1,188,p-[3,3.6,-3])
line(93,477,699,477);line(396,194,396,763)
for i in range(0,32,4):
    cc=hue(i)
    stock(s[i:i+5],plan,cc,.20)
    path([plan(x) for x in c[i:i+5]],cc,3)
    path([o1,plan(c[i])],lt,1.5,dash='4 6')
for i in range(32):
    v=plan(c[i]);k=(v-o1)/np.linalg.norm(v-o1)
    dot(v,hue(i),5 if i%4 else 8,white)
    p=o1+276*k
    if i==0:
        text(p[0],p[1]+5,'32 | 0',19,ink,700,'middle')
        dot(v,blue,11,'none',2)
    else:text(p[0],p[1]+6,str(i),18,hue(i),700,'middle')
rect(295,441,202,85,bg)
text(396,474,'R = 1.30',23,ink,700,'middle')
text(396,505,'32 × 11.25°',18,grey,400,'middle')
tag(62,177,'PLAN     /     +Z ↑');tag(663,177,'+X →')
tag(65,799,'20–24   SIX',teal);tag(261,799,'24–28   SEVENTH',gold);tag(537,799,'28–32   EIGHT',blue)
tag(805,180,'UNWRAPPED    /    LENGTH IN EX-TENTS')
for x,b in [(805,'Route'),(946,'Angle'),(1050,'Arc'),(1220,'Chords')]:text(x,221,b,18,grey,700)
for i,z in enumerate(r['spans']):
    y=257+i*38
    if i in [0,1,3]:rect(796,y-24,584,34,'#e3f2ef')
    for x,b in [(805,f"{z['start']} → {z['stop']}"),(946,str(int(z['angle']))+'°'),(1050,"%.8f"%float(z['arc'])),(1220,"%.8f"%float(z['chord']))]:
        text(x,y,b,19,teal if i in [0,1,3] else ink,400,mono=True)
line(805,551,1372,551)
text(805,590,'Two 135° runs reach 24.',26,teal,700)
text(805,625,'0 → 20 reaches 225°. Add 45° to reach 24.',20)
text(805,657,'32 returns to the ideal place of 0 at a new phase.',20)
text(805,689,'Stored X at 32 is 2.9999999999999996.',19,ink,400,mono=True)
tag(805,740,'SEPARATE RETURN   /   HISTORICAL V7')
text(805,775,'2 approach points   →   0 … 32   →   3 exit points',20,grey)
finish('dial')
start(2,'What turns about 24?','The same directed trial in two views. Gold follows 24–28 only. Fixed SIX, the Return Arc, post, Eye and EIGHT retain their sources.')
rect(40,142,660,674);rect(718,142,682,674)
tag(68,180,'PLAN    /    +Z ↑    +X →');tag(747,180,'UPRIGHT    /    A +Y = B −Z ↑    +X →')
def spin(arr,deg):
    u=math.radians(deg);v,t=math.cos(u),math.sin(u)
    return h+(arr-h)@a([[1,0,0],[0,v,-t],[0,t,v]])
def top(p):return xy(a([159,423]),155,p-h)
def up(p):return a([858,545])+322*a([p[0]-h[0],h[1]-p[1]])
for fn in (top,up):
    for first,col in [(20,teal),(28,blue)]:
        stock(s[first:first+5],fn,col,.18)
        path([fn(x) for x in c[first:first+5]],col,3)
        for i in range(first,first+5):dot(fn(c[i]),col,5)
    for m in (0,1,2):
        idx=r['journey'][m];pp=[fn(x) for x in a(idx['A'])]
        if (fn==top and m==0) or (fn==up and m==2):stock(spin(s[24:29],m*45),fn,gold)
        path(pp,gold,3 if m==2 else 2,dash=['4 5','10 5','none'][m])
        for x in pp:dot(x,gold,4)
    dot(fn(h),red,8)
for i in range(20,33):
    x,y=top(c[i])
    text(x-24 if i<=28 else x,y+(6 if i<=28 else -22),i,17,red if i==24 else hue(i),700,'middle')
for i,(x,y) in enumerate(map(up,a(r['journey'][2]['A']))):
    text(x-27,y+6,i+24,18,red if i==0 else gold,700,'end')
for m,b,delta in [(2,'90° · trial 28',0),(1,'45°',0),(0,'0° · fixed 28',44)]:
    x,y=up(a(r['journey'][m]['A'][-1]));text(x+22,y+6+delta,b,19,blue if m==0 else gold,700)
text(1276,590,'32',18,blue,700,'middle')
text(321,327,'28 stays with EIGHT',20,blue,700)
path([(302,322),(264,322),top(c[28])],blue,1.5)
text(321,377,'At 90° the raised run',19)
text(321,404,'lies along +X in plan.',19)
path([(310,399),(271,399),top(a(r['journey'][2]['A'][-1]))],gold,2)
text(321,473,'H stays at the original 24.',19,red,700)
text(321,508,'A +Z turns toward A +Y.',19)
text(321,542,'The two 28s separate by',19)
text(321,573,'1.30 in the ideal trial.',19)
line(66,616,670,616);line(745,616,1371,616)
tag(67,653,'SCISSORS   /   20 … 32   /   52 − i')
for i in (25,26,27):
    rr=r['stations'][i]['scissors']
    text(68,691+(i-25)*42,f"{i} ↔ {rr['reciprocal']}       {rr['here']}  +  {rr['across']}   =   1.4300",20,teal if i==26 else ink,400,mono=True)
tag(748,653,'QUARTER   /   24 … 32   /   56 − i')
text(748,699,'24 ↔ 32     25 ↔ 31     26 ↔ 30     27 ↔ 29     28 ↔ 28',19,blue,700)
text(748,739,'At 90° the rise of 26 is 0.49748846207461694.',19)
text(748,776,'The ideal gap to .50 is ≈ 0.0025115379253833.',19)
finish('quarter')
start(3,'The center stays. The walls meet.','Two finite sections through the original 24. Preserve the interference FOR Particularizing. The directed HALF remains a separate trial.')
rect(40,142,424,672);rect(480,142,460,672);rect(956,142,444,672)
tag(65,183,'01    /    ORIGINAL 24   •   X, Y')
tag(504,183,'02    /    SAME CUT AT 90°   •   Z, Y')
tag(979,183,'03    /    FREE TRIAL   •   MAGNIFIED')
def end(q):return a([252,389])+2930*a([q[0]-h[0],h[1]-q[1]])
for j in range(8):
    k=(j+1)%8
    path([end(q) for q in s[24,[j,k,k+8,j+8,j]]],teal,2,teal,.22)
xx=end(h+[.045,0,0])[0]
path([(xx,207),(xx,568)],red,2,dash='5 5')
dot(end(h),red,6);text(252,364,'24',20,red,700,'middle')
text(252,434,'bore',18,grey,400,'middle')
text(252,605,'X = Hₓ + .045',21,red,700,'middle')
line(66,630,434,630);text(65,675,'Eight finite sectors',22,ink,700)
text(65,713,'Vertex radii .035 and .055.',19)
text(65,750,'The center sits in the opening.',19)
text(65,784,'The dashed cut meets the wall.',19)
def section(row):
    # Intersect convex cell edges with the exact cut plane and clip the view to ±.038.
    x=h[0]+.045;pts=[]
    for tri in ConvexHull(row).simplices:
        for u,v in zip(row[tri],row[np.roll(tri,1)]):
            if (u[0]-x)*(v[0]-x)<0:
                p=u+(v-u)*(x-u[0])/(v[0]-u[0])
                pts.append([p[2]-h[2],p[1]-h[1]])
    if not pts:return []
    poly=a(pts)[ConvexHull(pts).vertices]
    for dim in [0,1]:
        for sign in [-1,1]:
            buf=[]
            for u,v in zip(poly,np.roll(poly,-1,axis=0)):
                b,d=sign*u[dim]-.038,sign*v[dim]-.038
                if b<=0:buf.append(u)
                if b*d<0:buf.append(u+(v-u)*b/(b-d))
            poly=a(buf)
    return [a([710,389])+4730*p*[1,-1] for p in poly]
for x in [530,620,710,800,890]:
    line(x,209,x,569,lt,1);line(530,x-321,890,x-321,lt,1)
for block,theta,col in [(23,0,teal),(24,90,gold)]:
    for j in range(8):
        poly=section(spin(a(w['faces'])[(block-20)*8+j],theta))
        if poly:path([*poly,poly[0]],col,2,col,.48)
pt=r['sectionTrials'][-1]['joint24']['witness']
pt2=(710+(pt[2]-h[2])*4730,389-(pt[1]-h[1])*4730)
path([pt2,(832,282),(884,282)],red,2)
dot(pt2,red,6,white,4)
text(892,263,'inside both',18,red,700,'end')
tag(605,558,'+Y ↑');tag(842,552,'+Z →')
text(529,605,'23 / 4',19,teal,700);text(889,605,'24 / 4',19,gold,700,'end')
line(506,630,915,630)
text(505,675,'One point in both solids',22,red,700)
text(505,713,'Center at H in the Y–Z view.',18)
text(505,750,'Interior depth ≈ .001414 in each.',19)
text(505,784,'Keep the refusal at this address.',19)
text(979,232,'P − Q    /    .005 EX-TENT',21,ink,700)
for y,cap in [(293,'0°     A −Y'),(403,'90°   A +Z  =  B +Y')]:
    text(979,y,cap,18,grey,700)
line(1265,267,1265,363,gold,4);dot((1265,267),teal);dot((1265,363),gold)
text(1287,274,'Q',20,teal,700);text(1287,369,'P',20,gold,700)
line(1055,467,1305,467,gold,4)
for x,t,col in [(1055,'other',grey),(1180,'Q',teal),(1305,'P',gold)]:
    dot((x,467),col);text(x,503,t,18,col,700,'middle')
line(979,532,1375,532);tag(979,571,'P AT 90°   /   FINITE MISSES')
for j,(k,cap) in enumerate(zip(('first','annulus','fixed','moving'),('28 / 0 / face 0','28 annulus','Fixed EIGHT','Moving SEVEN'))):
    text(979,616+40*j,cap,18,grey);text(1374,616+40*j,"%.9f"%r['finite'][6][k]['gap'],19,ink,400,'end',True)
text(979,784,'No receipt. Keep .01 available.',19,red,700)
finish('section')
start(4,'Through the EYE BAR, back to HERE','The inset discards depth. Keep the selected face, original Line, point, datum and authority when the drawn positions coincide.')
rect(40,142,669,672);rect(725,142,675,672)
tag(68,181,'SEVENTH INSET   /   REST AND 90° SUPERIMPOSED')
rect(69,209,610,247,ink)
def inset(q):return a([81,212])+1.22*a(q)
for lo,hi,col in [(20,24,'#83dbca'),(24,28,'#d6b479'),(28,32,'#90b9f5')]:
    pts=[inset(q['insetA']) for q in r['stations'][lo:hi+1]]
    path(pts,col,4)
    for pt in pts:dot(pt,col,4,ink,2)
trial=[inset(x) for x in r['journey'][2]['inset']]
path(trial,'#ffd086',3)
for pt in trial:dot(pt,'#ffd086',4,ink,2)
for pt,dx,dy,cap in [(trial[2],35,4,'26 rises'),(trial[-1],24,6,'28 trial'),(inset(r['stations'][22]['insetA']),-108,-20,'22 / 26'),(trial[0],-45,34,'24'),(inset(r['stations'][28]['insetA']),16,34,'20 / 28'),(inset(r['stations'][32]['insetA']),12,7,'32')]:
    x,y=pt;line(x,y,x+dx*.74,y+dy*.74,white,1)
    text(x+dx,y+dy,cap,17,white,700)
text(67,498,'Regard fixed SIX aims at 22.',24,ink,700)
text(67,536,'Resting 26 has the same canvas X and UP.',19)
text(67,570,'Depth difference along A +Z',19,grey)
for j,(i,k,d) in enumerate(r['sharedPixels']):
    y=610+j*38
    text(68,y,f'{i}  /  {k}',18,ink,700,mono=True)
    line(200,y-7,200+165*d,y-7,teal,7)
    text(668,y,f'{d:.6f}',18,teal,400,'end',True)
text(68,785,'An inset mark cannot identify the receiving face.',19,red,700)
tag(750,181,'EYE BAR    /    A +X RIGHT, A +Y UP')
bar=w['eyeBar']
def view(q):return a([764,259])+213*a([q[0]-1.8,1.63-q[1]])
v0,v1=map(view,bar['ordered_bar']);eye=view(bar['eye']);head=view(bar['head'])
path([v0,v1],blue,6)
for v in [v0,v1,eye]:dot(v,blue)
for v,label in [(v0,'1.8'),(eye,'Eye   3.0'),(v1,'4.2')]:text(v[0],v[1]-19,label,18,blue,700,'middle')
path([v1,head],red,2,dash='5 5');dot(head,red)
text(754,314,'Z = −3     /     Y = 1.63',19,grey)
text(754,355,'Eye to Monitor',20,ink,700)
text(754,391,'1.99 stock    •    2.00 nominal',19,ink)
text(754,427,'Projected COB comparison    2.51',19,ink)
text(754,468,'3D miss to finite Bar    1.138165426',19,red,700)
text(1268,508,'Head',18,red,700,'end')
line(752,537,1370,537)
tag(750,574,'ROOMING/01    /    LOCAL A    /    FACE COORDINATES')
own=w['owners']['local-a'];origin=a(own['face']['origin']);u,v,_=a(own['face']['basis'])
def local(q):
    d=a(q)-origin
    return a([756,783])+862*a([d@u,-d@v])
four=[local(q) for q in own['face']['four']]
path([*four,four[0]],grey,2,bg)
path([local(q) for q in own['line']],blue,4)
dot(local(own['reference']),teal,6)
dot(local(own['point']),gold,7,gold)
for j,(label,col) in enumerate([('Prepared Line',blue),('Reference',teal),('Elected point',gold)]):
    dot((1060,624+39*j),col,5,col);text(1081,631+39*j,label,19,col,700)
text(1050,753,'Door → original datum',19,ink)
text(1050,783,'HELD for owner proof',19,red,700)
finish('return')
