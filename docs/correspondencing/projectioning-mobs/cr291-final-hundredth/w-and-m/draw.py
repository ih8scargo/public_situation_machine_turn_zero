"""One graphic. Run under Python 3 from the CR-291 Station 26 documentary tree."""
import json, math, pathlib, sys, html
from math import hypot,sqrt,cos,sin,pi
path=pathlib.Path(__file__).resolve().parent
w=json.loads((path.parent/'witness.json').read_text())
s=w['extension']
diff=lambda a,b: [i-j for i,j in zip(a,b)]
dot=lambda a,b: sum(i*j for i,j in zip(a,b))
unit=lambda a: [x/hypot(*a) for x in a]
mid=lambda a:[sum(x)/len(x) for x in zip(*a)]
def same(x,y):
    assert max(abs(v) for v in diff(x,y))<1e-9
X=s['hips']['left'];Y=s['hips']['right'];S=w['here'][2]
pan=w['stock']['cb:seat'];front=pan[1][2];rear=pan[0][2]
P=[mid(w['stock']['cb:monitor'])[0],mid(s['patches']['L']+s['patches']['R'])[1],rear+(front-rear)*.25]
W=mid(s['wedge']['seam'])
V=unit(diff(W,P));N=s['square']['normal']
same(P,[3,1.10,-3.175]); same(S,[3,1,-3]);same(diff(P,S),[0,.10,-.175])
same([front-P[2],P[2]-rear],[.525,.175]); same(W,[3,2.4,-1])
same(V,s['square']['v']);same([dot(V,N)],[0])
dy=diff(Y,X);v=dot(dy,V);n=dot(dy,N);same([dy[1],v,n,hypot(*dy)],[0,.052168564059,.031181210702,.35])
same([dot(diff(X,Y),V)],[-v])
for a in [X,Y,P,S,W]:
    dx,h,k=diff(a,P)
    b=(a[0]+3,a[2]+5.02,.4-a[1]);same([b[0]-3,.4-b[2],b[1]-5.02],a)
    local=[dx,dot(diff(a,P),V),dot(diff(a,P),N)]
    same([P[i]+x*local[0]+V[i]*local[1]+N[i]*local[2] for i,x in enumerate([1,0,0])],a)
print('P, S, seam, V, N, signed inverse and named endpoints checked',P,S,W,V,v,n)
# Parallel oblique projection. Page rise is exactly measured along V.
def pr(a):
    x,y,z=diff(a,[3,1.10,-3])
    return 990-1480*x+800*z,707-1386*dot([x,y,z],V)
xt,yt,p,c=map(pr,(X,Y,P,S))
same([(xt[1]-yt[1])/1386],[v])
print('Page locations',xt,yt,p,c)
navy='#112f3b'; ink='#1a4050'; teal='#006b68'; turquoise='#15aa96'; rust='#bd4925';gold='#edab38'; och='#88520f'; pale='#f8f5ea';muted='#4f686b';blue='#334e88';white='#ffffff'
A=[];put=A.append
put('''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1960 1470" width="1960" height="1470" role="img" aria-labelledby="title desc">
<title id="title">W FROM HERE and M FROM OVER ACROSS · YT UP OVER XT</title>
<desc id="desc">One oblique drawing of a .70 Seat Pan. The reliable Seat ONE is fixed. The sacral point sits .175 rearward and .10 up from it. The civic hips have equal World Y 1.18. In the inclined HERE frame YT is .052168564 above XT. W and M mark two ways of regarding the same points before twist. No material attachment is asserted.</desc>
<defs>
<linearGradient id="pan" x2=".87" y2="1"><stop stop-color="#faf9ec"/><stop offset=".43" stop-color="#e2eee3"/><stop offset="1" stop-color="#9fcfc5"/></linearGradient>
<linearGradient id="cut"><stop stop-color="#639991"/><stop offset=".29" stop-color="#b0d4c8"/><stop offset=".75" stop-color="#84b5ac"/><stop offset="1" stop-color="#57918d"/></linearGradient>
<linearGradient id="axle" x2="0" y2="1"><stop stop-color="#274555" stop-opacity=".19"/><stop offset="1" stop-color="#254553" stop-opacity=".06"/></linearGradient>
<linearGradient id="axis"><stop stop-color="#b04120"/><stop offset=".65" stop-color="#cf5a29"/><stop offset="1" stop-color="#df7933"/></linearGradient>
<radialGradient id="dot" cx=".32" cy=".22" r=".8"><stop stop-color="#fffde1"/><stop offset=".28" stop-color="#ffcd65"/><stop offset=".78" stop-color="#ed9629"/><stop offset="1" stop-color="#b15422"/></radialGradient>
<pattern id="h" width="12" height="12" patternUnits="userSpaceOnUse"><path d="M-2 2L2 -2M0 12L12 0M10 14L14 10" stroke="#185e62" stroke-width="1.4" opacity=".44"/></pattern>
<pattern id="grid" width="39" height="39" patternUnits="userSpaceOnUse"><circle cx="1.8" cy="1.8" r="1.45" fill="#264c50" opacity=".14"/></pattern>
</defs>''')
def xy(t):return '%.3f,%.3f'%tuple(t)
def point(p,d):return (p[0]+d[0],p[1]+d[1])
def line(a,b,col=navy,w=2,dash='',op=1):
    put(f'<line x1="{a[0]:.3f}" y1="{a[1]:.3f}" x2="{b[0]:.3f}" y2="{b[1]:.3f}" stroke="{col}" stroke-width="{w}" stroke-dasharray="{dash or "none"}" opacity="{op}"/>')
def poly(t,fill='none',col='none',w=1,op=1,close=True):
    typ='polygon' if close else 'polyline'
    put(f'<{typ} points="{" ".join(xy(q) for q in t)}" fill="{fill}" stroke="{col}" stroke-width="{w}" opacity="{op}" stroke-linejoin="round"/>')
def join(t,col=navy,w=2):poly(t,'none',col,w,1,False)
def circle(t,r,fill='none',col='none',w=1,op=1):
    put(f'<circle cx="{t[0]:.3f}" cy="{t[1]:.3f}" r="{r}" fill="{fill}" stroke="{col}" stroke-width="{w}" opacity="{op}"/>')
def rect(x,y,w,h,color,op=1):put(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{color}" opacity="{op}"/>')
def label(x,y,t,size=25,col=navy,weight=400,align='start',spacing=0,serif=False,halo=None):
    f='Liberation Serif,Georgia,serif' if serif else 'Liberation Sans,Arial,sans-serif'
    bg=f' stroke="{halo}" stroke-width="7" paint-order="stroke" stroke-linejoin="round"' if halo else ''
    put(f'<text x="{x}" y="{y}" fill="{col}" font-family="{f}" font-size="{size}" font-weight="{weight}" text-anchor="{align}" letter-spacing="{spacing}"{bg}>{html.escape(t)}</text>')
def cap(x,y,t,col=navy,sz=20,anchor='start'):label(x,y,t,sz,col,700,anchor,2.1)
def marker(a,b,col,k=17):
    u=unit(diff(b,a));v=[u[1],-u[0]]
    pts=[(b[0]-k*u[0]+t*k*v[0],b[1]-k*u[1]+t*k*v[1]) for t in [.4,-.4]]
    poly([pts[0],b,pts[1]],col)
def arrow(a,b,col,w=3,k=16):
    line(a,b,col,w);marker(a,b,col,k)
def group(x,y,angle):put(f'<g transform="translate({x:.4f},{y:.4f}) rotate({angle:.4f})">')
def end():put('</g>')
def eye(q,d,col):
    group(*q,d)
    put(f'<path d="M-46,0 Q0,-49 46,0 Q0,49 -46,0Z" fill="{pale}" stroke="{col}" stroke-width="4"/>')
    circle((0,0),18,col);circle((0,0),8,pale);circle((0,0),4,col)
    for i in [-1,1]:line((i*51,0),(i*65,0),col,2)
    end()
def bead(q,col,r):
    circle(q,r+9,pale,navy,2)
    circle(q,r,col,navy,3)
    circle(q,r-7,'none',white,1.6,.75)
    circle(q,4,navy)
def face(y,left=2.65,right=3.35,zfront=front,zrear=rear):
    return [pr([x,y,z]) for x,z in [(right,zfront),(left,zfront),(left,zrear),(right,zrear)]]
rect(0,0,1960,1470,pale)
rect(62,116,1836,1196,'url(#grid)')
for x in [62,1898]:
    for y in [55,1418]:
        line((x-13,y),(x+13,y),ink,1.6);line((x,y-13),(x,y+13),ink,1.6)
line((94,56),(1866,56),navy,2)
cap(94,99,'PROJECTIONING-ER MOBS     /     STATION 26',ink,19)
cap(980,99,'ONE CONJOINT AT REST DIORAMA',teal,20,'middle')
rect(1510,74,17,17,gold)
cap(1866,90,'AT REST YELLOW   ·   TURN ZERO',navy,17,'end')
label(93,217,'YT UP OVER XT',81,navy,700,'start',-1.7,True)
label(97,268,'One Seat, regarded from both sides',32,teal,400,'start',0,True)
line((97,306),(227,306),rust,5)
label(96,354,'Both hips stand at World Y = 1.18.',25,navy)
label(96,389,'Read UP along inclined HERE.',25,navy)
# Pan and transparent central reference. Camera looks through the cut to the reliable Seat.
a,b,e,f=face(1.10);a0,b0,e0,f0=face(1.04)
poly([point(t,(8,14)) for t in [a,b,b0,e0,f0,f]],'#37655c',op=.085)
poly([f,e,e0,f0],'url(#cut)',ink,2.5)
poly([b,e,e0,b0],'#598787',ink,2)
poly([b,e,e0,b0],'url(#h)')
poly([a,b,e,f],'url(#pan)',ink,3)
for i in range(1,14):
    zz=rear+i*.05;xx=2.65+i*.05
    for l,r in [([xx,1.1,rear],[xx,1.1,front]),([2.65,1.1,zz],[3.35,1.1,zz])]:
        line(pr(l),pr(r),'#46817a',1.1 if i%2 else 1.5,'',.26 if i!=7 else .55)
poly([pr([x,1.1,z]) for x,z in [(3.34,front-.01),(2.66,front-.01),(2.66,rear+.01),(3.34,rear+.01)]],'none',white,2.4,.69)
line(f,e,ink,3)
line(point(f,(0,6)),point(e,(0,6)),white,2,'',.63)
# The .12 axle is cropped and seen through the Pan. Only its filed top reaches .94.
top=face(.94,2.94,3.06,-2.94,-3.06);bot=face(.39,2.94,3.06,-2.94,-3.06)
for i in [1,2]:
    j=(i+1)%4
    poly([top[i],top[j],bot[j],bot[i]],'url(#axle)',ink,1.2,.84)
poly(top,'#739f9c',ink,2,.6)
for i in range(4):line(top[i],bot[i],ink,1.5,'6 6',.66)
join([(850,1283),(918,1283),(932,1269),(942,1297),(956,1283),(1032,1283)],pale,8)
join([(850,1283),(918,1283),(932,1269),(942,1297),(956,1283),(1032,1283)],ink,2)
line((990,651),(990,1279),ink,2,'12 7 2 7',.72)
# .525 and .175 from the Pan's front and rear edges.
L=hypot(*diff(a,f));rot=math.degrees(math.atan2(a[1]-f[1],a[0]-f[0]))
group(*f,rot)
for t in [0,.25*L,L]:line((t,0),(t,-93),ink,1.8)
for i in range(71):
    tick=20 if i%10==0 else 10 if i%5==0 else 5
    line((i*L/70,0),(i*L/70,-tick),ink,1.35)
for u,z,t in [(0,.25*L,'.175'),(.25*L,L,'.525')]:
    line((u,-66),(z,-66),navy,2)
    marker((z,-66),(u,-66),navy,15);marker((u,-66),(z,-66),navy,15)
    midx=(u+z)/2
    rect(midx-54,-90,108,42,pale)
    label(midx,-55,t,34,navy,700,'middle')
cap(L*.63,-110,'PAN DEPTH   .70',teal,18,'middle')
end()
label(a[0],a[1]-19,'FRONT',19,ink,700,'start',2)
label(f[0]-24,f[1]+31,'REAR',19,ink,700,'end',2)
# Projection of the .175 depth across the entire Pan and to the midpoint above S.
foot=pr([3,1.10,-3])
line(pr([3.35,1.1,P[2]]),p,teal,2.2,'10 7')
line(pr([3,1.1,rear]),foot,teal,2,'8 7')
line(p,foot,navy,4)
line(foot,c,navy,4)
circle(foot,6,pale,navy,2)
line(c,p,navy,2,'4 7',.84)
# Two opposed bearings are on one measured line, with no assumed second support.
d=unit(diff(pr(W),p));angle=math.degrees(math.atan2(d[1],d[0]))+90
def station(t):return point(p,[d[0]*t,d[1]*t])
w_eye,m_eye=station(-353),station(800)
for t0,t1,col in [(-330,-56,teal),(775,55,blue)]:
    line(station(t0),station(t1),pale,14)
    line(station(t0),station(t1),col,5,'16 8')
    for t in ([-242,-74] if t0<0 else [700,356,78]):marker(station(t-(16 if t0<0 else -16)),station(t),col,30)
eye(w_eye,angle,teal);eye(m_eye,angle,blue)
label(m_eye[0]+94,m_eye[1]+39,'M',102,blue,700,'start',0,True)
cap(m_eye[0]+201,m_eye[1]+5,'FROM OVER ACROSS',blue,25)
label(m_eye[0]+201,m_eye[1]+41,'Approaching the same Seat',23,navy)
label(140,w_eye[1]+29,'W',102,teal,700,'start',0,True)
cap(255,w_eye[1]-6,'FROM HERE',teal,25)
label(255,w_eye[1]+30,'Toward the W S-E-A-M',23,navy)
# Thin ordered references. Civic points remain at equal world height.
for m in [xt,yt]:
    down=point(m,(0,.08*1386*V[1]))
    put(f'<ellipse cx="{down[0]}" cy="{down[1]}" rx="26" ry="12" fill="#2a5052" fill-opacity=".12" stroke="{ink}" stroke-width="1.8"/>')
    line(m,down,ink,2.3,'5 4')
    circle(down,4,ink)
for x1,x2 in [(xt,p),(p,yt)]:
    line(x1,x2,pale,8)
    line(x1,x2,ink,3.2,'11 6')
# The copper line is the projected civic baseline, and the ruler reads only its V component.
line(xt,yt,pale,12)
line(xt,yt,'url(#axis)',6)
for z in [xt,yt]:line(z,(1402,z[1]),rust,2.3,'7 7')
line((1375,yt[1]),(1375,xt[1]),rust,3)
for t1,t2 in [(xt,yt),(yt,xt)]:marker((1375,t1[1]),(1375,t2[1]),rust,17)
join([(995,703),(1086,545),(1190,545)],ink,1.9)
label(1090,528,'.10 above S',22,navy,700,'start',0,False,'#dfede3')
for z in [xt,yt]:bead(z,rust,22)
label(xt[0]-45,xt[1]-10,'XT',52,rust,700,'end',0,True)
cap(xt[0]-45,xt[1]+24,'LEFT HIP',navy,18,'end')
label(yt[0],yt[1]-71,'YT',52,rust,700,'middle',0,True)
cap(yt[0],yt[1]-43,'RIGHT HIP',navy,18,'middle')
# The reliable Seat remains a separate target below the Pan.
circle(c,28,pale,navy,3)
circle(c,19,navy)
circle(c,6,pale)
circle(p,42,'none',och,2)
bead(p,'url(#dot)',30)
for dx,dy in ((1,0),(0,1),(-1,0),(0,-1)):
    line(point(p,(dx*34,dy*34)),point(p,(dx*51,dy*51)),navy,2.4)
join([point(c,(26,9)),(1093,867),(1244,867)],navy,2.4)
label(1143,908,'Seat ONE',34,navy,700,'start',0,True)
cap(1143,939,'S   /   RELIABLE',ink,16)
join([point(p,(-28,29)),(742,1021),(457,1021)],och,2.5)
label(456,1005,'P   /   SACRAL PITTONING',21,navy,700,'start',1.3)
label(457,1056,'.175 behind S, .10 UP',25,navy)
# Oblique dimension drawn in page coordinates so its rise is the projected quantity.
join([(1375,(yt[1]+xt[1])/2),(1470,(yt[1]+xt[1])/2),(1515,824),(1831,824)],rust,2.3)
cap(1530,799,'YT UP OVER XT',rust,22)
label(1522,899,'+.052168564',56,rust,700,'start',-1.5,True)
label(1524,940,'EX-TENT along inclined V',25,navy)
label(1524,977,'World rise   0',25,navy)
# Named direction toward the off-sheet midpoint of the W seam.
group(*station(520),angle)
line((-50,42),(-50,-84),teal,3.5)
marker((-50,15),(-50,-84),teal,21)
label(-68,-50,'+V',26,teal,700,'end')
end()
label(958,463,'Inclined HERE',32,navy,400,'end',0,True)
label(958,496,'P toward the W seam',22,teal,400,'end')
# Reliable Seat, axis and inverse reference. Surface and footing stay separate.
join([(1081,1185),(1235,1185),(1335,1092),(1453,1092)],muted,2)
circle((1081,1185),5,ink)
cap(1474,1101,'FIXED AXLE',ink,18)
label(1474,1136,'Seen through the Pan',23,muted)
line((94,1335),(1866,1335),ink,2)
cap(95,1377,'SEAT ONE   →   SACRAL P',teal,18)
label(95,1417,'ΔX  0    ·    ΔY  +.10    ·    ΔZ  −.175',25,navy)
cap(732,1377,'SAME HIP POINTS',teal,18)
label(732,1417,'XT   →   P   →   YT   ·   Before twist',26,navy)
cap(1334,1377,'MATERIAL HOLD',teal,18)
label(1334,1417,'Five W/M stroke mounts remain HELD.',24,navy)
put('</svg>')
(path/'diorama.svg').write_text('\n'.join(A)+'\n')
