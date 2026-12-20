"""Exercise the unmodified pointer methods from the pinned native root with Node and Three.js.
The camera and canvas dimensions are a test fixture. No browser or server state is acquired.
"""
from pathlib import Path
import subprocess

source = Path("assets/js/at-rest-aperture.js").read_text()
viewer = Path("docs/architecture/inspectioning/convergence/viewer.in.html").read_text()

def method(name):
    start = source.index("\n  "+name+"(")
    return source[start:source.index("\n  }", start)+4]

js = """
import assert from 'node:assert/strict'
import * as THREE from './assets/node_modules/three/build/three.module.js'
import {pivotOrbit,rangeOrbit,orbitPanScale} from './assets/js/at-rest-orbit.js'
const vector = v => new THREE.Vector3(...v)
const endpoints = [[1.8,1.1,-1],[4.2,1.1,-1]]
class Fixture {
  constructor(){
    this.native={phase:'rest'}
    this.rehearsal={phase:'rest'}
    this.mode='orbit'
    this.model={view:{yaw:0,elevation:0,center:vector([3,1.1,-1]),range:4},span:4}
    this.contacts=new Map()
    this.captured=new Set()
    this.requests=[]
    this.canvas={clientWidth:800,clientHeight:600,closest:()=>null,focus(){},
      getBoundingClientRect:()=>({left:0,top:0,width:800,height:600})}
    this.aperture={setPointerCapture:i=>this.captured.add(i),
      hasPointerCapture:i=>this.captured.has(i),releasePointerCapture:i=>this.captured.delete(i)}
    this.camera=new THREE.OrthographicCamera(-2,2,1.5,-1.5,.1,100)
    this.camera.position.set(3,1.1,3)
    this.camera.updateMatrixWorld()
    this.ray=new THREE.Raycaster()
    this.architecture={section:'on-on',source:{on_on:{station:0,bar:{endpoints}}},draw(){}}
  }
  element(){return {}}
  invalidate(){}
  hover(){}
  moveOnOn(...args){this.requests.push(args)}
  send(type,id,x,primary=true,y=300){
    this.pointer({type:'pointer'+type,pointerId:id,clientX:x,clientY:y,button:0,
        target:this.canvas,isPrimary:primary,pointerType:'touch'})
    if(type==='up'||type==='cancel') this.captured.delete(id)
  }
""" + "\n".join(method(k) for k in ['pointer','doorGesture','restepGesture','rehearseGesture',
    'purchaseOnOn','cancelOnOnDrag','orbit','moveRange','pan']) + """
}
for(const [l,r] of [[1,1],[-1,-1],[1,-1],[1,2],[0,1]]){
  const f=new Fixture()
  f.send('down',17,160)
  f.send('down',23,640,false)
  assert.equal(f.onOnDrag.id,17)
  assert.deepEqual([...f.contacts.keys()],[23])
  f.send('move',17,160+80*l)
  f.send('move',23,640+80*r,false)
  assert.equal(f.onOnDrag.current,l)
  assert.equal(f.model.view.yaw,-r*Math.PI/5)
  assert.equal(f.requests.length,0)
  f.send('up',23,640+80*r,false)
  assert.equal(f.onOnDrag.id,17)
  f.send('up',17,160+80*l)
  assert.equal(f.requests.length,l===0?0:1)
  if(l) assert.equal(f.requests[0][0],l)
  assert.equal(f.architecture.onOnPreview,null)
  const common=(l+r)/2, differential=(r-l)/2
  assert.equal(common-differential,l)
  assert.equal(common+differential,r)
  console.log(JSON.stringify({mode:'isolated ON-ON preview',source:'Computatorium.reference/0 · bar',
    owner:null,pocket:null,plane:null,contactIds:[17,null],requestedStations:[l,r],
    candidate:{common,differential},observed:{station:l,secondStation:null,yaw:f.model.view.yaw},
    refusal:'no second Bar contact',acquisition:null}))
}
for(const primary of [true,false]){
  const f=new Fixture()
  f.send('down',17,160)
  f.send('move',17,240)
  const held=f.architecture.onOnPreview.slice()
  f.send('down',23,640,primary)
  assert.equal(f.onOnDrag.id,17)
  f.send('cancel',23,640,primary)
  assert.deepEqual(f.architecture.onOnPreview,held)
  f.send('cancel',17,240)
  assert.equal(f.requests.length,0)
}
for(const release of ['up','cancel']){
  const f=new Fixture()
  f.send('down',17,160)
  f.send('down',23,640,false)
  f.send('move',17,240)
  f.send(release,17,240)
  f.send('move',23,560,false)
  f.send('move',17,320)
  f.send('up',23,560,false)
  assert.equal(f.requests.length,release==='up'?1:0)
  assert.equal(f.onOnDrag,null)
  assert.equal(f.contacts.size,0)
  assert.equal(f.architecture.onOnPreview,null)
}
const f=new Fixture()
f.send('down',8,132) // 28 pixels beyond finite Bar
assert.ok(!f.onOnDrag)
f.send('cancel',8,132)
for(const [id,x,d] of [[9,160,1],[10,640,-1]]){
  f.send('down',id,x)
  f.send('move',99,400,false)
  assert.equal(f.onOnDrag.current,0)
  f.send('move',id,x+d*80)
  f.send('up',id,x+d*80)
}
assert.deepEqual(f.requests.map(x=>x[0]),[1,-1])
for (const [i,[,p]] of f.requests.entries())assert.ok(vector(p).distanceTo(vector(endpoints[i]))<1e-9)
const canvas={setPointerCapture(){},focus(){}}, camera={scale:100,az:0,el:0}
const clamp=(v,l,h)=>Math.min(h,Math.max(l,v)),draw=()=>{},sub=(a,b)=>a.map((v,i)=>v-b[i])
""" + viewer[viewer.index("const touches=new Map()"):viewer.index("canvas.oncontextmenu")] + """
const touch=(type,id,x)=>canvas['onpointer'+type]({pointerId:id,clientX:x,clientY:0})
touch('down',1,0);touch('down',2,100);touch('move',2,150)
assert.equal(camera.scale,150)
touch('cancel',2,150);touch('up',1,0)
assert.equal(touches.size,0)
console.log('legacy scale',camera.scale)
"""
subprocess.run(["node","--input-type=module"], input=js, text=True, check=True)

# Separate workshop hook, with capture and network delivery replaced by observation only.
subprocess.run(["node","--input-type=module"],input="""
import assert from 'node:assert/strict'
import {SeventhBar} from './assets/js/workshop/seventh-bar.js'
const el=new EventTarget(), sent=[]
el.dataset={stageToken:'initial'}
el.setPointerCapture=()=>{}
const hook={...SeventhBar, el, pushEvent:(name,data)=>sent.push([name,data])}
hook.mounted()
function fire(type,id,y=0){
  el.id='seventh-bar-draw'
  el.dispatchEvent(Object.assign(new Event(type),{pointerId:id,clientX:id,clientY:y,button:0}))
}
for(const release of ['pointercancel','lostpointercapture']){
  fire('pointerdown',1);fire('pointerdown',2)
  assert.equal(hook.draw.pointer,2)
  fire(release,1)
  assert.equal(hook.draw,null)
  fire('pointerup',2,24)
  assert.equal(sent.length,0)
}
fire('pointerdown',1);fire('pointerdown',2)
fire('pointerup',1,25)
assert.equal(sent.length,0)
el.dataset.stageToken='changed'
fire('pointerup',2,25)
assert.deepEqual(sent,[['card-motor',{operation:'stage_seventh',token:'initial'}]])
hook.destroyed()
console.log("Workshop emitted one captured-token request, intercepted before delivery")
""",text=True,check=True)

import json
import math
survey=json.loads(Path("priv/grounding/eighteenth/responsive-registration.json").read_text())
floor=survey["floor"]
pockets=json.loads(Path("priv/grounding/twentieth/twentieth-c-relationings.json").read_text())["pockets"]
anchors=[[(x+y+z)/3+d for x,y,z,d in zip(a,b,[3,0,-3],[0,1.025,0])]
         for a,b in zip(floor,floor[1:])]
assert len(anchors)==8
for p in pockets:
    nearest=min(range(8),key=lambda i:math.dist(anchors[i],p["center"]))
    print(p["key"], "closest Table",nearest+1,math.dist(anchors[nearest],p["center"]))
    assert nearest==7 and p["atlas"]=="ROOMING/01"
