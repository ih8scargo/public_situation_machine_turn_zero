# Gobbs · Workshop FIRST · Can the v13 Leaf directly reach B’s faces?

## Receipt and scope

The Human re-delivered the [Workshop FIRST PRINT][print] to the continuing Gobbs Office. Its exact digest matches the [original entry][original]. The [prior Return](../gobbs-workshop-b-fitment/README.md) and seal at 27ef0c77 passed receipt verification again. This follow-up preserves the subsequent [Moving Leaf](../gobbs-moving-leaf-receiver/README.md), [Sleeve correction](../gobbs-sleeve-leaf-correction/README.md), [B NEAR](../gobbs-b-near-pivotings/README.md) and [A-first](../gobbs-a-first-inheritance/README.md) findings.

[Live AGENTS.md][live] blob 288935767debde28f9240554b91e9c1c1cb30ce4 and [Engineering Coming-Aboard][entry] govern. Gobbs Cloud baseline cce9af63 was clean. [Preflight](../../../architecture/constitutional-invariants/rounds/gobbs-workshop-first-b/entry.json) passed at bb89ce1e with 138 dependencies. This is a source comparison on the unchanged 57d3c424 executable.

## Interim result · direct-contact control

**The v13 hinge alone cannot bring the recorded Leaf into direct contact with any of the three recorded faces.** The [Stage Leaf box][box] occupies Y = 4.44 through 5.60. Its [hinge][hinge] turns about +A Y, preserving the height of every point for the entire forward and reverse sweep. The B chart reads height through Z′ = 0.4 − Y. The Leaf therefore occupies Z′ from −5.20 through −4.04. All twelve [face corners][near] agree between charts within 10⁻¹² units.

| Fixed comparison face | Highest A Y | Lowest B Z′ | Minimum axial separation (u) |
|---|---:|---:|---:|
| c-pane-near | 3.05 | −2.65 | 1.39 |
| Elected Wall | 1.10 | −0.70 | 3.34 |
| Prepared SEVENTH | 2.656088205 | −2.256088205 | 1.783911795 |

These are lower bounds on distance for the stated stationary faces. The hypothesized consequential receiver could itself move. Its support, joint and signed motion are missing, so the control cannot certify or exclude that fitted course. Do not use these gaps as translations. The earlier 0.241178470 X′ gap concerns different stock.

**REGISTERED.** The [Workshop witness][workshop] retains 17 clear unit-route legs. Candidate B names a historical design. The only historical part changed by opening is doorway:stage-leaf. Its Stage frame and downstream receiving side port remain separate. The fixed pin and bore qualification does not authorize a carried copy.

**LAWFULLY NIL.** In the [3,9] records the authored A TURN 1 /02 and separately elected B prepared TURN 0 survive the informational Return. The two recorded Hailing directions do not imply physical acquisition. Common field values identify the comparison scope only. They cannot authenticate a new occurrence.

**GENUINELY YELLOW.** First bind A’s supported aperture to an identified Workshop connection. Then recover B’s independently elected stock, fitted support, ordered receiving face, authorized purchase and depth, and the signed Leaf-to-receiver motion in that occurrence. Check loaded clearance in both directions before claiming passage. Neither the Frame nor the side port has been elected by this comparison. No alternate mount or new writer was introduced.

### ROUNDABOUT dependency

The Post is fixed. Each historical Little ROUNDING Footing pairs rise and turn at sample 96−12j. The eight stations and closure check +j/8 in A Y and −j/8 in B Z′ together with 45j° Cylinder index. Closure at j = 8 reaches one extent higher. It is not a ninth material route. Surveyed Door bearings and the [Post presentation comparison](common-axle-cob.md) retain separate identities. Only ROOMING/01 lists the two inaugural Pocketings. A view change cannot authorize the consequential TURN.

Inherited optical, Road, Collar, actual Cage, Needle, Toe, Tail, Gauge, transverse and protected FOUR A dispositions continue. No application change, new connected session, physical acceptance or release. AT REST YELLOW. Human Furnishing suspended. RE-SOUNDING PENDING UN-BUTTONING. Favorable PRETEND OVER ACROSS stands. Outside-Floor FOR PRETENDING.

### Reproduction

Run with Python 3 from the root of the Gobbs branch at cce9af63. This compares the stored witnesses with the constructor.

```python
from pathlib import Path
import json, re, math
root = Path('docs/engineering/hardening-appliance-hallway')
def read(name):
    obj = json.loads((root/('gobbs-'+name)/'qualification.json').read_text())
    assert obj['executable'] == '57d3c4242f37fb153e5391dbdfae5ad990d25495'
    return obj
w = read('workshop-b-fitment')
b = read('b-near-pivotings')
a = read('a-first-inheritance')['exact_hailing']
s = read('sleeve-leaf-correction')['selectedHailing']
x = b['exact_occurrence']
assert a['bounds'] == s['bounds'] == x['issued_bounds'] == [3,9]
assert a['a_turn'] == x['issuer_turn'] == s['issuerTurn'] == 1
assert a['a_pocket'] == x['issuer_pocket'] == '/02'
assert a['b_prepared_turn'] == x['receiver_prepared_turn'] == s['receiverPreparedTurn'] == 0
assert x['separately_elected_facing'] and x['unchanged_cards_on_exact_return']
assert x['mounted_receiver'] is s['mountedReceiver'] is a['mounted_independent_receiver'] is None
assert not x['acquired_by_return']
src = Path('lib/public_situation_machine_turn_zero/workshop/one_cubical_doorway.ex').read_text()
lo,hi = json.loads('['+re.search(r'leaf_source = box\((.*)\)',src)[1]+']')
assert b['historical_openings']['hinge']['direction_a'] == [0,1,0]
v = b['numerical_witness']
for label,face in [('NEAR',v['c_pane_near']),*v['faces'].items()]:
    A,B = (face[k]['corners'] for k in (('A','B') if label=='NEAR' else ('a','b')))
    assert len(A)==len(B)==4
    for (i,j,k),q in zip(A,B):
        assert math.dist([i+3,k+5.02,.4-j],q)<1e-12
    gap = lo[1]-max(p[1] for p in A)
    assert gap>0 and abs(gap-(min(q[2] for q in B)-(.4-lo[1])))<1e-12
    print(label,'height gap',gap)
print('leaf Y',lo[1],hi[1])
station = w['native']['stationing']
rows = station['issued_stations']
assert len(rows)==8
for j,row in enumerate(rows+[station['historical_level_closure']]):
    assert (row['ordinal'],row['sample'],row['cylinder_degrees'])==(j,96-12*j,45*j)
    assert row['rise_a']==[0,j/8,0] and row['rise_b']==[0,0,-j/8]
print('route counts', [len(row['native_material_routes']) for row in rows])
print('information only',w['connected_reciprocal']['directions'])
```

[print]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/ce7aae5ceace8fee8be35a40316b6c3f5217bf55/docs/correspondencing/conjoint-workshop-first-b-fitted-attachment-reciprocal-at-rest-2026-12-19.md
[original]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/27ef0c7712973a11eef8cedd40b8aa0627dcbd83/docs/architecture/constitutional-invariants/rounds/gobbs-workshop-b-fitment/entry.json
[live]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/4d312b228fe9d5132b1a248e9a1bf01a7c4e0196/AGENTS.md
[entry]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/78cd5c8d12dbfb079ee70b4150e0d93dc7c4ab79/docs/engineering/hardening-appliance-hallway/engineering-coming-aboard.md
[box]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero/workshop/one_cubical_doorway.ex#L366-L371
[hinge]: https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/57d3c4242f37fb153e5391dbdfae5ad990d25495/lib/public_situation_machine_turn_zero/workshop/one_cubical_doorway.ex#L269-L275
[near]: ../gobbs-b-near-pivotings/qualification.json
[workshop]: ../gobbs-workshop-b-fitment/qualification.json
