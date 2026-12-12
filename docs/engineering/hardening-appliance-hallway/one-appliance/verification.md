# Verification and succession

## Reproduce the checked intake

Use this Return in a Git checkout that can resolve the revisions in [the source inventory](sources.tsv), including the pinned historical branches. Compile the accepted Shell at `98d4c1040a9bc1f0f9d188003b0faec6ee75e169` in a separate checkout with its existing Elixir dependencies. Set `one_appliance_accepted` to that checkout's absolute path. The replay loads the compiled modules and starts no Phoenix listener or database. Historical audit observations are read from their checked sources and keep their recorded scope.

```bash
git -C "$one_appliance_accepted" rev-parse HEAD
(cd "$one_appliance_accepted" && MIX_ENV=dev mix compile)
cd docs/engineering/hardening-appliance-hallway/one-appliance

one_appliance_input="$(mktemp)"
elixir -pa "$one_appliance_accepted/_build/dev/lib/*/ebin" native.exs > "$one_appliance_input"
python3 inventory.py < "$one_appliance_input"
rm "$one_appliance_input"
git diff --exit-code -- native.json coverage.json lineage.tsv
```

The replay checks the EIGHT address/face inverse and neighboring face pairing, the SIX subset, the native 25-letter order and intervals, the native signed chart and hinge inverse, the two separate Rail station families, R transform controls, axle/bore scope, and the unheld/stale ordinary refusals. The four upper and lower EIGHT comparisons derive from the prior exact corner records. The audit replay checks 70 Git blob registrations, maps 306 historical closure rows, keeps their seven independent register hashes, resolves the discovery router scopes and preserves which historical facts were executed or recorded-only. [Native outputs](native.json) · [Audit coverage](coverage.json) · [Complete lineage](lineage.tsv)

## Executed on intake

| Check | Outcome and scope |
| --- | --- |
| Live rendered build read | 4351 rendered `310f4240c4fb4b4e8b41c22e0843ba175f4aeb08`, accepted 4390 rendered `98d4c1040a9bc1f0f9d188003b0faec6ee75e169`, refused 4395 rendered `53fc04ae97d31b9e7d5eae0c8f17245815d47520`. Preserved current listeners and observed no 4396 listener. |
| Native and audit regeneration | Two consecutive reproductions checked for byte identity. Letter identity and local coordinates are reproducible. The proposed mounted association remains held. |
| Focused regressions | Hallway guard, FOURTEENTH Gauge and Fountain geometry passed 11 Node checks. Accepted compiled modules passed eight pure ExUnit checks for Inscription Resolution, JANUSITE inheritance and volumetric Standing. These runs excluded database-backed authorization and ordinary owner continuity. |
| Aggregate `mix precommit` | Hallway register passed. The inherited Eighteenth local conformity check stopped at its exact three-path Engineering succession inventory assertion. The same stop was present before editing this Return. The aggregate did not reach the full test suite. 4395 has the separate inherited Seat verification stop shown in [EARLINE’s custody evidence](README.md#independent-audit-carried-into-the-construction-order). |

From the repository root, the focused Node command is:

```bash
node --test docs/engineering/hardening-appliance-hallway/check.test.mjs \
  test/js/fourteenth_gauge_test.mjs test/js/fountain_geometry_test.mjs
```

To repeat the pure ExUnit checks independently of a running database, load those exact same accepted modules:

```bash
elixir -pa "$one_appliance_accepted/_build/dev/lib/*/ebin" -e '
  ExUnit.start(autorun: false)
  Enum.each(System.argv(), &Code.require_file/1)
  if ExUnit.run().failures > 0, do: System.halt(1)
' -- \
  "$one_appliance_accepted/test/public_situation_machine_turn_zero/architecture/inscription_resolution_test.exs" \
  "$one_appliance_accepted/test/public_situation_machine_turn_zero/janusite_inheritance_test.exs" \
  "$one_appliance_accepted/test/public_situation_machine_turn_zero/architecture/volumetric_standing_test.exs"
```

## Proposed succession after express Human issuance

| Checkpoint | Publish positive witness | Publish opposed witness or hold |
| --- | --- | --- |
| 0 · primitive source contract | From an exact candidate, retrieve every named identity and immutable native payload through the successor’s real packet. Demonstrate signed A/B inverse, 512/216, all 25 Cages, preserved Rail and source digests, and separate original custody of both accepted profiles. | Reject wrong chart/revision, absent identity, ambiguous source ID and out-of-scope cell/face. Enumerate unresolved signed stitch, mounting, letter transport, wall, 4 Slice receivers and genuinely absent consumer paths. |
| 1 · reversible EIGHT | In single Aperture do all four issued source-bound entrances, directed Advance and eligible Approach/Withdraw, nested SHAKING OFF, exterior NINTH drag and CENTER. Compare source/owner/view/focus, aspect and magnification, offsets, material TURN and Needle/COB before and after. Run the specified same-state device and portrait/landscape measures. | Refuse stale EIGHT election on SIX/FOUR, literal-vertex misjoin and finite SEVENTH passage. Exercise canceled capture, obstruction, continued intentional clipping and invalid HALF sweep. Keep the origin story beside an exact measured Return. |
| 2 · ordinary inheritance | Open a private authenticated candidate with the named owner. Restore each accepted Arrangementing, CSV, File, Pocketing, Door, III, SOUNDING and guarded RIBBON path by revision. Compare one authorized startup/rejoin, physical audio/touch and the exact receipt/restore after client and server interruption. | Refuse cross-owner, missing Foundation, duplicate or stale event, path/adjacency mismatch and absent authentic Gate. Confirm no extra TURN or material save on abort or reconnect. |
| 3 · conjoint read and write | Single source revision visible at Diorama, Flat and Cylinder. Same-owner HERE draft read through THERE and each Square. Show stable source IDs, exact inverse, finite fixture measurements where qualified, unoccluded Sign read, and ordinary receipt/reopen. | Deny writing from THERE, hold missing Cylinder/ring/receiver mounting, prevent duplicate or stale authoring and preserve prior receipts. Validate gesture constraints in their separately appointed Inspectioning. |
| Release | Independent EARLINE and Human review, inherited Seat/Twentieth exact checks, true hosted Constitutional provenance and independent technical evidence, Eighteenth connected ordinary Phoenix witness, exact aggregate precommit and traced rollback. | Keep refused 4395 in evidence. No release while exact technical, owner, physical receiver or express Human qualifications are outstanding for the affected consequence. |

Where an issued checkpoint produces an interactive appliance, return its exact commit, private route and reproducible startup before asking the Human to try it. Existing rendered profiles were inspected in place. This Return furnishes reproducible repository evidence and an Engineering charge for issuance.
