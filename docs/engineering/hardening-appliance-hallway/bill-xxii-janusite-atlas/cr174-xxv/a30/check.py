"""Independent reciprocal segment cuts and comparison of published rows."""
import json
from math import atan2, cos, degrees, dist, radians, sin
from pathlib import Path
from subprocess import check_output

root = Path(__file__).resolve().parents[5]
atlas = root/'architecture/inspectioning/one-working-machine/round-one'
ledger = json.loads((atlas/'cr174-yt.json').read_text())
prior = json.loads((Path(__file__).resolve().parents[2]/'cr173-xxv/eight-bars/results.json').read_text())
eye = prior['native_rays']['human-bearing']

def sub(a,b):
    return [x-y for x,y in zip(a,b)]

def dot(a,b):
    return sum(x*y for x,y in zip(a,b))

def cross(a,b):
    x,y,z=a
    u,v,w=b
    return [y*w-z*v,z*u-x*w,x*v-y*u]

def cut(p,q,face):
    first,second,third,last=face
    u,v=sub(second,first),sub(last,first)
    assert dist(sub(third,second),v)<1e-9
    n=cross(u,v)
    ray=sub(q,p)
    denominator=dot(n,ray)
    if abs(denominator)<1e-12:
        return dict(result='parallel')
    t=dot(n,sub(first,p))/denominator
    offset=sub([x+t*y for x,y in zip(p,ray)],first)
    uv=[dot(offset,d)/dot(d,d) for d in (u,v)]
    hit=all(-1e-12<=value<=1+1e-12 for value in [t,*uv])
    return dict(result='HIT' if hit else 'MISS',t=t,uv=uv)

def both(p,q,face):
    reverse=cut(q,p,face)
    forward=cut(p,q,face)
    assert reverse['result']==forward['result']
    if 't' in forward:
        assert abs(reverse['t']+forward['t']-1)<1e-9
    return dict(reverse=reverse,forward=forward)

def square(angle):
    a=radians(angle)
    return [[4,4.02,-2],[8,4.02,-2],
            [8,4.02-4*cos(a),-2+4*sin(a)],[4,4.02-4*cos(a),-2+4*sin(a)]]

checks={}
for name,ray in ledger['rays'].items():
    for key in ['0','-45','-90','Near/c-pane-near','/02','Collar W -1','Collar W 1']:
        face=[point['B'] for point in ledger['surfaces'][key]]
        if key in ['0','-45','-90']:
            expected=square(abs(int(key)))
            assert max(map(dist,expected,face))<1e-12
            face=expected
        result=both(ray['origin']['B'],ray['target']['B'],face)
        assert result['forward']['result']==ray['cuts'][key]['result'],(name,key,result)
        checks[name+'/'+key]=result

start=degrees(atan2(.77,2))
end=degrees(atan2(.77,2-dist(eye['origin'],eye['target'])))
short={}
for angle in [start-.001,start,45,end,end+.001,90]:
    result=both(eye['origin'],eye['target'],square(angle))
    assert (result['forward']['result']=='HIT')==(start<=angle<=end)
    short[str(angle)]=result

path='docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr173-bars-evidence.json'
packet=json.loads(check_output(['git','show','5ab11b6db6a419fdd1e04061b4ebbdef07a1097d:'+path]))
summary={}
for lane in ['isolated','held','empty']:
    for row in packet[lane]['rows']:
        key=lane+'/'+row['mode']
        record=[*row['sequence'],row.get('extent')]
        assert record==ledger['rows'][key],(key,record,ledger['rows'][key])
        if lane=='isolated':
            assert row['expected']==row['acquired'] and row['duplicateRefused']
            assert record[2]['issued']==1 and record[2]['carried']==0
        else:
            assert row['acquired'] is None and row['turn']==0
        summary[key]=record
print(json.dumps(dict(window=[start,end],finite=short,comparisons=checks,profiles=summary),indent=2))
