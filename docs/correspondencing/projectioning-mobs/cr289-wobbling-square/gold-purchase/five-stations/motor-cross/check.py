"""Check the exact offline HTML printed in study.md, with Chromium and Python Playwright."""
from playwright.sync_api import sync_playwright
from pathlib import Path
import os,math,xml.etree.ElementTree as ET
path=Path(__file__).resolve().parent
h=(path/'study.md').read_text().split('````html\n',1)[1].split('````',1)[0]
with sync_playwright() as w:
 b=w.chromium.launch(executable_path=os.environ.get('CHROMIUM','/usr/bin/chromium'),args=['--no-sandbox'])
 p=b.new_page(viewport={'width':1000,'height':925})
 errors=[]
 p.on('pageerror',lambda e:errors.append(str(e)))
 p.set_default_timeout(3000)
 p.set_content(h)
 loc=p.locator;ev=p.evaluate
 def click(i):loc('#'+i).press('Enter')
 def select(i,s):loc('#'+i).select_option(s)
 def model():return ev('pose(now,$("fault").value)')
 def read(x):return loc('#'+x).inner_text()
 def slider(i,v):ev('([i,v])=>{let q=$("q"+i);q.value=v;q.dispatchEvent(new Event("input"))}',[i,v])
 def close(a,b):assert math.dist(a,b)<1e-10,(a,b)
 original=ev('JSON.stringify([D.cross,D.four,D.foldFour,D.halves,D.origin,D.phase,accepted])')
 assert ev('k===26&&look===0&&obs===0&&bar==="trial"&&held')
 for chart in ['B','A']:
  select('chart',chart)
  for rev in [False,True]:
   if rev!=ev('rev'):click('reverse')
   for pos in range(5):
    loc('#stations button').nth(pos).press('Enter')
    k=28-pos if rev else 24+pos
    assert ev('k')==k and ev('verify(...pairs(rev),rev,$("chart").value).k')==26
    for fold in range(5):
     previous=ev('JSON.stringify(now)')
     loc('#looks button').nth(fold).press('Enter')
     assert ev('JSON.stringify(now)')==previous
     assert ev('look')==fold
     assert ev("""[D.cross.uv,D.trial.uv,[0,0],[.5,-.5],[-1,-1]].every(v=>{
        const a=theta*signs[look],q=window.fold?window.fold(v,a):[0,0,0]
        return len(sub(window.fold(q,-a),[...v,0]))<1e-12
     })""")
     count=ev("""()=>{const before=$('view').innerHTML,ix=k,f=look;let count=0
       for(let j=0;j<5;j++){
        $('sequence').children[j].click()
        if(k!==ix||look!==f||obs!==j||!held||bar!=='trial'||before!==$('view').innerHTML||JSON.stringify(now)!==JSON.stringify(samples[j]))throw Error('state crossed')
        const a=pose(now)
        if(a.gap!==[100,90,80,80,80][j]||!a.hit.where||$('three').innerHTML.includes("NaN"))throw Error('observation error')
        count++
       }return count}""")
     assert count==5
     assert ev('JSON.stringify([D.cross,D.four,D.foldFour,D.halves,D.origin,D.phase,accepted])')==original
     assert 'Your point is still held' in read('headline')
 print('500 combinations · A/B × both directions × 5 Stations × 5 Fold looks × 5 observations. Release of gesture kept original purchase.')
 click('home')
 for button,x,y in [('start',100,100),('handOnly',90,90),('ringOnly',100,90),('both',90,80)]:
  click(button);a=model();close([100-a['r'],a['gap']],[x,y])
  assert str(x)+' mm from the Monitor' in read('sense') and str(y)+' mm from the PRETEND' in read('sense')
 svg=ev("plates(pose(now),false)")+'\n';ET.fromstring(svg)

 click('away');assert model()['s']==0
 click('away');assert model()['s']==-10 and model()['gap']==100
 click('zero');assert model()['s']==0
 click('tilt');a=model();close(a['hit']['where'],[0,40+100*math.tan(math.radians(5)),100])
 assert '8.749' in read('distance')
 click('rise');a=model()
 close(a['f'],[0,50,0]);close(a['hit']['where'],[0,40,100])
 close([sum(q[i] for q in a['drop'])/4 for i in range(3)],[0,0,0])
 for c,q in zip([[-10,-10],[10,-10],[10,10],[-10,10]],a['q']):
  close([q[0]-a['f'][0],sum((x-y)*z for x,y,z in zip(q,a['f'],a['v']))],c)
 close([math.dist(a['grip'],a['f'])],[math.sqrt(5.25)])
 close([sum((x-y)*z for x,y,z in zip(a['grip'],a['f'],n)) for n in [[1,0,0],a['v'],a['d']]],[1,-.5,2])
 click('start');a=model();assert len({tuple(q) for q in a['drop']})==2
 for case,msg in [('parallel','Parallel ray'),('back','Backward intersection'),('outside','Outside face')]:
  select('fault',case);assert model()['hit']['where']==None and msg in read('distance')
 select('fault','ok')
 click('rise');last=loc('#three').inner_html()
 for case in ['covered','denied']:
  select('fault',case)
  assert 'can’t establish' in read('sense') and loc('#q1').is_disabled() and loc('#toward').is_disabled()
  assert loc('#three').inner_html()==last and ev('held')
  click('home');assert loc('#fault').input_value()==case and loc('#q3').is_disabled()
 select('fault','ok')
 click('start');slider(0,5);slider(3,100)
 assert 'Zero axial gap' in read('distance') and '5 mm' in read('distance')
 print('Equal apparent gaps, hidden rise, tilt, ordered corners, off-center grip, collapse, adverse rays, zero gap and loss passed.')
 for label,index in [('ACROSS',0),('UP',1),('OUT',2)]:
  click('start');select('lock',label)
  slider(0,7);slider(1,8);slider(2,12)
  a=model();assert abs(a['chosen'][index])<1e-10 and a['components'][index]>6
  n=[[1,0,0],[0,1,0],a['out']][index]
  close(a['residual'],[t*a['components'][index] for t in n])
  click('ref');close(model()['diff'],[0,0,0]);assert ev('baseline.join()')=='7,8,12'
  slider(0,13);assert ev('accepted.join()')=='0,0,0,0,0'
  click('unref');assert model()['diff']==[13,8,12]
 click('home');loc('#looks button').nth(1).press('Enter');click('toward')
 assert '0.0000000 EX-TENT' in read('components') and model()['s']==10
 select('anchor','cross');assert '+0.0000947' in read('components')
 click('zero');assert '+0.0000947' in read('components')
 select('anchor','bar');assert '0.0000000' in read('components');click('tryOther');assert '+0.0002706' in read('components')
 click('toward');loc('#looks button').nth(2).press('Enter');assert model()['s']==10 and '0.0000000' in read('components')
 click('home');click('tryOther');click('find');assert ev("bar==='trial'&&held")
 click('miss');assert ev("bad&&held")
 click('cancel');click('clasp');assert not ev("checked")
 click('tryHeld');click('clasp');assert ev('checked')
 loc('#pixels summary').click()
 assert ev('tipMap()')==[[[125,141],[125,41]],[[125,70],[125,112]]]
 assert 'miss / miss' in read('tiptext') and '22.5°' in read('tiptext')
 loc('#zoom').uncheck();assert ev('tipMap()')==[[[125,91],[125,91]],[[125,91],[125,91]]]
 loc('#inverse').check();assert '−0.005000' in read('tiptext') and '+0.002071068' in read('tiptext')
 print('Three locks, separate fresh reference, CENTER and off-center slide, independent undo, separate clasp, two finite misses and both display scales passed.')
 for panel in ('ledger','frames','body'):loc('#'+panel+' summary').click()
 click('release');click('home');assert not ev('held')
 click('restart')
 assert ev('JSON.stringify([D.cross,D.four,D.foldFour,D.halves,D.origin,D.phase,accepted])')==original
 import json
 assert ev("M")==json.loads((path/'witness.json').read_text())
 assert ev("""D.pipe===M.revision && M.pipe.revision===D.pipe && M.five.source_revision===D.pipe
  && M.fiveB.source_revision===D.pipe && JSON.stringify(M.four)===JSON.stringify(D.four)
  && cellAt(M.gold)==='EIGHT/3/1/4' && cellAt(M.blue)===cellAt(M.gold)
  && len(sub(M.gold,D.cross.a))<1e-12 && len(sub(M.blue,D.trial.a))<1e-12
  && Math.abs(len(sub(M.gold,M.blue))-.037831865)<1e-9 && M.law.length===5
  && M.cards.length===4 && M.cards.every(x=>x.seat.supported_join===null && x.card.source.entry==='rail-line/2')
  && M.looks.every((f,i)=>['gold','blue'].every((s,j)=>
   len(sub(f[s+'Inverse'],M.looks[0][s]))<1e-9 &&
   Math.abs(f[s+'Local'][2]-fold([D.cross.uv,D.trial.uv][j],theta*signs[i])[2])<1e-10))""")
 assert ev("""()=>{for(let i=0;i<4;i++){
  let [a,t]=pairs(false)
  if(i===0)t.pop()
  if(i===1)t[1]=t[0]
  if(i===2)[t[1],t[2]]=[t[2],t[1]]
  if(i===3)t[3].pipe='wrong'
  try{verify(a,t,false,'A');return false}catch(e){}
 }return true}""")
 click('tryOther');loc('#stations button').nth(2).press('Enter');loc('#looks button').nth(1).press('Enter')
 select('fault','denied');click('recordOne');assert 'Refused' in read('recordResult') and ev('receipt===null')
 select('fault','ok');click('start');click('recordOne');rec=ev('receipt');assert rec
 click('recordOne');assert 'Already' in read('recordResult')
 click('find')
 for face in ['B','A']:
  select('chart',face)
  for i in range(5):
   loc('#looks button').nth(i).press('Enter')
   before=ev('[k,look,bar,mode,held,$("view").innerHTML,receipt]')
   click('openMotor')
   assert ev("side===$('chart').value && k===26 && panel.open")
   assert ev("""(side==='B'?M.fiveB:M.five).rows.every((r,i)=>{
    const d=D.rows[i]
    return r.id===d.id && len(sub(r.reference,showPoint(d.ref)))<1e-10 &&
     len(sub(r.trial,showPoint(d.trial)))<1e-10 && Math.abs(r.signed_up-offsets[i])<1e-10
   })""")
   click('wrong');assert '0.037831865' in read('note')
   click('stale');assert 'Refused' in read('note')
   click('counter');assert ev('side')!=face
   click('counter');assert ev('side')==face
   click('leaveCard');p.wait_for_function('document.activeElement.id==="openMotor"')
   assert before==ev('[k,look,bar,mode,held,$("view").innerHTML,receipt]')
  loc('#openCell').click()
  for num in [0,1,2]:
   select('faceChoice',str(num));base=ev('faceID')
   assert ev('M.faces[faceID].office===null && M.faces[faceID].stitch===null')
   click('opposite')
   if num==2:assert ev('faceID')==base and 'Refused' in read('note')
   else:
    assert ev('faceID')!=base
    if num==1:assert "+0.390" in read("faceRead") and "+0.395" in read("faceRead")
    assert ev("""()=>{const f=M.faces[faceID],o=M.faces[f.opposite],q=side==='A'?'basis':'basisB'
     return len(sub(showPoint(f.origin),showPoint(o.origin)))<1e-12 &&
     f[q].every((v,i)=>len(sub(v,mul(i?-1:1,o[q][i])))<1e-12)}""")
    click('opposite');assert ev('faceID')==base
   click('linkLetter');assert 'Refused' in read('note')
  p.keyboard.press('Escape')
  click('openHelix');click('cwReturn')
  for j in range(17):
   if j:click('cwNext')
   assert ev('stepNo')==j
   assert ev("""()=>{const r=M.charts[side].stations[stepNo],a=stepNo*Math.PI/4
    return r.sample===96-12*(stepNo%8) && r.degrees===stepNo*45 &&
     len(sub(r.point.a,[3+1.5*Math.cos(a),-1+stepNo/8,-3-1.5*Math.sin(a)]))<1e-10 &&
     len(sub(r.point.regarded,showPoint(r.point.a)))<1e-10 && len(sub(r.point.a,r.point.inverse))<1e-10}""")
  click('cwWrap');click('cwNext');assert 'One winding' in read('note')
  click('cwBack');assert ev('stepNo')==7
  click('transfer');assert 'Refused' in read('note')
  click('returnCard')
 click('openRoute')
 for route,end in [('direct',2),('enter',5),('decline',4),('revisit',7)]:
  select('route',route)
  for j in range(1,end):
   click('more');assert ev('actNo')==j+1
  assert 'fixture-mark-28' in read('trail')
  if route in ('enter','revisit'):assert 'resumed at fixture-mark-14' in read('trail')
  assert ('Decline ·' in read('trail'))==(route in ('decline','revisit'))
  click('less');click('finish')
  old=read('trail')
  for i in ['duplicate','archived','teacher']:
   click(i);assert read('trail')==old and 'Refused' in read('note')
 click('returnCard');assert ev('receipt')==rec
 click('land');assert 'Refused' in read('refusal')
 click('home');assert ev("held&&k===24&&look===0&&bar==='center'&&mode==='pair'&&stepNo===0")
 click('release');click('home');click('openMotor');click('wrong')
 assert 'released' in read('note') and not ev('held')
 click('leaveCard');click('restart')
 assert ev('receipt===null')
 print('Both Card facings and five Fold images, adverse authority, exact return, signed faces, 17 coil stops, four paths and one observation passed.')
 phone=b.new_page(has_touch=True,viewport={'width':360,'height':760})
 phone.set_content(h)
 for i in ['openMotor','wrong','returnCard','home','find','tryHeld','clasp']:phone.locator('#'+i).tap()
 assert phone.evaluate('held&&checked&&k===24')
 phone.close()
 for width in (320,390,768,1040):
  p.set_viewport_size({'width':width,'height':900});ev("dispatchEvent(new Event('resize'))")
  assert ev('document.documentElement.scrollWidth<=innerWidth'),width
  for opener in ['openMotor','openCell','openHelix','openRoute']:
   click(opener)
   assert ev("panel.scrollWidth<=panel.clientWidth"),(width,opener)
   click('returnCard')
 assert not errors,errors
 print('Keyboard actions and four widths including 320 px passed. No page errors.')
 b.close()
