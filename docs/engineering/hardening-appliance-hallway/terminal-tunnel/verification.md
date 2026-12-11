# Exact Verification and reproduction

[Engineering rehearsal executable e4689bf194f2a41eee4b5bca82de1af5f89198d4][rehearsal] descends from the accepted [98d4c1040a9bc1f0f9d188003b0faec6ee75e169][accepted] shell. It uses the same Phoenix route, one appliance canvas and one COB. The candidate serves its own disposable database and Cabinet on **127.0.0.1:4393/machine/at-rest**. The existing shell at 4390 and earlier ordinary entrance at 4351 retain their previous respective executables and custody. The new work is a read-only Engineering candidate for the authorized Furnishing. Gobbs remains HELD.

## What the same-canvas rehearsal establishes

- **Desktop 1280 × 900 and Chromium touch emulation 390 × 844 and 844 × 390.** The tested grip lies outside and above the principal aperture and takes a real browser pointer. Moving the grip [0,−20] and then [28,0] produces exactly [0,−20] and [28,−20] CSS pixels of COB displacement. The actual camera direction, up, lens/aspect, zoom, geometry revision, held COB, PRETEND Needle reading and source remain equal. The canvas changes under the displacement. CENTER restores exact same-size framebuffer and complete witness. Pointer/escape cancel restores the entry offset, and resize retains the bounded offset and underlying viewpoint. DOWN and left give a matching [−20,20] screen displacement. The hold can be released and taken again while the presentation offset remains. The browser monotonic clock advances while native Standing stays equal and there are zero HTTP writes, LiveView operation events or page errors. [Connected results](browser.json) · [Browser proof](browser.mjs)
- **FOUR Approaches.** In each of those three layouts the source chooser begins without election. Follow each of the four sources to its upper-right, across to the reciprocal source read, and Return with the same canvas pixels, held COB, exact state and focus. The connected proof is a source-addressed PRETEND Regard with upper-right boundary disclosure. The independent native replay calculates the signed finite rays, all sixteen geometric correspondences back to the inherited ordered corners, parameter inverses, developed and diagonal lengths and terminal controls. [Connected results](browser.json) · [Numbers and source chart](recovery.json)
- **Inherited shell Navigationing.** The exact candidate passed the existing shell navigation browser suite at 1280 × 900 and 390 × 844, including held Rail, internal transverse motion, approach/withdraw, reciprocal view, finite Floor and exact cancellation. No write or operation events. [Independent path summary](navigation.json)
- **Local suites and gates.** The candidate ran **529 ExUnit tests with zero failures and one skip**, and all **270** existing JavaScript tests passed. The Hallway range recognizes this documentary Return and reconciles the inherited count of 54 AC, 69 requirements, 16 witnesses and 145 protected invariants. The 22 EARLINE entries retain their own existing evidence. Candidate **mix precommit** stops at Bill Fourteenth’s exact Seat source inventory after its TOWARD NEXT witness passes. The immutable historical test and named successor/actual-consumer review remain proposed FOR conjoint approval. [Exact earlier gate crosswalk](../encompassing-closure/verification.md#exact-seat-and-successor-crosswalk)

The acceptance work is actual installed ordinary access and authenticated covariance across draft, receipt and re-entry, real Needle release in its native operative scope, physical touch under both orientations and enlarged type, Sign discoverability and no overlap, meaningful audible Sounding, surviving protected checks and the named hosted gates. The browser TEST uses anonymous disposable custody and a **read-only PRETEND Needle**. No physical fit is inferred from this run or from the offset arithmetic.

## Reproduce

From the Return checkout, set `return_dir` to this directory. Use the developer BEAMs compiled at exact accepted source 98d4c104… to re-run the native maths and the workshop controls.

```sh
elixir -pa '/absolute/accepted/shell/_build/dev/lib/*/ebin' "$return_dir/recover.exs" > /tmp/terminal-recovery.json
cmp "$return_dir/recovery.json" /tmp/terminal-recovery.json
python3 "$return_dir/plate.py"
git diff --exit-code
node docs/engineering/hardening-appliance-hallway/check.mjs range \
  d0df255af498656b08a7106575b64363478d72e1 "$(git rev-parse HEAD)"
```

In a clean checkout of [the exact rehearsal][rehearsal], install the locked Mix and two asset dependency sets, and create and migrate a separate psm_thirtieth_ development database. Set its `PSM_DEV_DATABASE`, an empty private `PSM_GROUNDWARD_CABINET_ROOT`, a fresh `PSM_APPLIANCE_SECRET`, and the appropriate local PostgreSQL settings. Use a distinct test database. The existing private launcher validates profile and provenance.

```sh
npm ci --prefix assets
npm ci --prefix assets/manifold-service
mix assets.build
PSM_CONSTITUTIONAL_SHELL=1 PSM_THIRTIETH_PORT=4393 mix run --no-start --no-halt scripts/thirtieth-at-rest.exs
```

In a separate shell set `STEERING_PLAYWRIGHT` and `STEERING_CHROMIUM` to local Playwright/Chromium when needed, then run the two browser witnesses. The default new rehearsal target is 4393. The status route must return the exact candidate SHA.

```sh
PSM_REHEARSAL_BUILD=e4689bf194f2a41eee4b5bca82de1af5f89198d4 node "$return_dir/browser.mjs"
THIRTIETH_EXPECT_BUILD=e4689bf194f2a41eee4b5bca82de1af5f89198d4 \
  PSM_BROWSER_MACHINE_URL=http://127.0.0.1:4393/machine/at-rest node test/browser/appliance_shell_navigation.mjs
node --test test/js/*.mjs
mix test
mix precommit
```

[rehearsal]: https://github.com/ih8scargo/public_situation_machine_turn_zero/commit/e4689bf194f2a41eee4b5bca82de1af5f89198d4
[accepted]: https://github.com/ih8scargo/public_situation_machine_turn_zero/commit/98d4c1040a9bc1f0f9d188003b0faec6ee75e169
