# Ninth reproduction and verification

The Ninth candidate stands on `codex/ninth-composementing`, directly from `4d0738317bdd3875db2c9468a7b8a1238442677a`. Its verified governing comparison is `codex/engineering-succession` at `885e34efa6288e259414961ed10263298ea3e01a`. Exact prior candidates, authority and the complete Ninth changed-source inventory remain available. [Constitutional return](round-nine.md) · [Source inventory](ninth-changed-sources.json) · [Protection Register](ninth-protection-register.json)

## Ordinary Human Regarding

Run `bin/psm-regard 4297` from the candidate checkout with Python 3. Open [the ordinary Toy Box](http://127.0.0.1:4297/) or [the PRETEND AT REST entry](http://127.0.0.1:4297/?at-rest). Both bind to loopback.

1. Follow the ordinary opening to the Table, or start from the expressly PRETEND AT REST reference. Open **Observationary Netting**, appoint the marked C-H-A-I-R and its Cross region, and author a name, HERE HERE and words for this particular TERM.
2. Open **Regard the conjoint geometry and material accounts** to see the signed platform and articulated Tube Relationing and the distinct Road, Stringing, IN-Stringing-Menting, Chaining, NAV-STEPPING and ZEROETH offices. **Compare platform slide** is a bounded view of the supported relation and leaves the originating source fixed. The Human can Confirm HERE HERE from the same ordinary screen.
3. For the ordinary sequence, **RE-STEP · secure this TERM in PRETEND** qualifies the exact authored material. **Fieldside Standing** recovers the same source, indexed and measured Road, reservation, TERM, TURN and reciprocal readback. Earlier TERM and Framinging stay addressable.
4. For the paired sequence, use **Carry this TERM to conjoint FT** while the authored Standing is still prospective. The private transient file carries one exact source record to the FT/TF witness and is outside repository custody. FT performs the subsequent one computational securing. This exercises the one continuing TERM in both connected roles. [Ordinary accounts and exact source](round-nine-material.md)

## Actual paired Phoenix entrance

Use a private development-only PostgreSQL endpoint with the [development runbook](../../development.md). The named development database and test database must be separate. Use the existing fixture setup for the paired application, with the development database explicitly appointed for this disposable witness:

~~~sh
export PSM_DB_HOST=127.0.0.1 PGPORT=55462
export PSM_DEV_DATABASE=psm_ninth_development PSM_TEST_DATABASE=psm_ninth_test PORT=4559
export PSM_COMPOSITION_FIXTURE_DB="$PSM_DEV_DATABASE"
scripts/codex-development setup
mix run -e '{:ok, _snapshot} = PublicSituationMachineTurnZero.Architecture.Composition.install_local_fixture()'
scripts/codex-development start
~~~

Open [private FT](http://127.0.0.1:4559/workshop/conjoint/ft?pretend=1) and [private TF](http://127.0.0.1:4559/workshop/conjoint/tf?pretend=1) in two tabs in the same browser session. Choose the carried source in FT. Both connected mounts read the same authorized TERM while keeping their own Regard and local controls. Use the FT confirmation and separately qualified PRETEND actions. TF receives the same authorized Standing in the reciprocal Bearing and retains its own view. A reopened connection in the same signed browser session recovers the single stored revision. [Exact connected steps, roles and custody boundary](round-nine-liveviews.md)

The inherited [read-only FT](http://127.0.0.1:4559/workshop/conjoint/ft) and [read-only TF](http://127.0.0.1:4559/workshop/conjoint/tf) still open the original pinned constitutional source without operative commands.

## Independent checks

With Node, Python, Chromium and Playwright 1.65.1 available, set `STEERING_PLAYWRIGHT` to the installed module path and, if needed, `STEERING_CHROMIUM` to the Chromium executable.

~~~sh
ci=docs/architecture/constitutional-invariants
base=885e34efa6288e259414961ed10263298ea3e01a
node "$ci/constructioning-gate.mjs" preflight "$base"
node "$ci/constructioning-gate.mjs" postflight "$base"
python3 "$ci/verify-ninth-gate-refusals.py"
scripts/codex-development verify
~~~

The ordinary postflight uses a fresh loopback server and the unchanged applicable earlier numerical, material, read-only ordinary and disposable Fieldside witnesses. The hosted workflow uses this same ordinary/numerical Gate. With both the ordinary and private Phoenix endpoints serving the candidate, the dedicated Phoenix gate exercises the inherited actual Lanterning witness and the new connected FT/TF witness.

~~~sh
SEVENTH_PHOENIX_URL=http://127.0.0.1:4559/workshop/diorama-at-rest \
  NINTH_CONJOINT_URL=http://127.0.0.1:4559/ \
  NINTH_ORDINARY_URL=http://127.0.0.1:4297/ \
  node "$ci/constructioning-gate.mjs" phoenix "$base"
~~~

Also rerun the exact read-only Phoenix Diorama modes and the earlier conjoint browser. Supply the frozen Eighth Atlas URL to the earlier witness. The earlier witness uses the existing pinned fixture and Chromium. Both applications remain private.

~~~sh
DIORAMA_URL=http://127.0.0.1:4559/workshop/diorama-at-rest DIORAMA_APERTURE=1 \
  DIORAMA_READ_ONLY=1 BROWSER_BIN=/path/to/chromium node test/browser/diorama_at_rest.mjs
DIORAMA_URL=http://127.0.0.1:4559/workshop/engineering-quarry/diorama-at-rest DIORAMA_APERTURE=0 \
  DIORAMA_READ_ONLY=1 BROWSER_BIN=/path/to/chromium node test/browser/diorama_at_rest.mjs
COMPOSITION_ATLAS=http://127.0.0.1:4298/docs/architecture/inspectioning/one-working-machine/composition.html \
  COMPOSITION_APP=http://127.0.0.1:4559 ATLAS_PLAYWRIGHT=/path/to/playwright/index.mjs \
  CHROMIUM_PATH=/path/to/chromium node docs/architecture/inspectioning/one-working-machine/browser-composition.mjs
~~~

The earlier Atlas reproduction used `git archive 4d0738317bdd3875db2c9468a7b8a1238442677a docs/architecture assets/js`, expanded to a disposable directory and served on loopback with `python3 -m http.server 4298 --bind 127.0.0.1 --directory <fixture>`.

## Retained scopes and deliberate refusals

| Witness | Independent scope |
| --- | --- |
| Exact custody and accounting | Preserves 145 original records, exact prior source and expectations, the historical Eighth inventory, the Ninth changed-source inventory, the seven inherited YELLOW offices, 207 source Things and all 57 directed source records. The independent protection check passed, and the Gate refused all twelve altered-candidate checks. |
| Signed Table, Cross, Crossing, platform, Tube and Gauge | Retains the separate signed registrations, matched angular families, independent Camera identity and the inherited occupied-profile calculation, which refuses against the native Seat Pan at station 24 with margin −.15. Deliberate substitutions test the mount/fitted claim, wrong receiver, changed reference, signed passage and scope. Three signed platform specimens and seventeen geometrical refusals passed. |
| Indexed Road, distinct accounts and ZEROETH | Independent numeric/index and developed/projected proof, overlap accounting, source custody, no automatic YT continuation and no interval fabrication. The ordinary current local moment and later reciprocal reading use the same qualified historical TERM. Eleven independent numerical refusals passed. |
| Ordinary actual TERM | Actual authored prospect, held material, invariant SIXTH and prospective SEVENTH reservation, signed geometry and differentiated accounts, qualified PRETEND and same-material receiving, native failure and earlier ROOMING. Passed desktop pointer, portrait touch and landscape touch plus nine actual served refusals, including exact preservation of the authored prospect after the receiving Tail reserve refuses. |
| Connected FT/TF | Passed desktop pointer, portrait touch and landscape touch across two connected mounts, one authoritative owner-bound Repo revision, cancel and re-carry, separately qualified PRETEND, independent orbit and zoom, reconnect and exact Return. Deliberate stale revision, foreign source or material, same-endpoint course substitution, duplicate consequence, wrong role and outsider access all refuse. |
| Prior checks | Exact protected earlier numerical and ordinary browsers, Eighth own-Tuple-Ship restart, Seventh Lanterning and previous connected Phoenix read-only modes. |

## Continuing YELLOW and admission

The seven [inherited installation and constitutive offices](round-six-geometry.md#the-seven-yellow-offices) remain separately named. The signed PRETEND receiver path and the little platform’s planar support pass within the sampled profile. The installed receiver and occupied passage, loaded platform mount, continuous bend radius, exact signed assignment of the complementary eighth offices, Gauge installation and sensing, N18→M19 half-twist, and physical issuance, stock and receipt authority retain their respective open measurements. The native Pan refusal remains protected. Earlier exact WORD File ancestry remains YELLOW. These are independent of the indexed material and present computational PRETEND witness.

The Engineering target reports disabled classic branch protection and no effective mandatory rules. Independent review, governing admission, actual physical acquisition, general production and Gobbs remain HELD. [Administrative enforcement](round-four-verification.md#github-enforcement-held)
