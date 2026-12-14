# Gobbs · Groundward handoff Verification

[Groundward entrance](README.md) · [Interim checkpoint](checkpoint.md) · [Final Invariants Return](../../../architecture/constitutional-invariants/rounds/gobbs-groundward-standing-final/return.json)

| Evidence | Checked standing |
| --- | --- |
| **Fresh private service read** | `GET /machine/status` and the entrance’s build marker agree with the detached runtime at `fb64afe4789287271ce34316d3e68a94aafea95a`. The existing service is active and enabled. User lingering is enabled. The prior rollback checkout still resolves to `28c8425ec29890432edca39ae577315e1ecb21fe`. These are identity and availability checks. |
| **Fresh ordinary read-only regression** | [Ordinary browser runner](../../../../test/browser/appliance_inherited_conjoint.mjs) passed on 4402 at desktop 1280×920, portrait touch 390×844 and landscape touch 844×390. Each checked exact reciprocal Return, the withdrawn Pedal refusal, the Seat Pan’s occupied margin of −.15 and the signed independent Eye/Light distinction. The browser exercised the appointed read course. |
| **Fresh local checks** | Isolated `mix precommit` passed with **576 tests, zero failures and one inherited skip**. The pre-round entries and both receipt scopes retain the current Register and required dependency closure. The live executable, protected Gate and tested source paths have the exact prior bytes. |
| **Inherited technical evidence** | The [sealed appliance Return][sealed] records 272 Node tests, full historical postflight, connected authenticated desktop and both touch witnesses, source-addressed physical comparisons and remaining refusals. Its [hosted Gate][sealed-actions] passed. This handoff inherits that exact executable and evidence. |
| **Fresh Hallway publication** | The [initial checkpoint][interim], [interim receipt][interim-receipt], [interim index][interim-index] and [hosted interim Gate][interim-actions] are retrievable at exact addresses. The [Hallway index][current-index] provides the current doorway. |
| **Independent and receiving evidence** | Earline’s [tested standing-down procedure][earline] and [independent N18 witness][ordinary] retain their separate provenance. The incoming Gobbs and independent offices retain their respective receiving and acceptance records. |

## Reproduce the read-only checks

```sh
systemctl --user is-active psm-two-zero-localities.service
curl -fsS http://127.0.0.1:4402/machine/status
git -C "$(readlink -f "$HOME/.local/share/psm-appliance-shell/two-zero-localities/runtime")" rev-parse HEAD
```

Run the ordinary browser witness with `PSM_BROWSER_MACHINE_URL=http://127.0.0.1:4402/machine/at-rest` and `THIRTIETH_EXPECT_BUILD=fb64afe4789287271ce34316d3e68a94aafea95a` in the Engineering checkout. Use its existing Playwright and Chromium setup. Exercise mutations and credentials in an authorized isolated fixture.

[sealed]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/690e90db57199951bff7494d71363da7d11d7afd/docs/engineering/hardening-appliance-hallway/gobbs-lawful-inscriptioning/verification.json
[sealed-actions]: https://github.com/ih8scargo/public_situation_machine_turn_zero/actions/runs/49179401463
[interim]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/042e5a6d5da41ea69d25a0cf58ddde2a063ca1c9/docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/checkpoint.md
[interim-receipt]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/042e5a6d5da41ea69d25a0cf58ddde2a063ca1c9/docs/architecture/constitutional-invariants/rounds/gobbs-groundward-standing-interim/return.json
[interim-index]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/54d5d20579922de8d57e25a527a13bcdf8b830d4/docs/architecture/inspectioning/README.md
[interim-actions]: https://github.com/ih8scargo/public_situation_machine_turn_zero/actions/runs/49188022149
[current-index]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/development/docs/architecture/inspectioning/README.md
[earline]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/2d664027a2af68829c8f76fbd3a25d6f696db2b4/docs/architecture/inspectioning/earline-next-standing/standing-down.md
[ordinary]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/d5b9501f721205b34d31d71cd6d2d7684682a7ec/docs/architecture/inspectioning/earline-next-standing/ordinary.json
