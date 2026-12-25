import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
import test from "node:test"
import {turnAbout} from "../../assets/js/workshop/floatationing/aperture.js"
import {pick, surfaceHits, sweepRegarding} from "../../assets/js/workshop/floatationing/inspection.js"
import {add, look, projection, scale, scene, sectionPlane, subtract, unit} from "../../assets/js/workshop/floatationing/renderer.js"

const read = path => JSON.parse(readFileSync(new URL("../../" + path, import.meta.url)))
const atlas = read("docs/architecture/inspectioning/machine-atlas/source-world.json")
const historical = read("docs/architecture/inspectioning/gobbs-commissioning/round-one-through-geometry-witness.json").sweepRefusal
const current = read("docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr250/qualification.json").legacy_aperture.named_glass_opaque_sweep
const world = process.env.PSM_CR252_NATIVE_WORLD && JSON.parse(readFileSync(process.env.PSM_CR252_NATIVE_WORLD))
const open = {section: "open", bearing: "inspection", arriving: true}
const displaySection = {...open, section: "slice"}
const glassID = "cb:glass/face/0"
const monitorID = "cb:monitor/face/0"

function stockFace(id, transparent) {
  const source = atlas.stock[id]
  const [[left, down, front], [right, up]] = source.bounds
  return {id: id + "/face/0", revision: source.revision, transparent, clip: true,
    face: [[left, down, front], [right, down, front], [right, up, front], [left, up, front]]}
}

const geometry = world ? scene(world, open) : {
  surfaces: [stockFace("cb:monitor", false), stockFace("cb:glass", true)], paths: []
}
const sectionGeometry = world ? scene(world, displaySection) : geometry
const start = record => turnAbout(record.eye, record.origin, record.axis, -record.angle)
const replay = (stock, record, sign = 1) =>
  sweepRegarding(stock, start(record), record.origin, record.axis, sign * record.requested)
const close = (value, expected) => assert.ok(Math.abs(value - expected) < 1e-9, JSON.stringify({value, expected}))
const closePoint = (value, expected) => value.forEach((v, index) => close(v, expected[index]))

test("CR-252 exact historical Glass LOCK stops on the opaque Monitor in Open and Section", () => {
  const glass = geometry.surfaces.find(surface => surface.id === glassID)
  assert.equal(glass.revision, historical.revision)
  for (const stock of [geometry, sectionGeometry]) {
    const result = replay(stock, historical)
    assert.equal(result.samples, 28)
    close(result.angle, historical.angle)
    close(result.attempted, historical.obstruction.attempted)
    closePoint(result.eye, historical.eye)
    closePoint(result.obstruction.point, historical.obstruction.point)
    assert.equal(result.obstruction.id, monitorID)
    assert.equal(Boolean(result.obstruction.transparent), false)
    const returned = turnAbout(result.eye, historical.origin, historical.axis, -result.angle)
    closePoint(returned, start(historical))
  }
})

test("CR-252 centered Glass LOCK clears both signed sweeps while the direct Monitor control hits", () => {
  for (const stock of [geometry, sectionGeometry]) {
    for (const sign of [-1, 1]) {
      const result = replay(stock, current, sign)
      assert.equal(result.samples, 36)
      close(result.angle, sign * current.requested)
      assert.equal(result.obstruction, undefined)
    }
  }

  const target = [3, 2.4, -1.01]
  const eye = add(target, [0, 0, -0.5])
  const hits = surfaceHits(geometry, eye, unit(subtract(target, eye)), sectionPlane(open))
  assert.equal(hits.find(hit => !hit.transparent)?.id, monitorID)
})

test("CR-252 projects the filed Glass point to a source-matched pointer on the ordinary picker", () => {
  const travelEye = start(historical)
  const localEye = add(travelEye, scale(unit(subtract(travelEye, historical.origin)), .25))
  const camera = {...look(localEye, current.origin), aspect: 1}
  const width = 858, height = 858
  const pointer = projection(historical.origin, camera, width, height)
  const [picked] = pick({geometry, camera, width, height}, open, pointer.x, pointer.y)
  assert.equal(picked.id, glassID)
  assert.equal(picked.revision, historical.revision)
  closePoint(picked.point, historical.origin)
})
