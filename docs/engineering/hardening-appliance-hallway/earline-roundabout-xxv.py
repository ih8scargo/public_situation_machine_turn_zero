"""Run from the detached native root. Synthetic CSS and projection inputs."""
import subprocess
subprocess.run(['node','--input-type=module'],input="""
import assert from 'node:assert/strict'
import {reference} from './assets/js/at-rest-reciprocal-wedging.js'
globalThis.window={innerWidth:800,innerHeight:600}
const story={optics:{wedging:{openings:[[[-1,-1],[1,-1],[1,1],[-1,1]]]}},
  receiver:{native:[[0,0,0],[0,0,2]]}}
const read=(width,x)=>reference(story,{getBoundingClientRect:()=>({width,height:300})},
  ([,y,z])=>({x,y,z}))
const a=read(400,0), b=read(400,.5)
assert.deepEqual(a.near,b.near)
assert.deepEqual(a.projected,[[200,150],null])
assert.deepEqual(b.projected,[[300,150],null])
assert.equal(read(0,0),null)
assert.notDeepEqual(a.near,read(600,0).near)
console.log('Screen projection, clipping, resize and zero width passed')
""",text=True,check=True)
