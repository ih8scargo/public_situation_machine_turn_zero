# Gobbs · A-local support and NINTH steering · Source Return

[Human-delivered PRINT §IX](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/918d46e04770a082f12b9cd8b8e885a8f6da3b25/docs/correspondencing/conjoint-recommissioning-bill-xxv-reciprocal-bearing-facet-steering-motor-cards-glass-pair-2026-12-19.md#nine--conjoint-engineering-offices) · [Receiving Return](receiving-ordinary-2026-12-20.md) · [Entry](../../../architecture/constitutional-invariants/rounds/gobbs-seat-steering-recovery/entry.json)

**The bearing spans the height under A’s Seat. The axle clears its bore.** The first unresolved physical connection in this course is the keyed coupling between that axle and the bearing. The existing readout explicitly leaves it open. B cannot inherit a supported mounting from the center coordinates alone.

## A before B

1. [Atlas stock][world] places the post foot at [3, 0, −3] and ZERO ONE at [3, 1, −3]. The square axle ends at y = 0.94. The Seat pan begins at 1.04. [CoBuilding][pivot] supplies cb:pivot-one through those same levels. Its 16-sided annulus presents 0.1175603504 square units to the pan.
2. [SeatedSection][section] checks the square’s half-diagonal against the bore apothem. The clearance is positive by 0.0132257143 units. The native axle face area is zero and keyedCoupling is nil. This establishes the limit of this particular contact test. It does not rule out other supports.
3. [NinthPerch][perch] derives ground contacts from the two stiles. [ReceivingCourse][squares] signs those footprints and the post origin separately from HERE and the Monitor seam. Substituting those contacts for the Seat attachment would change source identity. [Shared Seat][shared] returns signed Seat, sacral and hip points with the current TURN, zero material delta and a nil supported join.
4. **Still needed** — an originating attachment or other supported joint keyed to A’s same seated occurrence, with ordered equal floor and ceiling, Stage Apron HERE and Groundward HERE-HERE. Preserve both the SIX×SIX comparison and native FOUR. No inferred spacer, coincident purchase or duplicate apparatus for B.

## What the existing Next control does

[The NINTH controls][controls] select the preceding Card, current Thing or succeeding Card. [The click handler][click] changes the ordinal by one. The reciprocal control switches chart independently. [Election][elect] bounds Next at the last Card, selects the chart’s source ID and carries the current context. [The hook][hook] sends at-rest-encompassing-read to [LiveView][live]. Only A may fall back to its prepared plane. [The server][read] checks owner, occurrence, election, chart, Bearing and Card identity before returning the reading.

[CardMotor][motor] selects here for A and across for B. The [filing][filing] contains ten ordinals in each course and twenty distinct IDs. Following [the actual path selector][shared], all nine forward boundaries per chart have zero endpoint gap. Reversing the same comparisons gives the same distances. Applying the [inverse chart][inverse] to all 90 paired samples yields maximum residual 1.26 × 10⁻¹⁵ units. This comparison checks coordinates only.

[Closure][facet] separately accepts toward135 and toward45 on qualified footings. Its [Pocket geometry][pocket] derives the reciprocal facets from one pivot. The inspected Next handler supplies no three-region facet key. The three buttons alone do not establish the mapping. Recover the actual region hit target and ordered facet adjacency before coupling either course. Keep the [RE-STEP gesture][gesture] separate.

**Open witnesses.** No runtime pivot, Fashioning grant or refusal, supplemented Return, physical passage or elected RE-STEP was exercised. Carry the [handoff holds](standing-down-ordinary-2026-12-20.md#witnesses-and-held-work) forward. AT REST YELLOW. Human Furnishing suspended. RE-SOUNDING PENDING UN-BUTTONING. Outside-Floor FOR PRETENDING.

## Reproduce the source comparisons

Run from the pinned executable root with Python 3.10 or later. The radii and polygon count come from the cited bearing definition.

```python
from pathlib import Path
import json, math
load = lambda path: json.loads(Path(path).read_text())
world = load('docs/architecture/inspectioning/machine-atlas/source-world.json')
lo, hi = world['stock']['cb:square-axle']['bounds']
pan = world['stock']['cb:seat']['bounds'][0]
r = math.hypot(hi[0]-lo[0], hi[2]-lo[2])/2
print('gap, bore clearance, annulus', pan[1]-hi[1], .10*math.cos(math.pi/16)-r,
      8*math.sin(math.pi/8)*(.22**2-.10**2))
c = load('priv/grounding/eighteenth/configurationings.json')['configuration']
chart = load('priv/grounding/twentieth/lawful-relationings.json')['chart']
print(chart['basis'])
assert len(c)==len({x['id'] for x in c})==20
paths = {}
for course,field in [('here','paths'),('across','across')]:
    rows = sorted((x for x in c if x['course']==course),key=lambda x:x['ordinal'])
    assert [x['ordinal'] for x in rows]==list(range(10))
    seq = paths[course] = [x[field][0] for x in rows]
    print(course,'maximum gap',max(math.dist(x[-1],y[0]) for x,y in zip(seq,seq[1:])))
def inverse(b):
    d = [v-t for v,t in zip(b,chart['table'])]
    return [n+sum(i*j for i,j in zip(axis,d)) for n,axis in zip(chart['native'],chart['basis'])]
pairs = [(a,b) for p,q in zip(paths['here'],paths['across'],strict=True)
         for a,b in zip(p,q,strict=True)]
print(len(pairs),'samples, max inverse error',max(math.dist(a,inverse(b)) for a,b in pairs))

```

[world]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/docs/architecture/inspectioning/machine-atlas/source-world.json
[pivot]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero/workshop/co_building.ex#L30-L38
[section]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero/architecture/seated_section.ex#L24-L94
[perch]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero/architecture/ninth_perch.ex#L90-L146
[squares]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero/architecture/at_rest_receiving_course.ex#L403-L426
[shared]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero/architecture/encompassing_cards.ex#L242-L284
[controls]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero_web/live/at_rest_live_encompassing.html.heex#L22-L39
[click]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/assets/js/appliance-encompassing-cards.js#L90-L100
[elect]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/assets/js/appliance-encompassing-cards.js#L316-L357
[hook]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/assets/js/at-rest-aperture.js#L4104-L4111
[live]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero_web/live/at_rest_live.ex#L701-L723
[read]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero/architecture/encompassing_cards.ex#L174-L235
[motor]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero/architecture/card_motor.ex#L162-L165
[filing]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/priv/grounding/eighteenth/configurationings.json
[inverse]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero/architecture/card_relationings.ex#L63-L93
[facet]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero/architecture/at_rest_closure.ex#L152-L158
[pocket]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero/architecture/at_rest_closure.ex#L381-L418
[gesture]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/assets/js/at-rest-aperture.js#L3459-L3476
