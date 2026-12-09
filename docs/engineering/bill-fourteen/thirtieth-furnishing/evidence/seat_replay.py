"""Instrument the native Twenty-Eighth witness without editing the native checkout."""
import json
from pathlib import Path
import subprocess
import sys

native, output = map(Path, sys.argv[1:])
expected = "d6e37b6b165f369da9bcdaa40cbe79e14483495f"
assert subprocess.check_output(["git", "-C", native, "rev-parse", "HEAD"], text=True).strip() == expected
path = native / "test/browser/gobs_inaugural.mjs"
source = path.read_text().replace(
    '"./sounding_witness.mjs"', json.dumps((path.parent / "sounding_witness.mjs").as_uri())
)

def replace(anchor, changed):
    global source
    assert source.count(anchor) == 1, anchor
    source = source.replace(anchor, changed)

replace(
    'of [[1180,920],[390,844]])',
    'of [[1180,920],[390,844]].filter(([w]) => !process.env.BILL14_WIDTH || w===Number(process.env.BILL14_WIDTH)))'
)
replace(
    '      const ready = () => page.locator(`.phx-connected #civic-instrument[data-build="${build}"]`).waitFor();',
    '''      const ready = () => page.locator(`.phx-connected #civic-instrument[data-build="${build}"]`).waitFor();
      const signal = (name, values={}) => console.log("BILL14_TRACE " + JSON.stringify({name, width, ...values}));
      const shape = () => page.evaluate(()=>{
        const bounds = id => {
          const r = document.getElementById(id)?.getBoundingClientRect();
          return r ? [r.x,r.y,r.width,r.height] : null;
        };
        return {glass:bounds("civic-glass"), staging:bounds("situationing-staging"),
          flat:bounds("constitutional-flat"), ready:document.querySelector("#civic-aperture")?.dataset.seatTaken??null};
      });'''
)
replace(
    '        witness.viewports.push({width,height,exactSection:expected.section,exactCabinet:expected.cabinet,',
    '        signal("authenticated-restart-exact");\n        witness.viewports.push({width,height,exactSection:expected.section,exactCabinet:expected.cabinet,'
)
replace(
    '      const selectedAddress = await address();',
    '      const selectedAddress = await address();\n      signal("explicit-door-and-pocket-election",{...(await shape()), exactLocalAddress:selectedAddress});'
)
replace(
    '      await phase("confirmed");\n      if (round27)',
    '      await phase("confirmed");\n      signal("inaugural-confirmed",await shape());\n      if (round27)'
)
replace(
    '''      if (seventh) {
        if (await id("ordinary-seat").isVisible()) await touchOrClick(id("ordinary-seat"));
        await page.locator('#civic-aperture[data-seat-taken="true"]').waitFor();''',
    '''      if (seventh) {
        const seat=id("ordinary-seat");
        const readySeat=page.locator('#civic-aperture[data-seat-taken="true"]');
        const status=await page.evaluate(()=>{
          const el=document.getElementById("ordinary-seat");
          const rect=el?.getBoundingClientRect();
          if (el) {
            document.addEventListener("pointerdown",e=>{
              document.documentElement.dataset.billSeatDown=e.target.id || e.target.tagName;
            },{capture:true,once:true});
            document.addEventListener("click",e=>{
              document.documentElement.dataset.billSeatClick=e.target.id || e.target.tagName;
            },{capture:true,once:true});
          }
          return {seat:Boolean(el),afterProfile:document.querySelector(".phx-connected")!==null,
            rendered:!!rect?.width, viewportIntersect:!!rect && rect.y+rect.height>0 && rect.y<innerHeight};
        });
        if (await seat.isVisible()) await touchOrClick(seat);
        try {
          await readySeat.waitFor({timeout:2500});
        } catch (error) {
          signal("post-profile-seat-stalled",{...status, ...await shape(),...await page.evaluate(()=>({
            down:document.documentElement.dataset.billSeatDown??null,click:document.documentElement.dataset.billSeatClick??null
          }))});
          throw error;
        }
        signal("post-profile-seat-qualified",{...status,...await shape(),...await page.evaluate(()=>({
          down:document.documentElement.dataset.billSeatDown??null,click:document.documentElement.dataset.billSeatClick??null
        }))});'''
)
replace(
    '        const acquired = await section();',
    '        const acquired = await section();\n        signal("first-acquired-turn",{turn:acquired.identity.turn,...await shape()});'
)
output.write_text(source)
