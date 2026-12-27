import assert from "node:assert/strict"
import test from "node:test"
import {groundwardTrial} from "../../assets/js/at-rest-groundward-ledge.js"

const initial = {across:0, up:0, out:0, tip:0, turn:0, aimUp:0, aimAcross:0, slide:0}
const run = (motion, options) => groundwardTrial({...initial, ...motion}, options)
const near = (a,b) => {
  assert.equal(a.length,b.length)
  for (const [i,value] of a.entries()) assert.ok(Math.abs(value-b[i]) < 1e-9, `${a} ≠ ${b}`)
}

test("equal ring gaps preserve the distinct reach, slide and fixed-face separation", () => {
  const cases = [[0,0,100,100],[10,0,90,90],[0,10,100,90],[10,10,90,80],[10,-10,90,100]]
  for (const [out,slide,monitor,ring] of cases) {
    const trial = run({out,slide})
    assert.equal(trial.gaps.monitor,monitor)
    assert.equal(trial.gaps.ring,ring)
    assert.deepEqual(trial.aim.point,[0,0,0])
    near(trial.trial.inverse,[0,0,0])
  }
  assert.deepEqual(run({}).approach.origin,[0,0,100])
})

test("tipping and hidden height resolve from three distinct registrations", () => {
  const level = run({})
  const tipped = run({tip:5})
  near(tipped.aim.point, [0,8.7488663525924,0])
  near(tipped.approach.origin,level.approach.origin)
  assert.notDeepEqual(tipped.approach.grip,level.approach.grip)
  const hidden = run({up:10,tip:-Math.atan(0.1)*180/Math.PI})
  near(hidden.ground.origin, level.ground.origin)
  near(hidden.aim.point, level.aim.point)
  assert.equal(hidden.ground.height-level.ground.height,10)
  for (const [i,corner] of hidden.approach.corners.entries()) near(hidden.ground.inverse[i],corner)
  const spread = run({tip:90})
  assert.ok(spread.ground.area < 1e-9)
  assert.equal(run({across:100}).ground.extension,true)
})

test("finite projection refuses parallel, backward, edge, and invalid observations", () => {
  for (const [motion,status] of [
    [{aimAcross:90},"parallel"], [{aimAcross:180},"backward"], [{aimAcross:65},"outside"],
    [{across:120},"outside"], [{out:100},"at-face"]
  ]) {
    const result = run(motion)
    assert.equal(result.aim.status,status)
    assert.equal(result.aim.point ?? null,null)
    near(result.trial.point,[0,0,0])
  }
  assert.equal(run({out:NaN}),null)
  const angled = run({aimAcross:15,aimUp:5})
  near(angled.aim.inverse,angled.approach.origin)
  assert.equal(angled.aimedCorners.length,4)
  assert.ok(angled.aimedCorners.every(corner=>corner.status==="hit"))
})

test("axis locks constrain response without removing movement from the observed pose", () => {
  const movement = {across:4,up:6,out:9,slide:10}
  const expected = {across:[4,0,0],up:[0,6,0],out:[0,0,9]}
  for (const lock of Object.keys(expected)) {
    const result = run(movement,{lock})
    near(result.approach.origin,[4,6,91])
    near(result.responseDelta,expected[lock])
    assert.equal(result.trial.slide,lock==="out" ? 0 : 10)
    assert.equal(result.gaps.monitor,91)
  }
  const newReference = {...initial,across:3,up:2,out:1}
  const fresh = run(movement,{lock:"up",reference:newReference,trialPoint:[10,0,0]})
  near(fresh.referenceDelta,[1,4,8])
  near(fresh.responseDelta,[0,4,0])
  near(fresh.trial.inverse,[10,0,0])
  near(run({}).trial.point,[0,0,0])
})

test("Fold and slide undo independently at CENTER and on the moving leaf", () => {
  const corner = [10,8,0]
  for (const fold of [-0.438527193,0,0.438527193]) {
    near(run({slide:10},{fold}).trial.point,[0,0,10])
    const folded = run({}, {trialPoint:corner,fold})
    const drawn = run({slide:10}, {trialPoint:corner,fold})
    near(folded.trial.inverse,corner)
    near(drawn.trial.inverse,corner)
    near(drawn.trial.folded,folded.trial.folded)
    near(drawn.trial.point,[...folded.trial.point.slice(0,2),folded.trial.point[2]+10])
  }
})
