"""Verify rendered CR-291 overlay. Run from a sealed checkout, pass output dir and optional later extraction and Three CJS file."""
from pathlib import Path
from playwright.sync_api import sync_playwright
import json,sys,subprocess,csv
src=Path(__file__).resolve().parent
out=Path(sys.argv[1]).resolve()
out.mkdir(exist_ok=True,parents=True)
subprocess.run([sys.executable,str(src/'gallery.py'),str(out),str(out/'office.json')],check=True)
geo=(out/'survey.json').read_text()
html=(src/'scope.html').read_text().replace('/*start*/DATA/*end*/',geo)
(out/'Regard.html').write_text(html)
witness=json.loads((src/'witness.json').read_text())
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
    p=tab(1400,{'index.html':html})
    assert not errors,errors
    rays=list(csv.DictReader((out/'Rays.csv').open()))
    checks=p.evaluate("""rows=>rows.map(x=>{
      $('door').value=x.door-1;$('face').selectedIndex=+x.face;$('chart').value=x.chart
      $('op').value=({own:'own',axis:'axis',TWO:'two','M shift':'shift','M aim':'aim',angle:'half',TABLE:'table',Light:'light'})[x.operation]
      draw()
      if(last.b.state!==x.state)throw Error(JSON.stringify([x,last.b]))
      return Math.max(...[last.s-x.forward_shell,last.b.t-x.plane_t,last.b.u-x.u,last.b.v-x.v,last.b.margin-x.jamb].map(Math.abs))
    })""",rays)
    print('Overlay vs independent solve',len(checks),max(checks))
    assert max(checks)<1e-9
    def select(i,j,k,ch='A'):
        p.select_option('#door',str(i-1))
        p.select_option('#face',index=j)
        p.select_option('#chart',ch)
        p.select_option('#op',k)
    for ch in ('B','A'):
        select(4,0,'half',ch)
        p.click('#keep')
        saved=p.evaluate('read()')
        for ops in (['door'],['op'],['door','op'],['op','door']):
            for key in ops:p.select_option('#'+key,'6' if key=='door' else 'table')
            p.click('#back')
            assert p.evaluate('read()')==saved
            assert p.evaluate('document.activeElement.id')=='back'
        p.select_option('#op','virtual')
        p.click('#raise')
        p.focus('#az')
        p.keyboard.press('ArrowRight')
        p.focus('#el')
        p.keyboard.press('ArrowUp')
        x=p.evaluate('read()')
        assert abs(x['proposal']['o'][1]-1.73)<1e-10 and x['proposal']['v'][1]>0
        p.reload()
        assert p.evaluate('read()')==x and p.evaluate('document.activeElement.id')=='el'
        p.click('#withdraw')
        assert p.evaluate('!proposal && last.mode=="own"')
        p.click('#back')
        assert p.evaluate('read()')==saved
        p.click('#reset')
        assert p.evaluate('read().sel[0]')=='1'
        p.click('#back')
        assert p.evaluate('read()')==saved
    p.locator('summary',has_text='UP FROM HERE').click()
    p.click('#lift')
    assert '−.10' in p.text_content('#raised')
    p.click('#lift')
    for op in ('upper','snail','held','screen','mark'):
        select(4,0,op)
        print(op,p.evaluate('[last.stock.map(x=>x.k),last.windows.map(x=>x.state)]'))
    for k in p.evaluate('tog'):
        p.click('#'+k)
        p.click('#'+k)
    for tag,i,j,k,ch,first in [('Axis',4,0,'axis','A',None),('Behind',4,2,'two','B','monitor'),('Monitor',2,2,'own','A','monitor'),('Back',5,1,'own','A','seat-back'),('Ninth',4,0,'upper','B',None),('Half',4,0,'half','A',None)]:
        select(i,j,k,ch)
        assert p.evaluate('last.stock[0]?.k??null')==first,tag
        p.pdf(path=str(out/(tag+'.pdf')),prefer_css_page_size=True,print_background=True)
    t=tab(390,{'index.html':html},True)
    t.tap('#next')
    assert t.evaluate('last.i===2')
    print('Phone width',t.evaluate('[innerWidth,document.body.scrollWidth]'))
    assert not errors,errors
    browser.close()
if len(sys.argv)>2:
    import numpy as np
    n=np.asarray
    def close(x,y):
        assert np.max(abs(n(x)-n(y)))<1e-9,(x,y)
    later=json.loads(Path(sys.argv[2]).read_text())
    plan=json.loads(geo)
    assert later['packets']==witness['packets']
    assert later['refused']==witness['refused'] and later['locative']==witness['locative']
    counts=[0,0]
    def ray(f,o,v,m):
        a,b,c,h=n(f)
        t,u,w=np.linalg.solve(n([v,a-b,a-h]).T,a-o)
        close(t,m['parameter'])
        close([u,w],m['uv'])
        return t,u,w
    for g in later['gallery']:
        i=int(g['door'][-1])-1
        r=plan['doors'][i]
        assert g['four']==r['faces'][0]
        for j,pk in enumerate(g['pockets']):
            f=pk['footprint']
            assert f==r['faces'][j+1] and pk['eye_monitor']==r['optics'][j]['monitor']
            for source in plan['doors']:
                read=pk['transported_bearings'][source['name']]
                t,u,v=ray(f,n(plan['points']['Eye']),n(source['d']),read)
                assert read['finite_hit']==bool(t>0 and 0<u<1 and 0<v<1)
                assert read['receiver']==None and read['return_residual']<1e-9
                counts[1]+=1
        op=g['selected_plan']
        f=r['faces'][0]
        Q,D=n(r['q']),n(f).mean(0)
        for key,read in (op['opening']|{k:op['half'][k] for k in ('linear','angular') if 'half' in op}).items():
            o=n(plan['points']['Camera'] if key.startswith('camera') else plan['M'] if key in ('centered_ray','moved_origin') else plan['points']['Eye'])
            v=n(r['angular'] if key=='angular' else (D-o if key=='camera_door' else Q-o) if key in ('centered_ray','camera_door','camera_shell') else r['d'])
            v=v/np.linalg.norm(v)
            close(o,read['origin'])
            close(v,read['direction'])
            t,u,w=ray(f,o,v,read['incidence'])
            close(read['jamb_margin'],min(u,1-u)*np.linalg.norm(n(f[1])-f[0]))
            if key.startswith('camera'):close(read['target'],Q if key=='camera_shell' else D)
            for ch,x in read['charts'].items():
                close(x['returned'],o)
                close(n(x['point'])-n(x['direction'])*t,x['origin'])
                close(x['origin'],o if ch=='A' else [o[0]+3,o[2]+5.02,.4-o[1]])
            counts[0]+=1
    print('Successor readings, transports',counts)
    assert counts==[48,128]
    witness=later
    code=Path('assets/js/at-rest-aperture.js').read_text()
    labels=code[code.index('const openingRayLabels'):code.index('class Aperture {')]
    fmt=code[code.index('function formatValue'):code.index('function tableCameraAccount')]
    harness=fmt+labels+"""
    const rows=JSON.parse(require('fs').readFileSync(0,'utf8'))
    const accounts=[]
    for (const row of rows) for(const k of Object.keys(openingRayLabels)){
        const r=openingRayRead(row,k)
        if (!r) continue
        for(const ch of ["B","A"]){
            const text=openingRayAccount(row,k,ch)
            if(!text.includes("chart "+ch+" from "+formatValue(r.charts[ch].origin))||
                !text.includes("Plane cut "+formatValue(r.charts[ch].point))||
                !text.includes("t "+formatValue(r.incidence.parameter)+" EX-TENT")||
                (r.target&&!text.includes("Target "+formatValue(r.charts[ch].target))))throw Error(k)
            accounts.push([row.door,k,ch,text])
        }
    }
    console.log(JSON.stringify(accounts))
    """
    raw=subprocess.check_output(['node','-e',harness],input=json.dumps([g['selected_plan'] for g in later['gallery']]),text=True)
    assert len(json.loads(raw))==96
    (out/'Accounts.json').write_text(raw)
    print('96 opening accounts passed')
if len(sys.argv)>3:
    js=Path('assets/js')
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
    const packet='''+json.dumps(witness['packets'])+'''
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
        q=tab(1000,{'index.html':harness,'three.js':'var exports={};(function(exports){\n'+Path(sys.argv[3]).read_text()+'\n})(exports);'})
        assert not errors,errors
        checks=q.evaluate("window.result")
        print('Changed corners',len(checks),max(max(x[3:]) for x in checks))
        assert len(checks)==16 and max(max(x[3:]) for x in checks)<1e-9
        (out/'Rendered.json').write_text(json.dumps(checks,indent=2))
