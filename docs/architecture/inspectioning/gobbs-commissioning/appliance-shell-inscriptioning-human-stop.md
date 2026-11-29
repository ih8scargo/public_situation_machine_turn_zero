# Appliance Shell Round THREE · Local Inscriptionings and seated references

**Engineering Hallway · November 28, 2026 · FOR Human Inspectioning**

Round THREE continues the accepted [Round TWO](appliance-shell-regarding-human-stop.md) at `eda9840`. Pull to open the Toy Box. Point to a visible piece to highlight it and read its Inscriptioning. Tap or click to hold or release the local reading. With the Theatre focused, Enter cycles admitted pieces and Escape releases the reading. Drag changes the Regarding bearing. The HERE Square button still previews its independent 36° fold.

The 8 × 4 Groundward floor carries its lettering inside the outer underside margin when highlighted from below. The transparent Shell monitor has an edge purchase. Ordinary Seated Regarding still admits the projection side. NINTH and Seated Regarding have their existing direct returns. The COB and its own pointer, the curved OVER ACROSS lettering, and the fixed Apron and sign retain their offices.

## Comparing the native World and the Shell

Choose **Compare native and Shell geometry** in the Theatre. Point to the outlines, datums and dashed guides for their local readings. **Monitor plane** opens the signed bearing and reference planes. Toggle the comparison to return to the existing drawing.

| Locality | Evidence |
| --- | --- |
| EIGHT and SIX | World to common chart is `(x − 4.5, y, −2.5 − z)`. The EIGHT pivot is `(0, 4, 0)`. SIX centers at `(0, 3, 0)`. |
| Native seated references | Native Seat ONE maps to `(−1.5, 1, .5)`. The inherited circle is a Ground-plan witness at Y = 0. The CAB Eye fixture has its own marker. HERE and NEXT Approaching Landingings retain distinct offices. |
| Seat-back | The first native corner maps to `(−1.85, 1.10, .90)`. The Shell marker uses its X/Y and monitor-relative depth, giving `(−1.85, 1.10, 2.39)`. The dashed span shows the 1.49 extent difference. |
| Monitor | Native stock spans World Z −1.01…−.99 and chart Z −1.49…−1.51. The comparison shows its first face. The transparent Shell FOUR and FOUR division stays at Z = 0. |
| 45° guide and NINTH | The guide runs toward `(−1.85, 2.26, 3.55)`, with +1.16 each along UP and HERE. The dashed NINTH axis extends from the EIGHT pivot toward the display eye. The view runs back along that axis. Parallelism leaves the guide’s constitutional office open. |
| Two Squares | HERE is a separate 4 × 4 piece. The standing Square and its prospective PUFFING seam stay OVER ACROSS. Both Square names remain provisional. |

The [HERE register](../../geometry/human-here-landingings.md) and [TWO/FIVE witness](../../geometry/toybox-commission-2026-11-16.txt#L398-L420) remain the constitutional antecedents. The guide, COB pointer, Human Pointing-able Thing and Eye-originating ray have separate offices. Shared monitor fit, embodied NINTH and Sight, final inscription mounts, fold geometry, and the mounted Apron remain YELLOW. **AT REST · Consequential line paid out 0.**

## Startup and verification

With the [development prerequisites](../../../development.md) installed, use separate development and test databases.

```sh
export PORT=4197 PGPORT=5432
export PSM_DEV_DATABASE=psm_shell_three_dev
export PSM_TEST_DATABASE=psm_shell_three_test
scripts/codex-development setup
scripts/codex-development start
```

Use only the start command in a configured checkout. Open the [Toy Box](http://localhost:4197/workshop/diorama-at-rest). The [Chromium witness](../../../../test/browser/diorama_at_rest.mjs) checks the local readings, underside text, reference comparison, returns, retained fold, Apron continuity, and zero consequential line.
