# FOR INCOMING IT WORK MOBS · NEW CLOUD ENVIRONMENT AND ENGINEERING HALLWAY RECOVERY

December 25, 2026 Pacific · XXXVII · FROM Medium Correspondencing MOBS · FOR Constitutioning Human hand-delivery.

## ZEROETH · Appointmenting and boundary

The Human requests a handoff so an incoming, separately appointed IT Work Mobs can help furnish a new Codex Cloud Engineering environment under a newly authorized account/workspace and recover the existing Public Situation Machine (PSM) Engineering Hallway. This is infrastructure and account-access recovery, not a seventh Engineering writer or replacement Machine, not a new CR, not automatic appointment or custody transfer, and not a request to move private data from a different account.

Upon actual Human delivery, acknowledge the IT Work Mobs Standing, the new selected account/workspace and environment **only as verified**, recover the sources below and work with the Human to provision the new environment. Keep account identifiers, personal email addresses, credentials, tokens, private database contents, session cookies, signing secrets, private fixture paths and billing details out of public Returns and Git. No old authenticated session or old environment is presumed transferable. The Human performs sign-in, consent and any owner-level access grant through the authorized settings, not by providing passwords or tokens in chat. Do not alter or delete the previous account, environment, checkout, database, published setup or active Engineering task. Keep the prior setup available for reference where legitimately accessible.

## ONE · Recover the previous IT Work Mobs' exact handoff first

[Outgoing IT Work Mobs Standing-Down Handoff, December 25](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/82f2b79799bc026b08952a4b108aab8368a80806/docs/correspondencing/it-work-mobs-standing-down-handoff-2026-12-25.md) is the primary infrastructure recovery source, not a substitute for fresh verification.

Previous Work Mobs recorded saved **Install script and Start skill**, verified draft readback and published configuration (active and latest version suffix 7b1 in that workspace); prior exact positive runtime readback [here](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/cbc7132cfb5e70c88b040e0c42c68fc35227b22a/docs/correspondencing/instant-bulletin-board.md). The earlier retained task passed startup, Elixir 1.18.3/OTP 27, Mix, Node, Chromium, PostgreSQL 17.12, both isolated databases (six migrations each), four Phoenix routes and two asset bundles, formatting, warnings-as-errors compile, and 105 JS tests on development a8e686ff. Earlier full development ExUnit 388 tests, two timeouts and one skip; timeout cases individually passed with longer deadline. Separate Chromium aperture selection mismatch and readiness timeouts retain their adverse scope. No automatic fresh-task restoration or Start skill availability was then established.

Port 14554 was configured in the earlier environment and internally responded at earlier verification, but at closure no 14554 or 4001 listener was observed and authenticated user-facing preview was unverified. A configured port is not a running service. Confirm current fresh environment settings, availability and launcher independently.

The earlier saved Cloud Install script and Start skill were not recovered verbatim as publicly committed files. If an authorized shared source is available, inspect and reuse exact reviewed settings, excluding private values. If not, reconstruct a new reusable setup from the public repository's official development instructions and verified requirements below, explicitly label it a newly provisioned configuration, verify it from a fresh task, and preserve equivalent functionality rather than pretend the prior private configuration was copied.

## TWO · Recover authorized GitHub access and the appointed locality

Repository: **ih8scargo/public_situation_machine_turn_zero**. One existing repository, no fork or substitute Machine. Intended baseline branch for environment provisioning: **development**. Actual Engineering role branches and exact candidate checkpoints are separately selected on role appointment; do not use a commissioning/documentation commit as the executable. The Human authorizes this bounded new-environment recovery; actual platform account/connector/workspace and GitHub permissions must be established through the appropriate owner/access controls.

1. Human signs into the intended new account/workspace; confirm the purchased seat and applicable access are actually available there through the account UI, without publishing identifying data. Do not assume account identity from the repository owner.
2. Establish authorized GitHub connection for the new workspace. Confirm the same repository is selected/available for the Cloud environment and connector. Public reads alone do not prove write access. If write access is necessary, have the Human or GitHub repository owner grant only the intended repository access through native settings; verify expected authenticated identity and permission without recording secret values. Do not use a PAT to bypass selection, network or permission restrictions. A denied grant is a real hold; report exact blocker and lawful remedial step. Do not test writes against a shared Engineering branch merely to prove access.
3. In the new authorized environment setup surface select/create the PSM development configuration. Name it recognizably; confirm destination is the new intended account/workspace before saving rather than overwriting a shared source. Record source branch, actual checkout root, HEAD, status, observed access policy and environment configuration version in the new private task/authorized Return, redacted appropriately. Preserve existing work and do not reset/merge/rebase another Office's branch.
4. First read the live [AGENTS.md](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/development/AGENTS.md), [Engineering Coming-Aboard](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/correspondencing/retreading/docs/engineering/hardening-appliance-hallway/engineering-coming-aboard.md), [Current Standing](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/correspondencing/retreading/docs/engineering/hardening-appliance-hallway/current-standing.md), and [Commissioning Index](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/correspondencing/retreading/docs/engineering/hardening-appliance-hallway/commissioning-index.md). GitHub and the selected PSM Cloud Engineering environment are the development localities. Google Drive/Docs are retired; no unrelated document-service fallback. If selected environment is starting, allow readiness; if missing or wrong, report exact limitation and ask the Human to select/provision the intended environment. No substitute workstation, old checkout, secret transfer or inferred custody.

## THREE · Provision and publish reusable Cloud setup

Follow the Cloud environment's current supported onboarding/setup mechanism; read the current draft before editing. Use the actual environment's runtime/package/network tools where offered, not unsupported guesses or unnecessary broad access. If the environment or setup feature is unavailable under the new account, name the limitation and ask for the specific action needed. Use only necessary package and repository access; secrets belong in settings/vault references, never the Install script, Start skill, repository or reusable snapshot.

Authoritative PSM runbook: [docs/development.md](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/f830cbddc19743c5e4d0473b2ce729e743f99c36/docs/development.md). Inspect the live [scripts/codex-development](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/development/scripts/codex-development) and lockfiles in the actual checkout; the script expects installed tools and running PostgreSQL. Prerequisites previously verified and expected:

| Runtime or service | Requirement |
| --- | --- |
| Git, Bash | Checkout and scripts from the actual repo root |
| Elixir / OTP | 1.18.3 / 27 |
| Mix / Hex / Rebar | Available; initialize once if needed |
| Node | 22 or newer for current project verification |
| PostgreSQL | 17 (previously 17.12); local disposable dev and test databases, separate names, role able to create/migrate them |
| Chromium | Actual browser binary for the applicable browser witness |
| Phoenix | Existing locked project dependencies, compiled assets, private dev endpoint |

Use exact project-supported commands **after** the runtime and local PostgreSQL are available. These are the public baseline hooks; adapt only to documented selected environment requirements, not another version of the Machine:

```sh
# From the verified repository checkout root; record actual HEAD and status
git rev-parse HEAD
git status --short
elixir --version
mix --version
node --version
psql --version
# If Hex/Rebar are missing:
mix local.hex --force
mix local.rebar --force
scripts/codex-development setup
```

Setup installs locked dependencies, builds assets and creates/migrates existing isolated dev/test databases. Confirm distinct databases and a known disposable scope **before** executing. The documented environment variables are PSM_DB_HOST, PSM_DB_USER, PSM_DB_PASSWORD, PGPORT, PSM_DEV_DATABASE, PSM_TEST_DATABASE; actual credential values reside privately in the selected environment settings. No production data/credentials, no copying old private signing material, no destructive migrations or changes to the private Windows standing appliance. Do not send environment variable dumps or secret-containing logs to GitHub. Keep production startup and release entirely separate.

Use the project's start hook from the same verified checkout:

```sh
PORT=4001 scripts/codex-development start
```

This is the documented private development startup, not production. Use the selected task's supported private, authenticated HTTP portal for a Human preview when elected; check configured ports/listeners, actual bind address and portal reachability. Earlier 14554 was configured for preview but is not a guaranteed available portal in this new environment. If the supported portal requires a non-loopback binding, use the project's authorized development configuration consistent with private portal requirements; do not expose the service publicly or alter a production setting. No unsupported listener or guessed URL.

Furnish Install and Start skill using the current setup surface; verify save/draft content, actual runtime and startup. The Human reviews the destination and settings and elects **Save for future chats** / the equivalent current UI publication. Wait for publication, record actual version, then open an independent fresh task selected on that published configuration. Do not treat saved draft, published ID, retained setup task or installed files in an old running instance as proof that future tasks restore. Do not prematurely overwrite the earlier configuration or force a new version onto already-running Engineering tasks.

## FOUR · Acceptance gate · one fresh task with no reliance on retained old overlay

The first IT success is separate from Engineering test custody. In the independent fresh task:

- Confirm selected new workspace, PSM repository, source and latest published version (when surfaced), actual branch/HEAD, checkout root and clean/dirty state. A matching version is necessary evidence, not proof of actual startup; if fields differ report them.
- Check Start skill appears and runs as expected, required runtime binaries and versions visible in a fresh shell, PostgreSQL readiness, both distinct disposable databases and expected migrations, locked dependencies and assets. Use documented launcher or the new reviewed equivalent, check actual service listener and internal HTTP responses and actual built bundles; verify supported private authenticated preview only when Human elects it. A startup failure is not automatically a Machine defect.
- [Runbook verification](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/f830cbddc19743c5e4d0473b2ce729e743f99c36/docs/development.md): `scripts/codex-development verify` where authorized and appropriate for environment readiness. Preserve exact command, exit status, observed counts, first failure or timeout; distinguish baseline development smoke from role-specific current Engineering candidate/invariants. Earlier 105 JS and six migrations are historical development observations, not mandated universal counts. The runbook's two browser modes are read-only when DIORAMA_READ_ONLY=1; run only when authorized and quote actual aperture selection/ready-state adverse, not infer full acceptance. Full suites on every Engineering branch are not an IT onboarding gate.
- Confirm SIX-Standing Return discovery from the new authorized account **without prior conversation or private file access**, from live sources in §FIVE; resolve exact artifacts, not simply open summary. Verify connector and checkout read agreement; explicitly report any write limit. If a safe write check is actually necessary and expressly authorized, use a designated disposable review locality, not another Office's branch or shared Hallway evidence. No inferred GitHub write permission/role transfer.
- Furnish one source-addressed IT Receiving/Readiness Return with selected public-safe baseline, setup/config version comparison, actual environment and runtime/readiness, authenticated preview status, repository read/write scope and exact limitations, fresh-task restoration result, and bounded next action. Do not include personal email or secret values. If unable to publish, give the Human the compact Return and precise blocker; do not claim success. Human election and Engineering appointment/preflight remain separate.

## FIVE · Recover the Engineering Hallway and all differentiated Standings

At the time of this handoff, [live Current Standing](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/correspondencing/retreading/docs/engineering/hardening-appliance-hallway/current-standing.md) and [live Commissioning Index](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/correspondencing/retreading/docs/engineering/hardening-appliance-hallway/commissioning-index.md) carried **CR-252**. Exact snapshot [Current Standing](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/24d5f2d45357e8d9860cddbf8a008719d72022dc/docs/engineering/hardening-appliance-hallway/current-standing.md). Recover any later advancements at actual new appointment, not presumed thread continuity.

- [CR-252 exact conjoint Human PRINT](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/29521d7c2608c911e112df2eb40a80264a9feff2/docs/correspondencing/conjoint-cr252-zero-i-projectioning-crossing-two-apertures-two-continuity-production-lines-all-six-2026-12-25.md).
- [Banked Registrationings B01–B103 / H01–H43](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/533ef9ed25a2eed5f791f74254676ab2a4b5dcfb/docs/correspondencing/medium-banked-registrationings-register.md).
- [Latest corrective builder evidence at this register](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/fe3afda56a8e0a6d4e96f4d51f11709d0d61ab54/docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr251-zero-i/qualification.json): executable bdd5815eda3a55a8360782f9206d3065b4f54c7a, seal fe3afda56a8e0a6d4e96f4d51f11709d0d61ab54, builder 24 native / 340 JS / 7+7 Platings; independent exact supplemental replay was still due in the bank. Separate executable 20c496dc and 61d13842 independent scoped successes retained. Provisioning baseline development is a different source from these role executables. CR-252 Gobbs branch exists; latest exact role Receivings/Works must be refreshed on appointment.
- [Medium Coming-Aboard](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/correspondencing/retreading/docs/correspondencing/coming-aboard.md), [Instant's Bulletin Board](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/correspondencing/retreading/docs/correspondencing/instant-bulletin-board.md), live [Protected Morphologies](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/correspondencing/retreading/giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md) and [Recognizable Deformationings](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/correspondencing/retreading/giraffe/REGISTER-OF-RECOGNIZABLE-DEFORMATIONINGS.md).

| Standing | Actual entry / receipt discovery |
| --- | --- |
| Gobbs FROM HERE | [#35](https://github.com/ih8scargo/public_situation_machine_turn_zero/issues/35) · native integrated Constructioning |
| Bill Green XXVI | [#36](https://github.com/ih8scargo/public_situation_machine_turn_zero/issues/36) · forward OVER ACROSS, ONE Flag |
| Bill Green XXV | [#36](https://github.com/ih8scargo/public_situation_machine_turn_zero/issues/36) · reciprocal Closure TOWARD HERE |
| EARLINE FROM HERE · Head A | [#37](https://github.com/ih8scargo/public_situation_machine_turn_zero/issues/37) · ONE Rod last evidenced at S |
| EARLINE FROM HERE, FROM HERE · Tail B | [#37](https://github.com/ih8scargo/public_situation_machine_turn_zero/issues/37) · reciprocal Inspectioning, no inferred Rod |
| Inspectioning-er Mobs | [independent maintained successor index](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/correspondencing/retreading/docs/correspondencing/inspectioning-er-mobs-succession-index-cr173-2026-12-22.md) · resolve each exact linked Return, independent of IT and Earline |

Additional fleet: [Projectioning-er Mobs index](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/correspondencing/retreading/docs/correspondencing/projectioning-mobs/README.md), Medium and Instant Correspondencing differentiated; IT Work Mobs separate infrastructure/process Standing, not an independent Engineering qualification. [Six-Standing discovery corrective](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/9691e2cfb41796e57dd74ea79d7a04761da4ad99/docs/correspondencing/it-work-mobs-six-standing-return-discovery-process-corrective-2026-12-24.md) documents actual CR-225 regression; read all four routes (#35–37 AND independent index). Publications, actual receipts, role-specific exact executable, tests and independent acceptance stand separately. No serial six-office gating, duplicate test solely for acknowledgment, automatic cross-thread activation, guessed role issue or assumption of continuity through account.

## SIX · Recover the build without changing Engineering custody

The Human will hand-deliver the appropriate current commissioning to each separately appointed Standing. A new seat/account/environment or thread does NOT automatically transfer role custody, unpublished changes, old databases, owner identity, sessions, private files, authorization, ONE Flag or ONE Rod. Each Engineering successor completes the governing Coming-Aboard, verifies predecessor exact handoff/checkpoint and actual authorized isolated scope, publishes/registers/verifies own Receiving Return, resumes applicable preflight/Invariants and changed-scope tests when authorized. No independent task sharing Gobbs's executable-writing checkout; Gobbs remains sole integrated writer. Work Mobs prepares environment and evidence of readiness, never impersonates these Offices or intervenes in their branches. No copying or migrating actual private state without separate source-owner permission and explicit scoped recovery plan. Existing authorized disposable fixtures are suitable for proving restoration; actual acquire/owner material is not.

CR-252 joins still appointed: actual four ordered Toe placements/common U13, owner-local opposite receiver and Projectioning Crossing LOCK, differentiated near/far apertures with particular same-occurrence EIGHTH refusal and independent Regarding, both actual ordered continuity HALF Lines, preceding-plane vs departure/Road, Monitor-vs-Glass finite sweep adverse, PRETEND PINCHING/conditional .10 OUT/.10 UP/.20 FOLD support/Common E. Carry nineteen rows, seven Platings, two independently constituted Tuple Ships, ONE COB and BOTH HALF Lines each, H24, prior B04/known EIGHTH and PINCHING scoped qualification and all HOLDS. CR-210 before its differentiated Invariants preflight, actual mount/physical fit/clearance/debit/material TURN/transfer, privacy/access/consent, protected media, Formal RE-SOUNDING, deployment/release and Human acceptance remain held.

## SEVEN · Completion report FOR Human

Success means: authorized new workspace/GitHub repository and Cloud environment; reviewed published Install and Start, freshly selected task restores actual runtime and project startup; SIX-Standing exact Return discovery available; scope/permission checked, any remaining blockers named; one verified public-safe IT Return and exact link FOR Human delivery. A published setup is not a native Engineering pass or release; role-specific work begins or continues only on actual Human appointment and applicable gates.

This package is documentary preparation only. Medium has not signed into a new account, copied any private data, changed Cloud settings, provisioned a host or performed native tests. The previous IT Work Mobs has stood down; this handoff does not appoint its successor or stand down Medium.

**ONE WORKING MACHINE FROM HERE. GROUNDWARD HERE HERE FIRST.**

**AT REST YELLOW · COMMON ONWARD FROM HERE, FROM HERE ON.**

FROM Medium Correspondencing MOBS · FOR incoming separately appointed IT Work Mobs · Constitutioning Human hand-delivery.
