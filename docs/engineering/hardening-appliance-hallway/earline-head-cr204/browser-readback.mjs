import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {writeFile} from "node:fs/promises"
import {join} from "node:path"
import {pathToFileURL} from "node:url"

const seal = "4525f38a967643a9ae6c8a3d365c78d8c96219d9"
const source = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr202/browser.mjs"
let program = execFileSync("git",["show",seal + ":" + source],{encoding:"utf8"})
const anchor = "        toward:readings"
assert.equal(program.split(anchor).length,2)
program = program.replace(anchor, [
  "        zero:readings.center.clip, signedVisual:readings.center.visual,",
  "        ownerFramesDistinct:stagedData.supplying_here.grounding !== stagedData.receiving_here.grounding,",
  "        toward:readings"
].join("\n"))
const amended = join(process.env.GOBBS_CONJOINT_SCRATCH, "head-a-ordinary.mjs")
await writeFile(amended, program)
await import(pathToFileURL(amended))
