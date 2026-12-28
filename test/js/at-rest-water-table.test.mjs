import assert from "node:assert/strict"
import {test} from "node:test"
import {rehearse} from "../../assets/js/at-rest-water-table.mjs"

const idle = rehearse({}, "back")
test("pause and incomplete input leave HEAD NIL, onset freezes the raw between-rooming heading", () => {
  const paused = rehearse(idle, "pause")
  assert.equal(rehearse(paused, "begin", -5.710593137499642).pin, null)
  const resumed = rehearse(paused, "pause")
  assert.equal(rehearse(resumed, "begin", NaN).pin, null)
  const alpha = rehearse(resumed, "begin", -5.710593137499642)
  const beta = rehearse(resumed, "begin", 26.56505117707799)
  assert.notDeepEqual(alpha.pin.direction, beta.pin.direction)
  assert.equal(beta.pin.heading, 26.56505117707799)
  assert.equal(rehearse(beta, "begin", 45), beta)
  assert.equal(rehearse(beta, "complete"), beta)
  assert.equal(rehearse(beta, "partial").pin, beta.pin)
  assert.deepEqual(rehearse(beta, "withhold"), idle)
  assert.deepEqual(rehearse(resumed, "begin", 360).pin.direction, [0, 0, 1])
})

test("SQUEEZE needs a separate hold and direction; release clears the selected course", () => {
  assert.equal(rehearse(idle, "here"), idle)
  assert.equal(rehearse(idle, "across"), idle)
  const held = rehearse(idle, "hold")
  assert.equal(held.course, null)
  assert.equal(rehearse(held, "here").course, "here")
  const across = rehearse(held, "across")
  assert.equal(across.course, "across")
  assert.deepEqual(rehearse(across, "release"), idle)
})
