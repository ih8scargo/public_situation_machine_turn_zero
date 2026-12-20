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
