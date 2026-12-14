# Codex Cloud Qualificationing Return

December 13, 2026 · Engineering Hallway

## Repository and standing

| Office | Exact readback |
| --- | --- |
| GitHub | Public `ih8scargo/public_situation_machine_turn_zero`. GitHub HTTPS ref reads, a clean clone, authenticated repository metadata, branch publication and public commit-addressed retrieval passed. GitHub reported `ADMIN` for the authenticated viewer. |
| Initial Cloud checkout | Clean detached `HEAD` at `e8a7afeb5cb48b0079e15a6548f9fd2ab045748b`. The remote annotated tag `pre-appliance-shell-2026-11-27` peels to the same commit. The local remote-tracking `development` was stale at `58d685d`. |
| Published development | GitHub default branch `development` at `16f63c3f5e3be7d66042c1ccec60a083f52fefad`, recovered into a separate clean checkout. Its runbook and development routes have their own verification scope. |
| Ordinary Machine witness | Clean detached `fb64afe4789287271ce34316d3e68a94aafea95a`, the inherited executable named by the Groundward Standing and Native Letter-Cage Return. The later candidate named there is in a separate qualification standing. |
| Engineering Hallway publication | `engineering/codex-cloud-qualification-2026-12-13`, based on the Gate-bearing `6e59fbcc4f116135ca828de70cc9aaa1887ea3db` from `codex/gobbs-inherited-conjoint`. The branch carries the reporting range and index pointer. |
| Cloud environment | Running and connected. Its source configuration matched the latest published version. Restricted network policy with the package managers preset was enforced. The only configured inbound portal was SSH on port 22. |

The November tag carried the historical Drive procedure. The current instructions direct repository-first publication, committed Gate receipts and exact GitHub readback. The committed entry passed the pinned Gate after the linked historical objects were fetched. The first checkpoint was pushed and read back while the builds ran. [Current AGENTS.md](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/16f63c3f5e3be7d66042c1ccec60a083f52fefad/AGENTS.md) · [Hardening Appliance Hallway](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/28e6f58a73dd92b465d423c5fe8e106806477abf/docs/engineering/hardening-appliance-hallway/README.md) · [Groundward operations](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/65bc50a7eff44ba2b0b76b017741ecc191c7127c/docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/operations.md) · [Groundward handoff](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/65bc50a7eff44ba2b0b76b017741ecc191c7127c/docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/handoff-template.md) · [Entry](../../../architecture/constitutional-invariants/rounds/codex-cloud-qualification/entry.json) · [Checkpoint](checkpoint.md)

## Runtime and recovered procedures

| Installed or resolved | Observed version |
| --- | --- |
| Elixir / Mix, Erlang/OTP | 1.18.3, OTP 27 / ERTS 15.2.7 |
| PostgreSQL client and disposable server | 17.12 |
| Hex and Rebar | Hex 2.7.0, Rebar 3.22.0 |
| Phoenix and database driver | Phoenix 1.8.9, LiveView 1.2.6, Postgrex 0.22.3 |
| Node, npm and browser | Node 24.22.3, npm 11.19.1, Chromium 156.0.8078.79, Playwright 1.57.0 |
| Main npm assets | `paper` 0.12.19, `three` 0.184.0, `tone` 15.5.57 |
| Manifold service and asset tools | `manifold-3d` 3.5.5, Tailwind CLI 4.3.0 and esbuild 0.25.4 |

1. On this Cloud image, source `/workspace/.psm-runtime/activate.sh` to put the recovered Elixir, OTP and PostgreSQL on PATH and select the installed Mix/Hex tooling. The recovered PostgreSQL helper targets the pre-existing cluster and default port. This qualification instead ran the same PostgreSQL binaries with new data and loopback port 55432. Provision distinct disposable development and test databases using the existing `PSM_DB_*`, `PGPORT`, `PSM_DEV_DATABASE` and `PSM_TEST_DATABASE` settings.
2. Use `scripts/codex-development setup`, `PORT=4001 scripts/codex-development start` and `scripts/codex-development verify`. Setup builds the assets and migrates the two development-local databases. The two Diorama routes have separate read-only browser modes. [Development runbook](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/16f63c3f5e3be7d66042c1ccec60a083f52fefad/docs/development.md)
3. For the ordinary Machine, use the existing isolated Hallway reproduction at the inherited executable SHA above. In the clean detached checkout, run `MIX_ENV=dev mix setup` and Ecto create/migrate against a new `psm_thirtieth_` database. Use an empty fixture Cabinet directory, a throwaway session secret, `PSM_THIRTIETH_PORT=14554` and the existing flags `PSM_CONSTITUTIONAL_SHELL=1`, `PSM_CONSTITUTIONAL_SUCCESSION=1` and `PSM_TWO_ZERO_LOCALITIES=1`. Start with `MIX_ENV=dev mix run --no-start --no-halt scripts/thirtieth-at-rest.exs`. The normal `mix setup` aliases use `npm ci --ignore-scripts` in both npm package directories. [Isolated Hallway reproduction](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/6e59fbcc4f116135ca828de70cc9aaa1887ea3db/docs/engineering/hardening-appliance-hallway/gobbs-native-cage-picking/README.md#reproduce)
4. Hex initially received proxy or upstream resets, ending in `Unknown package hpax in lockfile`. An offline retry also found missing registry entries. The inherited Hex mirror, served only on loopback, supplied the locked packages with signature and lock verification retained. The ordinary npm install first failed because the default home cache was unwritable. Setting `npm_config_cache` to a writable workspace path allowed both installs. Existing asset binaries were reused. This run established recovery with the preserved mirror and binaries. Fresh provisioning without those caches still needs a successful registry and asset install. Hex reported advisories for locked dependencies, including Phoenix, LiveView, Bandit, Plug and Postgrex. No dependency upgrades were part of this round.

## Continue Constructioning across WSL and Cloud

Follow the existing Groundward handoff with GitHub carrying the branch and exact revisions. Recover the active Human issuance, Inspectioning index, Hallway entry and Invariants Gate before beginning a new round. Use a separate worktree in WSL or a separate checkout in Cloud. Keep the installed WSL Machine under its existing local service and keep private material, credentials and logs on their appointed host. Cloud qualification uses fresh disposable PostgreSQL and a synthetic fixture only.

On the receiving host, substitute the branch and exact SHA from the outgoing Return. These commands also work when the Cloud clone tracks only `development`.

```sh
git status --short --branch
git remote get-url origin
git fetch origin "refs/heads/${branch}:refs/remotes/origin/${branch}"
git merge-base --is-ancestor "$checkpoint" "origin/$branch"
git worktree add --detach "$receiving_tree" "$checkpoint"
git -C "$receiving_tree" rev-parse HEAD
```

Verify the full SHA before work. For a read-only receipt, leave that checkout detached. For new issued work, appoint a topic branch from the authorized exact checkpoint. To continue writing an existing topic branch, make sure the previous writer has handed it off, fetch it, compare the tip to the handoff, then switch to the topic or create a local tracking branch in the separate tree. Resolve divergent tips before publishing. Commit the entry and scoped evidence on the appointed topic. Publish the first coherent witness and later material findings, then the final Return and index link. Push explicitly with `git push origin HEAD:refs/heads/$branch`. Read back the tip and committed Return through GitHub and hand over the branch, publication SHA, executable SHA, verification results, observed refusals and holds. The next host repeats the readback. Cloud publication used the existing authenticated GitHub CLI as the HTTPS credential helper for that one push. The equivalent command is `git -c credential.helper= -c 'credential.helper=!gh auth git-credential' push origin "HEAD:refs/heads/$branch"`. The WSL service procedure comes from the Hallway records. The GitHub handoff was verified from Cloud. Direct WSL verification remains outstanding. In WSL, the recovered readback is `systemctl --user is-active psm-two-zero-localities.service` and `curl -fsS http://127.0.0.1:4402/machine/status` before comparing the served SHA with the runtime checkout. [WSL lifecycle and rollback procedure](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/65bc50a7eff44ba2b0b76b017741ecc191c7127c/docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/operations.md)

## Verification and remaining qualifications

| Lane | Outcome |
| --- | --- |
| Development HTTP at 4001 | The documented launcher served `/`, `/correspondencingments`, both Diorama routes, and the built JS and CSS with HTTP 200. `/machine/status` returned 404 on this development checkout. |
| Development verification | `scripts/codex-development verify` passed on the exact development checkout. ExUnit reported 388 tests, zero failures and one skip. Node reported 105 passed and zero failures. The checkout remained clean. |
| Development browser | With `DIORAMA_READ_ONLY=1`, both initial runs timed out waiting for the Diorama ready marker. On retry, the engineering-quarry mode passed including the TD/TF controls, NAV Return, and guarded Storybooking. The aperture mode reached the surface-pick assertion and returned `cb:monitor/face/0` where `cb:glass/face/0` was expected. [Exact browser witness](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/16f63c3f5e3be7d66042c1ccec60a083f52fefad/test/browser/diorama_at_rest.mjs#L362) |
| Ordinary Cloud loopback at 14554 | `/machine/status` returned HTTP 200 and `fb64afe4789287271ce34316d3e68a94aafea95a`. `/machine/at-rest` returned HTTP 200. Fresh Chromium desktop (1280×920) and portrait touch (390×844) each rendered one Three.js canvas with the matching build. Both completed a LiveView WebSocket join and the initial `at-rest-context` read. The browser allowed same-origin GET and HEAD only and performed no interaction. It recorded zero uncaught page errors, zero blocked requests and zero consequential events. The Cabinet remained empty, and the Grounding, steward-profile, at-rest arrangement and Storybooking staging tables each had zero rows before and after. |
| Owner-only HTTP Preview | Outstanding. The current runtime advertised SSH only. The ordinary launcher listened on loopback, and a request with a foreign Host header was refused with HTTP 404. The owner must add HTTP Preview port 14554 and apply it to the chat. Then check the exact authenticated URL, the ingress Host and Origin behavior, and the LiveView WebSocket with the same isolated fixture. The WSL service is outside this hosted check. |
| Hosted GitHub workflow | The first checkpoint pushed successfully and both its contents and index were read back at the exact SHA. GitHub marked the initial Invariants readback job failed. Downloading the job log was forbidden by network policy, leaving the hosted failure cause unconfirmed. [Initial hosted check](https://github.com/ih8scargo/public_situation_machine_turn_zero/actions/runs/49192243488) |

Publication in the Engineering Hallway carries evidence and open checks. Consequential operationing, authentic Cabinet material, changes to the existing WSL service, integration into `development` and production release stand outside this Commissioning.

[Constitutional Invariants Return](../../../architecture/constitutional-invariants/rounds/codex-cloud-qualification/return.json)

COMMON ONWARD.
