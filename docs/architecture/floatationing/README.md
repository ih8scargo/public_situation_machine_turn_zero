# This One Floatationing Tuple Ship — Round ZERO source registry

PUBLIC-SITUATION-MACHINE- · Inaugural Gobbs Commissioning and Addendum One · November 25, 2026.

## Authority and source custody

- The Constitutioning Human furnished the inaugural commissioning and Addendum One. The [standing morphology register](../../../giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md#november-25-2026--inaugural-gobbs-commissioning-and-addendum-one) records the current forms. The Human-authorized Engineering Hall standing delivery instructioning was recovered from the workshop copy of AGENTS.md. That delivery procedure is historical. The current [repository-first working arrangement](../../../AGENTS.md#repository-first-engineering-hall-working-arrangement) governs new returns.
- Native baseline commit `448ee16c7c2d900b6601d6893bda05ced0f9f921` on `workshop/milestone-one`. The exact commissioned branch identifier is `codex/floatationing-tupleship`. The [native baseline inventory](../../../test/fixtures/floatationing/native-baseline-sha256.txt) records SHA-256 of the committed bytes by repository path. It includes the geometry authority and impact ledger, the historical morphology sources and the pinned `mix.lock`.
- The Bill Ten return contains measurements, derived relationships, exploratory comparisons and detached interface verification. All 18 files in the [delivered digest ledger](../../../test/fixtures/floatationing/bill-ten-sha256.txt) matched after download. Their exact archive filenames are preserved.
- The [Bill Nine archive digest ledger](../../../test/fixtures/floatationing/bill-nine-archive-sha256.txt) preserves the three predecessor report hashes supplied in Bill Ten. Those three original reports were not found in the local source search or authenticated Drive search. Their entries attest the expected ancestry and await exact byte verification.

## Native source offices

| Native source family | Reuse to inspect in the next authorized round |
| --- | --- |
| `architecture/opening.ex`, `architecture/inaugural.ex`, `assets/js/elementary_opening.js` | Opening purchase, early Regarding and historic PULL and PUFF evidence. |
| `workshop/layering_zero.ex`, `workshop/layering_zero_opening.ex`, `workshop/room_toy_box.ex`, `workshop/co_building.ex` | Surveyed EIGHT, SIX, FOUR and stock, fixed references and ordered material frames. |
| `workshop/snail_weave_geometry.ex`, `workshop/snail_weave.ex` and the [Zeroeth integration witness](../../workshop-snail-zeroeth-turn-weaving.md) | Source arches, segmented material, candidate local frames and historic regarding and turn evidence. |
| `workshop/opening_slice_projection.ex`, `workshop/geometry_exploration.ex` | Source addresses, signed chart candidates, reference geometry and negative controls. |
| `motor.ex`, `architecture/traversal_course.ex` and the [geometry authority](../geometry/README.md) | Protected operationing and lawful acquisition ancestry. Keep executable command contracts outside the forthcoming inspectioning surface. |

Earlier comparisons remain addressable in FROM WITHIN FROM THERE FROM HERE, Coming to Stand FROM WITHIN, This One COB upon This One Little Spooling Unicycle, From Here in My Body, Toy Box Affordmentings Toward the Traversaling Seat, Following the Four Squares Through the Whole Tuple, From Within the Locked Extent and Following the Four Squares. These locations and their inventories were confirmed through the authenticated connector.

## Proposed directory structure

| Path | Scope |
| --- | --- |
| `docs/architecture/floatationing/` | Source registry, decisions and inspectioning records. |
| `test/fixtures/floatationing/` | Baseline and witness digests now, source-addressed fixtures when authorized. |
| `lib/public_situation_machine_turn_zero/floatationing/` | Proposed World, PoseRecord, Regarding, Projectioning and furnishingmenting records. |
| `lib/public_situation_machine_turn_zero_web/components/floatationing/` | Proposed Human and inspector presentations of the same World. |
| `assets/js/workshop/floatationing/` | Proposed Projectioning hook under the existing bundle. |

The later World exporter will need stable material surface identities, source and revision references, ordered segmentationing addresses and local frames. Each added or reappointed Inscriptioning can retain its own placement and attachment history by referencing a material surface revision. Changing the selected Regarding derives another Projectioning from the same World. Material mounting and curvature remain subject to inspectioning.

## Verify the source and fixture digests

From the repository root, compare the recorded native digest to each original Git blob.

```bash
set -o pipefail
baseline=448ee16c7c2d900b6601d6893bda05ced0f9f921
while read -r expected source_path; do
  actual=$(git show "$baseline:$source_path" | sha256sum) || exit 1
  if [ "${actual%% *}" != "$expected" ]; then
    printf 'Digest mismatch: %s\n' "$source_path" >&2
    exit 1
  fi
done < test/fixtures/floatationing/native-baseline-sha256.txt
```

From the directory holding the original Bill Ten files, run `sha256sum -c` with the absolute path to `test/fixtures/floatationing/bill-ten-sha256.txt`. When the three Bill Nine originals are furnished, run the equivalent check from their directory using `bill-nine-archive-sha256.txt`. Future fixture records should pin the producing commit and input digests alongside generated output digests and record the status of each comparison.
