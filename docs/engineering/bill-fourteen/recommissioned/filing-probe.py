"""Add narrow owner-file traversal assertions to the exact native browser witness."""
import json
import subprocess
import sys
from pathlib import Path

native = Path(sys.argv[1]).resolve()
target = Path(sys.argv[2])
head = subprocess.check_output(["git", "-C", native, "rev-parse", "HEAD"], text=True).strip()
assert head == "d6e37b6b165f369da9bcdaa40cbe79e14483495f"
browser = native / "test/browser"
source = (browser / "gobs_inaugural.mjs").read_text()
source = source.replace('"./sounding_witness.mjs"', json.dumps((browser / "sounding_witness.mjs").as_uri()))
anchor = '        await id("diorama-cabinet").click();\n        const entry='
assert source.count(anchor) == 1
source = source.replace(anchor, '''        const standingBeforeFile = (await section()).identity;
        await id("diorama-cabinet").click();
        const entry=''')
anchor = '''        await id("diorama-reading-close").click();
        return result;'''
assert source.count(anchor) == 1
source = source.replace(anchor, '''        await entry.locator(":scope > summary").click();
        for (const label of ["Actual folder", "Actual file", "Originating Holding / TURN"]) {
          const value = entry.locator("dt").filter({hasText: label}).locator("xpath=following-sibling::dd[1]");
          await value.waitFor({state:"visible"});
          assert.ok((await value.textContent()).trim().length > 0);
        }
        await id("diorama-reading-close").click();
        assert.deepEqual((await section()).identity, standingBeforeFile);
        assert.equal(await id("civic-aperture").count(), 1);
        console.log("Verified material → owner file → same standing", {width, turn});
        return result;''')
target.write_text(source)
