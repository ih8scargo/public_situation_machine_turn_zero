"""Insert observation into a temporary copy of the exact native browser witness."""
import json
from pathlib import Path
import subprocess
import sys

root, out = (Path(arg).resolve() for arg in sys.argv[1:])
native = "d6e37b6b165f369da9bcdaa40cbe79e14483495f"
assert subprocess.check_output(["git", "-C", str(root), "rev-parse", "HEAD"], text=True).strip() == native
original = root / "test/browser/gobs_inaugural.mjs"
source = original.read_text().replace(
    '"./sounding_witness.mjs"', json.dumps((original.parent / "sounding_witness.mjs").as_uri())
)

def patch(anchor, replacement, count=1):
    global source
    assert source.count(anchor) == count, anchor
    source = source.replace(anchor, replacement, 1)

patch("      const page = await context.newPage();", """      const page = await context.newPage();
      const frames = [];
      page.on("websocket", ws => {
        if (!ws.url().includes("/live/websocket")) return;
        ws.on("framereceived", ({payload}) => {
          try {
            const [,, , kind, envelope] = JSON.parse(payload.toString());
            if (kind === "diff" || kind === "phx_reply")
              frames.push({time:Date.now(), kind, bytes:Buffer.byteLength(payload), hasDiff:
                kind === "diff" || Boolean(envelope?.response?.diff)});
          } catch {}
        });
      });
      const begin = () => ({time:Date.now(), clock:performance.now()});
      const record = (name, start, extra={}) => {
        const stop=Date.now();
        console.log("BILL14 " + JSON.stringify({
          width, height, name, begin:start.time, end:stop,
          browser_ms:Math.round(10*(performance.now()-start.clock))/10,
          diff_wire_bytes:frames.filter(f=>f.hasDiff && f.time>=start.time && f.time<=stop)
            .reduce((total, f)=>total+f.bytes,0), ...extra
        }));
      };
      const sizes = async ids => page.evaluate(ids=>Object.fromEntries(ids.map(id=>{
        const node=document.getElementById(id);
        const payload=node?.dataset.section ?? node?.dataset.reading;
        return [id, payload ? new TextEncoder().encode(payload).byteLength : null];
      })), ids);
      const profileCabinet = new Set();""")
patch('      await page.goto(entrance);\n      await ready();\n      await phase("rest");', '''
      const navigation=begin();
      await page.goto(entrance);
      await ready();
      await phase("rest");
      if (!recover) record("cold browser navigation", navigation);''')
patch('      const [seatingPoint]=await screen([[275,originating && touch ? 285 : 260]]);',
      '      const [seatingPoint]=await screen([[275,originating && touch ? 285 : 260]]);\n      const firstTouch=begin();')
patch('          await phase("seated");\n          await touchOrClick(id("originating-regard"));',
      '          await phase("seated");\n          record("first touch to seated",firstTouch);\n          await touchOrClick(id("originating-regard"));')
patch('          await down(seatingPoint);\n          await phase("seated");',
      '          await down(seatingPoint);\n          await phase("seated");\n          record("first pointer down to seated",firstTouch);')
patch('        await touchOrClick(id("originating-regard"));\n        await id("originating-standing").waitFor({state:"detached"});',
      '        const close=begin();\n        await touchOrClick(id("originating-regard"));\n        await id("originating-standing").waitFor({state:"detached"});\n        record("close geometrical disclosure",close);')
patch('          if (touch) await page.touchscreen.tap(point.x,point.y);\n          else await page.mouse.click(point.x,point.y);',
      '          const elect=begin();\n          if (touch) await page.touchscreen.tap(point.x,point.y);\n          else await page.mouse.click(point.x,point.y);')
patch('            await page.locator(`#civic-aperture[data-elected-door="${door}"]`).waitFor();',
      '            await page.locator(`#civic-aperture[data-elected-door="${door}"]`).waitFor();\n            record("Door election "+number,elect);')
patch('        await touchOrClick(id("inaugural-pocket-2").locator("circle"));\n        await page.locator(\'#inaugural-standing[data-pocket$="/02"]\').waitFor();',
      '        const region=begin();\n        await touchOrClick(id("inaugural-pocket-2").locator("circle"));\n        await page.locator(\'#inaugural-standing[data-pocket$="/02"]\').waitFor();\n        record("changed elected region",region);')
patch('      await touchOrClick(id("inaugural-lock-cross").locator("circle"));\n      await phase("locked");\n      const oldToken',
      '      const crossing=begin();\n      await touchOrClick(id("inaugural-lock-cross").locator("circle"));\n      await phase("locked");\n      record("prospective Crossing LOCK",crossing);\n      const oldToken')
patch('      await id("ordinary-string").fill(ribbonating ? `${head} Synthetic inaugural String` : "Synthetic inaugural String");',
      '      const writing=begin();\n      const textAtFirst = ribbonating ? `${head} Synthetic inaugural String` : "Synthetic inaugural String";\n      await id("ordinary-string").fill(textAtFirst);')
patch('      await id("civic-rest-cob").waitFor({state:"detached"});',
      '''      await id("civic-rest-cob").waitFor({state:"detached"});
      record("first writing",writing,{snapshot_bytes:await sizes(["ordinary-ribbon-section","ordinary-reciprocal","seventh-reference"])});
      const repeated=begin();
      await id("ordinary-string").fill(textAtFirst);
      await page.waitForTimeout(600);
      record("unchanged text observed for 600 ms",repeated);''')
patch('        if (originating) {\n          const cross = id("constitutional-cross").locator("circle");',
      '        let materialStep;\n        if (originating) {\n          const cross = id("constitutional-cross").locator("circle");')
patch('          await trace([from,{x:from.x,y:from.y+step}]);\n        } else await touchOrClick(id("ordinary-re-step"));',
      '          materialStep=begin();\n          await trace([from,{x:from.x,y:from.y+step}]);\n        } else {\n          materialStep=begin();\n          await touchOrClick(id("ordinary-re-step"));\n        }')
patch('        const acquired = await section();',
      '        record("first material RE-STEP",materialStep,{snapshot_bytes:await sizes(["ordinary-ribbon-section","ordinary-reciprocal"])});\n        const acquired = await section();')
patch('        await id("diorama-cabinet").click();\n        const entry=',
      '        const filePanel=begin();\n        await id("diorama-cabinet").click();\n        const entry=')
patch('        await id("diorama-reading-close").click();\n        return result;',
      '''        if (!profileCabinet.has(turn)) {
          record("verified File listing TURN "+turn,filePanel);
          const fileSelect=begin();
          await entry.locator(":scope > summary").click();
          await entry.getByText("Actual file",{exact:true}).waitFor({state:"visible"});
          record("expand addressed File TURN "+turn,fileSelect);
          profileCabinet.add(turn);
        }
        await id("diorama-reading-close").click();
        return result;''')
patch('      const readContemporary = async () => {\n        await touchOrClick',
      '      const readContemporary = async () => {\n        const exported=begin();\n        await touchOrClick')
patch('        return files;\n      };\n      const returnContemporary',
      '        record("signed contemporary CSV export",exported,{csv_bytes:Object.fromEntries(Object.entries(files).map(([key,data])=>[key,Buffer.byteLength(data)]))});\n        return files;\n      };\n      const returnContemporary')

patch("of [[1180,920],[390,844]])", """of [[1180,920],[390,844]].filter(([width]) =>
    !process.env.BILL14_WIDTH || width === Number(process.env.BILL14_WIDTH)))""")
patch('      if (seventh) {\n        if (await id("ordinary-seat").isVisible())',
      '      if (seventh) {\n        await page.locator(\x27#civic-aperture[data-seat-taken="true"], #ordinary-seat\x27).first().waitFor({state:"visible"});\n        if (await id("ordinary-seat").isVisible())')
patch('''        if (await id("ordinary-seat").isVisible()) await touchOrClick(id("ordinary-seat"));\n        await page.locator('#civic-aperture[data-seat-taken="true"]').waitFor();\n        const bar=''',
      '''        if (await id("ordinary-seat").isVisible()) {
          await touchOrClick(id("ordinary-seat"));
          if (touch) {
            try { await page.locator('#civic-aperture[data-seat-taken="true"]').waitFor({timeout:1200}); }
            catch {
              console.log("BILL14-WITNESS portrait Seat tap did not reach native occupation; use keyboard control");
              await id("ordinary-seat").press("Enter");
            }
          }
        }
        await page.locator('#civic-aperture[data-seat-taken="true"]').waitFor();
        const bar=''')
out.write_text(source)
