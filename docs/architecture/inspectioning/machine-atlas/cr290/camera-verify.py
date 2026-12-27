"""Verify the filed K-01 measurement witness without running a material operation."""
import json
from math import atan2, degrees, dist, hypot, isclose, sqrt
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DATA = json.loads((ROOT / "camera-evidence.json").read_text())
EPSILON = 1e-9


def sign(point):
    x, y, z = point
    return x + 3, z + 5.02, .4 - y


def inverse(point):
    x, y, z = point
    return x - 3, .4 - z, y - 5.02


def near(a, b):
    return dist(a, b) < EPSILON


def inclination(camera, target, up):
    delta = [v - a for v, a in zip(target, camera)]
    down = -sum(x * y for x, y in zip(delta, up))
    lateral = sqrt(max(0, sum(x*x for x in delta) - down*down))
    return degrees(atan2(lateral, down))


def verify_mount():
    optics = DATA["optics"]
    assert optics["structural_table"] == [6, 3, -2]
    assert optics["finished_table"] == [6, 3.02, -2]
    assert optics["invariant_camera"] == [6, 6, -2]
    assert optics["displacement"] == [0, 3, 0]
    for role in ("structural", "finished", "camera", "eye", "light"):
        pa = DATA["signed"]["A"][role]
        pb = DATA["signed"]["B"][role]
        assert near(sign(pa), pb) and near(inverse(pb), pa)
    left = DATA["corners"]["A"]
    right = DATA["corners"]["B"]
    assert left["mounted_registration"] is None and right["mounted_registration"] is None
    assert len(left["entrances"]) == len(right["entrances"]) == 4
    for a, b in zip(left["entrances"], right["entrances"]):
        assert a["corner"] == b["corner"]
        assert near(sign(a["from"]), b["from"])
        assert near(inverse(b["from"]), a["from"])
        assert a["inverse_residual"] < EPSILON and b["inverse_residual"] < EPSILON


def verify_door():
    door = DATA["doors"][1]
    assert door["id"] == "ROOMING/02"
    assert near(door["bearing"], [1/sqrt(10), 0, 3/sqrt(10)])
    assert abs(door["degrees"] + 32.275644315) < EPSILON
    apparent = door["aperture"]
    assert apparent["incidence"]["inside"]
    assert abs(apparent["incidence"]["parameter"] - 4.6) < EPSILON
    assert near(apparent["incidence"]["uv"], [.5, .795121951])
    assert apparent["inverse_residual"] < EPSILON
    for role in ("eye", "hit", "return"):
        assert near(sign(apparent["charts"]["A"][role]), apparent["charts"]["B"][role])
    assert near(apparent["charts"]["A"]["eye"], apparent["charts"]["A"]["return"])
    for number, directed in (("1", False), ("2", True)):
        for chart in ("A", "B"):
            read = DATA["door_two_rays"][number][chart]
            assert read["directedReceiving"] is directed
            assert read["monitorThrough"] is False
            for role in ("eye", "projection"):
                assert read[role]["receiving"]["inside"]
                assert abs(read[role]["receiving"]["parameter"] - 1) < EPSILON
    assert DATA["door_two_rays"]["1"]["A"]["projection"]["receiving"]["signed"] > 0
    assert DATA["door_two_rays"]["2"]["A"]["projection"]["receiving"]["signed"] < 0
    assert DATA["door_two_rays"]["1"]["A"]["eye"]["aperture"]["parameter"] > 1
    assert DATA["door_two_rays"]["2"]["A"]["eye"]["aperture"]["parameter"] < 1
    assert [d["native_receivers"] for d in DATA["doors"]] == [2,0,0,0,0,0,0,0]
    assert not DATA["doors"][2]["pockets"][0]["rays"]["A"][0]
    assert DATA["doors"][3]["pockets"][1]["shell"] < 0
    # Compare each filed corner with Door TWO without replacing the native Eye or Light.
    normal = [-axis for axis in door["bearing"]]
    for pocket, expected in zip(door["pockets"], [
        [-2.895409880, .361845834, 1.626756899, -1.630498815],
        [-4.623444965, -1.366189251, -.101278187, -3.358533901]
    ]):
        for corner, target_sign in zip(DATA["corners"]["A"]["entrances"], expected):
            delta = [p - q for p, q in zip(pocket["center"], corner["from"])]
            assert abs(sum(u * v for u, v in zip(delta, normal)) - target_sign) < EPSILON
    for gallery_door in DATA["doors"]:
        for pocket in gallery_door["pockets"]:
            assert pocket["inverse"] < EPSILON
            for a, b in zip(pocket["rays"]["A"][:4], pocket["rays"]["B"][:4]):
                assert a == b if isinstance(a, bool) else abs(a-b) < EPSILON


def verify_gauge():
    stations = DATA["stations"]
    assert [(s[0],s[1],s[2]-stations[0][2],s[3]) for s in stations] == [
        (24,0,0,0), (25,3,11.25,.0375), (26,6,22.5,.05),
        (27,9,33.75,.0375), (28,12,45,0)
    ]
    assert max(stations, key=lambda s:s[3])[0] == max(stations[::-1],key=lambda s:s[3])[0] == 26
    for a,b in zip(DATA["gauge"]["A"]["comparisons"], DATA["gauge"]["B"]["comparisons"]):
        for role in ("aligned_reference","raised_traversal","raised_gauge","inverse"):
            assert near(inverse(b[role]), a[role])
        assert near(a["aligned_reference"],a["inverse"])
        assert abs(a["radial_gap"]-.20) < EPSILON and a["bearing_residual"] < EPSILON
    angle = degrees(atan2(1.0,3.0))
    assert isclose(angle+degrees(atan2(1.50,3.0)),45.0)
    assert (angle+degrees(atan2(1.50,2.98)))/2 > 22.5
    assert DATA["doors"][1]["bearing"][2] > .94
    assert abs(DATA["signed"]["A"]["eye"][2] - DATA["gauge"]["A"]["center"][2]) == 1
    cam_a,cam_b = (DATA["signed"][chart]["camera"] for chart in ("A","B"))
    for row in stations:
        angle_a = inclination(cam_a,row[-1],[0,1,0])
        angle_b = inclination(cam_b,sign(row[-1]),[0,0,-1])
        assert abs(angle_a-angle_b) < EPSILON
    for row in DATA["gauge"]["A"]["comparisons"]:
        print("A04", row["address"], "raised 1.30 / Gauge 1.50 degrees", *(
            f"{inclination(cam_a,row[key],[0,1,0]):.9f}"
            for key in ("raised_traversal","raised_gauge")))
    print("Native trial inclinations", *(
        f"{inclination(cam_a,row[-1],[0,1,0]):.9f}" for row in stations))


verify_mount()
verify_door()
verify_gauge()
print("K-01 witness passed: mount datum, four corners, 16 Door surveys, dual-chart inverse and Station 26")
