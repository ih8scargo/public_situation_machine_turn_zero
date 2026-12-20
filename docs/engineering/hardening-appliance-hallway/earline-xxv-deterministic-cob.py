"""Run with Python Playwright and Chromium against the isolated development fixture."""
import json
import math
import statistics
from playwright.sync_api import sync_playwright

base = 'http://127.0.0.1:4179/workshop/'
with sync_playwright() as pw:
    browser = pw.chromium.launch(executable_path='/usr/bin/chromium',
        args=['--no-sandbox','--disable-gpu','--disable-accelerated-2d-canvas','--enable-unsafe-swiftshader'])
    page = browser.new_page(viewport={'width':1200,'height':900})
    errors = []
    page.on('pageerror', lambda error: errors.append(str(error)) or print(str(error)[:200]))
    page.on('console',lambda msg: print(msg.type,msg.text[:110],flush=True) if msg.type=='error' else None)
    page.set_default_timeout(90000)
    page.goto(base+'engineering-quarry/diorama-at-rest')
    page.wait_for_selector('#diorama-at-rest[data-ready="true"]')
    host = page.locator('#diorama-at-rest')
    def view():
        return json.loads(host.get_attribute('data-regarding'))
    def record():
        return json.loads(page.locator('#diorama-record-text').text_content())
    page.locator('#diorama-wedge-4').click()
    page.wait_for_function("()=>document.querySelector('#diorama-at-rest').dataset.selectedSource.endsWith('030')")
    print("ready and selected",flush=True)
    def settled():
        page.evaluate("()=>new Promise(done=>requestAnimationFrame(()=>requestAnimationFrame(()=>done(true))))")
        return view()
    original = settled()
    story = record()['storybooking']
    signed = json.loads(host.get_attribute('data-comparisons'))
    pivot = signed['post']['native'][0]
    assert pivot == [3,0,-3]
    times, poses = [], []
    page.locator('#diorama-90544').evaluate('el=>el.open=true')
    page.evaluate("""() => document.addEventListener('click', e=>{
        if(e.target.id.startsWith('diorama-rotation-')) window.earStart=performance.now()
    },true)""")
    def turn(button, index):
        page.locator('#diorama-rotation-'+button).click()
        data = page.evaluate("""async index=>{
          let frame=()=>new Promise(resolve=>requestAnimationFrame(resolve))
          const host=document.querySelector('#diorama-at-rest')
          let expected=JSON.parse(host.dataset.comparisons).roundabout[index]
          for(let i=0;i<120;i++){
            await frame()
            let r=JSON.parse(document.querySelector('#diorama-record-text').textContent)
            if(r.comparison?.rotation?.id===expected.id){
              await frame()
              return [performance.now()-window.earStart,r.comparison.rotation,
                      JSON.parse(host.dataset.regarding),r.storybooking]
            }
          }
          throw Error('missing signed position '+index)
        }""", index)
        ms, pose, v, after = data
        assert pose == signed['roundabout'][index] and story == after
        assert pose['rest_digest'] == signed['frozen_pose']['digest']
        assert math.dist(pose['eye'], v['eye']) < 1e-8
        assert math.dist(pose['camera']['n'], v['forward']) < 1e-8
        angle = math.radians(pose['angle_about_plus_Y'])
        ideal = [3-4.25*math.sin(angle),2.75,-3-4.25*math.cos(angle)]
        assert math.dist(ideal,v['eye']) < 1e-8
        print(pose['id'],round(ms,2),v['selected']['id'],flush=True)
        return ms,v
    for i in range(18):
        ms,v=turn('next' if i<9 else 'back',i)
        times.append(ms)
        poses.append(v)
        assert v['selected']==poses[0]['selected']
    for a,b in zip(poses[:9],reversed(poses[9:])):
        assert math.dist(a['eye'],b['eye']) < 1e-8
        assert math.dist(a['forward'],b['forward']) < 1e-8
    print('milliseconds min median max',min(times),statistics.median(times),max(times),flush=True)
    turn('next',0)
    turn('next',1)
    turn('next',2)
    _,at135=turn("next",3)
    _,restart=turn("back",9)
    print("change of order distance",math.dist(at135["eye"],restart["eye"]))
    page.locator('#diorama-return').evaluate('e=>e.click()')
    assert settled()==original, (view(),original)
    assert view()==original and record()['storybooking']==story
    print('Post Return restored',flush=True)
    for key in 'abc':
        page.locator('#diorama-increment-'+key).click()
        assert host.get_attribute('data-increment')==key
        prior=settled()
        for i in range(9):
            _,v=turn('next',i)
            assert host.get_attribute('data-increment')=='b'
            assert host.get_attribute('data-section')=='open'
            assert host.get_attribute('data-native-transition')==''
            assert v['selected']==prior['selected']
        page.locator('#diorama-return').evaluate('e=>e.click()')
        actual=settled()
        print('Return differences', [k for k in prior if actual.get(k)!=prior[k]])
        assert actual==prior, (actual,prior)
        assert host.get_attribute('data-increment')==key
        print('restored increment',key,flush=True)
    page.goto(base+'wedging-geometry')
    page.wait_for_selector('.phx-connected')
    wheel=page.locator('#sw-wheel')
    scene=page.locator('#sw-scene')
    def camera():
        return json.loads(scene.get_attribute('data-camera'))
    def model():
        return page.locator('#sw-renderer').get_attribute('data-model')
    for name in ['section','flat','plan','within','ceiling','contraption','volume','groundward','external']:
        if name=='external':
            page.locator('#sw-view-section').click()
            page.wait_for_selector('#sw-scene[data-view="section"]', state='attached')
        page.locator('#sw-alongside' if name=='external' else '#sw-view-'+name).click()
        page.wait_for_selector(f'#sw-scene[data-view="{name}"]:not([data-inspection])', state='attached')
        before,source=camera(),model()
        if name=='section':
            wheel.scroll_into_view_if_needed()
            box=wheel.bounding_box()
            x,y,r=box['x']+box['width']/2,box['y']+box['height']/2,box['width']*.36
            page.mouse.move(x,y-r)
            page.mouse.down()
            page.mouse.move(x+r,y,steps=6)
            page.mouse.up()
            angle=90
        else:
            wheel.press('Shift+ArrowRight')
            angle=45
        page.wait_for_function("""a=>document.querySelector('#sw-scene[data-inspection="active"] text:last-child')?.textContent.includes('AROUND ABOUT '+a+'°')""",arg=angle)
        assert camera()!=before and model()==source
        print(name,angle,scene.is_visible(),'eye displacement',math.dist(before["eye"],camera()["eye"]) if "eye" in before and "eye" in camera() else "no paired Eye field",flush=True)
        page.locator('#sw-wheel-return').click()
        page.wait_for_selector('#sw-scene:not([data-inspection])', state='attached')
        assert camera()==before and model()==source
    assert not errors,errors
    print('Wheel Return restored')
    browser.close()
