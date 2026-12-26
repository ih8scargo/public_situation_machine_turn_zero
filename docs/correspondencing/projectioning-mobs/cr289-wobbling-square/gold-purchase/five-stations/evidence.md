# Local verification · five Stations through the same purchase

[Human reading](return.md) · [Study source](study.md) · [Native and derived readings](witness.json)

Scope is the documentary gate. The unchanged appliance source is [80cd9c28](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/80cd9c287c930dc5bf266fc9fe39e5e02fce41a8/docs/architecture/inspectioning/one-working-machine/motor.mjs). No integrated file or protected register was edited. The local preflight is 3b4edf7dad2497018cbe7ef330db50638ff9ec74. The studied local revision is ac0366d8fc3063c0135f0ff0772405f097d37e39. These local Git objects travel in the documentary handback. They are separate from the public hallway pointers.

- Constructioning preflight passed for 138 dependencies. Node 22.24.0 read register fdd906f1a20ed1e527e398b93149864167841756. The local Constructioning course passed on the final comparison.
- The exact source compiled with MIX_ENV=test. I read the named native stations and two HALFs with no server startup. The ordinary product was untouched. No camera or private receipt was used. I ran the original Motor and Gauge functions. I checked the full source precision in the witness, including the B inverse, both hip pitches, aligned radii and return of the Table pivot. Maximum residual in the accumulated pitch, anchor and Gauge comparison checks was 1.37 × 10⁻¹⁵ EX-TENT or less.
- Chromium exercised the source block printed here. Early harness checks selected the legend along with the plotted marks and attempted a hidden pitch selector. The final check scopes the marks to the drawing and opens the panel first. Four viewport widths passed, including both lower panels. The stationary, crease and near-tip marks are also checked numerically.
- Scope excludes a fresh connected appliance replay, full Mix precommit, detached product postflight, hosted CI and release. See [Independent Inspectioning’s separate replay](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/54caf2082d245f3bad4c9ec147de409dc921a95d/docs/correspondencing/inspectioning-er-mobs-cr290-five-stations-sealed-worked-return.md) for the entering build. No product gate or general test passage is claimed from these documentary checks.

```text
100 paired pictures, both chart orders, 60 hip selections, fixed addresses, signed depths and inverses passed
Eight malformed collections refused. Recovery, ledge, occlusion, coincidence, unsupported landing and separate release passed
320, 390, 768 and 1050 px layouts passed. Malformed address removed the maximum from view.
```

## Repeat the comparison

Save the following blocks as prepare.py and check.py. In an already compiled MIX_ENV=test checkout of 80cd9c28, run prepare.py from the root with Python 3 and Node 22 on PATH. Its standard output is witness.json. Compare its parsed values against the published witness. For a browser-only check, place check.py, study.md, witness.json and peak.svg together. Run check.py with Python Playwright and Chromium. Set CHROMIUM to the local binary path if needed.

<details><summary>Read-only extraction and numerical comparisons</summary>

````python
"""Run from the executable checkout with Node 22, MIX_ENV=test and a compiled project."""
from pathlib import Path as P
import math as m, json, subprocess, os
def read(file): return json.loads(P(file).read_text())
def run(args,src):return subprocess.check_output(args,input=src,text=True,env={**os.environ,'MIX_ENV':'test','ERL_FLAGS':'+S 4:4'})
EX='alias PublicSituationMachineTurnZero.Architecture.{AtRestPipeFaces,AtRestStationRegistration,AtRestFirstTouch,AtRestBendingableOne,AtRestCobRecognition,AtRestStagePlate,Computatorium}\nalias PublicSituationMachineTurnZero.Workshop\n{:ok,touch}=AtRestFirstTouch.capture(%{"sequence"=>0},nil,"documentary")\ncal=Workshop.Calibration.registry(Workshop.Calibration.new(), Workshop.new())\nrows=for k <- ["u-bearing","u-aperture","human-entry"], into: %{}, do: {k,Enum.find(cal["items"], &(&1["id"]==k))["points"]}\ns=AtRestCobRecognition.through_alongs("A")\nsection=AtRestBendingableOne.references("A").sections\nm=AtRestStagePlate.first_touch_monitor()\ndata=%{pipe: AtRestPipeFaces.revision(), a: AtRestStationRegistration.ring("A").stations,b: AtRestStationRegistration.ring("B").stations, tips: section.tip.first, steps: s.filed_centerline.points, halves: touch["halves"], u: rows, monitor: Map.take(m,[:center,:eye,:dimensions]), table: Computatorium.native_world()["stock"]["cb:table"]["bounds"]}\nIO.puts("BEGIN-FIVE"<>Jason.encode!(data))\n'
JS="import fs from 'node:fs'\nimport {readMotor,motorInitial} from './docs/architecture/inspectioning/one-working-machine/motor.mjs'\nimport {fountainGaugeGeometry as gauge} from './docs/architecture/inspectioning/one-working-machine/fountain-geometry.mjs'\nlet {composition,sourceRevision}=JSON.parse(fs.readFileSync('docs/architecture/inspectioning/one-working-machine/motor-witness.json'))\nlet {arc}=readMotor(composition,motorInitial).regard\nlet gauges=[0,3,6,9,12].map(i=>{let {station,center,axis}=gauge(90,i);return {i,center,axis,angle:station.angle,start:gauge(0,i).station.reference,end:station.reference}})\nconsole.log(JSON.stringify({sourceRevision,arc:composition.arc,labels:arc.map(p=>p.station),maximum:arc.reduce((p,q)=>Math.hypot(...p.delta)<Math.hypot(...q.delta)?q:p).station??null,gauges}))\n"
def main():
    actual=run(['mix','run','--no-start','--no-compile','-e',EX],'')
    native=json.loads(actual.split('BEGIN-FIVE')[-1].splitlines()[0])
    motor=json.loads(run(['node','--input-type=module'],JS))
    build(native,motor)
def add(u,v):return [x+y for x,y in zip(u,v)]
def sub(u,v):return [x-y for x,y in zip(u,v)]
def mul(k,u):return [k*x for x in u]
def vec(v):x,y,z=v;return [x,z,-y]
def b(v):return add(vec(v),[3,5.02,.4])
def inv(v):x,y,z=v;return [x-3,.4-z,y-5.02]
def turn(v,deg):
    x,y,z=v;t=m.radians(deg);return [x,y*m.cos(t)-z*m.sin(t),z*m.cos(t)+y*m.sin(t)]
def build(n,M):
    assert M['labels']==[24,28,None,None,None] and M['maximum'] is None
    arc=M['arc']; assert arc['stations']==[24,28] and arc['id']=='cb:EIGHT-region-7'
    assert len(arc['points'])==len(arc['trial'])==5
    body=read('priv/grounding/eighteenth/civic-registration.json')['registration']
    t=read('priv/grounding/twentieth/twentieth-c-relationings.json')
    p=t['pockets'][0];c=p['center'];u,v,w=p['basis']
    assert p['ordinal']==1 and len(p['footprint'])==4
    filed=next(i for i in read('priv/grounding/twentieth/lawful-relationings.json')['squares'] if i['id']=='constitutional:HERE')
    def mark(address):
        x,y=[a*h/t['address']['addressHalf'] for a,h in zip(address,p['halfSpans'])]
        point=add(c,add(mul(x,u),mul(y,v)))
        assert m.dist(inv(b(point)),point)<1e-12
        return dict(address=address,uv=[x,y],a=point,b=b(point),line=[c,point],offset=m.hypot(x,y))
    cross=mark([.125,-.10]); trial=mark([.25,-.125])
    assert abs(cross['offset']-.0425)<1e-12
    S=body['sacral']; left,right=body['hips']['left'],body['hips']['right']
    anchors=[body['seat'],left,S,right]
    coil=read('docs/architecture/inspectioning/one-working-machine/operating-witness.json')['assembly']['coil']
    rows=[]; errors=[]
    for i,(P0,T) in enumerate(zip(arc['points'],arc['trial'])):
        k=i+24; key='cb:yt-pipe/station/'+str(k)
        r,s=[next(q for q in n[a] if q['id']==key) for a in ['a','b']]
        assert r['address']==s['address']==['cb:yt-pipe',k] and m.dist(P0,r['point'])<1e-11
        assert m.dist(b(P0),s['point'])<1e-11
        delta=sub(T,P0);assert m.dist(delta,[0,[0,.0375,.05,.0375,0][i],0])<1e-12
        g=M['gauges'][i]; gc=g['center']
        assert g['i']==3*i and g['axis']==[1,0,0] and m.dist(b([3,2.4,-2]),[6,3.02,-2])<1e-12
        # After the proper A to B rotation the 24 radius starts along -X.
        # A half turn around +Y maps (-x,y,0) to (x,y,0) for the Gauge comparison.
        base=[6,2.02,-3.2]
        def half(q):return [-q[0],q[1],-q[2]]
        radial=half(sub(b(P0),base))
        pivot=add(gc,turn(sub(g['start'],gc),90))
        errors.extend([m.dist(pivot,g['end']),m.dist(add(gc,turn(sub(pivot,gc),-90)),g['start']),m.dist(mul(1.50/1.30,radial),sub(pivot,gc)),m.dist(add(base,half(radial)),b(P0))])
        pitch=[]
        for degree in [-45,0,45]:
            moved=[add(S,turn(sub(h,S),degree)) for h in [left,right]]
            for h,rot in zip([left,right],moved):
                errors.append(m.dist(add(S,turn(sub(rot,S),-degree)),h))
            offsets=[sub(sub(P0,S),sub(h,S)) for h in [moved[0],S,moved[1]]]
            for d,h in zip(offsets,[moved[0],S,moved[1]]):
                errors.extend([m.dist(add(h,d),P0),m.dist(add(b(h),vec(d)),b(P0))])
            pitch.append(dict(degree=degree,hips=moved,xt_s_yt=offsets))
        rows.append(dict(k=k,id=key,ref=P0,refB=s['point'],trial=T,trialB=b(T),angle=g['angle'],gauge=g['i'],pitches=pitch,up=delta[1]))
    assert max(errors)<1e-11
    assert [h['extent'] for h in n['halves']]==[.5,.5] and n['halves'][0]['preparedReference']['A'][-1]==n['halves'][1]['preparedReference']['A'][0]
    x,y=cross['uv']; xx,yy=trial['uv']
    angles=[m.degrees(m.atan2(-q,r)) for r,q in [[x,y],[xx,yy],[xx-x,yy-y]]]
    assert abs(angles[0]-angles[1]-9.637538)<1e-6 and abs(angles[0]-angles[2]-20.477844)<1e-6
    end=add(cross['a'],[0,6,0])
    assert m.dist(sub(end,[0,6,0]),cross['a'])<1e-12 and m.dist(trial['a'],cross['a'])>.03
    D=dict(build='80cd9c287c930dc5bf266fc9fe39e5e02fce41a8',region=arc['id'],bounds=arc['stations'],pipe=n['pipe'],motorRevision=M['sourceRevision'],observedLabels=M['labels'],rows=rows,anchors=anchors,seat=anchors[0],origin=c,four=p['footprint'],basis=p['basis'],pocket=p['key'],phase=p['phaseIndex'],cross=cross,trial=trial,foldFour=filed['boundary'][:4],foldAxes=[filed[a] for a in ['u','v','normal']],halves=n['halves'],gauge=M['gauges'],u=n['u'],coil=[coil[i] for i in [42,72]],tips=n['tips'],steps=n['steps'],monitor=n['monitor'],table=n['table'],angles=angles,edges=[y*.15/x,yy*.15/xx],conditionalSix=[end,b(end)],roundtrip=max(errors))
    print(json.dumps(D,ensure_ascii=False,indent=1,allow_nan=False))
if __name__=='__main__':main()
````

</details>

<details><summary>Browser checks</summary>

````python
"""Run beside study.md, witness.json and peak.svg with Python Playwright and Chromium."""
from pathlib import Path
from playwright.sync_api import sync_playwright
import math,json,os
from xml.etree import ElementTree as ET
from itertools import product
R=Path(__file__).resolve().parent
D=json.loads((R/'witness.json').read_text())
html=(R/'study.md').read_text().split('````html\n',1)[1].split('````',1)[0]
assert D['observedLabels']==[24,28,None,None,None] and D['roundtrip']<1e-11
assert D['cross']['address']==[.125,-.1] and D['trial']['address']==[.25,-.125]
assert len(D['four'])==4 and D['halves'][0]['preparedReference']['A'][-1]==D['halves'][1]['preparedReference']['A'][0]
assert D['u']['u-aperture']==[[13.8,1.8,0],[16.2,1.8,0],[16.2,4.2,0],[13.8,4.2,0]]
assert D['u']['u-bearing']==[[15,3,0],[15,3,2]]
assert D['u']['human-entry']==[[15,3,-3],[15,3,0],[15,3,2]]
for i in [42,72]:
 x,h,z=D['coil'][int(i==72)]
 assert abs(math.atan2(z+3,3-x)*180/math.pi-(22.5 if i==42 else -90))<1e-10
assert abs(D['tips']['magnitude']-.00541196100146)<1e-11
assert all(abs(a-b)<1e-10 for a,b in zip(D['edges'],[-.08,-.05]))
with sync_playwright() as w:
 b=w.chromium.launch(executable_path=os.environ.get('CHROMIUM','/usr/bin/chromium'),args=['--no-sandbox'])
 page=b.new_page(viewport={'width':1050,'height':970})
 errors=[]
 page.on('pageerror',lambda e:errors.append(str(e)))
 page.set_content(html)
 js=page.evaluate;loc=page.locator
 def btn(id):loc('#'+id).press('Enter')
 def state():return js('[k,look,held,bar,bad,checked]')
 assert js('D')==D and js("plate(false)")+'\n'==(R/'peak.svg').read_text()
 ET.fromstring(js("plate(false)"))
 assert loc('#headline').inner_text()=='Station 26. Your point is still held.'
 first=js("JSON.stringify([D.cross,D.four,D.halves,D.foldFour])")
 loc("#body summary").click()
 for chart in 'BA':
  loc('#chart').select_option(chart)
  for reverse in [False,True]:
   if reverse!=js('rev'):btn('reverse')
   for position in range(5):
    loc('#stations button').nth(position).press('Enter')
    station=28-position if reverse else 24+position
    assert js('k')==station and js('verify(...pairs(rev),rev,$("chart").value).k')==26
    for look in range(5):
     loc('#looks button').nth(look).press('Enter')
     assert state()==[station,look,True,'trial',False,False]
     assert 'Station '+str(station)+'. Your point is still held.' in loc('#message').inner_text()
     assert js("JSON.stringify([D.cross,D.four,D.halves,D.foldFour])")==first
     marks=js("""[D.cross.uv,D.trial.uv,[0,0],[.5,-.5],[-1,-1],[1.8,1.8]].map(q=>{
       const th=theta*signs[look],p=fold(q,th);return [p,fold(p,-th)]})""")
     for (p,back),(u,v) in zip(marks,[D['cross']['uv'],D['trial']['uv'],[0,0],[.5,-.5],[-1,-1],[1.8,1.8]]):
      assert math.dist(back,[u,v,0])<1e-12
      assert abs(p[2]-max(0,u+v)*.01/(2*math.cos(math.pi/8))*[0,1,0,-1,0][look])<1e-12
     assert 'NaN' not in loc('#view').inner_html()
     assert loc('#view g[clip-path] circle[stroke="#ffcf73"]').count()==1 and loc('#view g[clip-path] circle[fill="#72cbff"]').count()==1
    for pitch in [-45,0,45]:
     loc('#pitch').select_option(str(pitch))
     assert js('k')==station and loc('#readings').text_content().startswith('cb:yt-pipe/station/'+str(station))
   assert loc('#next').is_disabled()
 print('100 paired pictures, both chart orders, 60 hip selections, fixed addresses, signed depths and inverses passed')
 failures=js("""()=>['a.pop()','a[2]=a[1]','a.reverse()','t[2].id=t[1].id','t[1].pipe="other"','t[1].region="other"','t[2].p=t[1].p','t[1].p[1]=NaN'].map(cmd=>{
 const [a,t]=structuredClone(pairs(false));eval(cmd);try{verify(a,t,false,'B');return false}catch(e){return true}
 })""")
 assert all(failures)
 btn('home');assert state()==[24,0,True,'center',False,False]
 btn('next');assert js('k')==25
 btn('previous');btn('tryOther');btn('find');assert state()==[24,0,True,'trial',False,False]
 btn('find');btn('miss');assert js('bad') and 'Refused' in loc('#message').inner_text()
 btn('cancel');btn('clasp');assert not js('checked')
 btn('tryHeld');btn('clasp');assert js('checked')
 btn('home');btn('tryOther');btn('cancel');assert js("bar==='center'")
 btn('toward');assert '18 mm' in loc('#gap').inner_text() and js('rings()[2]')==[[-10,-10,6],[10,-10,6],[10,10,6],[-10,10,6]]
 btn('zero');btn('away');assert '30 mm' in loc('#gap').inner_text()
 loc('#hidden').check();assert 'Unseen' in loc('#q4').text_content() and loc('#slide').is_disabled() and 'unknown' in loc('#gap').inner_text()
 loc('#hidden').uncheck();btn('zero');loc('#slide').press('End')
 assert 'Coincidence' in loc('#gap').inner_text() and js('held')
 loc('#ledger summary').click()
 btn('land');assert 'Refused' in loc('#refusal').inner_text()
 btn('release');btn('home');assert not js('held') and loc('#clasp').is_disabled()
 btn('restart');assert js('held')
 print('Eight malformed collections refused. Recovery, ledge, occlusion, coincidence, unsupported landing and separate release passed')
 loc('#q4').evaluate("e=>e.parentElement.open=true")
 assert 'Unseen' not in loc('#q4').text_content()
 for width in [320,390,768,1050]:
  page.set_viewport_size({'width':width,'height':890})
  js("dispatchEvent(new Event('resize'))")
  assert js("document.documentElement.scrollWidth<=innerWidth"),width
  loc('#enlarge').uncheck()
  assert 'Depth ×1' in loc('#view').text_content()
 js('D.rows[1].id=D.rows[0].id;render()')
 assert loc('#headline').inner_text()=='Station reading refused.' and loc('#view svg').count()==0
 assert not errors,errors
 b.close()
 print('320, 390, 768 and 1050 px layouts passed. Malformed address removed the maximum from view.')
````

</details>
