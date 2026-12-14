# Computational Locality Register

December 13, 2026 · WorkMobs · Cloud Consolidationing and Reciprocal Succession

Use one Engineering Hallway index for both localities. Elect the locality, exact source and office before launching a Workshop or writing to a topic branch. A Git checkpoint carries committed source and evidence. Runtime processes, database contents, Cabinet material, sessions, secrets and Preview URLs stay with their appointed locality. This round preserves the prior Qualificationing and hosted witness. [Human RE-COMMISSIONING](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/c54fc9f650e48cefd84bd26c720a08ec7ad72791/docs/correspondencing/workmobs-cloud-consolidationing-recommissioning-2026-12-13.md) · [Qualificationing](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/d62591f5a3a54c1a7286264844e34defc2d49223/docs/engineering/hardening-appliance-hallway/codex-cloud-qualification/README.md) · [Authenticated HTTP and LiveView](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/a28d1500ac6e4c07bc5c1dca0ae8fc1f8b14dfed/docs/engineering/hardening-appliance-hallway/codex-cloud-qualification/hosted-preview-qualification.md) · [Verification and open lanes](verification.md)

| Locality | Elect before work | Readback and recovery |
| --- | --- | --- |
| Standing WSL Machine | Existing Human-appointed service at its existing private checkout and datastore. Use a separate clean WSL checkout or worktree for engineering. VS Code is optional. | The established read-only office is `systemctl --user is-active psm-two-zero-localities.service` and `curl -fsS http://127.0.0.1:4402/machine/status`. Compare to the exact runtime checkout. Use the established rollback procedure only under separate authority. [Operations](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/65bc50a7eff44ba2b0b76b017741ecc191c7127c/docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/operations.md) |
| Prepared Cloud snapshot | Published checkout `e8a7afeb5cb48b0079e15a6548f9fd2ab045748b`, the peeled November 27 tag. Its existing install script and Start skill govern the baseline development app at loopback 4001. | The prepared toolchain is available after activating `/workspace/.psm-runtime/activate.sh`. The pinned source, package caches and retained files can outlive their processes. Check the selected configuration and actual listener after each launch. [November development runbook](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/e8a7afeb5cb48b0079e15a6548f9fd2ab045748b/docs/development.md) |
| Cloud ordinary Workshop | Instructions on `engineering/codex-cloud-qualification-2026-12-13`. The driver's separate detached executable is `fb64afe4789287271ce34316d3e68a94aafea95a`. The adapter and database belong to its isolated directory. | Run `workshop.sh status` against its chosen loopback port. Through the owner-only Preview, read `/machine/status`, then `/machine/at-rest`. Verify HTTP 200, the rendered build, WebSocket 101 and successful LiveView join. |

## Restore the ordinary Workshop

Use the exact Qualificationing publication address supplied by the departing office to recover this directory from GitHub. Preserve the November 27 checkout. The following example prepares a separate ordinary source tree and fresh synthetic cluster using the prepared Cloud toolchain. It reuses the registered Hex mirror method, package locks and verified asset artifacts, while using new Hex and npm caches. It needs Elixir 1.18.3 on OTP 27, PostgreSQL 17, Node 22 or newer, signed Hex/Rebar tooling, Python with aiohttp for the adapter, and the existing C build prerequisites. The prepared snapshot remains an input to this procedure.

```sh
# Run from the exact published driver checkout.
driver="$(pwd)/docs/engineering/hardening-appliance-hallway/computational-locality/workshop.sh"
workshop=$(mktemp -d /workspace/psm-workshop.XXXXXX)
"$driver" prepare "$workshop"

# In a separate terminal, use the same driver and Workshop paths.
"$driver" start "$workshop"
# From another terminal:
"$driver" status "$workshop"
```

The default isolated ports are PostgreSQL 15432, Phoenix 15555 and loopback ingress 14554. Choose unused ports via `PSM_WORKSHOP_DB_PORT`, `PSM_WORKSHOP_BACKEND_PORT` and `PSM_WORKSHOP_INGRESS_PORT` when comparing Workshops in the same runtime. Keep matching values across terminals. Launch the adapter on the owner-only 14554 portal only in the intended Cloud runtime, with `PSM_WORKSHOP_INGRESS_BIND=0.0.0.0`, `PSM_WORKSHOP_INGRESS_PORT=14554`, and `PSM_PREVIEW_HOST` set to the exact hostname returned by the current platform Preview setting. Then run `"$driver" preview "$workshop"` in its own terminal. The ordinary endpoint remains bound to loopback. The adapter accepts the registered Host and HTTPS Origin, permits the named read-only paths and WebSocket boot/read events, and translates the accepted request to loopback. The owner authenticates through the platform and confirms the exact served SHA and join. Use the URL currently reported by Cloud. It can change across runtimes.

To recover after restart, verify the Workshop checkout and marker again, repeat `start`, then `status` and `preview`. Phoenix uses a new disposable session secret at each start. For rollback, stop the selected Workshop's foreground adapter and Phoenix terminals and run `"$driver" stop-db "$workshop"`. Use a different marked Workshop directory for a prior SHA under its pinned procedure. Keep the current qualified Preview until the Human elects retirement after a separate fresh-runtime witness. An unmarked or populated destination is refused.

### Proposed environment application

Keep the published repository source at the November 27 pin and preserve its install script, restricted network policy and owner-only port 14554. Add the exact GitHub Workshop recovery path to the Start skill as an elected ordinary workflow alongside existing development. Start the separate fresh task with the existing published environment for the first acceptance witness. This preserves the current runtime during comparison. If the fresh configuration needs different package access, use the recorded registry error first to identify the exact destination and retain signature and lock verification. No secret or real Cabinet is an installation input.

## Reciprocal source succession

[WSL Receiving Return](wsl-receiving-2026-12-13.md) records the exact published Cloud Standing received in WSL and the read-only status of the standing WSL Machine.

[WSL Workshop Qualificationing and Cloud handoff](wsl-workshop-2026-12-13.md) records the loopback WSL procedure, scope and restart witnesses, and the marker for independent Cloud receiving readback.

For either WSL → GitHub → Cloud or Cloud → GitHub → WSL, the outgoing writer records the exact branch and full commit, verifies a clean tree, and pushes with an explicit branch destination and without any force option. Read the branch back through GitHub. The receiving office uses a separate clean checkout and checks the exact publication SHA before accepting work. The same procedure applies to a fresh Cloud task. Appoint one writer per active branch. If the fetched tip advanced, inspect both tips and reconcile before writing. A later commit can contain the handed-off SHA, but it cannot silently substitute for the elected executable.

```sh
# In a separate receiving checkout with the verified origin.
git status --short --branch
git remote get-url origin
git fetch origin "refs/heads/${branch}:refs/remotes/origin/${branch}"
git merge-base --is-ancestor "$checkpoint" "origin/$branch"
git switch --detach "$checkpoint"
test "$(git rev-parse HEAD)" = "$checkpoint"
```

Use an empty separate clone if switching might disturb existing work. Publish a receiving Return with the source SHA, actual locality, executable/status, verified Refusals, unresolved scope and next writer. Real WSL receipt and fresh Cloud receipt require those environments; the verification record identifies which lanes were exercised.

## Offices and proposed Billing linkage

| Office | Advancing pointer | Exact historical address |
| --- | --- | --- |
| Earline · independent constitutional and Human Furnishing Inspectioning | [inspection/earline-next-standing](https://github.com/ih8scargo/public_situation_machine_turn_zero/tree/inspection/earline-next-standing) | [Receiving Return](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/ae2dd8063019a3892f23ce2079f47120664e0cde/docs/architecture/inspectioning/earline-next-standing/receiving.md) |
| Gobbs · issued appliance Constructioning | [codex/gobbs-inherited-conjoint](https://github.com/ih8scargo/public_situation_machine_turn_zero/tree/codex/gobbs-inherited-conjoint) | [Groundward Stationing and incoming Standing](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/65bc50a7eff44ba2b0b76b017741ecc191c7127c/docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/README.md) · [Native Letter-Cage Return](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/6e59fbcc4f116135ca828de70cc9aaa1887ea3db/docs/engineering/hardening-appliance-hallway/gobbs-native-cage-picking/README.md) |
| Billing Seventeenth · signed fit and Engineering readiness | [codex/bill-seventeenth-closing-recommissioning](https://github.com/ih8scargo/public_situation_machine_turn_zero/tree/codex/bill-seventeenth-closing-recommissioning) | [Closing Inspectioning Return](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/b2b4bc3a96dfada27ded47ffc3d43af5faf6676d/docs/engineering/hardening-appliance-hallway/one-appliance/closing-recommissioning/README.md) · [Publication and exact succession evidence](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/b2b4bc3a96dfada27ded47ffc3d43af5faf6676d/docs/engineering/hardening-appliance-hallway/one-appliance/closing-recommissioning/publication.md) |

Proposed Groundward Stationing FOR Billing takes the Closing Inspectioning and publication ledger as its entrance. The reusable handoff would give the Human issuance, actual served build and profile, exact signed requirements and adverse controls, witness reproduction, outstanding fit and acceptance, and first independent replay. Link Earline's received findings and Gobbs's scoped Return without taking either office's authority. An incoming Billing receipt and any successor appointment remain with the Constitutioning Human and appointed office.

## Publication permissions

Use the authenticated GitHub connection only for the commissioned qualification branch. A scoped alternative is a repository-limited publisher identity without administrative permissions, with separate rulesets protecting development and active office branches and preventing force updates and deletion of protected refs. A repository-level write grant by itself does not enforce topic-branch custody. A read-only receiver can use public Git evidence. The Human and repository administrator own any permission or ruleset change.

Managed workspace access and network rules are distinct from GitHub credentials. Automatic approval review evaluates an escalation request when the tool and policy permit one. In a never-request profile, use permitted commands or report the unavailable capability. Connected-tool confirmations are separate from shell approvals and GitHub authorization. Keep writes to the elected Cloud workspace, keep the databases and Cabinet isolated, and retain the owner-only Preview.

COMMON ONWARD.
