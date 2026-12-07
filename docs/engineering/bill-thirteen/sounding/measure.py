"""Read the Seventh connected witness and evaluate two proposed consumer mappings."""
import json
import math
import sys


def add(a, b):
    return [u + v for u, v in zip(a, b, strict=True)]


def lift(uv, origin, basis):
    point = origin
    for component, axis in zip(uv, basis[:2], strict=True):
        point = add(point, [component * value for value in axis])
    return point


with open(sys.argv[1], encoding="utf-8") as source:
    capture = json.load(source)

rows = []
for viewport in capture["viewports"]:
    filed = viewport.get("seventh")
    ribbon = viewport.get("acquiredRibbon", {})
    witness = filed or ribbon["seventhReading"]
    table = witness["prepared"]["table"]
    chart = table["panelComparison"]
    assert chart["appointedMaterialPlacement"] is None

    planar = [point[:2] for point in chart["local"]]
    assert all(abs(point[2]) < 1e-12 for point in chart["local"])
    lifted = [lift(uv, table["table"], chart["tableBasis"]) for uv in planar]
    residual = max(math.dist(a, b) for a, b in zip(lifted, chart["forward"], strict=True))
    assert residual < 1e-12

    reference = next(bar["road"] for bar in witness["bar"] if bar["coordinate"] == 0)
    gauge = witness["retainedGauge"] if filed else ribbon["fifthReading"]
    gauge_result = gauge["gauge"]["particular"]
    chord = gauge_result["three"]["reliable"]
    developed = gauge_result["four"]["developed"]
    availability = developed - chord
    assert math.isclose(availability, gauge_result["available"], abs_tol=1e-12)
    assert math.isclose(availability, reference["seven"]["available"], abs_tol=1e-12)
    q = gauge["elected"]
    assert 0 <= q <= availability + 1e-12
    assert math.isclose(gauge["range"], availability, abs_tol=1e-12)
    ratio = chord / (chord + q)
    ratio_full = chord / developed
    assert 0 < ratio_full <= ratio <= 1

    first = witness["successive"]["first"]
    second = witness["successive"]["second"]
    assert first["turn"] == 1 and second["turn"] == 2
    assert first["bearing"] == second["bearing"]
    assert first["road"] == second["road"] == gauge["gauge"]["source"]
    assert first["revision"] != second["revision"]
    assert second["predecessor"]["material"] == first["material"]

    rows.append({
        "viewport": [viewport["width"], viewport["height"]],
        "cages": witness["grid"]["addresses"],
        "chord": chord,
        "developed": developed,
        "available": availability,
        "separate_zero_bar_road_id": reference["prospectiveRoad"],
        "gauge_extent": q,
        "proposed_inverse_length_ratios": {"zero": 1, "gauge": ratio, "full": ratio_full},
        "bar": [{key: bar[key] for key in ("coordinate", "degrees", "lock")}
                for bar in witness["bar"]],
        "unchanged_bearing_and_road_through_turns": [first["turn"], second["turn"]],
        "table_origin": table["table"],
        "table_basis": chart["tableBasis"],
        "panel_uv": planar,
        "comparison_lift_residual": residual,
        "native_panel_inverse_residual": chart["maximumInverseResidual"],
        "mounted_material_placement": chart["appointedMaterialPlacement"],
    })

print(json.dumps({"build": capture["build"], "viewports": rows}, indent=2))
