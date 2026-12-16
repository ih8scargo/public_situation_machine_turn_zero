// Isolated CPU fixture. No DOM, canvas, renderer or device.
const fs = require('node:fs'), assert = require('node:assert/strict')
const {REVISION, Matrix4, Vector3, PerspectiveCamera} = require('three')
assert.equal(REVISION, '184')
const {a,b,eye} = JSON.parse(fs.readFileSync(0))
const V = p => new Vector3(...p)
const frame = f => new Matrix4().makeBasis(V(f.u),V(f.v),V(f.normal)).setPosition(V(f.center))
const local = frame(a), reciprocal = frame(b).multiply(local.clone().invert())
const camera = new PerspectiveCamera(44,1,0.025,10*12)
camera.position.copy(V(eye))
camera.lookAt(V(a.center))
camera.updateMatrixWorld()
const rows = a.ends.map((p,i)=>{
  const q = V(p).applyMatrix4(local.clone().invert())
  const ndc = V(p).project(camera)
  return {local:q.toArray(), ndc:ndc.toArray(), inside:ndc.toArray().every(x=>Math.abs(x)<=1),
    forward:V(p).applyMatrix4(reciprocal).distanceTo(V(b.ends[i])),
    roundtrip:ndc.clone().unproject(camera).distanceTo(V(p))}
})
const near = V(a.center), far = near.clone().lerp(camera.position,-1)
const u=near.clone().project(camera), v=far.clone().project(camera)
const flatCollision = Math.hypot(u.x-v.x,u.y-v.y)
assert(flatCollision<1e-12 && Math.abs(u.z-v.z)>1e-4)
assert(rows.every(r=>r.forward<1e-12 && r.roundtrip<1e-11))
assert(Math.abs(local.determinant()-1)<1e-12)
console.log(JSON.stringify({REVISION,rows,flatCollision,depths:[u.z,v.z],det:local.determinant()}))
