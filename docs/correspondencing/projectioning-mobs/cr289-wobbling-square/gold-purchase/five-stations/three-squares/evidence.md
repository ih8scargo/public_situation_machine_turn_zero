# Three independent comparisons · verification

[Worked Return](return.md) · [Self-contained study](study.md) · [Source data from the five-Station reading](../witness.json)

- The local documentary branch starts at 80cd9c287c930dc5bf266fc9fe39e5e02fce41a8. The previous Station and Fold receipt is 790eaf56c378c1336cbcfd2b10ec6e87e198562e. The new preflight cc67ce595c6952c96dd7cc4f0c00cc09e5683add passed 138 dependencies. The local Constructioning Gate passed under Node 22.24.0. Local tested study bbfe1239343855cc438fad893618644f3766b5e2 carries the separate signed grip from the newer cut. The live governing revision at entry and readback was [9db39424](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/9db39424e8be5c3dd64c3a1059cd484e58a990c4/AGENTS.md).
- I ran the [changed Motor verifier](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/49fa7bc50ff7ea604f676fa1074772078f904363/docs/architecture/inspectioning/one-working-machine/verify-motor.mjs#L131-L144) on a detached 49fa7bc50ff7ea604f676fa1074772078f904363. It passed, as did both focused JavaScript tests in test/js/at-rest-five-stations.mjs. Compilation in the test environment with warnings as errors passed. All five tests in [the focused native file](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/49fa7bc50ff7ea604f676fa1074772078f904363/test/public_situation_machine_turn_zero/architecture/at_rest_cob_recognition_test.exs#L251-L320) passed using ExUnit without Phoenix startup. The entry data, Guide and structural difference sources stayed unchanged between cuts. For connected Phoenix behavior I refer to [Gobbs’s witness](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/ae39d2a6c9429206e1384c0d5ef5899f61f90e88/docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr290-five-stations/interim.md). I did not run a second live session, full precommit, product postflight or hosted release.
- Chromium read the exact source in study.md. The full grid covers both directions and charts. It walks the Station and Fold choices by keyboard and selects each Observation in place. It checks the unchanged plotted pair, registered addresses, original FOUR, HALFs, aim, inverse and separate controls. The first test expected the alternate Bar immediately after BACK HERE. That control returns the Bar to CENTER. The corrected test requires zero depth at CENTER and deliberately selects the other address before requiring its positive rise. The final pass also checks the local grip in the rotated frame and continued loss through BACK HERE.
- These are calculated examples. No personal identifiers, live controls, camera permission or release credentials are embedded. Achieving a contact-like image has no material consequence.

```text
500 combinations · A/B × both directions × 5 Stations × 5 Fold looks × 5 observations. Release of gesture kept original purchase.
Equal apparent gaps, hidden rise, tilt, ordered corners, off-center grip, collapse, adverse rays, zero gap and loss passed.
Three locks, separate fresh reference, CENTER and off-center slide, independent undo, separate clasp, two finite misses and both display scales passed.
Keyboard actions and four widths including 320 px passed. No page errors.
```

To replay, put study.md, three.svg and the following check.py together. Use Python Playwright with Chromium. The optional CHROMIUM environment variable specifies the browser executable.

<details><summary>Reproduce the comparisons and refusals</summary>

````python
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
 assert ev('k===24&&look===0&&obs===0&&bar==="trial"&&held')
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
 assert svg==(path/'three.svg').read_text()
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
 for width in (320,390,768,1040):
  p.set_viewport_size({'width':width,'height':900});ev("dispatchEvent(new Event('resize'))")
  assert ev('document.documentElement.scrollWidth<=innerWidth'),width
 assert not errors,errors
 print('Keyboard actions and four widths including 320 px passed. No page errors.')
 b.close()
````

</details>
