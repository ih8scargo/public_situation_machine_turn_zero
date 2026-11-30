# Third Return · evidence and reproduction

**30 November 2026 · FOR the Incoming Correspondencing Hall**

[Architectural Inspectioning](README.md) · [Maintained constitutional record](../../../../constitutional-operationings/README.md)

## Subjects and custody

| Subject | Exact source and maintained readback |
| --- | --- |
| A · [FOUR and FOUR](plates/a-four-and-four.svg) | Human §§ONE, FOUR and FIVE, R05/R20, earlier source dimensions from exploration-six-v1 at a8d328b, and FOUR + FOUR/EIGHT from f237c35 and the frozen World. The physical signed transform between registered circles, Square faces and enclosing references is still open. |
| B · [Transverse SEAM](plates/b-the-seam.svg) | Human §§SIX–VIII. The line's span and direction of order stand; the diagram leaves numerical d/h unset. The native finite .24/.30 comparator survives in f237c35. |
| C · [Inaugural Regarding](plates/c-inaugural-regarding.svg) | Human §§NINE, TEN and SIXTEEN, inaugural source §§II–VI and existing paired-aperture CAB, Alongside and Return. The qualified FROM WITHIN transition is a constitutional sequence, with installed mount and protective receipt unverified. |
| D · [Transverse support](plates/d-transverse-support.svg) | Human §TWELVE plus the [earlier named bar/raised trial and relative LOCKs at f237c35](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/f237c35030c3e586261a6b62023f20dabe549197/docs/architecture/inspectioning/machine-atlas/third/from-ninth-toward-inhabitation.md#b-lock-relative-pivoting-clearance-and-return). The .70 span and Eye offsets are those of that particular trial. Other placements shown by the diagram are schematic. |
| E · [Reciprocal RE-STEP](plates/e-reciprocal-re-step.svg) | Human §FIFTEEN and [Stage Apron](../../../stage-apron-rooming.md), plus the [earlier prospective sequence at 20009b6](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/20009b641cd80a1663da0e64c9ea777db0f5933e/docs/architecture/inspectioning/machine-atlas/third/one-working-machine.md). Diagram protects distinct constitutional dispositions without manufacturing a mechanism. |

The application baseline is **ddd2199e57dad94a47fa88464d491e896e2f19d8**. The legacy World digest is **6ea7042baa2b983a17ebad2a6b14a1d68c2fb01adfa3b1a7d3962d15fee4f927**, rigid SIX **f17d734f697638c0c57ede04fee24eae21bb6c69fdb3ae0885d57121672d78b5** and frozen pose **d1f183362959b24cbccf4cbd28dc17415f607f665268372621e96f9509976415**. The source World is native at **448ee16c7c2d900b6601d6893bda05ced0f9f921**. The standing custody retains exact names and measurements. [World](../../source-world.json) · [NINTH measurements](../ninth-plates/measurements.json) · [Prior direct-ray negative and diagonal witness](../opening-the-tuple/acceptance-register.md#verification)

Earlier Human memos used here remain in Correspondencing custody. The earlier Stage Apron and the final GROUNDWARD LOCK addendum establish Seat-level LOCK TOWARD Ground. The November 29 Toy Box memo, §§VI–VII and line 562, supplies the earlier explicit HERE width, suspended bar and reciprocal DOWN/UP Inquiry. The November 30 memo governs the actual appointments. The report quotes only the passages needed to identify those offices. No private attachment or raw working record is deposited here.

## Actual verification

| Check | Result and boundary |
| --- | --- |
| Repository `mix precommit` | **388 tests, zero failures, one inherited skip.** Compiled with warnings as errors, checked dependencies, formatted and tested in disposable PostgreSQL 18 on port 5475. |
| `node --test test/js/*.mjs` | **106 passed.** Inherited browser-side geometry, projection and view tests. |
| [Detached constitutional registration](registration-study.py) | **Six full-width and three horizontally clipped readbacks** across three monitor/viewports and three viewed offsets. Exactly inverted the drawn coordinates of both charts' ordered edges, diagonals and center in rational arithmetic. Horizontal inference recovers the full FOUR width, with h symbolic and d unset. The same read-only fixture account and nil receipt remain. An initial assertion assumed every frame fully visible. It was replaced with an explicit clipping check; clipped geometry remains registered. This is a 2D projection/readback comparison, with the actual physical ray, mounted transform and app-level authorization outside its scope. |
| Existing corner, diagonal and reciprocal-office witnesses | Passed the finite native Glass/monitor intersection and outside-rectangle controls, the distinct A/B resize through 4/6/8 in the old source chart, and both reciprocal-office detached tests. The inherited geometrical, Human frame and Con-Jointing-Menting verifiers passed, including 64 localities and the frozen pose. |
| Chromium Located Regards and Coming Aboard | Both passed, using disposable Phoenix port **4194** and PostgreSQL **5476**. Located CAB/Glass, Alongside, yaw, exact CAB Return, retained points, reception and reload worked through a real monitor-mediated rendering in Chromium. Coming Aboard confirmed displaced tab, curve/fold, Flat Return, keyboard and narrow layout. Tests exercised inherited routes. The Located Regards runner was copied outside the repository with only URL and browser-binary overrides. No application changes. |
| Five static SVG plates | Generated deterministically, checked as XML and rendered in Chromium. They are explanatory figures. |

No integrated browser gate for the proposed inauguration, mounted optical or occupied-material passage, account change, or first authorized RE-STEP was executed. No new interactive route is furnished. The disposable browser service was stopped after verification.

### Repository and detached checks

From the isolated worktree root, prepare PostgreSQL 18 on 5475 with the [disposable startup procedure](../reciprocal-offices/verification.md#reproduction), using database `psm_third_reinspection`. Run:

```bash
export MIX_ENV=test ERL_FLAGS='+S 8:8' PGPORT=5475 PSM_TEST_DATABASE=psm_third_reinspection
mix ecto.create
mix ecto.migrate --quiet
mix precommit
third=docs/architecture/inspectioning/machine-atlas/third
python3 "$third/registering-from-here/registration-study.py"
python3 "$third/registering-from-here/build-plates.py"
python3 "$third/opening-the-tuple/corner-study.py"
mix run --no-start "$third/opening-the-tuple/diagonal-study.exs"
mix run --no-start "$third/reciprocal-offices/rehearsal.exs"
python3 "$third/inheritance/geometrical.py"
node "$third/human/verify.mjs"
node "$third/conjoint/verify.mjs"
node --test test/js/*.mjs
```

### Inherited positive browser witness

Use a separate disposable development database `psm_third_browser` on PostgreSQL 5476 and launch the standing application at **127.0.0.1:4194** per the [earlier disposable development commands](../held-fashioning-inspectioning.md#verification). Use an available Chromium executable at the absolute path in CHROMIUM_PATH, and set PLAYWRIGHT_MODULE to the available absolute runner module path if required. The tested routes are [Located Regards](http://127.0.0.1:4194/experiments/architecture) and [Coming Aboard](http://127.0.0.1:4194/workshop/coming-aboard). With the server running:

```bash
located_check=$(mktemp /tmp/psm-located.XXXXXX.mjs)
sed -e 's/127.0.0.1:4001/127.0.0.1:4194/' \
  -e 's/{headless:true,args:/{executablePath:process.env.CHROMIUM_PATH,headless:true,args:/' \
  test/browser/located_regards.mjs >"$located_check"
node "$located_check"
COMING_ABOARD_URL=http://127.0.0.1:4194/workshop/coming-aboard node test/browser/coming_aboard.mjs
```

The unmodified Located Regards runner targets port 4001. The temporary copy avoids interfering with another local service and keeps the assertions intact. The new plates and the two reproduction scripts live alongside this report. The publication also adds the maintained constitutional entry and links it from repository practice, morphology, the geometry table, the R01 record and standing Inspectioning custody.
