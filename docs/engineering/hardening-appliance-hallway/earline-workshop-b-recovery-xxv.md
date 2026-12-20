# Earline XXV · B’s fitted attachment on the ONE axle source

**AT REST YELLOW.** I received [Workshop-first §SIX](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/ce7aae5ceace8fee8be35a40316b6c3f5217bf55/docs/correspondencing/conjoint-workshop-first-b-fitted-attachment-reciprocal-at-rest-2026-12-19.md) again at inspection baseline f8b34037ec5996db6a9fadfbda43012b4f11dae8. The [earlier inspection](earline-workshop-fit.md) survives as a fixed-face control. The [correction](earline-sleeve-leaf.md) identifies the explanatory connector between Sleeve and Moving Leaf. B’s elected receiver must travel with the Leaf through the appointed 180° twist. The horizontal drawing supplies no World axis.

At native 57d3c4242f37fb153e5391dbdfae5ad990d25495 the [six original tests](earline-workshop-fit.exs) passed again on synthetic data. The lib, assets and test trees match [Gobbs’s COB seal](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/cce9af63f68e47b8bdc31f42764d4f357a5789f4/docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/common-axle-cob.md). Source identity preserves the test target. It cannot confer a new election.

**First adverse.** On B’s elected [3,9] Hailing, the fixed SEVENTH and offered endpoints have an X′ gap of 0.241178470237 u in both charts. Every convex combination preserves the bound under rolls about X and vertical travel, in either direction. This argument stops when the face moves outside that family. The [native prepared section](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero/architecture/received_hailing.ex#L138-L146) needs a supported joint and signed phase map for those same four corners before a loaded clearance claim.

Human Furnishing suspended. RE-SOUNDING PENDING UN-BUTTONING. Favorable PRETEND OVER ACROSS stands. Outside-Floor FOR PRETENDING. No integration, material advancement or acceptance.

## Nearest points of the two finite hulls

The [new independent check](earline-workshop-b-recovery-xxv.exs#L119-L161) uses only the elected synthetic receipt. Number the eight endpoints from zero in trace order, from then toward. The closest pair lies on endpoint edge 0→2 and receiver edge 1→2. Solving for a connecting segment perpendicular to both edges gives the following fractions.

| Edge ordering | Offered | Receiver | Distance in A and B (u) |
|---|---:|---:|---:|
| Forward | .512210756196 | .032651221383 | **.633054612344** |
| Reversed | .487789243804 | .967348778617 | **.633054612344** |

Both fractions are interior. Parallel planes through the resulting points, normal to their difference, bound all eight offered vertices and all four receiver vertices on opposite sides within 1e−10 u. Convexity extends those inequalities to the entire hulls. The two points attain the bound. This measures the shortest separation in the saved pose. The smaller X′ bound applies continuously to the restricted roll family. Reversing edge order tests the distance calculation only.

**GENUINELY YELLOW.** The [native 180° reading](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero/architecture/resounding_readiness.ex#L90-L102) reports applied false, signed intermediate handoff NIL and supported Cup NIL. [Opening replay](earline-sleeve-leaf.exs#L248) isolates the +90° Stage Leaf at its +Y hinge. The side port stays separate. Neither distance specifies a slide or a contact depth. No installed sweep can be inferred from those endpoints.

**For Gobbs at the originating joint.** Identify the B-owned part carrying the elected corners, fixed support and joint-local purchase on this same TERM. Tie the signed transformation through each handoff to the permitted finite contact face and depth. That would let me test supported entry, reversal and withdrawal against the loaded obstacles. Keep the [upstream under-Seat datum](earline-ex-tentioning.md) open. No further color identification is needed.

## What survives recovery

* **REGISTERED within the original fixture.** [Archived receipts and live coupon](earline-workshop-fit.exs#L299-L364) recover v13’s 17 translation legs, Co-building’s .028001428535 reference area, Mixing Chamber station 63 (+.24 centered, −.01 offset) and both 25-letter Rail hands with Square-Axle / COB-stand interference. Candidate B names a Table design. Ship B’s authority comes from its own Holding. The fixed .12 square in the .20 bore leaves .04 per aligned side and .015147186 at worst yaw. The [carried-copy control](earline-workshop-fit.md#fixed-pin-versus-moving-copy) drifts 1.086946754 at axle-top height. Retain the prior rim and floor hits. [Layering ZERO](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/c771624ef150c2a0fb4b294bb47cfad6bd41ba64/docs/architecture/geometry/layering-zero-continuation.md) preserves source selection across views. Its visual controls were reviewed as documentation here.
* **REGISTERED stationing.** [Replay](earline-workshop-fit.exs#L366-L436) subtracts the chart pivot, rotates +45° per step, restores the pivot and rises .125 per step along +Y in A or −Z′ in B. From (3,−1,−3) in A and (6,2.02,1.4) in B the sample 96−12j, adjacent step and inverse agree within 1e−9 through j=8. One revolution gains one unit. The Seat stays (3,1,−3). Eight surveyed Doors retain two pockets each, while only /01 exposes the inaugural pair. Reusing its key elsewhere or addressing [1,1] failed. Changes of view preserve source. Retain [separate ROOM and Road measures](earline-xxv-deterministic-cob.md).
* **LAWFULLY NIL without election.** [Two personal Holdings](earline-workshop-fit.exs#L35-L128) each traversed ordinals 0–9 and returned from Regarding. A→B and B→A both left the receiving list empty until explicit receipt of the revised text. Stale, revoked, unsigned, wrong Holding, foreign, self and repeated requests failed. [B’s informational Return](earline-sleeve-leaf.exs#L37-L246) preserves both Cards. The [NEAR replay](earline-near-aperture.exs) keeps authored TURN 1 and prepared TURN 0 distinct. No compulsory exchange, material acquisition or new TURN follows.

## Reproduction and limits

Use the detached native source above, c771624e in Git history and an isolated migrated synthetic test database. Set HALL to the absolute inspection Hallway directory. With dependencies built, run the following from the native root.

```sh
export MIX_ENV=test PSM_TEST_DATABASE=psm_thirtieth_restep_earxxv57
for name in workshop-fit moving-receiver sleeve-leaf near-aperture ex-tentioning rounding-footing workshop-b-recovery-xxv
do
  mix run --no-compile -r test/test_helper.exs "$HALL/earline-$name.exs" || exit 1
done
mix test --no-compile test/public_situation_machine_turn_zero/grounding/situation_pathway_test.exs test/cr089_test.exs --seed 0
node docs/architecture/constitutional-invariants/constructioning-gate.mjs local
```

17 inspection tests, standalone [Footing assertions](earline-rounding-footing.exs) and 13 ordinary tests passed. The finite Snail section still reaches Y 11.399267925. Committed preflight and local Constructioning passed. No full precommit or hosted CI result claimed. [Interim pointer](https://github.com/ih8scargo/public_situation_machine_turn_zero/issues/37#issuecomment-7883789846). Only the inspection record, replay, index and Gate filings changed.
