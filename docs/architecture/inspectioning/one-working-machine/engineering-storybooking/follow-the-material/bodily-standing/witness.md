# Bounded sectional witness and verification

[Continuing story](README.md) · [Specificationings](specificationings.md) · [Original source custody](inheritance.md) · [Sectional plate](section.svg)

The intake geometry and authored metadata were read directly from the published `composition.json`. The documentary checks use the immutable historical source IDs at `dedb39d6a7f5aa42d2107ec9b14809302b3759f1`. A disposable calculation tested the two frame proposals and their section and interval arithmetic. All values below refer to these comparisons.

| Test | Numerical observation | What it establishes |
| --- | --- | --- |
| **Chart and inverse** | Pairs `(6,3,−2)→(3,0,−3)`, `(6,4,−2)→(3,1,−3)`. Both proposed orientations keep those pairs. The first maps all eight unique old THREE corners to Y −3…0 and each inverse restores the exact old corners. The +.16 edge at C reads 3.16 or 2.84 in seated X. | Two central landmarks establish this translation test, with sign around the axis still undetermined. One signed ordered off-axis feature and its occupied frame would discriminate. No physical stock was transformed. |
| **Inherited closed face and square gauge** | The old THREE top at Y=3 is touched by the previous 2.80→4 centered vertical path. The alternative numerical .20 gauge gives .040000000 aligned clearance for a .12-square shaft, .015147186 at 45°, and **−.004852814** under .020 offset at 45°. | The old refusal is valid for the solid. The centered square turning envelope can clear in the chosen gauge. A modest displaced center fails. The older cabinet proof concerned a fixed shaft. |
| **Shaft and representative Line section** | Exact common center gives overlapping sections. At U=.16 with the .12×.02 Line-sized sample, the nearest shaft-envelope gap is .015147186 and local Table-bore radial margin is .098231957. At the .20-square gauge it exceeds the positive edge by **.120000000**. | Table annulus fit alone proves neither shared occupancy nor a continuous computer outlet. A qualified passage and its physical receiver remain unmeasured. |
| **Upper comparative pickup** | Previous pickup `(6,4.10,−1)` misses the narrow monitor line at Y=2.40, X=1.80…4.20 by **2.475883681**. Applying the same F to both preserves the measured miss. | An OVER ACROSS to DOWN UNDER re-expression cannot make a wrong receiver fit. A mounted receiver with ordered faces in the constitutional SEAM is still required. |
| **Cushion roles** | The isolated reciprocal image of the Human Cushion trial spans Y=4.10…4.28 in the Table chart, while the old THREE comparator ends at Y=3.00. | Directly copying its solid gives no seating contact with that comparator. Equivalent holding offices require separately observed load and eligible intake/outlet. |
| **Continuing material** | .50 + .40 + .40 + .50 = 1.80 on the earlier PRETEND Road chart. Its 2.00 minus 1.80 support remainder is .20. The inherited R retains nil receipt. | Identity and accounting survive the transform comparison. Actual payout, supported remainder and gathered free Line need measured material. The figures do not serve as gear phase, average Chaining or NAV-STEP distance. |

A minimal scalar reproduction uses the old geometry values already pinned by the [Table and bore](../stringing-joint/specificationings.md#one-center-and-two-different-tests) and [v13 cabinet](../../../../../geometry/one-cubical-doorway-v13-2026-11-17.md). The executed disposable check also read the composition's vertices to verify the Table basis, closed upper face and monitor bounds.

```python
from decimal import Decimal as D
from math import cos, hypot, pi, sqrt, isclose

shaft_extent = .12 / sqrt(2)
gauge = .10
bore_apothem = .32 * cos(pi / 32)
assert gauge - shaft_extent > 0
assert gauge - shaft_extent - .020 < 0
assert bore_apothem - hypot(.22, .01) > 0
assert .22 > gauge
assert isclose(hypot(6 - 4.2, 4.10 - 2.4), 2.475883681, abs_tol=1e-9)
assert D("2.00") - sum(map(D, (".50", ".40", ".40", ".50"))) == D(".20")
```

Verification was bounded to source and link checks, the SVG plate and sections, independent frame and clearance arithmetic, and preservation of the existing Storybook and runtime files. No actual material operation, renewed Viewer, installed drive test or application suite was performed for this documentation return.
