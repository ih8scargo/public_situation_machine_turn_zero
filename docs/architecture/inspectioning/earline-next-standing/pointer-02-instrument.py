"""Generate an inspection-only copy of the exact native fixture driver."""

from pathlib import Path
import subprocess
import sys

CANDIDATE = "bb7b1e1804afee689b683da7a992711ec41d744a"
DRIVER = "test/browser/appliance_ready_to_pretend.mjs"
source = subprocess.check_output(["git", "show", f"{CANDIDATE}:{DRIVER}"], text=True)


def extend(anchor, replacement):
    global source
    if source.count(anchor) != 1:
        raise ValueError(f"Expected one native witness anchor: {anchor}")
    source = source.replace(anchor, replacement)


extend('    if (process.env.PSM_VIEWPORT_WIDTH', '    if (width === 844) continue\n    if (process.env.PSM_VIEWPORT_WIDTH')
extend("    const before = await data()", """    let stagedStand, committedStand, secondPrepared
    const before = await data()""")
extend('        if (number === 9) {', '''        if (number === 9) {
          stagedStand = {view:reading.view, stand:reading.stand, string:reading.string_offices,
            authored:reading.authored, preparedReceiving:reading.prepared_receiving}''')
extend('      assert.equal(read.bearing.phase, "ACQUIRED")', '''      assert.equal(read.bearing.phase, "ACQUIRED")
      committedStand = {view:read.view, stand:read.stand, string:read.string_offices,
        authored:read.authored, bearing:read.bearing}''')
extend('      const prepared = (await data()).restep.prepared','''      const prepared = (await data()).restep.prepared
      secondPrepared = prepared''')
extend('    evidence.push({viewport: [width, height], turn: first.turn, pocket: first.pocket,', '''    const pick = (object, keys) => Object.fromEntries(keys.filter(key=>key in object).map(key=>[key,object[key]]))
    const prepare = packet => pick(packet, ["pocket","address","preceding","draft_revision","documented_source",
      "head","tail","reservation","mark_count","groundward","plane"])
    const receipt = packet => {
      const read = pick(packet, ["turn","pocket","address","material","draft_revision","authored_origin",
        "plane","pointingable","tail","reservation","groundward"])
      read.marks = pick(packet.marks, ["count","revision","road","priorMaterial","reservedMarkAddresses",
        "extentPerMark","markDerivedExtent"])
      read.entries = packet.marks.marks.map(mark=>pick(mark,["address","identity","cumulativeCount"]))
      return read
    }
    evidence.push({trace:{firstPrepared:prepare(before.restep.prepared),firstReceipt:receipt(first),
        firstStagedStand:stagedStand,firstCommittedStand:committedStand,
        exactReopened:JSON.stringify(reopened)===JSON.stringify(first),oldSweepRefusal:replay.refusal,
        secondPrepared:secondPrepared&&prepare(secondPrepared),secondReceipt:successor&&receipt(successor),
        secondTransport:successor&&successor.transport},
      viewport: [width, height], turn: first.turn, pocket: first.pocket,''')
Path(sys.argv[1]).write_text(source)
