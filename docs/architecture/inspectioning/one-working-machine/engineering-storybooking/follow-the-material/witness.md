# Bounded measurements and verification

[Follow the Material](README.md) · [Specificationings](specificationings.md) · [Source custody](framework-and-joints.md)

**Scope.** A disposable Python calculation checked the middle-case placement, material amounts and refusals against cited source geometry at `c49f778f9ca6a5d007f05433cdb2812848eb9266`. No resulting fit or material grant has standing outside the examples. Existing geometry and optical bodies were read from the published fixtures. The hip/trial mounting, particular 1.80 String, two budget capacities and chair have new PRETEND coordinates and disposition.

| Witness | Measured result | Consequence |
| --- | --- | --- |
| **Groundward circle against native World** | Native rendered r1.5, at P `(3,0,−3)`. A radius-4 outline there exceeds native minimum X by 1.50 and minimum Z by .50. World ground midpoint is offset by length 1.581138830. | Literal common-stock fit is refused. Different chart purposes and an appointed directional split can be retained. A signed installed mount requires its own check. |
| **Neutral and forward/back bodily comparison** | Candidate neutral Eye `(3,1.630000,−3.000000)` to the chosen Door address gives 1.965000. At +8° the same calculation gives Eye `(3,1.609533,−2.927309)`, distance 1.892419. At −8°, Eye `(3,1.640151,−3.074832)`, distance 2.039858. | Rotating about the trial hip preserves the Eye-to-hip length and the fixed Door/Seat. A pin condition and actual clearances in the three postures remain open. |
| **Near plane and native obstruction** | Neutral PRETEND Door target is at `z=−1.035` and `y=1.63`. A separate ray to native monitor center `(3,2.4,−1)` crosses the Glass near face at `(3,2.38691,−1.034)` within actual X/Y bounds. | Incidence at the Door plane is an address. It does not prove physical viewing or passage through Glass and monitor. The neutral target precedes the Glass face and is below that stock's lower edge. |
| **ROOM/Chair equalizable local allowance** | Four slots project to 1.60. Their proposed finite centerline develops 1.80. At S1.50, the developed shortfall is .30. At 2.10, the completed 2.30 spend would be .20 over. S2.50 leaves .20 after ROOM and chair. C2.00 independently leaves .20 chain units. | Actual path length, reservation peak and support budgets must retain their own measure and receipts. Reversing the signed 1.80 address twice restores the original. |
| **M loop and mounted limitation** | A horizontal full 1.05-radius circuit has lower bound 6.597344573, exceeding the whole local allowance. The published native continuous path comparator is 30.697738471 including its actual nominated legs. | A short, same-source packet carried on separately furnished support can be tested in PRETEND. An extended lay-down with the local budget fails. Require independent supporting stock and finite occupied continuity. |
| **Placed chair contact** | Candidate .45 footprint centered at X .60, Z .40 within the three-wide Floor leaves .675 minimum axis-aligned side inset. | All four candidate feet lie in the floor plan. A proof of contact, actual load and jurisdiction remains separate. |
| **Competing active direction** | An isolated predicate admitted read-only TF on the FT hold and declined starting TF under the same incompatible FT hold. | Illustrates the chosen command boundary only. No production state-machine or actual aperture was exercised to prove it. |
| **Existing operating control** | The inherited `verify-operating.mjs` passed exact historic witness bytes, signed Framings/Footings, 47/45 readbacks, native Pan refusal, relieved finite comparison and receipts-null custody. | Retain the current native negative and the separate positive. This is the previous material and fixture, with no issuance for the ROOM/Chair example. |

The following standard-library calculation reproduces the scalar witness using the signed assignments in the [Specificationings](specificationings.md). It is an explanatory extract of the calculation, with no application writes.

```python
from decimal import Decimal as D
from math import cos, sin, radians, hypot, pi, sqrt, atan, degrees, isclose

for pitch in (0, 8, -8):
    c, s = cos(radians(pitch)), sin(radians(pitch))
    y_eye = 1.10 + .53*c - .11*s
    z_eye = -3.11 + .53*s + .11*c
    assert isclose(hypot(y_eye - 1.10, z_eye + 3.11), hypot(.53, .11))
    print(pitch, y_eye, z_eye, hypot(1.63 - y_eye, -1.035 - z_eye))

monitor_glass_y = 1.63 + ((-1.034 + 3)/2)*.77
assert 1.75 < monitor_glass_y < 3.05
assert -1.035 < -1.034
assert (.5 - (3 - 4), -6.5 - (-3 - 4)) == (1.5, .5)

deltas = [(.4, .3), (.4, 0), (.4, 0), (.4, -.3)]
assert isclose(sum(hypot(x, y) for x, y in deltas), 1.80)
assert isclose(1.80 - (1.80 - .50), .50)
assert 2.50 < 2*pi*1.05 < 30.697738471
assert D("2.50") - D("1.80") - D(".50") == D(".20")
assert D("2.00") - 4*D(".35") - D(".40") == D(".20")
assert D("1.80") - D(".50") - D("1.30") == 0
print(2*pi*1.05, 3/sqrt(2)-1.5, degrees(atan(1/sqrt(2))))
```

The source reads included original Human commissions, text extracts and exact historical matches under Git custody. Markdown link targets and anchors, captured Inscriptionings, the 28 retained subsidiary IDs, and absence of runtime changes were checked. No full application suite or browser acceptance was rerun for this documentation commission. No fitted installation, actual cross-Ship grant or simulated fixture deployment was undertaken.
