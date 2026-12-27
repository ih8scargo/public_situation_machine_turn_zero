# Station 26 · How to check the Return

**CR-291 · A-first projection and inverse · AT REST YELLOW · TURN ZERO**

## What was measured

[Receiving](receiving.md) and [Interim](interim.md) belong to the entering [seal](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/c27c85f52bfaa7ef5071c73bb59083c44f2f7eb2/docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr290-eight-door-bearings/interim.md) at [16d6a388](https://github.com/ih8scargo/public_situation_machine_turn_zero/tree/16d6a3883343467437383e52b144c074da938e63). The [later receipt](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/b257d08100badad49894cf8e28b0b3c1b9bee77f/docs/architecture/constitutional-invariants/rounds/gobbs-cr291-both-halves/return.json) serves [8bcf1b3e](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/lib/public_situation_machine_turn_zero/architecture/gallery_plan.ex). I compared the two in detached worktrees. The later seal and executable agree under assets, lib, priv and test. The source register, native coordinates, public comparison point, Door faces, Eye, THROUGH apertures and corner packets survive. A second entering extraction agreed as parsed JSON. Key serialization order varied.

[Native extraction](extract.exs) uses an isolated fixture. [Witness](witness.json) holds its entering readings. [Independent geometry](gallery.py) uses three ordered vertices and checks the fourth. For origin O, unit direction d, corners a,b,c,h, solve O + td = a + u(b−a) + v(h−a). A forward crossing must also meet the finite bounds. Normal is ordered by (b−a) × (h−a). Jamb is width × min(u,1−u). Reverse with O = P − td. B(x,y,z) = (x+3,z+5.02,.4−y). Subtract the translated zero when carrying vectors. Use 1e−10 for classifying near zero and 1e−9 for comparison. Do not infer authorization at an edge.

For heading d in the plan take right = UP × d. Keep longitudinal and lateral projections from H, plus signed height from H. Their sum in that basis plus H recovers the original point. A projection alone cannot recover it. Elevation.csv gives 16 landmarks × eight headings. A +.10 in Y keeps all 128 depths and moves B by (0,0,−.10). Subtract .10 after inverse. Largest reconstruction error 9.94e−16 EX-TENT. Rays.csv gives 360 signed readings with face 0 for opening, 1 and 2 for prepared Pocketings. Independent inverse error ≤3.67e−15. The stock column there ends at a positive plane. The sheet uses the actual chosen aim or the forward shell when the comparison plane lies behind. A transported TWO at FOUR can therefore show forward Monitor while the CSV excludes stock toward a negative plane.

[Changed producer](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/lib/public_situation_machine_turn_zero/architecture/gallery_plan.ex#L91-L198) supplies linear, angular, moved-origin, re-aimed, own and two Camera readings where applicable. [Consumer](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/assets/js/at-rest-aperture.js#L279-L313) signs the account. [Drawing](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/assets/js/at-rest-aperture.js#L4522-L4539) takes obstruction, then target, then positive plane cut. Preserve the separate endpoint labels if carrying the overlay into ordinary use. [Transport](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/lib/public_situation_machine_turn_zero/architecture/card_threshold.ex#L224-L250) has no receiver. Its zero and negative parameters share the behind label. The comparison separates origin, parallel, behind, edge and forward interior. In order at FOUR these gave approximately zero, no unique cut, −4.6, +4.898295622 and +4.6. Reversing ordered held FOUR leaves the point and flips the normal and u to 1−u.

## Present consumers of the historical readings

| Office | Current source, comparison and limit |
| --- | --- |
| [001](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/34771eb594c2d9d953b560d8bc2799b0d3257e7a/docs/architecture/constitutional-invariants/register.json#L552) | [Ground F](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/docs/architecture/constitutional-invariants/origin-registration.mjs#L27-L56) → [rim drawing](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/docs/architecture/inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/embodied-drawing.mjs#L230-L233). +X, −Z, UP. Eight radius-four sectors of five points use the Post foot. Translating both center and paths one unit to ZERO fails. The placeholder radius 1.5 and SIX radius 3 at (4.5,0,−2.5) supply no installation. The relation to ZERO does not replace the numeric foot. |
| [026](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/34771eb594c2d9d953b560d8bc2799b0d3257e7a/docs/architecture/constitutional-invariants/register.json#L3215) | [NINTH](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/lib/public_situation_machine_turn_zero/architecture/ninth_perch.ex#L19-L117) → [native display](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/assets/js/at-rest-aperture.js#L485-L515). Readable center (1.97,3.91,−1), U −X, V +Y, normal −Z. Adjacent paired opening occupies X 2.94…4.64 and Y 3.54…4.28. A turn toward the readable Flat encounters presentation stock. Turning toward EIGHTH crosses both openings. The folding PRETEND NINE has its own parent. |
| [027](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/34771eb594c2d9d953b560d8bc2799b0d3257e7a/docs/architecture/constitutional-invariants/register.json#L3347) | [Inaugural passage](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/docs/architecture/inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/theatre.mjs#L39) → [step within](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/docs/architecture/inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/embodied-use.mjs#L60-L71). Existing guard checks recomputed passage, prior SEAM and opened pull. A state label cannot supply those. Keep optical passage and installed ceiling separate from this repaired sequence. No new connected admission tested. |
| [031](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/34771eb594c2d9d953b560d8bc2799b0d3257e7a/docs/architecture/constitutional-invariants/register.json#L3746) | [Reserved ceiling](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/docs/architecture/constitutional-invariants/origin-registration.mjs#L92-L112) has null Eye and bodily offset. [Snail PRETEND](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/docs/architecture/constitutional-invariants/pretend-registration.mjs#L76-L105) → [inspection](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/docs/architecture/inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/complete-inspection.mjs#L94-L96). Seam midpoint (3,2.4,−1), aim (4.5,2.315,−2.31), lens .72. In the overlaid frame this Eye coincides with Screen center and starts within Monitor stock. A .10 Eye shift fails composition. Appointing that Eye to the reserved ceiling also fails. Physical support, hinge-to-body registration and live image remain open. |
| [032](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/34771eb594c2d9d953b560d8bc2799b0d3257e7a/docs/architecture/constitutional-invariants/register.json#L3886) | [Seat Eye](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/lib/public_situation_machine_turn_zero/architecture/at_rest_embodied_cob.ex#L140) is +.63 UP in A, −.63 on B’s third component. Eye to Screen (0,.77,2) meets Glass at 2.106672435 then Monitor at 2.132389698. Eye toward (4.5,6.5,1.5) crosses the front and rear at fractions .444444444 and .471111111 of that segment, UV (.427451,.343844) and (.450980,.519339). Reverse each by the same fraction and vector. No listed stock intervenes there. Shell-to-Monitor translation (0,0,1.5) cannot fill the missing bodily registration. |
| [033](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/34771eb594c2d9d953b560d8bc2799b0d3257e7a/docs/architecture/constitutional-invariants/register.json#L4004) | [Ordinary glance](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/assets/js/at-rest-theatre.js#L44-L70) and [view methods](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/assets/js/at-rest-aperture.js#L3982-L4025) use prior view and the native Eye. [Exterior section](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/docs/architecture/inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/embodied-drawing.mjs#L75-L129) and the whole inspection have separate poses. Exterior appoints no ceiling. The browser checks below cover the saved sheet and corner view only. A connected sequence through all views remains unverified here. |
| [034](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/34771eb594c2d9d953b560d8bc2799b0d3257e7a/docs/architecture/constitutional-invariants/register.json#L4117) | Structural TABLE (6,3,−2), finish 3.02, Camera (6,6,−2). Structural lens .95. Restore THREE UP from the structural datum. The isolated corner test below retains the native pose in both charts. The Camera mount remains HELD. |
| [069](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/34771eb594c2d9d953b560d8bc2799b0d3257e7a/docs/architecture/constitutional-invariants/register.json#L8139) | [Placement](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/docs/architecture/constitutional-invariants/pretend-registration.mjs#L248-L292) → [working TABLE](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/docs/architecture/inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/embodied-drawing.mjs#L419-L422). Globular then synthetic Square keeps root (6,4,−2). Taking terminal (3,1.63,−2.62) + Y yields (3,2.63,−2.62) and fails. Restore the TABLE parent. Globe (3,6.13,1.5) is a different landmark. |

Across the inspected [Theatre](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/lib/public_situation_machine_turn_zero/architecture/at_rest_theatre.ex), [Gallery](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/lib/public_situation_machine_turn_zero/architecture/gallery_plan.ex#L11-L69), threshold and drawing paths I found no foot-for-ZERO substitution. HERE center (3,1.75,−2.0875), ZERO (3,0,−2), foot (3,0,−3), Seat (3,1,−3), Eye (3,1.63,−3) and Stanchion from foot to (3,6,−3) remain differentiated. The computational inspections above do not verify a physical rendering.

## Replay

Use the project test environment with compiled dependencies. From the entering checkout set D to this folder’s absolute path, O to a new absolute output folder. Save the module below to O/office.mjs. Use Python with NumPy and Playwright, Chromium at /usr/bin/chromium and Three 0.184.0 CJS for the camera check.

```sh
export MIX_ENV=test
mix compile --warnings-as-errors
mix run --no-start --no-compile "$D/extract.exs" "$O/enter.json"
(cd docs/architecture/constitutional-invariants && node --input-type=module < "$O/office.mjs" > "$O/office.json")
python -B "$D/verify.py" "$O"
# In a second checkout at b257d081, retain the absolute D and O and set THREE to three.cjs.
sed 's/16d6a3883343467437383e52b144c074da938e63/8bcf1b3e474f8ead2acf349864f8c96710e7d55b/g' "$D/extract.exs" > "$O/next.exs"
mix compile --warnings-as-errors
mix run --no-start --no-compile "$O/next.exs" "$O/next.json"
python -B "$D/verify.py" "$O" "$O/next.json" "$THREE"
```

[Browser and successor replay](verify.py) used intercepted local HTML and native packets. All 360 plotted comparisons agreed within 6.97e−13. A and B starts, Door alone, viewpoint alone, both orders, kept view, default reset, virtual lift, keyboard change, reload with focus, withdrawal, layer switches and a 390-pixel touch viewport passed. Back keeps focus on the sheet’s Back control. The separate real Three camera harness exercised all four corrected corners and TABLE for both charts before returning to the earlier view and its focused control. Sixteen pose comparisons, worst component test 8.89e−16 or less. Replies were local with Crossing preselected. The later native replay passed 48 opening readings, 128 transports and 96 formatted A/B accounts.

Both compiles passed. Focused ExUnit ran 22 entering and 26 later, zero failures, zero skips. Suites under test/public_situation_machine_turn_zero/architecture were at_rest_camera_registration, at_rest_ninth_resolution, embodied_regarding, ninth_perch, gallery_plan, at_rest_five_attachment, at_rest_groundward_gallery and theatre_standing. Local engineering gate passed 102 across 15 summaries with zero failures or skips. Node emitted module-type warnings. PRETEND and embodied checks passed with 97 registered Things, seven unregistered fitments and 17 numerical refusals in the former. No full suite, authenticated session, private visits, measured speech, independent Office sign-off, mounted optical test or release test claimed.

### Reproduce the registration readings

```js
import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFile,writeFile} from "node:fs/promises"
import {prepare,sources} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/model.mjs"
import {originate} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/embodied-geometry.mjs"
import {furnishTheatre} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/theatre.mjs"
import {embodied,collarTransfer} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/impression.mjs"
import {verifySource} from "../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/registration.mjs"
import {
  bodyPlacement,composePretend,foldedNinth,pretendRevision,registeredCamera,returnNinth,verifyComposition,verifyConsumer,verifyPlacement,
} from "./pretend-registration.mjs"

const nativeBytes=await readFile(new URL("native-inscription.json",import.meta.url))
assert.equal(createHash("sha256").update(nativeBytes).digest("hex"),
  "5f0f3f19de90b0e978525786f4e3d38397175811924080ffa353324e4e2949df")
const root=new URL("../../../",import.meta.url)
const data=Object.fromEntries(await Promise.all(Object.entries(sources).map(async ([key,path])=>{
  const bytes=await readFile(new URL(path,root))
  await verifySource(key,bytes)
  return [key,JSON.parse(bytes)]
})))
const g=prepare(data,{minLevel:-2})
const origin=originate(g), theatre=furnishTheatre(g,origin)
const model=composePretend(g,origin,theatre,axis=>collarTransfer(g,embodied(g),axis,true).transfer)
const table=bodyPlacement(model,g,"table")
const section=bodyPlacement(model,g,"segmentationing")
import {verifyCircle,verifyCeiling} from "./origin-registration.mjs"
const delta=(v,w)=>v.map((n,i)=>n-w[i])
const neg=(name,fn)=>assert.throws(fn,undefined,name)
const rim=origin.standing,ghost=structuredClone(rim)
ghost.center=[3,0,-2]
ghost.paths=ghost.paths.map(p=>p.map(([x,y,z])=>[x,y,z+1]))
neg("swap",()=>verifyCircle(ghost,'swap'))
verifyCircle(rim,'own')
verifyCeiling(origin.references.ceiling,'own')
neg("substitute eye",()=>verifyCeiling({...origin.references.ceiling,eye:model.snail.eye},'swap'))
const candidate={material:'synthetic',revision:1,id:'trial',extent:{head:{point:[3,1.63,-2.62]}}}
const square=bodyPlacement(model,g,'table',candidate)
assert.deepEqual(square.body.origin,table.body.origin)
const wrong=structuredClone(square)
wrong.body.origin=[3,2.63,-2.62]
neg("terminal",()=>verifyPlacement(model,wrong))
const views=Object.fromEntries(['snail','table'].map(role=>{
 const c=registeredCamera(model,role)
 verifyConsumer(model,table,c,role,'Station 26')
 verifyConsumer(model,square,c,role,'Station 26')
 return [role,c]
}))
let opposed=structuredClone(model)
opposed.snail.eye[1]+=.1
neg("snail",()=>verifyComposition(opposed))
const data26={views,ceiling:origin.references.ceiling,snail:model.snail,table:model.table,fold:model.fold,closed:foldedNinth(model,90),root:table.body,changed:square.body,wrong:wrong.body.origin,rim:{basis:rim.basis,center:rim.center,paths:rim.paths,mount:rim.mount},zero:origin.zeroeth,monitor:origin.monitor,here:origin.here,offset:origin.references.offset}
console.log(JSON.stringify(data26))
```
