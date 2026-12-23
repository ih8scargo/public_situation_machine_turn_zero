"""B-first BAR and finite path comparison. Python 3."""
from math import dist, sin, cos, pi, sqrt
from pathlib import Path
import json, subprocess, sys

here = Path(__file__).resolve().parent
def source(file):
    path = 'priv/grounding/twentieth/'+file+'.json'
    return json.loads(subprocess.check_output(['git','show','c696b0897c52daae030ef9046f7e36b7bd5f286a:'+path]))

def A(b):
    x,y,z=b
    return [x-3,.4-z,y-5.02]

def B(a):
    x,y,z=a
    return [x+3,z+5.02,.4-y]

def delta(p,q):
    return [x-y for x,y in zip(p,q)]

def stand(p):
    assert dist(A(B(p)),p)<1e-12
    return dict(native=p,chart_B=B(p),returned=A(B(p)))

def cut(p,q):
    # Finite Monitor at B_y=4.02, half width 1.2, half height .9.
    if abs(q[1]-p[1])<1e-12:
        return 'parallel or coplanar'
    t=(4.02-p[1])/(q[1]-p[1])
    hit=[a+t*(b-a) for a,b in zip(p,q)]
    margin=min(1.2-abs(hit[0]-6),.9-abs(hit[2]+2))
    return dict(t=t,margin=margin,hit=0<=t<=1 and margin>=0)

def ray(p,q):
    forward,back=cut(p,q),cut(q,p)
    if isinstance(forward,dict):
        assert abs(forward['t']+back['t']-1)<1e-10
        assert abs(forward['margin']-back['margin'])<1e-10
    return dict(origin=p,target=q,direction=delta(q,p),reverse=delta(p,q),forward=forward,back=back)

law=source('lawful-relationings')
body=source('card-sources')
seats={k:{s:stand(p) for s,p in body[k].items()} for k in ['pairedSeats','pairedEyes']}
cards={row['id']:row for row in law['cards']}
assert len(cards)==20
faces=[]
for key,row in cards.items():
    other=cards[row['reciprocal']]
    assert other['reciprocal']==key
    faces.append(dict(id=key,previous=row['previous'],other=other['id'],source=row['source'],
                      thing=row['thing'],start=stand(row['from']),end=stand(row['toward'])))
paths=law['piece']['fittings']
rays={name:ray(*map(B,paths[name][0])) for name in ['human-bearing','main-projection']}
prior=json.loads((here.parent/'pointer/results.json').read_text())
heads=[]
for i in range(8):
    t=i*pi/4
    head=[9-3*sin(t),3.02+3*cos(t),-5.6]
    alternate=[head[0]-3,head[1]+1,head[2]]
    foot=[head[0],head[1],-2.6]
    assert abs(dist(head,[9,3.02,-2.6])-3*sqrt(2))<1e-12
    assert dist(B(A(head)),head)<1e-12
    assert dist(alternate[:2],prior['tables_B'][i][:2])<1e-12
    heads.append(dict(id=f'PRETEND/T/{i+1:02}',T_B=head,T_A=A(head),W_B=alternate,W_A=A(alternate),
                      survey_offset=prior['clockwise'][i]-45*i,foot_B=foot,
                      bug_trial=ray(head,[6,4.02,-2]),opposite_view=[sin(t),-cos(t),0]))
for i,row in enumerate(heads):
    assert abs(dist(row['T_B'],heads[i-4]['T_B'])-6)<1e-12
    assert abs(dist(row['T_B'],heads[i-1]['T_B'])-6*sin(pi/8))<1e-12
previous=here.parent/'one-extent'
replay=json.loads(subprocess.check_output([sys.executable,previous/'check.py']))
assert replay==json.loads((previous/'results.json').read_text())
print(json.dumps(dict(seats=seats,cards=faces,heads=heads,native_rays=rays,
                      wrong_plane=replay['wrong_four_gap'],contact=replay['historical_occupied_height']),indent=2))
