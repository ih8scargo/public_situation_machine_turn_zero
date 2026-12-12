# Gobbs · ONE Appliance Stage ONE technical Return

Thirty-Second Compose-Menting · December 11, 2026

**Stage ONE technical checkpoint.** Exact candidate `3539f577e3732a7156b758e42cd6965e115ea525` on `codex/gobbs-one-appliance-one`. The isolated entrance is [AT REST on 4397](http://127.0.0.1:4397/machine/at-rest). The candidate inherits Bill’s independently qualified ZERO `e3d22bf97811f74f8a0b211cb84d28022f126050` and the bounded issuance at `b8958f05adaaf8c16fdb749e053876b00b4523aa`. [Inaugural Standing](README.md) · [Human issuance](issuance.md) · [Candidate source][candidate] · [Bill’s charge][charge]

## Operative Regarding

| Office | Executed protocol and result |
| --- | --- |
| Whole Diorama | Enter **AROUND ABOUT EIGHT** with no COB hold or Thing election. The full projected EIGHT bounding box fits inside its protected aperture at 1280×900, 390×844 and 844×390. Compare A and reciprocal B. Use **APPROACH** and **WITHDRAW** for the local bounded inverse. Native actual pivot, pinch, deeper clipping, Rail Back and magnification have separate controls. |
| Four EIGHT entrances | Elect the corner native face from EIGHT, which records **ADVANCE** with an unchanged Eye. **APPROACH elected source** enters at the lower NINTH Eye in A or the reversed bounded endpoint in B. Next APPROACH takes a world-unit HALF of 0.5 through the admitted sweep. Every corner was exercised twice in each direction at every viewport. The desktop replay continued the upper-left course to terminal refusal in each bearing. **WITHDRAW** restored each entering view and canvas. |
| WEDGING and Sign | The small directional Sign and tether use the existing registered WEDGING projection. Its fuller NINTH reading and **THIS ONE STICKERING THING** occupy exterior layout lanes. The connected witness measured a disjoint Sign body at 150% type on all three layouts, activated the lower native WEDGING, and executed Rail Back. A canceled drag on the corner touch target preserves the current view and page. |
| THREE and SHAKING OFF | Drag the Diorama off CENTER. From ZERO elect THREE, separately ADVANCE from the Table Thing and to Table CENTER, take a HALF, open the Stickering reading and use independent CENTER. Then **SHAKING OFF** restores the entering source, navigator, actual presentation shift, rendered canvas and focused grip. |
| Exterior NINTH and CENTER | Use the grip to move the whole presentation by +42 and +56 CSS px. The COB moves by the same signed deltas and the moved ray accepts the same native purchase. Cancel retains the earlier arrangement. Independent CENTER translates the view back to [0, 0] while retaining its optical state. |

Named controls refuse a source APPROACH without current directed ADVANCE, a stale revision, a mismatched source, an EIGHT request from SIX or FOUR, and a step beyond the finite approach. The last two frames retain local APPROACH and WITHDRAW. The Stage ZERO literal faces, behind-origin upper-perch rays and all four finite prepared SEVENTH receiver misses retain their registered scope. [Connected replay](evidence/stage-one.json) · [Native readback](evidence/primitive-browser.json) · [Bill’s independent finite measurements][zero]

| Corner | Registered face |
| --- | --- |
| Upper-left | `EIGHT/7/7/7/face/Z/1` |
| Upper-right | `EIGHT/0/7/7/face/Z/1` |
| Lower-left | `EIGHT/7/0/7/face/Z/1` |
| Lower-right | `EIGHT/0/0/7/face/Z/1` |

## Source custody and performant Appliancing

The existing browser primitive read reproduced all 29 family records, all 25 Letter Cage records, the EIGHT/SIX/FOUR geometry, four signed comparison rays, ten Rail and six theatre stations, and eleven Bar stations. The entire Stage ZERO machine manifest matched apart from the expected served executable revision field. The Stage ONE optical packet additionally reads G23 for its existing bounded comparison ends and the existing finished Table datum for the independent Table CENTER. No geometry catalogue or native source identities changed. The connected protected Standing readback was byte-equal and the optical witness recorded zero HTTP writes and zero LiveView operations. This uses fresh isolated fixture custody. [ZERO native readback][zero-witness] · [Source comparison and regressions](evidence/verification.json)

| Viewport and input | Presentation updates (ZERO → ONE) | Layouts | WebGL draws | Main-thread CPU ms |
| --- | ---: | ---: | ---: | ---: |
| 1280×900 pointer | 12 → 1 | 72 → 1 | 336 → 28 | 32.36 → 15.06 |
| 390×844 emulated touch | 12 → 1 | 72 → 1 | 338 → 29 | 26.89 → 9.17 |
| 844×390 emulated touch | 12 → 1 | 72 → 1 | 336 → 28 | 39.58 → 14.27 |

Medians of three runs per build and viewport, with twelve pointer moves in one browser task after native pointer capture, equal outer viewports and raw deltas, and each profile’s measured canvas bounds. The replay verifies the complete final input, two observed animation frames per run, capture cancellation and exact Return. SwiftShader and emulated touch characterize this replay. Physical usability, bodily posture and touch, and Human responsiveness remain untested. [Matched raw trace](evidence/performance.json) · [Benchmark source][performance]

[Desktop whole Diorama](evidence/around-eight-1280.png) · [Portrait exterior Sign](evidence/exterior-sign-390.png) · [Landscape exterior Sign](evidence/exterior-sign-844.png)

## Verification and held offices

Native navigation, Cards, and reciprocal WEDGING/PRETEND Needle regression checks passed on the exact candidate. ExUnit ran 534 tests with zero failures and one skip. Node ran 271 checks with zero failures. `mix precommit` stopped at the inherited Bill Fourteenth Seat inventory assertion. The closed historical Seat, Twentieth C, and Engineering inventory comparisons separately passed. [Exact verification record](evidence/verification.json)

Independent EARLINE technical Verification remains appointed. Stage ONE exercises E01–E03, E05, E11 and E16 at the technical scope above. E04, E06–E10 and E13–E15 keep their respective later or continuing offices. E12, consequential material passage and ordinary cutover are **HELD**. **SUSPENDED** is the Human Furnishing gate. The earlier Human refusal of 4395 remains standing. Hosted Constitutional exact-origin jobs, Eighteenth connected ordinary Phoenix, authentic owner Groundward Standing and same-owner receipts, aggregate acceptance and rollback remain their respective release evidence. [Inherited verification][verification] · [EARLINE office matrix][findings] · [Verification record](evidence/verification.json)

4351 ordinary, 4390 accepted, 4395 refused and 4396 ZERO retained their served identities, process IDs and restart counts. The 4397 candidate uses a separate migrated fixture database and private Cabinet. [Listener verification](evidence/verification.json)

## Reproduction

Use a clean detached checkout of `3539f577e3732a7156b758e42cd6965e115ea525`, PostgreSQL already running, an otherwise unused `psm_thirtieth_` fixture database, and an absolute private Cabinet directory. No ordinary owner credentials or custody are required.

```bash
export PSM_DEV_DATABASE=psm_thirtieth_gobbs_one
export PSM_THIRTIETH_PORT=4397
export PSM_CONSTITUTIONAL_SHELL=1
export PSM_GROUNDWARD_CABINET_ROOT="$HOME/.local/share/psm-appliance-shell/one-appliance-one/cabinet"
export PSM_APPLIANCE_SECRET="$(openssl rand -hex 64)"
mkdir -p -m 700 "$PSM_GROUNDWARD_CABINET_ROOT"
mix deps.get
mix ecto.create && mix ecto.migrate
mix assets.build
mix run --no-start --no-halt scripts/thirtieth-at-rest.exs
```

The current fixture is served by the `psm-one-appliance-one.service` user service independently of this terminal. To reproduce that launch, run the same Mix command in the detached checkout under `systemd-run --user`, passing the named environment variables and the fixture working directory. Check the exact revision at [/machine/status](http://127.0.0.1:4397/machine/status). For the connected replay use Node and Playwright Chromium, setting `THIRTIETH_EXPECT_BUILD` to the revision above. `PSM_BROWSER_MACHINE_URL` and `PSM_ZERO_URL` default to the isolated ONE and ZERO entrances. `WITNESS_SCREENSHOTS` optionally records the fit and Sign images.

```bash
node test/browser/appliance_shell_stage_one.mjs
node test/browser/appliance_shell_stage_one_performance.mjs
node test/browser/appliance_shell_primitive_registration.mjs
node test/browser/appliance_shell_navigation.mjs
node test/browser/appliance_shell.mjs
node test/browser/appliance_shell_wedging_needle.mjs
```

[candidate]: https://github.com/ih8scargo/public_situation_machine_turn_zero/commit/3539f577e3732a7156b758e42cd6965e115ea525
[charge]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/b8958f05adaaf8c16fdb749e053876b00b4523aa/docs/engineering/hardening-appliance-hallway/one-appliance/stage-one-constructioning.md
[zero]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/b8958f05adaaf8c16fdb749e053876b00b4523aa/docs/engineering/hardening-appliance-hallway/one-appliance/stage-zero-inspection.md#fixed-lower-ninth-admits-four-paired-optical-comparisons
[zero-witness]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/66fad9cf6d6e8421336774a469d4f7ac52139461/docs/engineering/hardening-appliance-hallway/gobbs-one-appliance-zero/evidence/primitive-browser.json
[performance]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/3539f577e3732a7156b758e42cd6965e115ea525/test/browser/appliance_shell_stage_one_performance.mjs
[verification]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/b8958f05adaaf8c16fdb749e053876b00b4523aa/docs/engineering/hardening-appliance-hallway/one-appliance/verification.md
[findings]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/b8958f05adaaf8c16fdb749e053876b00b4523aa/docs/engineering/hardening-appliance-hallway/one-appliance/findings.tsv
