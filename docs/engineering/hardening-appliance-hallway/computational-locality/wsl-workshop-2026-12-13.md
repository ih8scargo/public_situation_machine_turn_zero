# WorkMobs — WSL Workshop Qualificationing and Receiving Return FOR Cloud

December 13, 2026 · Engineering Hall · WSL Ubuntu

WorkMobs received the published Cloud Standing at `d70e35d1a6d47fa115afd62fa179b20b98d29658` and qualified its exact executable `fb64afe4789287271ce34316d3e68a94aafea95a` in a separate WSL Workshop. The standing Machine answered on loopback 4402 at the same build throughout the Workshop restart. Its systemd MainPID was unchanged across that observation. [WSL source and standing-service receipt](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/691c67484bb073ac8f7c925ebccf78cdeeb0dd62/docs/engineering/hardening-appliance-hallway/computational-locality/wsl-receiving-2026-12-13.md) · [Exact published Cloud resume](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/d70e35d1a6d47fa115afd62fa179b20b98d29658/docs/engineering/hardening-appliance-hallway/computational-locality/published-resume.md)

## Witnesses in WSL

| Witness | Observed outcome |
| --- | --- |
| Checkout and locks | The registered Cloud driver fetched the exact executable into a new, independently initialized detached checkout using public HTTPS. The executable checkout stayed clean. `mix setup`, both `npm ci --ignore-scripts` runs, asset compilation, database creation and migrations completed. The Git, Hex and two npm lockfiles were retained. Tailwind 4.3.0 and esbuild 0.25.4 passed the driver's artifact checks. Manifold WebAssembly measured a synthetic 1×2×3 cuboid at volume 6 with 12 triangles. |
| Toolchain and cache dependence | WSL Ubuntu 26.04 LTS used Elixir 1.18.3, OTP 27, PostgreSQL 18.7, Node 22.22.1, Hex 2.4.2, Rebar 3.22.0 and Python 3.14.4. The Workshop used a fresh Hex cache, npm cache and dependency directories. The WSL-installed toolchain, Hex/Rebar and browser remained prerequisites. Cloud used PostgreSQL 17.12, Node 24.22.3 and Hex 2.7.0. The WSL loopback Hex mirror returned 404 on the optional Hex version probe. Resolution and downloads completed. npm reported zero findings for both trees in this run. The older Hex client's install output did not enumerate the advisories previously recorded in Cloud. Those advisories remain open. |
| Startup and browser | PostgreSQL listened on 127.0.0.1:15438 and Phoenix on 127.0.0.1:15558. HTTP 200 and the exact Git build were confirmed in both `/machine/status` and the rendered `/machine/at-rest`. Browser instrumentation observed HTTP 101 for the LiveView WebSocket and a connected LiveView with a rendered context. The registered [Two ZERO,ZERO browser witness](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/fb64afe4789287271ce34316d3e68a94aafea95a/test/browser/appliance_two_zero_localities.mjs) passed on 1280×920 desktop, 390×844 portrait touch and 844×390 landscape touch using Playwright 1.65.1 with the explicit installed Chromium 156.0.8078.4 binary. All three had one Three.js canvas and zero uncaught page errors. |
| Read-only scope and refusals | The connected witness exercised Charts A and B and recovered each exact prior view. In every viewport, stale revision, foreign source, foreign chart and unappointed office probes returned the registered refusal without a reading. `/workshop/diorama-at-rest` returned 404. The driver refused a populated destination with exit 2 before creating its marker. |
| Restart and custody | Stopped the isolated Phoenix process and PostgreSQL cluster, confirmed both listeners disappeared, and restored them from the same marker and source with no second `prepare`. The repeated 101, LiveView join, exact build and three browser cases passed. The before/after browser witness bytes matched at SHA-256 `841bcde2c92f2fe79a363cb8a1b3718305495413168d31ef65a1b49933ef0e0d`. The Cabinet stayed empty, and Grounding, steward profiles, arrangements and Storybooking staging each remained at zero rows. The precommit test database and its synthetic Cabinet were separate from the Workshop's. |
| Local Engineering checks | `mix precommit` passed, including the local Constitutional Constructioning gate and ExUnit with 576 tests, zero failures and one skip. The standalone Engineering Hallway test and the registered morphology readback passed. |

The Workshop exposes its ordinary endpoint only on WSL loopback. The Cloud ingress adapter and hosted Preview were outside this WSL run. The prior aperture monitor/glass discrepancy and independent fresh Cloud acceptance remain open. [Inherited Cloud Verification](verification.md)

## Reproduce the WSL Workshop

Recover the [exact registered driver](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/d70e35d1a6d47fa115afd62fa179b20b98d29658/docs/engineering/hardening-appliance-hallway/computational-locality/workshop.sh) with its adjacent `hex_mirror.py` in a clean checkout at the Cloud publication. Run from the root of that checkout. The observed WSL paths assume the PostgreSQL 18 executables are installed at `/usr/lib/postgresql/18/bin` and the WSL Elixir, OTP, Node, Python, C compiler, Hex and Rebar prerequisites are available. The driver downloads the locked dependencies into the fresh Workshop and uses its own disposable PostgreSQL cluster and synthetic Cabinet.

```bash
set -euo pipefail
root=$(mktemp -d "$HOME/.cache/psm-wsl-workshop.XXXXXX")
workshop="$root/workshop"
mkdir -m 700 "$workshop"
printf '%s\n' 'export PATH="/usr/lib/postgresql/18/bin:$PATH"' \
  'export ERL_FLAGS="+S 8:8"' > "$root/activate-wsl.sh"
export PSM_WORKSHOP_ACTIVATE="$root/activate-wsl.sh"
export PSM_WORKSHOP_DB_PORT=15438 PSM_WORKSHOP_BACKEND_PORT=15558
# Check both selected ports and substitute unused ports if needed.
if [[ -n "$(ss -H -ltn "( sport = :$PSM_WORKSHOP_DB_PORT or sport = :$PSM_WORKSHOP_BACKEND_PORT )")" ]]; then
  printf '%s\n' 'Choose unused Workshop ports before preparing.' >&2
  exit 1
fi
driver="$PWD/docs/engineering/hardening-appliance-hallway/computational-locality/workshop.sh"
"$driver" prepare "$workshop"
"$driver" start "$workshop"
```

From a second terminal with the same paths and settings, run `"$driver" status "$workshop"` and open `http://127.0.0.1:15558/machine/at-rest`. To replay the registered browser witness, set `THIRTIETH_EXPECT_BUILD` to the full executable SHA above, set `PSM_BROWSER_MACHINE_URL` to the local `/machine/at-rest` URL, and run `node test/browser/appliance_two_zero_localities.mjs` in `"$workshop/repo"`. Set `STEERING_PLAYWRIGHT` to the installed Playwright module if it is outside the checkout. Set `STEERING_CHROMIUM` to the installed browser executable if the browser is outside that package's managed cache. For restart, stop only the Workshop's foreground Phoenix process, run `"$driver" stop-db "$workshop"`, then repeat `start` and `status`. The witnessed restart used a transient WSL user unit to keep the isolated route available for Regarding.

## Cloud recovery and receipt

**Synthetic witness marker** `WORKMOBS-WSL-2026-12-13/WORKSHOP/691c6748/fb64afe4/15558/15438`

The outgoing writer is WSL WorkMobs on `engineering/workmobs-wsl-succession-2026-12-13`. The next writer is Cloud WorkMobs on its own receiving topic. In a separate clean checkout in actual Codex Cloud, fetch the WSL publication from GitHub and elect the full commit furnished with this Return. The branch is a lookup pointer if its tip advances. Compare the exact commit and its ancestry, then match the Return's Git blob standing and recover the marker.

```bash
set -euo pipefail
branch=engineering/workmobs-wsl-succession-2026-12-13
# Set checkpoint to the exact 40-character publication SHA furnished with this Return.
path=docs/engineering/hardening-appliance-hallway/computational-locality/wsl-workshop-2026-12-13.md
cloud=d70e35d1a6d47fa115afd62fa179b20b98d29658
executable=fb64afe4789287271ce34316d3e68a94aafea95a
test -z "$(git status --porcelain)"
origin=$(git remote get-url origin)
case "$origin" in
  https://github.com/ih8scargo/public_situation_machine_turn_zero.git|git@github.com:ih8scargo/public_situation_machine_turn_zero.git) ;;
  *) printf '%s\n' 'Unexpected repository origin.' >&2; exit 1 ;;
esac
printf '%s\n' "$origin"
git fetch origin "refs/heads/$branch:refs/remotes/origin/$branch"
git merge-base --is-ancestor "$checkpoint" "origin/$branch"
git merge-base --is-ancestor "$executable" "$cloud"
git merge-base --is-ancestor "$cloud" "$checkpoint"
git switch --detach "$checkpoint"
test "$(git rev-parse HEAD)" = "$checkpoint"
test -z "$(git status --porcelain)"
blob=$(git rev-parse "$checkpoint:$path")
public_blob=$(curl -fsSL "https://raw.githubusercontent.com/ih8scargo/public_situation_machine_turn_zero/$checkpoint/$path" | git hash-object --stdin)
test "$blob" = "$public_blob"
printf '%s\n' "$blob"
git show "$checkpoint:$path" | grep -Fqx '**Synthetic witness marker** `WORKMOBS-WSL-2026-12-13/WORKSHOP/691c6748/fb64afe4/15558/15438`'
```

Publish the Cloud receiving Return to GitHub with the locality, origin, WSL publication SHA and blob, marker, clean checkout and verified ancestry. If Cloud witnesses a running executable, record its actual SHA, profile and status separately. Preserve the existing owner-only Cloud Preview and its synthetic custody. The Cloud readback remains outstanding at WSL publication, and the acceptance criterion requires both directions. Receiving source in a separate Cloud checkout and qualifying startup in a separate fresh Cloud runtime are distinct witnesses. [Computational Locality Register](README.md#reciprocal-source-succession)

## Constitutional Standing

The [Inspectioning index](../../../architecture/inspectioning/README.md), [Geometry RE-Surfacing Table and impact ledger](../../../architecture/geometry/README.md), and [Standing Morphology register](../../../../giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md) retain their offices. This round changes infrastructure evidence and recovery instructions. It carries Appointmentings 17E-39 and 17E-40 through the published readback, with no proposed expression or new geometry. [Morphology Inspectioning and exact RAIL LINE sources](../../../architecture/constitutional-operationings/pre-commissioning-morphology.md)

The first push of the independent WSL topic triggered a hosted range from its older `development` merge base, which included inherited Cloud branch paths outside the declared WSL round. The exact WSL round from the commissioned Cloud publication passed locally. The Workshop publication's follow-up push passed hosted verification against the prior published WSL tip. [First hosted gate](https://github.com/ih8scargo/public_situation_machine_turn_zero/actions/runs/49198265726) · [Passing Workshop hosted gate](https://github.com/ih8scargo/public_situation_machine_turn_zero/actions/runs/49198948747) · [Workshop Invariants entry](../../../architecture/constitutional-invariants/rounds/workmobs-wsl-workshop/entry.json) · [Workshop Invariants Return](../../../architecture/constitutional-invariants/rounds/workmobs-wsl-workshop/return.json)

The continuing [Groundward Stationings of Earline, Gobbs and Billing Seventeenth](README.md#offices-and-proposed-billing-linkage) remain in their appointed custody. Gobbs Constructioning remains HELD pending Human issuance. Private Cabinet custody, loaded material, consequential RE-STEP, internal RE-SOUNDING, registry succession, integration, production release and final Human Furnishing remain HELD.

COMMON ONWARD.
