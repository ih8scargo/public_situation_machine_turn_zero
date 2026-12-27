"""Rebuild the CR-291 offline sheet. Optionally supply a folder with the three original K03 files."""
from pathlib import Path
import json,subprocess,sys,re
from playwright.sync_api import sync_playwright
src=Path(__file__).resolve().parent
out=Path(sys.argv[1]).resolve()
subprocess.run([sys.executable,str(src/'gallery.py'),str(out)],check=True)
geo=(out/'geometry.json').read_text()
D=json.loads(geo)
plate=(src/'plate.md').read_text().split('```html\n')[1].split('\n```')[0]
plate=plate.split('/*start*/')[0]+'/*start*/'+geo+'/*end*/'+plate.split('/*end*/')[1]
f=out/'Common-Eight.html'
f.write_text(plate)
assert len(D['hits'])==24 and all(a==b for a,b,c in D['hits'])
for n in (1,3,5,7):
    a=D['doors'][n]
    print(n+1,a['angular']['az'],a['h'],a['reads']['Angle'][0]['margin'])
errors=[]
with sync_playwright() as pw:
    browser=pw.chromium.launch(executable_path='/usr/bin/chromium',args=['--no-sandbox'])
    def tab(width,pages,touch=False):
        page=browser.new_page(viewport={'width':width,'height':1040},has_touch=touch)
        page.set_default_timeout(4000)
        def handle(r):
            file=r.request.url.split('/')[-1]
            if file in pages:r.fulfill(content_type='application/javascript' if file.endswith('.js') else 'text/html',body=pages[file])
            else:r.abort()
        page.route('**/*',handle)
        page.on('pageerror',lambda e:errors.append(str(e)))
        page.goto('http://127.0.0.1/'+next(iter(pages)))
        return page
    if len(sys.argv)>2:
        k=Path(sys.argv[2])
        markup=(k/'gallery-bearings.html').read_text()
        plate_data=json.loads(re.search('id="gallery-bearings-evidence">(.+?)</script>',markup)[1])
        ledger=json.loads((k/'gallery-bearings-evidence.json').read_text())
        for a,b,c,r in zip(ledger['native']['arcs'],plate_data['metrics'],D['doors'],ledger['metrics'],strict=True):
            assert a['ordered']==b['ordered']==c['rows'][0]['f']
            assert r['q']==b['q'] and max(abs(x-y) for x,y in zip(b['q'],c['Q']))<1e-10
            for f1,f2,f3 in zip(a['pockets'],b['pockets'],c['rows'][1:],strict=True):
                assert f1['ordered']==f2['ordered']==f3['f']
                assert abs(f3['shell']-f2['shell'])<1e-10 and abs(f3['light']-f2['signedLight'])<1e-10
        q=tab(1260,{'gallery-bearings.html':markup,'gallery-bearings.js':(k/'gallery-bearings.js').read_text()})
        q.select_option('#bearing-regard','camera')
        assert 'above' in q.inner_text('#bearing-status')
        q.select_option('#bearing-regard','transport')
        q.select_option('#bearing-door','4')
        q.select_option('#bearing-pocket','2')
        for ch in 'AB':
            q.select_option('#bearing-chart',ch)
            for side in ['forward','inverse']:
                q.select_option('#bearing-side',side)
                print('K03 FOUR P2',ch,side,q.locator('#bearing-detail dd').nth(2).inner_text())
        assert q.locator('#bearing-measures tr').count()==8
        q.close()
    for width,mode in [(1440,'pointer'),(900,'keyboard'),(390,'touch')]:
        q=tab(width,{f.name:plate},mode=='touch')
        action=lambda name:q.tap(name) if mode=='touch' else q.press(name,'Enter') if mode=='keyboard' else q.click(name)
        def pick(k,i):q.select_option('#'+k,index=i)
        assert q.evaluate('document.documentElement.scrollWidth<=innerWidth')
        for target in [1,2]:
            pick('target',target)
            assert ('wrong side' if target==1 else 'Monitor') in q.inner_text('#status')
        action('#reset')
        for ch in [0,1]:
            pick('chart',ch)
            for i in [2,3,7]:
                pick('door',i)
                action('#save')
                initial=q.evaluate('state()')
                for key in ['next','prev','opp','opp']:action('#'+key)
                assert q.evaluate('state()')==initial
                action('#next');pick('cam',1);pick('chart',1-ch)
                q.reload()
                assert q.evaluate('state()')[:5]==[(i+1)%8,0,0,1,1-ch]
                action('#back')
                assert q.evaluate('state()')==initial and q.evaluate('document.activeElement.id')=='back'
                pick('cam',1);action('#next');action('#prev');pick('cam',0)
                assert q.evaluate('state()')==initial
        action('#reset')
        if width==1440:
            assert q.locator('[role=status]').count()==1
            result=q.evaluate("""()=>{
              let n=0,over=[]
              for(let c of [0,1])for(let d of [1,2,3,4,5,6,7,0,0,7,6,5,4,3,2,1])for(let p of [0,1,2])
              for(let t of [0,1,2,3])for(let cam of [0,1,2]){
                set([d,p,t,cam,c,0,0,false])
                if(!document.getElementById('read').textContent.includes(fmt(data.P)))throw Error('P')
                if(/NaN|undefined/.test(document.querySelector('figure').textContent))throw Error('nonfinite')
                n++
              }
              for(let k=0;k<6;k++)for(let fold of [0,1])for(let r of [false,true]){
                set([3,0,0,0,0,k,fold,r])
                for(let x of document.querySelectorAll('svg text')){
                  let b=x.getBBox();if(b.x<0||b.x+b.width>640)over.push(x.textContent)
                }
              }
              return [n,over]
            }""")
            print('States',result[0],'outside',set(result[1]))
            assert not result[1]
            for name,i,fold,o in [('Four',3,0,0),('Eight',7,1,3),('Two',1,0,1)]:
                action('#reset');pick('door',i);pick('fold',fold);pick('origin',o)
                if i in [1,3]:pick('cam',1)
                path=out/(name+'.pdf')
                q.pdf(path=str(path),prefer_css_page_size=True,print_background=True)
                assert re.search(r'Pages:\s+1\b',subprocess.check_output(['pdfinfo',str(path)]).decode())
                with open(out/(name+'.txt'),'w') as fp:
                    for el in q.locator('details').all():el.evaluate('d=>d.open=true')
                    fp.write(q.inner_text('body'))
        action('#reverse');action('#reverse')
        print(mode,width,'passed')
        q.close()
    assert not errors,errors

# Optional changed-seal replay. Use the exact unmodified methods, DOM focus, native
# replies, and Three camera. The reply transport and crossing selection are local.
if len(sys.argv)>3:
    work=Path(sys.argv[3]).resolve()
    new=json.loads((work/'changed.json').read_text())
    old=json.loads((src/'witness.json').read_text())
    for key in ['purchase','wall','eye','camera','light','locative','refused']:
        assert new[key]==old[key],key
    for g in new['gallery']:
        r=D['doors'][int(g['door'][-1])-1]
        assert g['four']==r['rows'][0]['f']
        p=g['selected_plan']
        assert abs(p['cut']['distance']-r['t'])<1e-10
        for q,s in zip(g['pockets'],r['rows'][1:]):
            assert q['footprint']==s['f']
            assert bool(q['eye_monitor'])==bool(s['eyeStop'])
            if s['eyeStop']:assert abs(q['eye_monitor']['distance']-s['eyeStop'])<1e-9
    js=work/'successor/assets/js'
    code=(js/'at-rest-aperture.js').read_text()
    def part(start,end):
        pos=code.index(start)
        return code[pos:code.index(end,pos)]
    harness="""<button id="prior">Entrance</button><button id="leave">Return</button>
    <input id="four-crossing-chart"><output id="four-crossing-reading"></output>
    <script src="three.js"></script><script>const THREE=exports
    """+(js/'at-rest-orbit.js').read_text().replace('export function','function')+'''
    const vector=values=>new THREE.Vector3(...values)
    '''+part('function formatValue','function pocketOpticsAccount')+'''
    class Local {
      element(id){return document.getElementById(id)}
      sendPreference(_,p,done){done({reading:packet[p.corner+p.chart]})}
      invalidate(){this.draw()}
    '''+part('  viewFrom(eye, center) {','  showTheatre(mode) {')+part('  fourCrossingAction(corner) {','  cancelDoorGesture() {')+part('  draw() {\n    const {center, zoom}', '    if (this.architecture?.updateEye)')+'''
      }
    }
    const packet='''+(work/'packets.json').read_text()+'''
    const a=new Local(), o=document.getElementById("prior"), ans=[]
    Object.assign(a,{root:document.body,selected:"projectioning-crossing",context:{selected:{source:"local"}},camera:new THREE.PerspectiveCamera(),model:{view:{center:vector([2,1,0]),range:4,zoom:1,yaw:0,elevation:0}}})
    a.draw()
    const initial=JSON.stringify(a.model.view)
    for(let ch of ["B","A"]) for(let name of ["lower-left","upper-left","upper-right","lower-right"]){
      const k=name+ch, ref=packet[name+"A"], expected=ref.selected.from
      document.getElementById("four-crossing-chart").value=ch
      o.focus()
      for(let control of [name,"table-camera"]){
        a.fourCrossingAction(control)
        const target=ref.regard.target, from=control===name?expected:[6,6,-2]
        const err=a.camera.position.distanceTo(vector(from))
        const angle=a.camera.getWorldDirection(new THREE.Vector3()).distanceTo(vector(target).sub(vector(from)).normalize())
        const targetErr=a.model.view.center.distanceTo(vector(target))
        const output=document.getElementById('four-crossing-reading')
        if(!output.textContent.includes(formatValue(control===name?packet[k].zeroeth.from:packet[k].selected.from))||JSON.parse(output.dataset.reading).chart!==ch)throw Error(k)
        ans.push([ch,name,control,err,targetErr,angle])
      }
      document.getElementById('leave').focus()
      a.fourCrossingAction('return')
      if(document.activeElement!==o||initial!==JSON.stringify(a.model.view))throw Error('Return')
    }
    window.result=ans</script>'''
    with sync_playwright() as pw:
        browser=pw.chromium.launch(executable_path='/usr/bin/chromium',args=['--no-sandbox'])
        q=tab(1000,{'index.html':harness,'three.js':'var exports={};(function(exports){\n'+(work/'harness/node_modules/three/build/three.cjs').read_text()+'\n})(exports);'})
        assert not errors,errors
        checks=q.evaluate("window.result")
        print('Changed corners',len(checks),max(max(x[3:]) for x in checks))
        assert len(checks)==16 and max(max(x[3:]) for x in checks)<1e-9
        (out/'Rendered.json').write_text(json.dumps(checks,indent=2))
