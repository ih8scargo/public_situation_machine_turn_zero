# Station 26 · Evidence for the numbered Wall and the two Bars

[Return](return.md) · [Interactive source](study.md) · [Native extraction](extract.exs) · [Native witness](witness.json) · [Independent arithmetic and browser checks](verify.py) · [Address and measure ledger](wall.json)

## Replay boundary

The [Human PRINT](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/68b84cc37d7689227b8b7c194dfa6063abd7220e/docs/correspondencing/cr290-conjoint-four-by-four-wall-fold-five-through-six-head-tail-interpolationing-all-seven-2026-12-26.md) assigns a local study to Projectioning-er in § FOUR.6. I used the later [documented seal](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/64983e81ab3400968c7188bbe9fe644629b33551/docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr290-motor-card-purchase/interim.md) at 64983e81ab3400968c7188bbe9fe644629b33551, executable 7f76d47d9dbe244e653fce5116ae72c3b78cbddc. The entering executable was e24e9e4e. No appliance change, private account, authenticated session, camera or database was needed.

In a configured checkout at the seal, put the furnished files together and set D to their directory. A direct browser opening of the saved HTML needs no server. The arithmetic uses diagnostic signed coordinates. JSON floating point precision applies. Compare decoded values when map ordering differs.

```sh
MIX_ENV=test mix compile --warnings-as-errors
MIX_ENV=test mix run --no-start --no-compile "$D/extract.exs" /tmp/wall-native.json
python -c 'import json,sys; assert json.load(open(sys.argv[1])) == json.load(open(sys.argv[2]))' "$D/witness.json" /tmp/wall-native.json
python "$D/verify.py" /tmp/wall-study
```

The last step uses Python 3 with Playwright and Chromium on PATH. It regenerates the HTML, two PNGs and ledger from the study and native witness. It checks that the embedded data match the witness. The controls draw the local Fold and recompute the interpolation. The face readings come from the sealed native replay. The study sends no commands to Phoenix.

## Native and arithmetic checks

* [Wall source](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/7f76d47d9dbe244e653fce5116ae72c3b78cbddc/lib/public_situation_machine_turn_zero/architecture/at_rest_bendingable_one.ex#L37-L133) · initial signed coordinate = origin + uU + vV + dN. The moving half has u+v greater than 4. Rotate it +30° around the unit direction (1,−1,0)/√2 through (0,4,0). The fixed half and five crease vertices stay put. Invert by subtracting the origin, resolving against the ordered orthonormal basis and undoing the angle on the retained half. A to B points use (x+3,z+5.02,.4−y). Vectors omit translation. The native reader supplies flat and bent points and vertex residuals. A separate Rodrigues calculation checks forward and inverse at every vertex and CENTER, both charts. Worst return error 2.19 × 10⁻¹⁵ EX-TENT, below 10⁻¹⁰.
* In each pose the replay checks 25 vertices, 40 unit edges, 16 CENTERs and 20 directed patches. The four split cells supply eight triangles. A patch normal follows its ordered cross product. There are 16 single-owner perimeter edges and 24 double-owner interior edges. The two halves have different normals at B after folding. The mirror comparison lies outside the native rotation range. The Wall drawing uses a separate oblique illustration of these local coordinates.
* [The prepared locality](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/7f76d47d9dbe244e653fce5116ae72c3b78cbddc/lib/public_situation_machine_turn_zero/architecture/at_rest_gold_ring.ex#L31-L90) · the script seats a synthetic owner, elects ROOMING/01, previews B and uses its ticket for the prepared lock, Cross and Return. Only then does it preview A, checking current occasion, Pocketing and wrong-owner refusal. The three interpolation samples in both charts use constructed ordinates at the locality reader. Only entry and the separate finite browser address were replayed via Bar operations. No second person, saved lesson or installed Tail attachment follows from this fixture.
* [Local Square](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/7f76d47d9dbe244e653fce5116ae72c3b78cbddc/lib/public_situation_machine_turn_zero/architecture/at_rest_wobbling_square.ex#L112-L140) · [display](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/7f76d47d9dbe244e653fce5116ae72c3b78cbddc/assets/js/at-rest-aperture.js#L4977-L5029) · flat x = 406+37a+14b and y = 120−27b. O to P measures 1.232135 backing px. At entry P to Q measures 1.324398. The folded point uses u,v about (2,2) and signed depth d. x = 304+37u+14v and y = 174−27v−140d. With known d recover v = (174−y−140d)/27, u = (x−304−14v)/37, then undo the Fold and subtract (2,2). Image coordinates alone leave depth unresolved.
* All 36 native point images were inside the 552 × 212 backing frame. Full-frame clipping applies outside it. CSS scaling, device pixels and physical size are separate. For a CSS content box W × H use W/552 and H/212 independently. The plots enlarge separations around O. The face-on control uses 37 pixels per local unit on each axis and drops depth. The native Square uses ±.438527193°, separate from the 30° comparison. At ONE, frozen originals give 1.351807 px down, 1.350093 flat and 1.348838 up while groundward separation stays .037606339.

## Eye, independent Light and the two sides

The [finite reader](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/7f76d47d9dbe244e653fce5116ae72c3b78cbddc/lib/public_situation_machine_turn_zero/architecture/projectioning_manifold.ex#L308-L334) is exercised through the [bounded cuts](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/7f76d47d9dbe244e653fce5116ae72c3b78cbddc/lib/public_situation_machine_turn_zero/architecture/at_rest_bilateral_purchasing.ex). From NINTH in A the Seat is (3,1,−3), Eye (3,1.63,−3), Light (3,3.63,−1). Compare the upper opening (4.5,6.5,1.5), Monitor CENTER (3,2.4,−1) and P as distinct aims. Retargeting does not establish an installed light path.

Each chart supplies 2 sources × 3 aims × 7 finite faces × 2 directions. All **168 directed tests** were recomputed from the signed corners. Resolve the plane parameter by dot products, compute UV and test all directed edges. For each nonparallel pair the two parameters sum to one. Plane incidence alone grants no interior cut or transmission.

| Aim | Eye | Light |
|---|---|---|
| Upper opening | Misses finite Slate, both Glass and Monitor faces | Both Glass faces behind, no finite Monitor passage |
| Monitor CENTER | Slate .9825, near Glass .983, far Glass .9875, near Monitor .995. Far Monitor 1.005 beyond segment | Parallel or coplanar with these planes |
| Door P | Glass cuts outside face and beyond P | Both Glass cuts outside face |

Separately, WITHIN Voice toward P meets the Slate plane at 2.053682 outside the face, behind on reversal. OVER ACROSS meets its Cage at its own origin, at target on reversal. Eight directed P checks cover both charts. The native CENTER and prior FOUR controls preserve each side’s respective statuses. These are separate from the two optical sources.

Five unit-face probes all reach the plane at .5. UV (0,.5) and (0,0) are geometrically incident and the native answer is outside_face. At v=.5 the reader admits u=1.01×10⁻⁹ and refuses .99×10⁻⁹ and −1.01×10⁻⁹. No angle or view overrides that clearance.

## Results and limits

Local Invariants preflight passed at 138 dependencies, compilation passed with warnings as errors and the local gate passed. Its 15 reported Node test groups recorded 102 passes and zero failures. These are separate from the full suite. Three offline runs passed on Chromium 156.0.8078.79 at 1260 × 960 (pointer), 840 × 960 (keyboard buttons) and 390 × 960 (emulated touch buttons). Both chart selections, all 16 cells, both sides, contrary numbering, refusal, reversal through both HALFs, frozen view, separate trial, optical and edge controls were checked. Select menus used Playwright selection. Button focus was checked on keyboard activation. The live status region changed. Audible speech, hardware touch, physical scale, camera and screen reader performance remain unverified.

Gobbs’s cited seal reports 67 focused native and continuity passes and 355 JavaScript passes. The entering full native run recorded 914 tests with one inherited signed SOUNDING failure involving assets/js/app.js and one skip. No fresh full-suite count or connected Door run here. **Zero newly connected ordinary uses** from this local study. Door TWO and the remaining Doors gain no evidence from this Pocketing. Independent appliance verification stays with the appointed Office.

Local documentary candidate 2020085661521398975b33b58902ba8eae836c67 follows Entry 8c0da8cc3248f10839937a39f60e112f88d3eadc. The Gate receipt and inherited conditions travel in the local bundle. The Hallway carries the documentary files.

| File | SHA-256 |
|---|---|
| FIVE-through-SIX.html | 05a9d8921983c8223b3fb45e8cf9ec629a46721e63c3dfdd5f74918ee9100786 |
| witness.json | 46f001dd8abb2bd525f802b9b4ae147b6f0de24223fb3db9381a1e9af09e75e1 |
| wall.json | 8eb535649b32f5f9450918080d56880eba1915ba8dd3cfd599a8534bfecc0023 |
