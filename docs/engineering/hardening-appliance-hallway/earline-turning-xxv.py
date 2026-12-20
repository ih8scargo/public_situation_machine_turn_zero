"""Synthetic NEAR geometry only. No sensor, network, image acquisition or saved pose."""
from dataclasses import dataclass, replace
import numpy as np

@dataclass(frozen=True)
class Choice:
    owner: str
    source: str
    layout: int
    pose: int
    consent: bool = False

def require(ok):
    if not ok:
        raise ValueError("Return to unchanged manual view")

def refuse(fn):
    try:
        fn()
    except ValueError:
        return
    raise AssertionError("expected refusal")

def manual(choice, current, eye, point, center, axes, half):
    require(choice == current and choice.consent)
    u,v = axes
    n = np.cross(u,v)
    ray = point-eye
    require(np.linalg.norm(n)>1e-9 and abs(ray@n)>1e-9)
    t = ((center-eye)@n)/(ray@n)
    require(0<t<1)
    xy = axes@(eye+t*ray-center)
    require(np.all(np.abs(xy)<=half))
    return xy

axes=np.eye(3)[:2]
eye=np.array([0.,0.,-.95])
target=np.array([.05,.02,0.])
screen=np.array([.012,0.,-.66])
half=np.array([.035,.075])
for owner in ['teacher','student']:
    a=Choice(owner,'Glass',2,3,True)
    read=lambda b,p=target:manual(b,a,eye,p,screen,axes,half)
    xy=read(a)
    assert np.allclose(xy,[.05*.29/.95-.012,.02*.29/.95])
    for b in [replace(a,owner='peer'),replace(a,source='Wall'),replace(a,layout=1),
              replace(a,pose=2),replace(a,consent=False)]:
        refuse(lambda:read(b))
    refuse(lambda:read(a,np.array([.25,0.,0.])))
    refuse(lambda:manual(a,a,eye,target,screen,axes[[0,0]],half))
    assert np.array_equal(xy,read(a))
print("Manual controls passed",xy)

# Independent optical feasibility after the no-camera control. Units in metres.
import cv2 as cv
glass=np.array([[-.24,-.135,0],[.24,-.135,0],[.24,.135,0],[-.24,.135,0]])
K=np.array([[900.,0,640],[0,900.,360],[0,0,1.]])
def project(r,t):
    return cv.projectPoints(glass,r,t,K,None)[0].reshape(-1,2)
def estimate(ticket,expected,uv,labels,tracking,offset):
    require(ticket==expected and ticket.consent and tracking and offset is not None)
    require(labels==(0,1,2,3) and cv.isContourConvex(uv.astype('float32')))
    require(cv.contourArea(uv.astype('float32'),oriented=True)>100)
    ok,rs,ts,_=cv.solvePnPGeneric(glass,uv,K,None,flags=cv.SOLVEPNP_IPPE)
    require(ok)
    fits=[]
    for r,t in zip(rs,ts):
        R=cv.Rodrigues(r)[0]
        err=np.linalg.norm(project(r,t)-uv,axis=1).max()
        if err<.5 and np.all((glass@R.T+t.ravel())[:,2]>0):
            fits.append((R,t.ravel(),err))
    require(len(fits)==1)
    R,t,err=fits[0]
    return R.T@(offset-t),R.T@axes.T,err

# Frontoparallel symmetry retains two answers. Do not pick one by array order.
for owner in ['teacher','student']:
    ticket=Choice(owner,'ordered Glass',4,8,True)
    rot=np.array([.14,-.21,.02])
    translation=np.array([.02,-.01,.65])
    offset=np.array([.012,0.,-.01])
    uv=project(rot,translation)
    def trial(t=ticket,points=uv,ids=(0,1,2,3),tracked=True,known=offset):
        return estimate(t,ticket,points,ids,tracked,known)
    center,basis,err=trial()
    assert np.linalg.norm(center-cv.Rodrigues(rot)[0].T@(offset-translation))<1e-9
    assert np.allclose(basis.T@basis,np.eye(2))
    print(owner,center,err)
    for change in [dict(owner='peer'),dict(source='other'),dict(pose=7),dict(layout=3),dict(consent=False)]:
        refuse(lambda:trial(replace(ticket,**change)))
    bad=uv.copy()
    bad[1,1]+=20
    for other in [bad,uv[::-1],np.zeros_like(uv),project(np.zeros(3),np.array([0.,0.,.65]))]:
        refuse(lambda:trial(points=other))
    refuse(lambda:trial(ids=(1,2,3,0)))
    refuse(lambda:trial(tracked=False))
    refuse(lambda:trial(known=None))
    assert np.array_equal(trial()[0],center)
print('Synthetic optical controls passed')
