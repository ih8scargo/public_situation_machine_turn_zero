"""Repeat the signed readback without an Appliance or authored write."""
import json
import math
from pathlib import Path


def a_to_b(point):
    x, y, z = point
    return x + 3, z + 5.02, 0.4 - y


def b_to_a(point):
    x, y, z = point
    return x - 3, 0.4 - z, y - 5.02


def ray_at(ray, parameter):
    return tuple(o + parameter * d for o, d in zip(ray["eye"], ray["direction"], strict=True))


def main():
    data = json.loads(Path(__file__).with_name("operands.json").read_text())
    a, b = (data["optical"][chart] for chart in "AB")
    errors = [
        math.dist(a_to_b(a["eye"]), b["eye"]),
        math.dist(a_to_b(a["tail"]), b["tail"]),
        math.dist(b_to_a(b["tail"]), a["tail"]),
    ]
    for ray in (a, b):
        assert ray["incidence"]["inside"]
        assert math.dist(ray["incidence"]["uv"], (0.5, 0.5)) < 1e-12
        errors.append(math.dist(ray_at(ray, ray["incidence"]["parameter"]), ray["tail"]))
    for originating, receiving in zip(
        data["phaseA"]["plane"]["corners"], data["preparedB"]["corners"], strict=True
    ):
        errors.append(math.dist(originating, b_to_a(receiving)))
    assert max(errors) < 1e-12
    assert math.dist(a["tail"], data["archway"]["from"]["point"]) < 1e-12
    glass = data["glass"]
    assert not glass["inside"]
    assert math.dist(ray_at(a, glass["parameter"]), glass["point"]) < 1e-12
    assert abs((glass["point"][0] - 3.8) - 1.613053190864226) < 1e-12
    pointer = data["portrait01Pointer"]
    assert [toe["address"] for toe in pointer["cage"]] == list(range(1, 24))
    assert len({toe["identity"] for toe in pointer["cage"]}) == 23
    assert "awaits" in data["desktop02Pointer"]["status"]
    assert len({stand["address"] for stand in data["regardingStands"]}) == 9
    assert all(data[key] is None for key in (
        "receivingSightRayB", "finiteWallToStagingReceiver", "finitePurchasingSectionB",
        "fileToWorldAttachment", "helicalTuplePoseCrosswalk", "cupFittedRadii",
    ))
    print(f"Maximum signed transform and incidence residual: {max(errors):.3g} extent")
    print(f"Finite Glass exterior distance in X: {glass['point'][0] - 3.8:.12f} extents")
    print("Nine inherited Stand addresses and 23 ordered /01 Cage occurrences verified.")


if __name__ == "__main__":
    main()
