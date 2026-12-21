"""Read the companion native JSON in 308797dc. No owner writes."""
import json,sys,subprocess
import numpy as np
j=json.load(open(sys.argv[1]))
def source(rev,path):
    return json.loads(subprocess.check_output(['git','show',rev+':'+path]))
def same(a,b):
    np.testing.assert_allclose(a,b,atol=1e-9,rtol=0)
def native(b):
    x,y,z=b
    return [x-3,.4-z,y-5.02]
def oag(v):
    x,y,z=v
    c=np.array([x,y-z,np.sqrt(2)*z])
    same(c@np.array([[1,0,0],[0,1,0],[0,2**-.5,2**-.5]]),v)
    return c
h='docs/engineering/hardening-appliance-hallway/'
owners=source('654c215345a47517455e42f55a3b20eac0ae2c5f',h+'bill-xxii-janusite-atlas/house-xxvi.json')['apertures']
w=source('308797dcc710d8fc67f826a3ec72331436018f93',h+'gobbs-bill-xxii-prepared-occurrence/verification.json')
occ=w['prepared_occurrence']
assert occ['exactReturn'] and occ['reload'] and w['registered_extent'] is None
b,a=j['charts']
for key in a:
    same(list(map(native,b[key])),a[key])
points=[]
assert len(j['runs'])==8
for room in j['runs']:
    for rb,ra in room:
        for k in ['origin','tip']:
            same(native(rb[k]),ra[k])
            points.append(ra[k])
for owner in owners.values():
    R=np.array(owner['basis'])
    k=owner['scale']
    g=np.array([3,0,-3])
    u=owner['G']+(np.array(points)-g)@R*k
    same((u-owner['G'])@R.T/k+g,points)
    same(np.linalg.norm(u[1::2]-u[::2],axis=1),.5*k)
monitor=j['monitor']
right,down,n=np.array(monitor['basis'])
seat=np.array(a['step'][0])
d=seat-monitor['center']
foot=seat-n*(n@d)
same(foot,occ['geometry']['native']['foot'])
same(native(occ['reciprocal']['signed']['foot']),foot)
same(.5+np.array([right@d,down@d])/monitor['extent'],occ['geometry']['foot_uv'])
same(n@d,2)
v={}
for i,quad in enumerate(j['folds'],-3):
    l,r,t,s=np.array(quad)
    normal=np.cross(t-s,l-s)
    normal/=np.linalg.norm(normal)
    distance=(r-s)@normal
    same(distance,4*np.sin(np.deg2rad(18*i)))
    v[i]=distance*normal
    angle=np.deg2rad(9*i)
    c,z=np.cos(angle),np.sin(angle)
    same(np.array([[1,0,0],[0,c,-z],[0,z,c]])@normal,n)
    print(i,distance,normal)
change=v[3]-v[1]
print('difference in fixed frame',change,np.linalg.norm(change),oag(change))
same(np.linalg.norm(v[3])-np.linalg.norm(v[1]),n@d)
print('signed reference',seat-foot,oag(seat-foot))
for key in ['step','cross','glass']:
    for delta in np.diff(a[key],axis=0):
        print(key,delta,oag(delta))
print('max inverse',max(q['inverse'] for row in j['runs'] for pair in row for q in pair))
for (bid,bl,bc),(aid,al,ac) in zip(*j['cages']):
    assert (bid,bl)==(aid,al)
    edges=np.array(ac['edges']).reshape(-1,3)
    same([native(p) for p in np.array(bc['edges']).reshape(-1,3)],edges)
    same(native(bc['anchor']),ac['anchor'])
    shaft=np.array(j['shaft'])
    normal=np.array(ac['basis'][2])
    same(np.linalg.norm(normal),1)
    depths=(shaft-ac['anchor'])@normal
    bounds=(edges-ac['anchor'])@normal
    lower=max(bounds.min()-depths.max(),depths.min()-bounds.max())
    assert lower>0
    bshaft=np.array([[x+3,z+5.02,.4-y] for x,y,z in shaft])
    same((bshaft-bc["anchor"])@bc["basis"][2],depths)
    same((np.array(bc["edges"]).reshape(-1,3)-bc["anchor"])@bc["basis"][2],bounds)
    print(aid,al,len(edges),depths,bounds.min(),bounds.max(),lower)
    if aid=='inscription-letter-18':
        assert al=='N' and lower>0
        print('infinite t',-depths[0]/np.diff(depths)[0])
        print('anchor offset',ac['anchor']-shaft[0],np.linalg.norm(ac['anchor']-shaft[0]))
