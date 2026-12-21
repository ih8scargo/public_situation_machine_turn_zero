import assert from "node:assert/strict"
import test from "node:test"
import {EmbodyingPreview, previewLine} from "../../assets/js/at-rest-embodying.mjs"

test("independent digits share signed motion and recovery without sharing ownership", () => {
  const state = new EmbodyingPreview()
  assert.equal(state.begin("a","xt-in","first"),false)
  assert.equal(state.occupy("first"),true)
  assert.equal(state.begin("a","xt-in","first"),true)
  assert.equal(state.begin("a","foot-1","first"),false)
  assert.equal(state.begin("b","xt-out","first"),false)
  assert.equal(state.begin("c","yt-in","wrong"),false)
  assert.equal(state.begin("c","yt-out","first"),true)
  assert.equal(state.read().common,0)
  assert.equal(state.read().differential,-1)
  assert.equal(state.track("a",-.25,"first"),true)
  assert.equal(state.read().left,-.25)
  assert.equal(state.release("c"),true)
  assert.equal(state.read().right,0)
  assert.equal(state.track("a",Infinity,"first"),false)
  assert.equal(state.occupy("second"),true)
  assert.deepEqual(state.read().active,[])
  assert.equal(state.track("a",1,"first"),false)
  state.clear()
  assert.equal(state.begin("d","curve","second"),false)
})

test("all four tracked Roller Feet stay distinct and line/curve Return stays finite", () => {
  const state = new EmbodyingPreview()
  const plane = {corners:[[0,0,1],[2,0,1],[2,2,1],[0,2,1]]}
  state.occupy("origin")
  for(const index of [1,2,3,4]) assert.equal(state.begin(index,"foot-"+index,"origin"),true)
  assert.deepEqual(state.read().feet,[1,2,3,4])
  assert.equal(state.begin("bend","curve","origin"),true)
  assert.equal(state.begin("thumb","extend","origin"),true)
  const trial = previewLine(plane,state.read())
  assert.deepEqual(trial.return,[...trial.points].reverse())
  assert.ok(trial.points.every(([x,y,z])=>x>=0 && x<=2 && y>=0 && y<=2 && z===1))
  assert.notEqual(trial.points[4][1],trial.points[0][1])
  assert.equal(state.select(3,3),false)
  assert.equal(state.select(0,3),true)
  assert.equal(state.read().plane,0)
  assert.deepEqual(state.read().active,[])
})
