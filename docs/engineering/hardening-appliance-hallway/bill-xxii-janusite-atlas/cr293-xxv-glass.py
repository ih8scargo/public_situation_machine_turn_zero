"""Compiled dev checkout 7a75a51b, NumPy. Read only, no saved profile."""
import json,csv,subprocess,math
import numpy as np
from pathlib import Path
f=Path(__file__)
def run(*a):return subprocess.check_output(a,text=True).strip()
assert run('git','rev-parse','HEAD')=='7a75a51ba978f007bf4d8af00d4d7f5c4b7d02b3'
code="""
alias PublicSituationMachineTurnZero.Architecture.{AtRestAgar,AtRestRoomingSequence,EmbodiedRegarding,Computatorium,CardThreshold,TraversalingPurchase}
rooms=for i <- 1..8 do
 r=CardThreshold.gallery_rotation("ROOMING/0"<>to_string(i))
 [r.door,r.regarding.eye,r.regarding.toward,r.bearing,r.own_aperture.table_camera["A"].aimed.render.origin,r.own_aperture.table_camera["A"].aimed.render.target,r.degrees]
end
true=Enum.all?(AtRestRoomingSequence.source_joins().rows,&is_nil(&1.raw_value))
wall=PublicSituationMachineTurnZero.Architecture.AtRestBendingableOne.fold("A",0).numbered_wall
IO.puts Jason.encode!([AtRestAgar.read("A"),AtRestAgar.read("B"),EmbodiedRegarding.read(0,"monitorPlane",nil,"A")["eyeBar"],rooms,Computatorium.registration().inscriptions,TraversalingPurchase.medium()["sacral"],TraversalingPurchase.medium()["soundCup"],wall])
"""
a,b,bar,rooms,ins,sacral,cup,wall=json.loads(run('mix','run','--no-start','--no-compile','-e',code).splitlines()[-1])
v=np.array
norm=np.linalg.norm
def unit(z):return z/norm(z)
def angle(x,y):return math.degrees(math.acos(np.clip(unit(x)@unit(y),-1,1)))
def B(p):return v(p)[...,[0,2,1]]*[1,1,-1]+[3,5.02,.4]
def A(p):return (v(p)-[3,5.02,.4])[...,[0,2,1]]*[1,-1,1]
def check(x,y):np.testing.assert_allclose(x,y,atol=1e-11,rtol=0)
def read(p):return json.loads(Path(p+'.json').read_text())
world=read('docs/architecture/inspectioning/machine-atlas/source-world')
stock={k[3:]:v(d['bounds']) for k,d in world['stock'].items()}
data=[]
def save(name,p,**d):
    p=v(p)
    check(A(B(p)),p)
    data.append(dict(name=name,points=p,B=B(p),back=A(B(p))[::-1],**d))
def sections(o,t):
    hits=[]
    for key,(lo,hi) in stock.items():
        l,r=0.,1.
        for x,u,m,M in zip(o,t-o,lo,hi):
            if abs(u)<1e-12:
                if not m<=x<=M:r=-1
            else:
                i,j=sorted([(m-x)/u,(M-x)/u])
                l,r=max(l,i),min(r,j)
        if l<=r+1e-12:hits.append((l*norm(t-o),key,r*norm(t-o)))
    return sorted(hits)
G,T=v(a['horse'])
X,S,Y=v(a['body']['triangle'])
check(S,sacral)
check(B([X,S,Y]),b['body']['triangle'])
E=v(bar['origin'])
M=v(a['monitor']).mean(0)
N=v([0.,0.,-1.])
check(M,[3,2.4,-1])
print('Horse to Sacral',norm(np.cross(S-G,unit(T-G))),angle(S-G,T-G),angle(S-T,T-G))
save('reverse centers',[G,T,S,M],turns=[angle(T-G,S-T),angle(S-T,M-S)])
print('bends',data[-1]['turns'])
def cut(o,d,i,z):return o+d*((z-o[i])/d[i])
for label,j in [('center',M),('off',M+[.30,.20,0]),('miss',M+[1.35,0,0]),('fixed extension',E+[0,0,2])]:
    for name,o in [('Eye',E),('Seat',T)]:
        d=unit(j-o)
        hits=sections(o,j)
        print(label,name,angle(M-o,d),hits)
        save(label+' '+name,[o,j],direction=d,normal=N,depth=norm(j-o),wedge=angle(M-o,d),hits=hits)
    if label=='miss':continue
    i=unit(j-E)
    mirror=i-2*(i@N)*N
    check(mirror-2*(mirror@N)*N,i)
    toward=unit(S-j)
    for key,d in [('mirror',mirror),('aimed',toward)]:
        print(label,key,'difference',angle(d,toward))
        for n,c in [('Sacral',S),('Seat',T),('Ground',G)]:
            h=cut(j,d,2,c[2])
            l=(c-j)@d
            near=j+max(0,l)*d
            save(label+' '+key+' '+n,[j,h,near,c],direction=d,normal=-N,depth=norm(h-j),miss=h-c,closest=near-c,difference=angle(d,toward))
            if label=='center':print(n,h-c,norm(near-c))
        if key=='aimed':
            for c in (T,G):
                u=cut(j,d,1,c[1])
                save(label+' extension',[j,S,u],miss=u-c,hits=sections(j,u))
                if label=='center':print('level',u-c,sections(j,u))
for o in [E,T]:
    check(norm((o-M)),norm(B(o)-B(M)))
for z in [-1.034,-1.025,-1.01,-1.0]:
    h=cut(E,M-E,2,z)
    save('face '+str(z),[E,h,S],depth=norm(h-E),difference=angle(S-h,(M-E)-2*((M-E)@N)*N),hits=sections(h,S))
    print(z,h,norm(h-E),data[-1]['difference'])
p={r['id']:v(r['points']) for r in ins}
P=p['xt-toward-yt'][1]
J=p['yt-toward-yt']
print('J',norm(P-J,axis=1),norm(P-S),wall['direct_crossing'])
save('J independent',[P,*J],gap=norm(P-J,axis=1))
for deg in range(0,181,45):
    c,s=np.cos(np.deg2rad(deg)),np.sin(np.deg2rad(deg))
    R=v([[c,0,-s],[0,1,0],[s,0,c]])
    moved=S+R@(v(cup)-S)
    check(S+R.T@(moved-S),cup)
    save("J suspension trial "+str(deg),[moved,S,T],gap=norm(moved-S))
    trial=S+R@(P-S)
    check(S+R.T@(trial-S),P)
    save('forbidden P substitution '+str(deg),[P,trial],gap=norm(trial-P))
patch=next(r for r in read('priv/grounding/twentieth/lawful-relationings')['squares'] if r['id']=='constitutional:HERE')
base=v(patch['boundary'][0])
u,w,n=[v(patch[k]) for k in ('u','v','normal')]
vertex=v(wall['direct_crossing']['point'])
check(vertex,base+u+3*w)
print('basis',base,u,w,n,'Horse cut',cut(G,T-G,1,(base-G)@n/n[1]))
def closest(o,d,p):return o+d*np.clip((p-o)@d/(d@d),0,1)
sights=[]
for door,e,t,ray,c,q,turn in rooms:
    for name,o,target in [('Eye',v(e),v(t)),('Table',v(c),v(q))]:
        d=target-o
        k=(base-o)@n/(d@n)
        pt=o+k*d
        uv=v([(pt-base)@u,(pt-base)@w])
        inside=0<=k<=1 and np.all((uv>=0)&(uv<=4))
        meet=closest(o,d,vertex)
        corner=min(((i,j) for i in range(5) for j in range(5)),key=lambda ij:norm(closest(o,d,base+ij[0]*u+ij[1]*w)-(base+ij[0]*u+ij[1]*w)))
        hits=sections(o,target)
        save(door+' '+name,[o,target],normal=n,direction=unit(d),depth=norm(d),hits=hits,wall_uv=uv,k=k,inside=bool(inside),nearest=corner,numbered_square=('square/%d/%d'%tuple(np.floor(uv)) if inside else None),miss=meet-vertex,gap=norm(meet-vertex),azimuth=math.degrees(math.atan2(d[0],d[2])))
        sights.append(data[-1])
        print(door,name,round(k,3),np.round(uv,3),bool(inside),corner,round(norm(meet-vertex),4),[i[1] for i in hits])
body={r['id']:v(json.loads(r['current_A'])) for r in csv.DictReader(f.with_name('cr292-xxv-body.csv').open()) if r['current_A'].startswith('[')}
for side,hip in [('L',X),('R',Y)]:
    knee,ankle,toe=[body[side+k] for k in ('knee','ankle','toe')]
    print(side,hip,knee,ankle,toe,norm(knee-hip),norm(ankle-knee))
    save(side+' section',[hip,knee,ankle,toe])
print('ground up',sections(G,S),sections(T,S),sections(S,M))
print('plane offsets',[(p-base)@n for p in [G,T,S,M,E]],'HS',sections(T,S),sections(S,M))
check((S-base)@n,0)
check((M-base)@n,0)
check(cut(M,S-M,2,-3),[3,1.2045977011494253,-3])
for q in [T,G]:
    h=cut(S,S-q,2,-1)
    print('reverse toward',q,h)
    save('reverse line extension',[q,S,h],direction=unit(S-q),depth=(h-S)@unit(S-q))
for side,hip in [('L',X),('R',Y)]:
    q=body[side+'knee']
    foot=body[side+'ankle']
    d=norm(foot-hip);axis=(foot-hip)/d
    t=(.52**2-.57**2+d*d)/(2*d)
    center=hip+t*axis
    bend=unit(q-center-((q-center)@axis)*axis)*math.sqrt(.52**2-t*t)
    for sign in [-1,1]:
        k=center+sign*bend
        check([norm(k-hip),norm(k-foot)],[.52,.57])
        save(side+' opposed '+str(sign),[hip,k,foot,body[side+'toe']],hits=sections(hip,k))
    finger=body[side+'fingers']
    print('finger',side,finger,norm(finger-M))
    save('finger '+side,[body[side+'wrist'],finger,M],gap=norm(finger-M))
letters=read('priv/grounding/eighteenth/civic-registration')['registration']['inscription']['letters']
assert letters[2]['letter']=='E'
stroke=v([x['point'] for x in letters[2]['samples']])
check(stroke[[0,-1]],a['ribbon']['e'])
for deg in [0,45,90,135,180]:
    c,s=np.cos(np.deg2rad(deg)),np.sin(np.deg2rad(deg))
    R=v([[1,0,0],[0,c,-s],[0,s,c]])
    moved=stroke[0]+(stroke-stroke[0])@R.T
    check(stroke[0]+(moved-stroke[0])@R,stroke)
    save('E local '+str(deg),moved)
for name,path in [('Horse',[G,T]),('Pan',[X,S,Y]),('Eye Bar',[E,bar['tip']]),('HALFs',[T,T+[0,0,-.5],T+[.5,0,-.5]])]:
    save(name,path)
for o,t in [(G,T),(T,S),(S,M),(M,E)]:
    save('proposed reverse',[o,t],hits=sections(o,t),depth=norm(t-o))
for h in [-1.034,-1.025]:
    point=cut(E,v([3,1.75,0])-E,2,h)
    print('FIFTH',point[1]-1.75)
for j in [M,M+[.3,.2,0]]:
    for o in [E,T]:
        d=unit(j-o)
        for z in [-1.034,-1.025,-1.01,-1]:
            x0=cut(o,d,2,z)
            dist=norm(x0-o)
            normal=v([0.,0.,-1.])
            mirror=d-2*(normal@d)*normal
            bdir=B(x0)-B(o)
            check(B(x0)-unit(bdir)*dist,B(o))
            check(B(x0)+unit(bdir)*norm(j-x0),B(j))
            check(B(x0)-B(o),B(x0-o)-B(v([0.,0.,0.])))
            assert np.all(abs(x0[:2]-M[:2])<=[.8,.65])
            save('finite wedge face '+str(z),[o,x0,j],normal=normal,depth=dist,direction=d,mirror=mirror)
with f.with_suffix('.csv').open('w') as out:
    wr=csv.DictWriter(out,dict.fromkeys(k for row in data for k in row),lineterminator='\n')
    wr.writeheader()
    for r in data:wr.writerow({k:json.dumps(z,default=lambda x:x.tolist()) if k!='name' else z for k,z in r.items()})
ink,teal,red,blue,gray='#153148','#00766d','#be4423','#405bb2','#718597'
def plate(split):
    s=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1140 752" style="font:16px sans-serif;fill:#153148"><rect width="1140" height="752" fill="white"/>']
    def label(pt,word,color=ink,size=16):
        x,y=pt
        s.append(f'<text x="{x}" y="{y}" font-size="{size}" fill="{color}" stroke="white" stroke-width="3" paint-order="stroke">{word}</text>')
    def dot(pt,color,r=4):
        x,y=pt
        s.append(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{color}"/>')
    def line(path,c=gray,width=1,dash='none'):
        pts=' '.join('%.3f,%.3f'%tuple(pt) for pt in path)
        s.append(f'<polyline points="{pts}" stroke="{c}" stroke-width="{width}" stroke-dasharray="{dash}" fill="none"/>')
    def rect(x,y,w,h,c):
        s.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{c}"/>')
    def title(word):label((20,31),'31    /    CR-293     •     7a75a51b     /     '+word,teal,19)
    if split is not None:
        title('SIGNED PLAN     •     A  +X right, −Z up     /     B  +X′ right, −Y′ up')
        label((20,65),'Two cameras, eight distinct Doors',ink,26)
        plan=lambda p:v([315+56*(p[0]-3),370+56*(p[2]+3)])
        def grid(i,j):return plan(base+i*u+j*w)
        for i in range(5):
            line([grid(i,0),grid(i,4)])
            line([grid(0,i),grid(4,i)])
        for i in range(4):
            for j in range(4):
                m=wall['labels'][f'square/{i}/{j}']['upper_left']
                label(grid(i+.36,j+.56),m,gray,14)
        for r in sights[::-1]:
            o,t=map(plan,r['points'])
            color=teal if 'Eye' in r['name'] else blue
            e=unit(t-o);side=v([-e[1],e[0]])
            if split:
                for off in (-2,2):
                    for l,h in [(o,o+.53*(t-o)-6*e),(o+.53*(t-o)+6*e,t)]:
                        line([l+off*side,h+off*side],color,1.2)
            else:line([o,t],color,1.8)
            dot(t,color,3)
            label(t+e*14-[8,-4],r['name'][8:10],color,13)
        for pt,txt,col in [(G,'Horse / Eye',teal),(rooms[0][4],'Table',blue),(vertex,'1,3',red)]:
            dot(plan(pt),col)
            label(plan(pt)+[6,-6],txt,col)
        label((20,668),'4 display units apart • 12-unit mid-ray break' if split else 'Exact centerlines • zero gap',ink,18)
        label((20,696),'Each pair copies one ray. The break has no physical width.')
        label((20,722),'16 labels count from upper left. Addresses use column and row.')
        label((635,76),'Filed corner   /   u right, v up',ink,20)
        for i in range(3):
            line([(654+i*89,107),(654+i*89,285)])
            line([(654,107+i*89),(832,107+i*89)])
        for i,j,k in [(0,0,1),(1,0,2),(0,1,5),(1,1,6)]:label((690+i*89,158+j*89),k)
        dot((743,196),red,6)
        label((844,146),'vertex/1/3',red,18)
        label((844,174),'A (2, 2.26304, −1.22914)')
        label((844,210),'5 → 6 → 2   •   prepared')
        label((844,240),'No signed hole or hinge.')
        label((637,335),'Paired depth   /   /05 from B',ink,20)
        for j,r in enumerate(sights[8:10]):
            o,t=r['points']
            x0=670+j*227
            line([(x0,566),(x0+191,566)])
            line([(x0,566),(x0,371)])
            line([(x0,566-21*o[1]),(x0+21*norm(t-o),566-21*t[1])],teal if j==0 else blue,3)
            label((x0+6,605),r['name'])
            label((x0+6,629),'range %.4f'%norm(t-o))
        label((636,669),'Height Y vs distance along each ray. 21 units per EX-TENT.')
        label((636,700),'Eye meets Seat-back. Table misses the finite FOUR.')
        label((636,727),'Neither reaches the proposed corner.')
    else:
        title('GLASS RETURN     •     section at X = 3     /     +Z right, +Y up')
        label((20,72),'The Horse line misses Sacral by .175',ink,27)
        def yz(p):return v([185+162*(p[2]+3),648-162*p[1]])
        for k,(lo,hi) in stock.items():
            if lo[0]<=3<=hi[0]:
                x0,y0=yz(lo);x1,y1=yz(hi)
                rect(x0,y1,x1-x0,y0-y1,'#abcccf' if k=='glass' else '#d6e2ea')
        line([yz(G),yz(E)],ink,1,'5 4')
        line([yz(E),yz(bar['tip'])],ink,3)
        line([yz(E),yz(M),yz(S)],teal,3)
        line([yz(S),yz(cut(S,S-M,1,.6))],teal,1.7,'5 3')
        line([yz(S),yz(T),yz(G)],red,3)
        line([yz(M),yz([3,3.17,-3])],blue,2)
        for pt,k,xoff,yoff,c in [(E,'Eye',-47,-8,ink),(bar['tip'],'Bar tip',-28,26,ink),(M,'Monitor',12,4,teal),(S,'Sacral',-64,-7,red),(T,'Seat',14,12,red),(G,'Groundward',-47,26,red),([3,3.17,-3],'Mirror',-44,-15,blue)]:
            dot(yz(pt),c);label(yz(pt)+[xoff,yoff],k,c)
        label((20,711),'Teal • aimed via plane center. Red • required redirection.',teal)
        label((20,737),'Mirror and aimed directions differ by 51.923515°. No loaded return.')
        label((622,104),'Seat section enlarged    /    same axes',ink,20)
        def detail(p):return v([870+540*(p[2]+3),347-540*(p[1]-1)])
        rect(681,293,378,32.4,'#d6e2ea')
        line([detail([3,.85,-3]),detail([3,1.38,-3])],ink,2,'4 5')
        line([detail(cut(M,S-M,1,.95)),detail(cut(M,S-M,1,1.36))],teal,3)
        line([detail(S),detail(T)],red,3)
        for p,k,dx,dy in [(T,'Seat',8,20),(S,'Sacral',-68,-8),(X,'XT',-32,-16),(Y,'YT',9,-12),([3,1.204597701,-3],'1.204598',9,-10)]:
            dot(detail(p),red)
            label(detail(p)+[dx,dy],k)
        label((620,457),'Projected Hip locations • Pan 1.040–1.100 • Hip 1.180')
        for i,t in enumerate(['Monitor → Sacral lies in the Constitutional FOUR.','At Seat height it passes .342308 behind Seat.','At floor height it passes 2.015385 behind Groundward.','Groundward → Seat → Sacral changes bearing 60.255°.','Sacral → Monitor requires another 119.388° change.','Glass stock .009    /    Pan interception on reverse.']):
            label((620,505+i*35),t,ink if i<3 else teal,17)
    return ''.join(s)+'</svg>'
f.with_suffix('.svg').write_text(plate(True))
html="""<!doctype html><meta charset=utf-8><title>31 • Glass Return</title><style>body{max-width:1120px;margin:auto;font:16px system-ui}button{padding:10px 14px;font:inherit;color:#153148}svg{width:100%}@page{size:A4 landscape;margin:9mm}@media print{button{display:none}section{break-before:page}svg{height:184mm}}</style><button onclick="change()">Split / exact centerlines</button><div>"""+plate(True)+'</div><div hidden>'+plate(False)+'</div><section>'+plate(None)+'''</section><script>function change(){document.querySelectorAll('div').forEach(x=>x.hidden=!x.hidden)}</script>'''
f.with_suffix('.html').write_text(html)
