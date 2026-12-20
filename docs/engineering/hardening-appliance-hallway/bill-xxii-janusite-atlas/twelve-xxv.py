"""Run in a separate directory with Python 3 and NumPy from this Git checkout.
Writes twelve-xxv.json and twelve-xxv.svg into the current directory.
"""
import json
from math import cos, sin, pi, sqrt
from pathlib import Path
from subprocess import check_output
import numpy as np

prior='f8b37e6742d70684e1fa01ad50d442b0f526cd8f'
native='308797dcc710d8fc67f826a3ec72331436018f93'
candidate='0473c4b450f943c3791a15ba793ce7d572a9fd3c'
atlas='docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/'
source='docs/architecture/inspectioning/'
def read(commit,path):
    return check_output(['git','show',commit+':'+path],cwd=Path(__file__).resolve().parent)

def shared(path):
    raw=read(native,path)
    assert raw==read(candidate,path)
    return json.loads(raw)

def eq(x,y):
    np.testing.assert_allclose(x,y,rtol=0,atol=1e-10)

old=json.loads(read(prior,atlas+'closure-xxv.json'))
rooms=json.loads(read(prior,atlas+'house-xxvi.json'))['apertures']
world=shared(source+'machine-atlas/source-world.json')
assembly=shared(source+'one-working-machine/operating-witness.json')['assembly']
seat=world['stock']['cb:seat']
S=np.array(world['eye'])
lo,hi=np.array(seat['bounds'])
coil=np.array(assembly['coil'])
top,bottom=S[1]-hi[1],S[1]-lo[1]
eq((lo+hi)[[0,2]]/2,S[[0,2]])
eq((hi-lo)[[0,2]]/2,[.35,.35])
eq([top,bottom],[.53,.59])
def arc(u):
    a=u*pi/48
    return np.array([3+1.5*cos(a),-u/96,-3+1.5*sin(a)])
eq(coil,[arc(i) for i in range(145)])

def clip(a,b,low,high):
    start,end=0.,1.
    enter,leave=[],[]
    for k,step in enumerate(b-a):
        if abs(step)<1e-12:
            if not low[k]<=a[k]<=high[k]:
                return None
            continue
        for sign,plane in [('-',low[k]),('+',high[k])]:
            t=(plane-a[k])/step
            face=sign+'XYZ'[k]
            if (sign=='-')==(step>0):
                if t>start+1e-12:
                    start,enter=t,[face]
                elif abs(t-start)<=1e-12:
                    enter.append(face)
            elif t<end-1e-12:
                end,leave=t,[face]
            elif abs(t-end)<=1e-12:
                leave.append(face)
    if start>end+1e-12:
        return None
    return dict(t=[start,end],faces=[enter,leave],points=[a+start*(b-a),a+end*(b-a)])

def margin(q,d):
    return .35-d*max(abs((q-S)[[0,2]]))/(S[1]-q[1])

def course(i):
    q=coil[i]
    hit=clip(S,q,lo,hi)
    back=clip(q,S,lo,hi)
    assert (hit is not None)==(back is not None)==bool(margin(q,top)>=0)
    if hit:
        eq(back['t'],1-np.array(hit['t'][::-1]))
        eq(back['points'],hit['points'][::-1])
        assert back['faces']==hit['faces'][::-1]
    owners={}
    for name,room in rooms.items():
        U=np.array(room['basis'])
        k=room['scale']
        origin=np.array(room['G'])
        def place(x):
            return origin+k*(x-old['G'])@U
        def unplace(x):
            return old['G']+((x-origin)@U.T)/k
        eq(place(S),room['eye'])
        eq(unplace(place(q)+(place(S)-place(q))),S)
        box=np.array([place(lo),place(hi)])
        local=clip(place(q),place(S),box.min(0),box.max(0))
        assert bool(local)==bool(back)
        if local:
            eq(local['t'],back['t'])
            eq(unplace(np.array(local['points'])),back['points'])
        owners[name]=dict(qMetres=place(q),towardEyeMetres=place(S)-place(q),returnCut=local)
    return dict(index=i,Q=q,topMargin=margin(q,top),baseMargin=margin(q,bottom),
                out=hit,back=back,owners=owners)

out=dict(native=native,candidate=candidate,previous=prior,seat=seat,eye=S,pairs=[],
         roots=[],footing=[],ownerFixtures={k:dict(phase=r['phase'],receiver=r['receiver'],
         eye=r['eye'],selection=r['selected']) for k,r in rooms.items()})
for i,pair in enumerate(old['pairs']):
    rows=[course(i),course(i+96)]
    for r,prev in zip(rows,pair):
        assert r['index']==prev['index']
        eq(r['Q'],prev['Q'])
        if r['out']:
            eq(r['out']['t'],prev['seat'])
        else:
            assert prev['seat'] is None
    eq(rows[0]['Q']-rows[1]['Q'],[0,1,0])
    out['pairs'].append(rows)

def root(i,d):
    a,b=float(i),float(i+1)
    fa,fb=margin(arc(a),d),margin(arc(b),d)
    assert fa*fb<0
    for _ in range(42):
        m=(a+b)/2
        if margin(arc(m),d)*fa>0:
            a=m
        else:
            b=m
    u=(a+b)/2
    # Straight chord through filed samples. Dominant signed coordinate is fixed on each bracket.
    L=fa*(S[1]-coil[i,1])
    R=fb*(S[1]-coil[i+1,1])
    f=L/(L-R)
    eq(margin(coil[i]*(1-f)+coil[i+1]*f,d),0)
    q=arc(u)
    t=d/(S[1]-q[1])
    return dict(drop=d,bracket=[i,i+1],margins=[fa,fb],arcBracket=[a,b],u=u,
                degrees=u*3.75,chordIndex=i+f,point=S+t*(q-S),t=t,inverse=1-t,
                controlMargins=[margin(arc(u+s),d) for s in [-1e-5,1e-5]])
for d in [top,bottom]:
    for i in range(48):
        if margin(coil[i],d)*margin(coil[i+1],d)<0:
            out['roots'].append(root(i,d))
assert len(out['roots'])==6
# Compare identity separately from geometry. This is an advisory fixture only.
out['controls']={}
for i in [0,12,36]:
    p,q=out['pairs'][i]
    sameFaces=bool(p['out']) and p['out']['faces']==q['out']['faces']
    eq(p['Q'][[0,2]],q['Q'][[0,2]])
    assert q['out'] and (not p['out'] or p['out']['t']!=q['out']['t'])
    assert sameFaces==(i==36)
    out['controls'][i]=dict(substitution=i+96,planMatch=True,facesMatch=sameFaces,
                            heightMatch=False,indexMatch=False)
for i in [10,13,32,41]:
    assert bool(out['pairs'][i][0]['out'])!=bool(out['pairs'][i+1][0]['out'])
assert all(p[1]['out']['faces']==[['+Y'],['-Y']] for p in out['pairs'])
assert out['pairs'][12][0]['out']['faces'][1]==['+X','+Z']
assert out['ownerFixtures']['alpha']['phase']!=out['ownerFixtures']['beta']['phase']
for foot in assembly['footings']:
    i=foot['station']
    out['footing'].append(dict(i=i,contact=foot['contact'],delta=foot['contact']-coil[i]))
assert (assembly['eighth'],assembly['quarter'])==(12,24)
assert [t['footingStations'] for t in assembly['transitions']]==[[12,24],[36,48]]
Path('twelve-xxv.json').write_text(json.dumps(out,indent=2,default=lambda a:a.tolist(),ensure_ascii=False)+'\n')

# The dots are native samples. Curves evaluate the source arc between samples.
ink,teal,red,gold,muted='#173549','#006e66','#a94226','#935b05','#496478'
svg=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1120 880" width="1120" height="880">',
     '<title>Returning to the Seat from both windings</title>',
     '<rect width="1120" height="880" fill="#fcfbf6"/>',
     '<g font-family="DejaVu Sans,sans-serif">']
def label(x,y,text,size=16,color=ink,anchor='start',weight=400):
    svg.append(f'<text x="{x}" y="{y}" font-size="{size}" fill="{color}" text-anchor="{anchor}" font-weight="{weight}">{text}</text>')
def line(x,y,x2,y2,color,width=1):
    svg.append(f'<path d="M{x} {y} L{x2} {y2}" stroke="{color}" stroke-width="{width}"/>')
def dot(x,y,color,r=4):
    svg.append(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{color}"/>')
def X(i):
    return 80+20*i
def Y(m):
    return 302-1100*m
label(48,39,'BILL GREEN XXV    /    CR-126     •     20 DEC 2026                                    CLOSURE TOWARD HERE',15,teal,weight=700)
label(48,90,'Why the Seat catches three rays, then nine',34,weight=700)
label(48,127,'Upper winding   /   Signed edge margin in EX-TENTS at each face height. Positive is inside.',19)
for m in [.1,.05,0,-.05,-.1,-.15,-.2]:
    y=Y(m)
    line(80,y,1040,y,ink if not m else '#d4dcdb',2 if not m else 1)
    label(69,y+5,f'{m:.2f}',14,muted,'end')
for i in [12,24,36]:
    line(X(i),184,X(i),530,'#b9c8c9')
for j,r in enumerate(out['roots'][:4]):
    x=X(r['u'])
    line(x,178,x,Y(0),teal)
    label(x+(-4 if j%2==0 else 4),171,f"{r['degrees']:.3f}°",15,teal,'end' if j%2==0 else 'start')
for d,c in [(top,teal),(bottom,gold)]:
    points=' '.join(f'{X(i):.2f},{Y(margin(arc(i),d)):.2f}' for i in np.linspace(0,48,481))
    svg.append(f'<polyline points="{points}" fill="none" stroke="{c}" stroke-width="2.5"/>')
    for i in range(49):
        dot(X(i),Y(margin(coil[i],d)),c,3.6)
for i in range(0,49,4):
    label(X(i),554,str(i),15,ink,'middle')
label(80,590,'●  Top   +Y',17,teal,weight=700)
label(260,590,'●  Underside   −Y',17,gold,weight=700)
label(1040,590,'Placed index i     /     3.75° per sample',17,muted,'end')
line(48,610,1072,610,'#b9c8c9')
label(48,649,'Exit from the Seat box along S → Q',23,weight=700)
for j,tag in enumerate(['Upper   i','Lower   i + 96']):
    label(48,694+j*41,tag,16,ink,weight=700)
    for i,pair in enumerate(out['pairs']):
        hit=pair[j]['out']
        f=hit['faces'][1] if hit else []
        label(216+i*17.3,694+j*41,'·' if not f else '◆' if len(f)>1 else
              {'+X':'R','-X':'L','+Z':'F','-Y':'B'}[f[0]],16,
              red if not f else gold if f==['-Y'] else teal,'middle',700)
label(48,776,'·  Miss      R  +X      L  −X      F  Front +Z      ◆  +X and +Z      B  Base −Y',17)
label(48,819,'Every hit enters at the top. On Return, read the exit first and reverse t to 1 − t.',19,ink,weight=700)
label(48,853,'308797dc   /   0473c4b4       •       Fixed Eye S       •       Source arc and samples       •       Stock bounds only',15,muted)
Path('twelve-xxv.svg').write_text(''.join(svg)+'</g></svg>\n')
