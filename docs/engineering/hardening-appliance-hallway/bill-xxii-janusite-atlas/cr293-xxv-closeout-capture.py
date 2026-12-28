"""Disposable local fixtures only. Reuse signed synthetic opening setup."""
import sys,json
from pathlib import Path
import subprocess
cut=subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip()
assert cut=="f8f98c559404683a9b16f92224eba146066e17d5"
import math,csv
def measure(chart,mode,p):
    def sub(x,y):return [a-b for a,b in zip(x,y)]
    def advance(x,y,t):return [a+t*b for a,b in zip(x,y)]
    def dot(x,y):return sum(a*b for a,b in zip(x,y))
    def A(q):return q if chart=='A' else [q[0]-3,.4-q[2],q[1]-5.02]
    square=p['square']
    C=square['origin']
    R,U,N=square['axes']
    H=p['eye']
    assert square['receiving_side']=='negative depth'
    assert p['pin']==p['confirmation']==p['fitted']==p['incidence']['veiling']==None
    assert p['ancestryLength']==0
    assert math.dist(p['address'],[-.02,.605,-3.1])<1e-12
    assert math.dist(A(H),[3,1.63,-3])<1e-12
    assert math.dist(A(p['foot']),[4.148271192999837,1.76,-2.0346641686300395])<1e-10
    def local(q):return [dot(sub(q,C),axis) for axis in [R,U,N]]
    signs=[]
    for i,q in enumerate([p['center']]+p['outline']):
        v=sub(q,H)
        incidence=dot(v,N)/math.hypot(*v)
        ratio=dot(sub(C,H),N)/dot(v,N)
        hit=advance(H,v,ratio)
        u,y,z=local(hit)
        margin=min(.42-abs(u),1.025-abs(y))
        error=math.dist(advance(hit,v,-ratio),H)
        assert abs(z)<1e-12 and error<1e-12 and incidence>0 and ratio>1
        if not i:
            assert math.dist(hit,p['incidence']['point'])<1e-12
            assert abs(margin-p['incidence']['edge_margin'])<1e-12
        signs.append(margin>0)
        yield [cut,chart,mode,p['revision'],i,*local(q),*A(q),incidence,ratio,ratio*math.hypot(*v),u,y,margin,'HIT' if margin>=0 else 'MISS',error]
    assert signs==[True,True,False,False,True]
if sys.argv[1]=='--ledger':
    writer=csv.writer(sys.stdout,lineterminator=chr(10))
    writer.writerow('build chart arrangement revision center0_corner1to4 right up depth A_x A_y A_z incidence ray_multiplier ray_distance hit_right hit_up margin extended_ray eye_error'.split())
    for chart,file in zip('AB',sys.argv[2:],strict=True):
        lines=Path(file).read_text().splitlines()
        assert lines[0].startswith('GUARDS') and lines[-2].startswith('FOREIGN')
        assert json.loads(lines[-1])['bothBack']
        points=[json.loads(l[5:]) for l in lines if l.startswith('POINT')]
        assert points[0]==points[1]
        for mode,p in zip(['WITHIN','ALONGSIDE WITH'],points,strict=True):
            writer.writerows(measure(chart,mode,p))
    sys.exit()
source=Path(__file__).with_name('cr293-xxv-opening-capture.py').read_text().replace('a010b4bb70c6eff0a57090b5d9be7e40f13acf9a',cut)
exec(source[:source.rindex("    subprocess.run(['node'")].replace('with tempfile.TemporaryDirectory() as tmp:', 'tmp_holder=tempfile.TemporaryDirectory()\ntmp=tmp_holder.name\nif True:'))
env.update(PSM_EIGHT_PROFILES=tmp+'/profiles',PSM_EIGHT_REPLAY=sys.argv[1])
script=Path('test/browser/cr293_eight_doors.mjs').read_text()
script=script.replace('"B", 5,','"B", 1,').replace('"B", 3,','"B", 1,').replace('for (const index of targets)', 'for (const index of [1])')
script=script.replace('plan === "within" ? "0.02" : "0.04"','"0.02"')
script=script.replace('    const retained = await read()', '''    const retained = await read()
    const hookNode=page.locator("#at-rest-hook")
    await hookNode.evaluate(n=>{
      const h=window.liveSocket.owner(n).getHook(n).appliance.hook
      const send=h.pushEvent.bind(h)
      h.pushEvent=(event,params,cb,...args)=>event!=="at-rest-gallery-framing"?send(event,params,cb,...args):
        send(event,params,(reply,...rest)=>{
          if(reply.framing?.file?.placement)n.latest=structuredClone(reply.framing)
          return cb(reply,...rest)
        },...args)
    })
    const snap=()=>hookNode.evaluate(n=>{
      const app=window.liveSocket.owner(n).getHook(n).appliance
      const f=n.latest
      app.camera.updateMatrixWorld()
      return {first:f.first,placement:f.file.placement,owner:f.owner,chart:f.chart,eye:f.eye,
        door:f.door,bearing:f.bearing,stanchion:f.fixed_stanchion,seat:f.local_seat,
        firstTouch:app.context.native_iii.first_touch,standing:app.context.standing,
        camera:app.camera.matrixWorld.toArray()}
    })
    const compare=(a,b)=>{for(const k in a)assert.ok(JSON.stringify(a[k])===JSON.stringify(b[k]),k)}
    let baseline,source
    const geometry=async()=>hookNode.evaluate(n=>{
      const p=n.latest.file.placement
      return {square:p.square,eye:p.seated_eye,outline:p.trial_outline,center:p.original_point,
        address:p.address,incidence:p.incidence,foot:p.proposed_footing.point,revision:p.source.revision,
        ancestryLength:p.source.ancestry.length,pin:p.first_pinning,fitted:p.fitted,confirmation:p.confirmation}
    })''')
script=script.replace('        const accepted = await fileRead.textContent()', '''        const accepted = await fileRead.textContent()
        source=(await snap()).placement.source''')
script=script.replace('        const firstAfter =', '''        const beforeTwo=await snap()
        compare({source},{source:beforeTwo.placement.source})
        if(baseline)compare(baseline,beforeTwo)
        baseline=beforeTwo
        const firstAfter =''').replace('        assert.equal(await firstReading.textContent(), firstAfter)','''        compare(beforeTwo,await snap())
        assert.equal(await firstReading.textContent(), firstAfter)''')
script=script.replace('        const before = await read()', '''        const before = await read()
        const closedOne=await snap()
        compare({source},{source:closedOne.placement.source})
        console.log("POINT"+JSON.stringify(await geometry()))''')
script=script.replace('        const addressBeforeBack =', '''        const elevated=await snap()
        assert.notDeepEqual(elevated.camera,closedOne.camera)
        compare(closedOne,{...elevated,camera:closedOne.camera})
        const addressBeforeBack =''')
script=script.replace('        assert.equal(await addressRead.textContent(), addressBeforeBack)', '''        compare(closedOne,await snap())
        assert.equal(await addressRead.textContent(), addressBeforeBack)
        await press(framing.getByRole("button",{name:"Visit succeeding framing UP OVER"}))
        await identity.getByText(/Succeeding framing/).waitFor()
        await press(framing.getByRole("button",{name:"BACK to current framing"}))
        await identity.getByText(/Current framing/).waitFor()
        compare(closedOne,await snap())
        await press(framing.getByRole("button",{name:"BACK to Gallery bearings"}))
        await page.locator("[data-gallery-framing]:not([open]) > summary:focus").waitFor()
        await reveal(framing,firstPlace)
        await fileRead.getByText(/Antecedent File/).waitFor()
        compare(closedOne,await snap())''')
script=script.replace('    for (const index of [...ordering.slice(1).reverse(), first]) await go(index)','    await go(first)')
script=script.replace('    console.log(JSON.stringify({build, owner, circuit:true','''    compare({source},{source:(await snap()).placement.source})
    console.log(JSON.stringify({build, owner, bothBack:true''')
# The Folder click returns before the next server step can be used.
script=script.replace('        const wrong = await send("file",', '''        await groundwardEntries.locator('[data-id="garden-log"]').waitFor()
        const other=await send("file",{id:"garden-notes",revision:source.revision},"at-rest-groundward")
        assert.match(other.refusal,/exact source revision/)
        const wrong = await send("file",''')
script=script.replace('        await pickFile("garden-log")','''        console.log("GUARDS",JSON.stringify([other.refusal,wrong.refusal]))
        await pickFile("garden-log")''')
script=script.replace('    const wrong = await send(null,','''    const preForeign=await snap()
    const wrong = await send(null,''').replace('    assert.match(wrong.refusal, /original FIRST TOUCH/)','''    assert.match(wrong.refusal, /original FIRST TOUCH/)
    compare(preForeign,await snap())
    console.log("FOREIGN",wrong.refusal)''')
subprocess.run(['node','--input-type=module'],input=script,text=True,env=env,check=True)
