import assert from "node:assert/strict"
import test from "node:test"
import {readFileSync} from "node:fs"
import {registerDoors,position,monitorPoint,collarFrame} from "../../assets/js/at-rest-gallery-plan.mjs"
const {doors} = JSON.parse(readFileSync(new URL("../../priv/grounding/eighteenth/responsive-registration.json",import.meta.url)))
const things = new Map(doors.map(d => [d.id,{registration:d,id:d.id}]))
const rows = registerDoors(things)

test("survey remains ordered at every displayed step, across SIX and the seam", () => {
  const angles = [0,32.275644,79.765197,129.400661,195.172915,253.909184,288.239401,325.905022]
  for (let i=0;i<8;i++) {
    const row = rows[i]
    assert.equal(row.regular,45*i)
    assert.ok(Math.abs(row.survey-angles[i]) < 1e-6)
    for(let f=0; f<=100; f++) {
      const {angle,right,forward} = position(row,f/100)
      assert.ok(angle < (i===7 ? 360 : position(rows[i+1],f/100).angle))
      assert.ok(Math.abs((Math.atan2(right,forward)*180/Math.PI+360)%360-angle)<1e-10)
      assert.equal(row.door.id,doors[i].id)
    }
  }
  assert.ok(position(rows[5],1).angle > 247.5)
  assert.ok(position(rows[1],0).right > 0)
  assert.equal(registerDoors(new Map()),null)
})

test("near face and prepared UVW remain separate from filed shaft", () => {
  assert.deepEqual(monitorPoint({eye:[3,1.63,-3],center:[3,2.4,-1],faces:{A:{origin:[3,2.4,-1.01]}}}),
    [3,2.39615,-1.01])
  const c=collarFrame([[2.25,1.275,-1.425],[2.0629171306613032,1.5556243040080455,-1.518541434669349]],doors[0].bearing)
  assert.ok(Math.abs(c.wMargin+.007508394)<1e-9)
  assert.ok(Math.abs(c.exit[1]-.02)<1e-12)
  for (const [i,axis] of c.basis.entries()) {
    for (const [j,other] of c.basis.entries())
      assert.ok(Math.abs(axis.reduce((a,v,k)=>a+v*other[k],0)-Number(i===j))<1e-12)
  }
})
