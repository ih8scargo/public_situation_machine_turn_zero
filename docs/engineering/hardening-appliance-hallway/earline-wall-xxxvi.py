"""Independent source comparison. No app launch, material action or mounting inference."""
import json, subprocess, math, sys
from pathlib import Path
rev='6ab8454d87e24908e6cf30dc1e35dfe83d16f112'
def data(p):
    return json.loads(subprocess.check_output(['git','show',rev+':priv/grounding/'+p+'.json']))
ct=data('twentieth/twentieth-c-relationings')
pivot=data('twentieth/continuing-relationings')['pivot']
original=data('eighteenth/configurationings')['things']['bar']['paths'][0]
mid=[3,pivot['point'][1] if 'point' in pivot else data('twentieth/lawful-relationings')['pivot'][1],-1]
width=4
limit=len(ct['seam']['halfSections'])
step=width/(2*limit)
degrees=pivot['upper']['step']/limit
assert limit==5 and step==.4 and degrees==9
short=math.dist(*original)
assert abs(short-2.4)<1e-9
def move(x,y,s):
    angle=math.radians(s*degrees)
    return [mid[0]+x+step*s,mid[1]+y*math.cos(angle),mid[2]+y*math.sin(angle)]
def edges(l,r):
    return [move(-2,-4,l),move(2,-4,r),move(2,0,r),move(-2,0,l)]
def close(a,b):
    assert math.dist(a,b)<1e-9,(a,b)
def check(l,r):
    c=(l+r)/2
    d=(r-l)/2
    assert (c-d,c+d)==(l,r)
    a,b,q,p=edges(l,r)
    seam=width+2*step*d
    far=math.hypot(seam,8*math.sin(math.radians(degrees*d)))
    close([math.dist(q,p),math.dist(a,b),math.dist(a,p),math.dist(b,q)],[seam,far,4,4])
    return seam,far
def inspect(rows):
    assert len(rows)==25 and [tuple(r["stations"]) for r in rows]==seq
    for row in rows:
        assert len(row["corners"])==len(row["inverse"])==4
        l,r=row['stations']
        for a,b in zip(row['corners'],edges(l,r)):close(a,b)
        for a,b in zip(row['inverse'],edges(0,0)):close(a,b)
        close(row['degrees'],[l*degrees,r*degrees])
        if 'registration' not in row:continue
        g=row['registration']
        assert g['width'] is None and g['station_arrival'] is None
        close(g['margins'],[short/2-step*abs(i) for i in (l,r)])
        close([g['projected'],g['chord']],check(l,r))
        close(g['fixed'][0],[3,1.63,-3])
        close(g['fixed'][1],[3,-.9,-1])
        if l!=r:
            assert g['cuts'] is None
            continue
        angle=math.radians(degrees*l)
        co,si=math.cos(angle),math.sin(angle)
        t=(2*co+.53*si)/(2*co+2.53*si)
        v=1+((.53-2.53*t)*co+(2*t-2)*si)/4
        u=.5-.1*l
        for name,param,x in [('forward',t,u),('reverse',1-t,1-u)]:
            cut=g['cuts'][name]
            close([cut['parameter'],*cut['uv']],[param,x,v])
            close(cut['point'],[3,1.63-2.53*t,-3+2*t])
        print(l,round(t,9),'finite',0<=t<=1 and 0<=v<=1 and 0<=u<=1)
    print('All native Wall poses and inverses agree')
common=[0,*range(1,6),*range(4,-6,-1),*range(-4,1)]
seq=[(s,s) for s in common]+[(-1,0),(-1,1),(0,1),(0,0)]
pairs=[(l,r) for l in range(-limit,limit+1) for r in range(-limit,limit+1)]
for subset in [pairs,set(seq)]:
    spans={pair:check(*pair) for pair in subset}
    print(len(spans),'distinct',sum(abs(a-b)<1e-9 for a,b in spans.values()),'equal spans')
for pair in [(-1,0),(-1,1),(0,1),(1,-1),(3,3),(4,4),(5,5),(5,-5)]:
    l,r=pair
    print(pair,check(l,r),'grip overrun',max(0,max(abs(l),abs(r))*step-short/2))
if len(sys.argv)>1:inspect(json.loads(Path(sys.argv[1]).read_text()))
