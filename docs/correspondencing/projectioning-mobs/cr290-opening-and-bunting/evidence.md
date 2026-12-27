# Station 26 · Reproducible views and measurements

[Return and joint index](return.md) · [Printable viewer source](atlas.md) · [Extraction](extract.exs) · [Sealed readings](witness.json) · [Checks](verify.py)

[Commission](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/9e22194a126cda279464b4254c827dc3f4a702fa/docs/correspondencing/cr290-conjoint-authored-purchase-through-five-door-two-gallery-audit-machine-atlas-all-seven-2026-12-26.md) · [Build seal](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/c561db0c2fd7f9fde1f54eaa7e54dfde03c1cc88/docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr290-numbered-wall/interim.md) · [Fourth Atlas](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/354af692b9d176e7eec9e6d35a519aaee59e8993/docs/architecture/inspectioning/machine-atlas/fourth/README.md). Local study on executable 354af692b9d176e7eec9e6d35a519aaee59e8993 at documentary checkpoint d4def29845e8c1c5e5ef9d6b2eee43ce169d58e2. These differ only in four documentary paths. Local Entry 067074de23c8fbd113dc3034dd58417af3f0a5d9, candidate 9e2a7d3eb1c9e4bd31bb6c40c83d732d814b322a.

## Rebuild

Keep these files together. With Python 3, Playwright, Chromium and Poppler on PATH run the verification below to make Atlas.html, the A3 landscape Atlas.pdf and three detail PNGs. Alternatively save the fenced HTML as Atlas.html. External references are links only. Changing the chart changes the signed coordinate readout while the locator stays in its named source axes.

```sh
python verify.py ./plates
```

To reproduce the native fixture set D to the absolute directory of these files and work in a configured checkout at the checkpoint. Compare decoded JSON, because exact key ordering is incidental. The two focused ExUnit modules run separately without a server, database, authenticated session or private lesson.

```sh
MIX_ENV=test mix compile --warnings-as-errors
MIX_ENV=test mix run --no-start --no-compile "$D/extract.exs" /tmp/cr290-native.json
python -c 'import json,sys; assert json.load(open(sys.argv[1])) == json.load(open(sys.argv[2]))' "$D/witness.json" /tmp/cr290-native.json
MIX_ENV=test mix run --no-start --no-compile -e 'ExUnit.start(); for f <- ~w(at_rest_fore_edge projectioning_law), do: Code.require_file("test/public_situation_machine_turn_zero/architecture/" <> f <> "_test.exs")'
```

The saved pose is A, U13 uncompressed, +90° narrow test, Eye toward Monitor CENTER, outward P and Q at entry, native Square flat, Wall +30° from HERE, upper-left numbering, Gallery Door TWO. Each SVG uses 1200 × 390 drawing units. Every coordinate map is in the corresponding named function in [the viewer](atlas.md). Figure units are illustrative. Use the printed values or witness for native measurements. The printed sheets keep the chosen states. Switch back to the original state by reopening the file.

## Opening and ordered curvature

[Registered Letters](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/354af692b9d176e7eec9e6d35a519aaee59e8993/priv/grounding/eighteenth/civic-registration.json) · [Opening](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/32b01dabbc1d4bdde645db126100f35fa2313646/docs/engineering/bill-fifteen/thirty-second-compose-menting/there-here-engagingmenting/engagingmenting.md) · [Groundward and backside appointment](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/39e585c22dc8616fd97bfa9eb1deebed348185c6/docs/correspondencing/conjoint-cr226-oag-lock-hairpin-pinning-understage-instrumentationing-conjoint-laborings-2026-12-24.md). Nine consecutive 8-chord samples follow (1.6 sin θ, 0, 1.6(1−cos θ)), θ = kπ/144 for k from 0 through 72. The positive tangent is (cos θ, 0, sin θ). Each Letter owns both limits of its interval. E₃ ends at sample 24 where P₄ begins. This 72 is an Opening endpoint in its own sample register. The coil below has a different sample 72.

| Read | Endpoint | Directed tangent | Sum of chords in EX-TENTS |
|---|---|---|---:|
| THE 01–03 | (.8,0,.214359354) | (.866025404,0,.5) | .8377414267532062 |
| PUBLIC 04–09 | (1.6,0,1.6) | (0,0,1) | 1.6754828535064126 |
| THE PUBLIC 01–09 | C₉ | (0,0,1) | 2.5132242802596187 |

The displayed sum uses source precision. The analytic arc is 1.6π/2. The appointed Letter counts are 3, 6, 9 and 7 by word. The [working Bar](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/354af692b9d176e7eec9e6d35a519aaee59e8993/lib/public_situation_machine_turn_zero/architecture/at_rest_on_on.ex#L39-L62) in A runs (1.8,1.1,−1) to (4.2,1.1,−1). B runs (4.8,4.02,−.7) to (7.2,4.02,−.7). Its length 2.4 is a local reading. The XT source and opened YT passage need explicit shared references. The posture diagram is qualitative.

## Law and Bunting

[Native Law](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/354af692b9d176e7eec9e6d35a519aaee59e8993/lib/public_situation_machine_turn_zero/architecture/projectioning_law.ex#L35-L102) · [placed coil](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/354af692b9d176e7eec9e6d35a519aaee59e8993/docs/architecture/inspectioning/one-working-machine/operating-witness.json) · [crosswalk](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/354af692b9d176e7eec9e6d35a519aaee59e8993/lib/public_situation_machine_turn_zero/architecture/at_rest_center_regarding.ex#L203-L314) · [FIVE consumer](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/354af692b9d176e7eec9e6d35a519aaee59e8993/assets/js/at-rest-directed-harbor.js#L773-L795). The same original i has normalized interval [(i−1)/25,i/25]. Follow the finite placed-chord prefix at each of nine samples per Letter. The independent equal-chord check applies only after verifying all 144 chord lengths agree to within 10⁻¹³. N18 begins at 9.665528582 developed EX-TENTS and joins M19 at 10.234089086. The common position in A is (4.313844828,−1.08,−2.277701429). The shared centerline residual is zero. The stock opening is absent.

| U13 CENTER at .50 | A | B |
|---|---|---|
| Civic | (1.6,.289356729,2.517722298) | (4.6,7.537722298,.110643271) |
| Placed and prepared TWO | (3,−.75,−4.5) | (6,.52,1.15) |
| Compressed | (3,−.75,−3) | (6,2.02,1.15) |
| Workshop aperture | (15,3,0) | (18,5.02,−2.6) |

A point goes to B as (x+3,z+5.02,.4−y). Return as (x−3,.4−z,y−5.02). Directions omit the translation. Compression weight zero removes depth. Preserve the exact original and material address. Native crosswalk revision 1196d15d06b3f5737da3b34137fed6743d51021d uses eight subdivisions. The original placed CENTER returns from both images. The [Workshop fixture](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/354af692b9d176e7eec9e6d35a519aaee59e8993/lib/public_situation_machine_turn_zero/architecture/projectioning_law_u13.ex#L37-L142) gives ZEROETH +Z in A, +Y in B. Its supported computational line has length five. UV (.5,.5) is interior at .6 and .4. No actual mounted line follows.

**Section trial.** The [earlier comparison](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/32b01dabbc1d4bdde645db126100f35fa2313646/docs/engineering/bill-fifteen/thirty-second-compose-menting/there-here-engagingmenting/engagingmenting.md) gives a centered .30 × .20 receiver. At angle θ the signed clearances are .15−(w|cos θ|+h|sin θ|)/2 and .10−(w|sin θ|+h|cos θ|)/2. With w=.12 and h=.02 the half-diagonal leaves at least .039172375 at every angle. With w=.36, the limiting margins are −.03 at 0°, −.034350288 at 45° and −.08 at 90°. The positive and negative histories converge at 180° and differ in between. These are local width trials. The [Seat Pan phase](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/354af692b9d176e7eec9e6d35a519aaee59e8993/lib/public_situation_machine_turn_zero/architecture/bounded_stage_one.ex#L139-L170) retains the closed margin −.15 and no opened polygon. No loaded traversal or current installation was inferred.

## Signed optics, Head and Tail

From A Eye (3,1.63,−3) toward (3,2.4,−1), Slate precedes the two Glass planes and the opaque near Monitor at t=.9825, .983, .9875 and .995. Monitor far lies outside the segment at 1.005. Light (3,3.63,−1) has no unique plane intersection on that aim. Toward the upper opening the Eye misses the finite Glass and Light has the Glass behind it. WITHIN Voice → P misses Slate at 2.053682. OVER ACROSS starts at its Cage at t=0 and returns at t=1. These are different controls. Retargeting a ray grants no transmission.

[Prior point study](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/4d3798841cdcb09ceb0da894ee8c9efa185e31af/docs/correspondencing/projectioning-mobs/cr289-wobbling-square/gold-purchase/five-stations/motor-cross/four-by-four/return.md) · [current display](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/354af692b9d176e7eec9e6d35a519aaee59e8993/assets/js/at-rest-aperture.js#L4977-L5029). P is held in B, Q previewed in A on the same synthetic owner and occasion. A second owner was refused. Only the entry and separate .069,−.021 finite example are Bar operations. HALF and ONE use the named analytical ordinates. No private owner is represented. P and entry Q are .390 and .395 below Y+ in EIGHT/3/1/4. At fixed d solve v=(174−y−140d)/27 then u=(x−304−14v)/37. The native Square senses are ±.438527193° and flat. The Wall comparison is separately +30°. The crease route stays 2 and the shared-corner surface route √2. The space chord shortens to 1.366025404. No measured screen scale or material departure follows.

## Door TWO first

[Gallery rotation](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/354af692b9d176e7eec9e6d35a519aaee59e8993/lib/public_situation_machine_turn_zero/architecture/card_threshold.ex#L84-L177) · [ordinary receiver list](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/354af692b9d176e7eec9e6d35a519aaee59e8993/lib/public_situation_machine_turn_zero/architecture/inaugural_coming_aboard.ex#L25-L44). The extraction requests 02 first, then 03–08 and finally 01. The native survey itself explicitly rotates the original two prepared templates into each Door’s own frame. It retains the antecedent and inverse. There is no independently authored Door TWO fixture in this read.

Door TWO’s surveyed A threshold is (3.948683298,1.63,−.153950106), pivot −32.275644°. The first direction lacks directed optical reception despite positive shell clearance. The second is finite. Neither gives Monitor-through. Door THREE repeats this pattern. Door FOUR’s second survey is optically directed but exceeds its shell. All 16 signed surveys invert. Seven non-01 Door commands return “This surveyed Door has no directed receiver for ordinary inaugural ROOMING.” One refusal per Door applies to its two survey addresses. [Gobbs’s evidence](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/c561db0c2fd7f9fde1f54eaa7e54dfde03c1cc88/docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr290-numbered-wall/interim.md) separately reports fourteen refused Pocketing trials and two ROOMING/01 reopenings. No such authenticated reopen was performed by this local study.

## Counts and scope

The 138-dependency preflight and warnings-as-errors compile passed. The two source test modules [Fore Edge](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/354af692b9d176e7eec9e6d35a519aaee59e8993/test/public_situation_machine_turn_zero/architecture/at_rest_fore_edge_test.exs#L49-L73) and [Projectioning Law](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/354af692b9d176e7eec9e6d35a519aaee59e8993/test/public_situation_machine_turn_zero/architecture/projectioning_law_test.exs) passed 14 tests with zero failures in an isolated ExUnit run. The local Invariants gate recorded 102 passes and zero failures across 15 Node test groups. These counts may overlap other suites.

[Verification script](verify.py) checked 25 Letter intervals, 225 transported samples, the three rim frames in both charts, reciprocal finite aperture, optical segment reversals across 168 directed rows, five boundary dispositions, the Fold and all 16 Gallery survey addresses. Chromium 156.0.8078.79 offline passed pointer at 1350 × 990, keyboard button activation at 860 × 990 and emulated touch buttons at 390 × 990. Selects used Playwright selection. Focus, live status, figure bounds and navigation back to Machine were checked. The PDF has eight pages. Screen-reader audio, physical touch, live camera, hosted and connected use were outside this local replay.

The entering build reported 70 focused native and 355 JavaScript passes and 914 full native tests with one inherited signed SOUNDING failure involving assets/js/app.js and one skip. No fresh full-suite count here. Independent Inspectioning remains separate.

Viewer SHA-256 `6f088a35fec720dd111cc5d325ef4d8543658f99d3447b6af47449107d673dac`. Witness SHA-256 `30009b469c609876322880e466b7e5c23a9aac8ef8b2ead560a6afe28619b7ee`.
