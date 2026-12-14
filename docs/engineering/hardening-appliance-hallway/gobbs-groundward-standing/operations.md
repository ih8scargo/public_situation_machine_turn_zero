# Gobbs · Appliance and Engineering custody runbook

[Groundward entrance](README.md) · [Current Standing](standing.md)

## Identify the place before operating

| Item | Standing at departure |
| --- | --- |
| Shared repository | `ih8scargo/public_situation_machine_turn_zero`, existing `origin` and repository permissions. Current publication branch `codex/gobbs-inherited-conjoint`. |
| Existing Codex WSL project | `$HOME/portal/public_situation_machine_turn_zero`. At handoff it is on `workshop/milestone-one`, with local Human changes. |
| Existing Engineering checkout | `$HOME/.codex/worktrees/gobbs-inherited-conjoint/public_situation_machine_turn_zero`. Check `git status --short --branch` before using it. The WSL user owns the checkout. If another agent owns the active checkout, use a separate Git worktree in the existing Codex worktrees directory from the exact delivered checkpoint. Attach it to the receiving Codex chat through the available Desktop worktree feature. |
| Exact live runtime | The systemd user unit `psm-two-zero-localities.service` follows `$HOME/.local/share/psm-appliance-shell/two-zero-localities/runtime`. It resolves to `$HOME/.codex/worktrees/gobbs-lawful-runtime/public_situation_machine_turn_zero`, a detached executable checkout at `fb64afe4789287271ce34316d3e68a94aafea95a`. Keep the runtime worktree available while the service points to it. |
| Known prior rollback | `$HOME/.local/share/psm-appliance-shell/two-zero-localities/toy-inheritance-28c8425ec29890432edca39ae577315e1ecb21fe` checked at exact `28c8425ec29890432edca39ae577315e1ecb21fe`. The current and previous executables have separate witnesses. [Prior Return](../gobbs-toy-box-inheritance/README.md) |

GitHub access continues through the existing collaborator permissions and the existing Codex project. An incoming agent uses the site’s configured access within that project. Service credentials, authenticated profiles, Groundward database and Cabinet stay in their private host custody. Public evidence uses source links and scoped synthetic records. Browser or agent sessions are dispensable after publication.

## Confirm the entrance and start after shutdown

Run these in the same WSL or host user session. The loopback entrance refers to that host. Other Hallway members can inspect published evidence from GitHub.

```sh
systemctl --user is-enabled psm-two-zero-localities.service
systemctl --user start psm-two-zero-localities.service
systemctl --user is-active psm-two-zero-localities.service
curl -fsS http://127.0.0.1:4402/machine/status
git -C "$(readlink -f "$HOME/.local/share/psm-appliance-shell/two-zero-localities/runtime")" rev-parse HEAD
```

At this handoff both executable checks yield `fb64afe4789287271ce34316d3e68a94aafea95a`. The service is enabled and the host reports user lingering enabled. The browser entry is [Machine AT REST](http://127.0.0.1:4402/machine/at-rest). Running `start` on an active unit preserves its existing process. If the service fails to start, inspect its existing user journal locally, the runtime target and its clean executable checkout, and the configured private dependencies. Keep private configuration values out of shared logs. Investigate a mismatch between the running HTTP build and local Git before using either as evidence.

For an authorized future candidate switch, record and verify the prior symlink destination and served SHA first. Build in a clean detached candidate, exercise isolated fixtures, and check exact build identity through status and the ordinary entrance. Atomically switch the existing runtime link and restart the same unit only when the applicable gates allow the private candidate change. Restore the recorded target and restart the same unit if the new candidate fails readback. Keep the active service environment, DB and Cabinet in the existing custody. Record the before/after SHAs and the actual rollback observation in the Hallway. A private candidate exercise carries its own scope, with general release separately qualified.

## Reproduce the technical course

- Read the currently adopted [Invariants Gate](../../../architecture/constitutional-invariants/gate.md) and [geometry authority](../../../architecture/geometry/README.md). For any new round, create a standalone committed entry first and run the active preflight against its full 40-character commit. Include exact authorized paths, pinned Human source and affected CI closure. Appliance changes additionally file the Hallway entry.
- Use an isolated test database for `mix precommit`. The outgoing checks used the existing synthetic test database `psm_gobbs_lawful_exact_test`. Include the actual Elixir, Node and browser results, suspected environmental failures, retries and independent verification boundaries. The archived postflight can run several minutes. Use a detached user unit and exit-status file for long checks so a tool or agent terminal can close without terminating the check.
- The 4402 read-only ordinary regression is [appliance_inherited_conjoint.mjs](../../../../test/browser/appliance_inherited_conjoint.mjs). For actual writing or login, use the separately scoped [authenticated synthetic witness](../../../../test/browser/appliance_authenticated_regard.mjs) at its declared fixture URL and test DB. That runner requires the isolated port 14556 and database `psm_thirtieth_gobbs_auth`. Verify the listener’s scope before using it. Temporary fixtures are stopped after their evidence is captured.
- Build and launch follow the [Mix aliases](../../../../mix.exs) and [private loopback launcher](../../../../scripts/thirtieth-at-rest.exs). Install the existing dependency sets at their pinned revisions. The main assets and `assets/manifold-service` have separate package installs. The launcher checks the clean Git checkout. Generated digest files made a previous fixture refuse startup as dirty. Keep generated output outside the tracked source scope and verify status and entrance from the exact served candidate.
- Use signed source, chart, receiver, phase, focus and authoritative draft snapshots to assert exact Return. Wait for a current scoped receipt and the updated browser frame. A request or a status text can arrive before the rendered pose. Recheck desktop, portrait touch, landscape touch, and keyboard where relevant.
- Keep `A/B` reciprocal chart changes apart from forward/backward travel, locative Confirmationing and consequential RE-STEP. Preserve source and authored material through reversals. An independent Eye hit and independent Light miss can both be positive constitutional witnesses. See the [protected Pan and Line Return](../gobbs-inherited-conjoint/README.md).

## Verify published custody

In the Engineering checkout use `git status --short --branch`, `git rev-parse HEAD` and `git fetch origin` for the checkout and published references. The final Markdown commit can be newer than the executable. Compare the executable SHA with HTTP, and compare the public Return and index with their committed blobs through GitHub. Test the exact published Git range and keep the prior Return available. Local folder contents, test sessions and uncommitted draft findings are insufficient for the next agent to inherit.
