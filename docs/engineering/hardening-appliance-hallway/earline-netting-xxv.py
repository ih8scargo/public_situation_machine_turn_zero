"""Check synthetic native exports. No writes, camera or material operation."""
import json,sys
import numpy as np
from numpy.linalg import norm
def eq(a,b):
    np.testing.assert_allclose(a,b,rtol=0,atol=1e-9)
def rot(x,angle):
    c,s=np.cos(np.radians(angle)),np.sin(np.radians(angle))
    return x@np.array([[1,0,0],[0,c,s],[0,-s,c]])
def chart(p):
    return np.array([3,5.02,.4])+p@np.array([[1,0,0],[0,0,-1],[0,1,0]])
def inverse(b):
    x,y,z=np.moveaxis(b,-1,0)
    return np.stack([x-3,.4-z,y-5.02],axis=-1)
with open(sys.argv[1]) as f:
    rows=list(map(json.loads,f))
assert [r["turn"] for r in rows]==[1,0,1,0]
for r in rows:
    F,T,J,G,H,Q=map(lambda k:np.array(r[k]),['fixed','table','hinge','ground','seat','pivot'])
    eq(H-G,[0,1,0])
    eq(r['axis'],[1,0,0])
    paths=np.array(r['paths'])
    assert paths.shape==(7,4,33,3)
    eq(paths[:,:,0],paths[:,:,-1])
    eq(paths[0,0]+(F-Q),r['scissor'][0]['table'])
    for i,pose in enumerate(paths):
        eq(pose-Q,rot(paths[0]-Q,i*15))
        for origin in [F,H,Q]:
            comparison=pose+(origin-Q)
            eq(rot(inverse(chart(comparison))-origin,-i*15)+Q,paths[0])
            if i in (0,3,6) and r is rows[0]:
                print('pivot',origin,'tilt',15*i,'y range',comparison[:,:,1].min(),comparison[:,:,1].max())
    for step in r['scissor']:
        eq(step['table'],paths[step['tilt']//15,0]+(F-Q))
    S,W=map(np.array,[r['ray']['from'],r['ray']['toward']])
    face=r['squares'][2]['placed']
    a,b,c,d=np.array(face)
    n=np.cross(b-a,d-a)
    eq(n/norm(n),[0,0,1])
    eq(np.degrees(np.arcsin((W-S)[2]/norm(W-S))),r['ray']['signed_angle'])
    far=r['squares'][3]['placed'][2]
    eq(norm(far-S),6.4560734409)
    eq(norm(chart(far)-chart(S)),norm(far-S))
    if r is rows[0]:
        for name,p in [('structural',T),('fixed',F),('local',Q)]:
            print(name,H-p,norm(H-p),chart(H)-chart(p))
        print('hinge',J,'ray',norm(W-S),'far',norm(far-S))
boundary=np.array(r['octagon'])
for door in r['doors']:
    i=door['id']
    edge=boundary[[i,(i+1)%8]]
    eq(np.array([pair.split(',') for pair in door['wedge'].split()],float),200+72*np.vstack(([0,0],edge)))
    x,z=edge.mean(0)
    print('Gallery',i,np.degrees(np.arctan2(x,-z))%360,norm(edge[1]-edge[0]))
for item in r['bellows']:
    angle=item['angle']
    t=np.radians(angle)
    u,v,n=np.array(item['basis'])
    center=np.array(item['reference'])
    eq(center,[3+.9*(1-np.cos(t)),2.4,-1.035+.9*np.sin(t)])
    eq(u,[np.cos(t),0,-np.sin(t)])
    eq(v,[0,1,0])
    eq(n,np.cross(u,v))
    eq(item['section'][:4],[center+.31*(x*u+y*v) for x,y in [(-1,-1),(1,-1),(1,1),(-1,1)]])
    k=(center-S)@n/((W-S)@n)
    hit=S+k*(W-S)
    shift=(hit-center)@np.array([u,v]).T
    print('Bellows',angle,k,shift,'inside',max(abs(shift))<.31,'native block',item['nativeOcclusion'])
    eq(inverse(chart(hit)),hit)
    window=np.array(item['opening'][:4])
    for name,line in [('center',center-S),('issuing',W-S)]:
        crossing=S+line*(window[0,2]-S[2])/line[2]
        margin=min(np.minimum(crossing-window.min(0),window.max(0)-crossing)[:2])
        print('window',angle,name,margin)
        assert (margin>0)==(name=='center' or angle<24)
        if name=='center' and angle:
            eq(item['nativeOcclusion'],crossing)

# Minimize y over every filed straight rim edge and the continuous rotation.
# At fixed angle the edge minimum is at an endpoint.
for origin in [F,H,Q]:
    lows=[]
    for x,y,z in (paths[0]-Q).reshape(-1,3):
        t=np.arctan2(z,-y)
        for a in [0,np.pi/2,np.clip(t,0,np.pi/2)]:
            lows.append((origin[1]+y*np.cos(a)-z*np.sin(a),np.degrees(a)))
    print('minimum',origin,min(lows))
def read(path):
    with open('priv/grounding/'+path+'.json') as f:return json.load(f)
law=read('twentieth/lawful-relationings')
piece=law['piece']
civic=read('eighteenth/civic-registration')
responsive=read('eighteenth/responsive-registration')
eq(piece['fixed']['table'],responsive['table']['paths'])
eq(piece['fixed']['table'],paths[0]-Q+F)
eq(piece['fittings']['human-bearing'][0][0],S)
eq(law['pivot'],[3,1.1,-3.175])
print('piece',len(piece['lower']),len(piece['upper']))
eq(responsive['origin'],G)
apex=np.array(civic['wedgings'][0]['floor'][0])
print('apex shift',apex-G,'pivot shift',(apex-G)/3)
assert len(civic['wedgings'])==len(responsive['doors'])==8
for i,(w,door) in enumerate(zip(civic['wedgings'],responsive['doors'])):
    assert w['id']==door['id']
    eq(w['opening'][:4],door['points'])
    eq(w['floor'],[apex,*responsive['floor'][i:i+2],apex])
    b=np.array(w['floor'][1])-apex
    h=door['bearing']
    print(w['id'],'floor start, door',np.degrees(np.arctan2([b[0],h[0]],[b[2],h[2]])))
    for p in [w['opening'],w['floor']]:
        eq(inverse(chart(np.array(p))),p)
path=np.array(civic['card']['paths'][0])
eq(inverse(chart(path)),path)
print('civic tunnel',len(path),path.min(0),path.max(0))

with open(law['source']['planes']) as f:
    planes=json.load(f)
nxt=next(p for p in planes['planes'] if p['id']=='constitutional:NEXT')
field=law['squares'][3]
eq(nxt['boundary'],field['sourceBoundary'])
original=np.array(field['sourceBoundary'][:4])
placed=np.array(field['boundary'][:4])
eq(original,inverse(placed))
eq(chart(original),placed)
for i,(a,b) in enumerate(zip(original,placed)):
    print('vertex',i,a,b,norm(a-S),norm(b-S),norm(b-W))
    for p in (a,b):
        for start,end in ((S,W),(W,p),(p,W),(W,S)):
            leg=end-start
            assert norm(leg)<=6
            eq(start+leg/norm(leg)*6*(norm(leg)/6),end)
            eq(inverse(chart(end)-(chart(end)-chart(start))),start)
assert sum(norm(b-S)>6 for b in placed)==1
D=placed[2]-S
print('straight tip',S+6*D/norm(D),'leg sum',norm(W-S)+norm(placed[2]-W))
for key in ['upper','lower']:
    neutral=np.array(r['scissor'][0][key])
    for q in r['scissor']:
        turned=np.array(q[key])
        eq(rot(neutral-J,q['degrees'])+J,turned)
        eq(rot(inverse(chart(turned))-J,-q['degrees'])+J,neutral)
        eq(q['seam'],r['scissor'][0]['seam'])
for w in civic['wedgings']:
    delta=np.mean(w['opening'][:4],0)-W
    print('from W',w['id'],np.degrees(np.arctan2(delta[0],-delta[2])))

for row in rows:
    ordered=row['ordered']
    eq(ordered['half-here'][1],ordered['half-across'][0])
    chain=np.array(ordered['half-here']+ordered['half-across'][1:])
    eq(norm(np.diff(ordered['six'],axis=0)),6)
    for coords in [chain,chart(chain)]:
        for seq in [coords,coords[::-1]]:
            legs=np.diff(seq,axis=0)
            eq(norm(legs,axis=1),[.5,.5])
            eq(legs[0]@legs[1],0)
            p=seq[-1]
            for leg in reversed(legs):p=p-leg
            eq(p,seq[0])
    eq(row['fifth'],[8,3+np.sqrt(2),-2+np.sqrt(2)])
V=np.array(r['fifth'])
print('structural fifth',V,'distance from S',norm(V-S),'gap to placed vertex',norm(placed[2]-V),'vector',placed[2]-V)
print('separate radii about structural +X', norm((V-T)[1:]),norm((placed[2]-T)[1:]))

with open('docs/architecture/geometry/diagrams/co-building-v7-witness.json') as f:
    parts=json.load(f)['parts']
A,B=[p for p in parts if p['id'] in ['cb:wedge-A','cb:wedge-B']]
eq(A['points'][:2],B['points'][:2])
eq(A['points'][:2],ordered['xt-to-xt'])
eq(A['points'][2],H)
for part in [A,B]:
    pp=np.array(part['points'])
    eq(inverse(chart(pp)),pp)
    eq(norm(np.cross(pp[1]-pp[0],pp[2]-pp[0]))/2,.5)
    eq(part['pivot']['axis'],[0,0,-1])
    print(part['id'],part['points'],'trial pivot line offset',norm((G-part['pivot']['origin'])[:2]))
