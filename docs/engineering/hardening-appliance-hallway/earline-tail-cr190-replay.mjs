import assert from "node:assert/strict"
import { readFile } from "node:fs/promises"

// Use the exact served driver's native route and trusted input. Start with the
// B owner and check the acquired-prefix stopping point in addition to the
// inherited controls, reciprocal returns and quiet state.
const driver = await readFile(
  "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr189/browser.mjs",
  "utf8"
)
const order = '[["a",1280,920,false],["b",390,844,true]]'
const releaseRead = '    await until(query("#ninth-course-acquired")+".hidden")'
const settledRelease = '    await until(`${parse(chooser)}?.ordinal === 9 && !${parse(chooser)}.line && ${query("#ninth-course-acquired")}.hidden`)'
const firstRead = "    const first = await openLine()"
assert.equal(driver.split(order).length, 2)
assert.equal(driver.split(firstRead).length, 2)
assert.equal(driver.split(releaseRead).length, 2)
const reciprocal = driver
  .replace(releaseRead, settledRelease)
  .replace(order, '[["b",390,844,true],["a",1280,920,false]]')
  .replace(firstRead, `${firstRead}
    assert.equal(first.course.intervals.length, 1)
    assert.equal(first.course.filed.intervals.length, 5)
    assert.equal(first.course.mark_distance_binding, null)
    assert.equal(first.regarding.e14.binding, null)
    assert.equal(first.regarding.groundward.ribbon_closure, null)
    assert.match(await evaluate(query("#ninth-course-road-regarding")+".textContent"),
      /E14 attachment unregistered.*Groundward SEAM mount pending/)
  `)
try {
  await import("data:text/javascript;base64," + Buffer.from(reciprocal).toString("base64"))
} catch (error) {
  console.error(error.message)
  console.error(error.stack?.split("\n")[1]?.replace(/data:[^ ]+(?=:\d+:\d+)/, "connected-driver"))
  process.exitCode = 1
}
