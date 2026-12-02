# Verification executed in this audit

**Inspected executable checkpoint** · 63a2f876402c80eafea1233a8653b13ed306d6dc. The remote Engineering branch and isolated working base agreed. The primary workspace's workshop branch has an unrelated AGENTS.md modification and untracked worktree directory. The older local Engineering Succession checkout at ec05d91d3ba186a3c92db8abbc339e3a3f46bd7b served only its exact historical verification role. Its branch was behind remote at intake. The audit reused the clean isolated Second COMPOSEMENTING worktree of the published commit for reading and documents. No checkout or remote lineage rewrite was needed. The operative tree stays pinned through publication.

## Reproduced gates

Unless stated otherwise these commands ran at the inspected baseline. Commands use Node v22.22.1, Python 3.14.4, Chrome for Testing 156.0.8078.4 through Playwright Core and Mix 1.18.3 on OTP 27. In commands below, set STEERING_PLAYWRIGHT and ATLAS_PLAYWRIGHT to the local Playwright Core index.mjs path, and STEERING_CHROMIUM and CHROMIUM_PATH to the Chrome executable. Use a disposable DB. The local executable servers bound loopback.

~~~sh
a=docs/architecture/inspectioning/one-working-machine
s="$a/engineering-storybooking/follow-the-material/steering"
MIX_ENV=test PSM_DB_HOST=127.0.0.1 PGPORT=55442 PSM_TEST_DATABASE=psm_report_custody_test mix precommit
python3 "$a/build-inheritance.py" --check
node "$a/build-composition.mjs" --check
node "$a/verify.mjs"
node "$a/verify.mjs" --ref d6a3246847829635923ca05b5c81b0a37fdab11a
node docs/architecture/inspectioning/machine-atlas/third/human/verify.mjs
node docs/architecture/inspectioning/machine-atlas/third/conjoint/verify.mjs
for program in "$a"/verify-{motor,operating,architecture,architecture-refusals}.mjs "$s"/verify*.mjs; do
  node "$program"
done
node --test test/js/*.mjs
~~~

- **PASSED** · Mix **388 tests, 0 failures, 1 inherited skip**. The skip remains in the existing Tuple Ship Field suite. Node **106 tests, 0 failures, 0 skips**. An initial incorrect glob assets/js/*.test.js matched no tests and is not credited as execution.
- **PASSED** · Source checks at both named revisions, 971 baseline paths, 76 older file witnesses, 86 Toy Box entries and current generation of 166 composed Things and 28 poses. Current composition digest be8424bd27acba5e1537deab7f073b5f0fc7c1946f2262c89323d1df408a6cfa. Third Human and conjoint geometry, Motor and Operating all passed the stated scope.
- **PASSED** · Each existing Steering verifier ran. The expanded source glob executed verify.mjs plus verify-appliance, verify-computation, verify-embodied, verify-harbor, verify-next, verify-particular, verify-registration, verify-restep and verify-theatre. Architecture and its refusal runner passed, including missing circle, HERE/Table rim substitution, wrong THREE, loss of Table supports and Camera movement. The circle rule verifies the native radius, as separately measured below.

### Actual browser routes

~~~sh
# In separate local terminals, start the inherited servers.
python3 "$s/serve.py" --port 4231
python3 "$s/serve.py" --port 4232
python3 "$a/serve.py" --port 4233

export STEERING_URL=http://127.0.0.1:4231/
for program in "$s"/browser-{embodied,theatre,registration,appliance,harbor}.mjs; do
  node "$program"
done
export STEERING_URL=http://127.0.0.1:4232/
for program in "$s"/browser.mjs "$s"/browser-{restep,next,particular,computation}.mjs; do
  node "$program"
done
atlas_url="http://127.0.0.1:4233/$a/index.html"
ATLAS_URL="$atlas_url" node "$a/browser-viewer-acceptance.mjs"
ATLAS_URL="$atlas_url" node "$a/browser-renewal.mjs"
ATLAS_URL="$atlas_url?view=operating" node "$a/browser-operating.mjs"
ATLAS_URL="$atlas_url?view=operating" node "$a/browser.mjs"
~~~

- **PASSED** · All ten Steering browser programs. Ordinary EMB reproduced on 1180×920 pointer, 390×844 touch and 844×390 touch layout with keyboard Pull. Ordinary qualified material behavior passed. Theatre, registration, appliance and Harbor scripts each run their explicit predecessor entry or mode. Those passes carry only those named scopes.
- **PASSED** · The four Atlas browser programs, including 47 relieved and 45 native frozen addresses, exact Return, +/− elevation, stable camera/pose control and >360° movement. Initial setup launched the plain static server without its allowlist and supplied Operating without its required query. That missed the Operating readback and did not reject the probe of a repository file. The correct operating route and repository allowlisted server passed their existing guards. No browser test/source was revised.

### Paired LiveViews and independent Viewer defects

~~~sh
export MIX_ENV=dev PSM_DB_HOST=127.0.0.1 PGPORT=55442 PORT=4239
export PSM_DEV_DATABASE=psm_ci_63a2f87
export PSM_COMPOSITION_FIXTURE_DB="$PSM_DEV_DATABASE"
mix ecto.create
mix ecto.migrate
mix run -e '{:ok, s} = PublicSituationMachineTurnZero.Architecture.Composition.install_local_fixture(); IO.puts(s["revision"])'
mix assets.build

# Start the local servers in separate terminals.
mix phx.server
python3 "$a/serve.py" --port 4240
export COMPOSITION_ATLAS="http://127.0.0.1:4240/$a/composition.html"
export COMPOSITION_APP=http://127.0.0.1:4239
node "$a/browser-composition.mjs"
node "$a/browser-architecture.mjs"

# Serve the exact baseline Atlas independently on port 4237.
python3 "$a/serve.py" --port 4237
composition_url="http://127.0.0.1:4237/$a/composition.html"
python3 "$a/verify-composition-refusals.py" --atlas "$composition_url"
python3 "$a/verify-second-viewer-refusals.py" --atlas "$composition_url"
~~~

- **PASSED** · Phoenix asset build, composed Atlas shared revision, paired actual FT/TF LiveViews and reciprocal coordinates, touch, exact Return, source labels OFF/HOVER/ALL and invariant native Camera readbacks. Startup provisioned only the pinned public witness in an isolated dev DB. Neither fixture provisioning nor these successful readbacks establishes the ordinary embodied scene's dependency.
- **PASSED** · The intact Atlas before/after each program and **three + ten** expected browser refusals in temporary copies. Those include missing Cup Inscriptioning, geometry selection, incorrect OUT-Reading-Menting, optical confusion, native fixed Camera movement, lost subject, and unsupported view substitution. No mutations touched the baseline tree.

The legacy command is pinned to its original runner and viewport. The first attempt from the current checkout failed its protective source-byte preflight. It was then executed from the previously published legacy Engineering checkout, with the correct intact Renewal baseline and no working edits.

~~~sh
# From d09cdf125a4b31c9cee9ea741eef91fe06a0d491.
python3 "$a/serve.py" --port 4238
# From ec05d91d3ba186a3c92db8abbc339e3a3f46bd7b.
python3 "$a/verify-viewer-refusals.py" --intact-url "http://127.0.0.1:4238/$a/index.html"
~~~

**PASSED** · Intact before/after and three expected refusals in the old suite, limited azimuth, zoom substituted for approach, and camera drift changing paused pose. Current suite and old script guard preserve the distinct source pins.

## Independent examination of the ordinary route

The audit measured the generated Landinging's eight paths at [3,0,−3]. Every radius is 1.5 extents. The native Table Camera field independently measures [6,6,−2]. These direct readings are separate from the ordinary renderer's selected Camera. For a minimal reproduction at the inspected checkpoint:

~~~sh
python3 - <<'PY'
import json, math
from pathlib import Path
base = Path('docs/architecture/inspectioning/one-working-machine')
records = json.loads((base/'composition.json').read_text())['things']
for item in records:
    if item['id'] in ('landinging', 'table-camera', 'stage-apron'):
        print(item['id'], item['anchor'], len(item['paths']))
    if item['id'] == 'landinging':
        print(sorted({round(math.dist(item['anchor'], p), 9)
                      for path in item['paths'] for p in path}))
PY
~~~

**FAILED · appointed Theatre extent correspondence.** The source comparison yields 1.5 instead of 4 for the Landinging paths copied by the ordinary draw source. The native simulator witness passes its own scope. The independent audit finding is a comparison against the actual Human appointment, not a newly installed test. The full Groundward/Seat/Camera mounted fit remains unexecuted.

The examination also counted the following actual ordinary SVG constituents at 1180×920 and 390×844. A count is evidence of rendered elements only. The authored sources identify which ones are the integral Thing or merely the bounded visual comparison.

| Phase | Tab | HERE | NEXT comparison | SEAM | Visible Door | Body or ring | Working Table |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Closed | 1 | 0 | 0 | 0 | 0 | 0 | 0 |
| Exterior and theatre-puffed | 0 | 1 | 1 | 1 | 0 | 0 | 0 |
| Interior | 0 | 0 | 0 | 0 | 1 | 0 | 0 |
| Door-puffed, grounded and pocket-poofed | 0 | 0 | 0 | 0 | 1 | 1 ring | 0 |
| Table | 0 | 0 | 0 | 0 | 0 | 1 articulated | 1 |

The observation was done as a temporary browser readback of the unchanged route. The existing browser harness exercises actual pointer and touch separately. This observation used keyboard release in both layouts to obtain an independent view of the same later scenes. Start the inherited steering server on port 4235, save the probe below as /tmp/psm-invariant-observe.mjs, and run node /tmp/psm-invariant-observe.mjs.

~~~js
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM})
try {
  for (const [width, height, touch] of [[1180, 920, false], [390, 844, true]]) {
    const page = await browser.newPage({viewport:{width,height}, hasTouch:touch, isMobile:touch})
    const home = "http://127.0.0.1:4235/"
    const id = name => page.locator("#" + name)
    const snapshot = () => page.locator("#geometry").evaluate(svg => ({
      phase: svg.dataset.embodiedPhase,
      tab: svg.querySelectorAll("[data-hollow-square]").length,
      here: svg.querySelectorAll(".embodied-here").length,
      apronComparison: svg.querySelectorAll(".embodied-next-square").length,
      seam: svg.querySelectorAll("[data-embodied-target='seam']").length,
      visibleDoors: svg.querySelectorAll(".embodied-door").length,
      cob: svg.querySelectorAll("[data-cob],.embodied-cob-outline").length,
      table: svg.querySelectorAll("[data-working-table]").length
    }))
    await page.goto(home)
    await id("embodied-next").waitFor()
    console.log(width, await snapshot())
    for (const key of ["Enter","ArrowDown","Enter"]) await id("embodied-next").press(key)
    console.log(width, await snapshot())
    for (let i = 0; i < 6; i++) {
      await id("embodied-next").click()
      console.log(width, await snapshot())
    }
    await page.close()
  }
} finally { await browser.close() }
~~~

## Inherited reports and scope still open

The earlier EMB-01–06 dispositions remain in custody and reproduced in the recorded local scope. The Human's latest ordinary Inspectioning refuses the missing or substituted affordments registered in this return. Existing executable tests never asserted the complete necessary chain. Several missing requirements are explicitly **NOT PROTECTED BY AN APPLICABLE TEST** in the matrix. The new actual-route refusal proposals, accepted physical fit, real acquired material, live external Correspondencing and production authority are **NOT EXECUTED**. The latter remain outside this audit. Neither repository publication nor verification of an interactive local specimen is public deployment. [Prior EMB register](../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/dollhouse/embodied-acceptance.md) · [Complete reconciliation](reconciliation.md)
