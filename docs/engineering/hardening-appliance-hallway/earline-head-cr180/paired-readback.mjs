import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"

const git = (...args) => execFileSync("git", args, {encoding: "utf8"}).trim()
const executable = "96006d563060d6f899ff23da2aa2b8f7f28a2540"
const seal = "790d5b542905c17d52f29fb7fcef97803db61edd"
const path = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr180/browser.mjs"
assert.equal(git("rev-parse", "HEAD"), executable)

const original = git("show", seal + ":" + path)
const firstRead = "    const received = await evaluate("
const endFirstRead = "    assert.ok(received.tuple_ships"
const afterReload = "    assert.deepEqual(exceptions,[])"
for (const point of [firstRead, endFirstRead, afterReload]) {
  assert.equal(original.split(point).length, 2)
}
const repeated = original
  .replace(firstRead, "    const readRegion = () => evaluate(")
  .replace(endFirstRead, "    const received = await readRegion()\n" + endFirstRead)
  .replace(afterReload, [
    '    await open("#at-rest-things")',
    '    await activate("#at-rest-choice-ninth-perch")',
    '    await until(app+"?.context?.selected?.id === \'ninth-perch\'")',
    "    const reranged = await readRegion()",
    "    assert.deepEqual(reranged.tuple_ships,ships)",
    afterReload
  ].join("\n"))
  .replace("reciprocalRead:true,exactReload:true,relation:",
    "reciprocalRead:true,exactReload:true,exactRelationAfterReload:true,relation:")
await import("data:text/javascript;base64," + Buffer.from(repeated).toString("base64"))
