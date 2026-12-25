import assert from "node:assert/strict"
import test from "node:test"
import {readClothespinFrame} from "../../assets/js/workshop/clothespin-toy-box.js"

const pink = [245, 39, 156, 255]
const cyan = [17, 208, 237, 255]

function frame(marks) {
  const width = 160, height = 96
  const data = new Uint8ClampedArray(width * height * 4)

  for (const {x, y, radius, color} of marks) {
    for (let py = Math.max(0, y - radius); py <= Math.min(height - 1, y + radius); py++) {
      for (let px = Math.max(0, x - radius); px <= Math.min(width - 1, x + radius); px++) {
        if (Math.hypot(px - x, py - y) <= radius) data.set(color, 4 * (py * width + px))
      }
    }
  }

  return {data, width, height}
}

const jaws = (separation, radius = 4) => [
  {x: 96 - separation / 2, y: 48, radius, color: pink},
  {x: 96 + separation / 2, y: 48, radius, color: cyan}
]

test("the two camera markers give a stable midpoint and distinguish open from squeezed", () => {
  const open = readClothespinFrame(frame(jaws(30)))
  const closed = readClothespinFrame(frame(jaws(10)))

  assert.equal(open.x, .6)
  assert.equal(open.y, .5)
  assert.equal(closed.x, open.x)
  assert.equal(closed.y, open.y)
  assert.equal(open.gap, 3 * closed.gap)
})

test("marker size normalizes jaw distance across changes of apparent scale", () => {
  const near = readClothespinFrame(frame(jaws(32, 8)))
  const far = readClothespinFrame(frame(jaws(16, 4)))
  assert.ok(Math.abs(near.gap - far.gap) < .03)
})

test("missing, clipped, and ambiguous jaws do not report a clothespin", () => {
  const [first, second] = jaws(30)
  assert.equal(readClothespinFrame(frame([first])), null)
  assert.equal(readClothespinFrame(frame([first, {...second, x: 159}])), null)
  assert.equal(readClothespinFrame(frame([first, second, {...second, x: 37}])), null)
})
