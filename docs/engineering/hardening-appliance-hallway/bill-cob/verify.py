"""Independent finite comparison of the filed synthetic readbacks. No Motor writes."""

import hashlib
import json
from pathlib import Path
from itertools import combinations
import numpy as np

root = Path(__file__).resolve().parent
load = lambda name: json.loads((root / name).read_text())
d = load("native.json")
cams = load("../bill-cr139/native.json")
previous = load("../bill-cr136/ledger.json")
A = np.asarray
norm = np.linalg.norm
unit = lambda v: v / norm(v)
eps = 1e-9
errors = []


def eq(x, y, tol=eps):
    r = abs(A(x) - A(y)).max()
    assert r < tol, (x, y, r)
    errors.append(r)


R = A(d["chart"]["basis"])
shift = d["chart"]["table"] - A(d["chart"]["native"]) @ R
sign = lambda x: A(x) @ R + shift
back = lambda x: (A(x) - shift) @ R.T
eq(np.linalg.det(R), 1)
eq(R @ R.T, np.eye(3))


def frame(q):
    a, b, _, h = A(q)
    u, v = unit(b - a), unit(h - a)
    F = A([u, v, np.cross(u, v)])
    eq(F @ F.T, np.eye(3))
    eq(q[2], b + h - a)
    return F


def rotation(ax, deg):
    x, y, z = unit(A(ax))
    K = A([[0, -z, y], [z, 0, -x], [-y, x, 0]])
    r = np.radians(deg)
    return np.eye(3) + np.sin(r) * K + (1 - np.cos(r)) * K @ K


def cut(q, a, b):
    """Finite directed segment versus ordered planar parallelogram."""
    x, y, _, w = A(q)
    n = frame(q)[2]
    v = A(b) - a
    den = v @ n
    if abs(den) < eps:
        return dict(kind="coplanar" if abs((x - a) @ n) < eps else "parallel")
    t = (x - a) @ n / den
    p = a + t * v
    uv = A([(p - x) @ e / (e @ e) for e in [y - x, w - x]])
    kind = (
        "outside_segment"
        if not -eps <= t <= 1 + eps
        else ("hit" if max(abs(uv - 0.5)) <= 0.5 + eps else "outside_section")
    )
    return dict(kind=kind, t=t, uv=uv, point=p, dot=den / norm(v))


def passage(path, q):
    seg = [cut(q, a, b) for a, b in zip(path, path[1:])]
    return dict(segments=seg, hits=[i for i, r in enumerate(seg) if r["kind"] == "hit"])


def material(s):
    a, b = [s["views"][k] for k in "AB"]
    ac, bc = a["collar"], b["collar"]
    F = A(s["plane"]["basis"])
    P = A(s["plane"]["center"])
    eq(a["receiver"]["corners"][:2], a["receiver"]["second_xt"])
    eq(frame(a["receiver"]["corners"]), F)
    for k in ["xtToXt", "xtTowardYt", "ytTowardYt", "ytToXt"]:
        eq(back(bc[k]), ac[k])
    x, xt = A(ac["xtToXt"])
    pin, y = A(ac["xtTowardYt"])
    terminal, second = A(ac["ytTowardYt"])
    eq(x, pin)
    eq(y - x, second - terminal)
    eq([y, x], ac["ytToXt"])
    eq([xt - x, y - x], 6 * F[:2])
    eq(terminal, ac["pinning"]["terminal"])
    eq(ac["crossing"]["twoTowardThree"], ac["crossing"]["threeTowardTwo"][::-1])
    eq(a["standing"]["displacement"] @ R, b["standing"]["displacement"])
    eq(sign(a["standing"]["from"]), b["standing"]["from"])
    eq(A(a["standing"]["displacement"]) @ d["axes"]["up"], a["standing"]["up_by"])
    eq(A(a["standing"]["displacement"]) @ d["axes"]["out"], a["standing"]["out_by"])
    ledger = s["marks"]
    assert ledger["source"] == s["file"]
    ordered = ledger["marks"]
    assert [m["address"] for m in ordered] == list(range(1, len(ordered) + 1))
    assert len(set(m["identity"] for m in ordered)) == ledger["count"]
    assert (
        hashlib.sha256("".join(m["mark"] for m in ordered).encode()).hexdigest()
        == s["revision"]
    )
    c, e = a["cob"], b["cob"]
    if c:
        for k in (
            "two",
            "three",
            "crossing",
            "four",
            "rise",
            "division",
            "head",
            "tail",
            "pin",
            "reference",
            "seventh",
            "second_xt",
            "yt_toward_yt",
        ):
            eq(sign(c[k]), e[k])
        eq(c["head"], s["head"]["projected"]["point"])
        eq(c["tail"], s["tail"])
        eq(c["pin"], s["pinning"])
        eq(c["seventh"], s["replay"]["carried"])
        eq(c["seventh"], a["held"]["seventh"])
        assert (
            c["phase"] == s["phase"] and c["mounting"] is None and c["release"] is None
        )
        assert c["turn"] == s["index"] and c["opening"] == ac["openedAt"]
        assert c["following"]["extents"] == [1.5, 1.5]
        eq(A(c["rise"])[1] - c["rise"][0], d["axes"]["up"])
        origin = s["road"]["fromFrame"]
        eq(
            c["division"],
            A(origin["center"]) + np.outer([-0.5, 0, 0.5], origin["basis"][1]),
        )
        for key, p in [
            ("fifth", d["geom"]["fifth"]),
            ("second_yt", second),
            ("tip", c["following"]["tip"]),
        ]:
            if p is not None:
                eq(P + A(c["plane"][key]) @ F, p)
                eq(c["plane"][key], e["plane"][key])
        assert c["inverse"] < eps
    cup = ac["cupToCollar"]
    G, H = A(cup["cupBasis"]), A(cup["collarBasis"])
    q, o = A(cup["collar"]), A(cup["cup"])
    Q = H.T @ G
    eq(Q.T @ Q, np.eye(3))
    eq(np.linalg.det(Q), 1)
    received = A(cup["transported"])
    recovered = o + (received - q) @ Q
    eq(recovered, cup["purchases"])
    eq(q + (recovered - o) @ Q.T, received)
    eq(sign(received), bc["cupToCollar"]["transported"])
    valve = ac["valve"]
    eq(q + A(valve["collarCoordinates"]) @ H, valve["section"])
    eq(sign(valve["section"]), bc["valve"]["section"])
    route = d["route"]
    pos = cut(valve["section"], route["origin"], route["toward"])
    assert pos["kind"] == "hit" and valve["matchedAttachment"] is None
    eq(pos["point"], [3.18, 1.19, -3.02])
    assert cut(received, route["origin"], route["toward"])["kind"] == "parallel"
    if len(s["road"]["path"]) > 1:
        tail = cut(a["receiver"]["corners"], *s["road"]["path"][-2:])
        assert tail["kind"] == "hit"
        eq(tail["point"], P)
    else:
        assert s["finite"]["standing"] == "refused finite contact"
        tail = dict(kind="no directed segment")
    return dict(
        material=s["material"],
        term=s["revision"],
        turn=s["index"],
        pocket=s["pocket"],
        opening=ac["openedAt"],
        phase=s["phase"],
        road=s["road"]["registration"],
        tail=tail,
        secondYT=second,
        offset=terminal - x,
        COB=bool(c),
        cup_to_collar=Q,
        recovered_purchases=recovered,
        native_valve=pos,
        rail_valve=passage(s["road"]["path"], valve["section"]),
        rail_collar=passage(s["road"]["path"], received),
    )


def horns():
    source = d["horn"]["source"]
    sender = d["stages"]["first"]
    assert source["file"] == {k: sender[k] for k in ("material", "revision")} | {
        "turn": sender["index"]
    }
    eq(source["senderTail"], sender["views"]["A"]["cob"]["yt_toward_yt"])
    out = []
    for step in d["horn"]["steps"]:
        h, s = step["horn"], step["reading"]
        row = material(s)
        assert not row["COB"] and s["pocket"].endswith("/01")
        assert h["source"]["file"] == source["file"] and h["turn"] == s["index"]
        for k in ["basis", "center"]:
            eq(h["aperture"][k], s["plane"][k])
        F, G = A(source["basis"]), A(s["plane"]["basis"])
        T = G.T @ F
        k = abs(step["station"])
        assert h["tail"]["address"][1:] == [s["index"], s["pocket"], k]
        anchor = A(source["trace"][k])
        pin = A(h["tail"]["pin"])
        eq(pin, s["plane"]["center"])
        eq(pin, h["path"][k])
        for key, original in [("path", "trace"), ("sections", "sections")]:
            inverse = (A(h[key]) - pin) @ T + anchor
            eq(inverse, source[original])
            eq((inverse - anchor) @ T.T + pin, h[key])
        depth = (A(h["path"])[[k - 1, k + 1]] - pin) @ G[2]
        eq(depth, h["tail"]["neighborDepths"])
        assert depth[0] < 0 < depth[1]
        assert norm(A(h["eye"]["intersection"]) - pin) > eps
        ca = s["views"]["A"]["collar"]
        cloth = ca["cupToCollar"]
        fold = h["collar"]
        eq(fold["prospective"], cloth["transported"])
        rot = rotation(fold["axis"], fold["signedDegrees"])
        q = A(cloth["collar"])
        eq(q + (A(fold["prospective"]) - q) @ rot, fold["preceding"])
        row.update(
            station=step["station"],
            source_anchor=anchor,
            receiver_pin=pin,
            transport=T,
            depths=depth,
            ordered=h["valveCollar"]["ordered"],
        )
        for name, section in [
            ("valve", ca["valve"]["section"]),
            ("collar", cloth["transported"]),
        ]:
            row[name] = passage(h["path"], section)
            assert row[name]["hits"] == h["valveCollar"][name + "Entries"] == []
        assert not row["ordered"]
        out.append(row)
    return out


def clip(rows):
    """Intersect [0,1] with affine half-spaces given at both ends."""
    lo, hi = 0.0, 1.0
    for a, b in rows:
        if max(a, b) < -eps:
            return None
        if min(a, b) < -eps:
            t = a / (a - b)
            if a < 0:
                lo = max(lo, t)
            else:
                hi = min(hi, t)
    return [lo, hi] if lo <= hi + eps else None


def through(eye, ends, square):
    """Parameter range where the finite square lies between the eye and target."""
    u, v, n = frame(square)
    a, b, _, h = A(square)
    den = (ends - eye) @ n
    t = (a - eye) @ n
    if abs(t) < eps:
        return None
    den = den * np.sign(t)
    t = abs(t)
    bounds = [den - t]
    for edge in (b - a, h - a):
        # Multiply homogeneous coordinates by the positive denominator.
        val = ((eye - a) @ edge) * den + t * ((ends - eye) @ edge)
        bounds.extend([val, edge @ edge * den - val])
    return clip(bounds)


def under(ends, eye, room, origin):
    # Parallel comparison to the opening, followed by central projection
    # through the same finite opening. Neither is a camera appointment.
    F = frame(room["face"])
    u, v, n = F
    local = (ends - origin) @ F.T
    eq(local @ F + origin, ends)
    eq((sign(ends) - sign(origin)) @ (F @ R).T, local)
    a, b, c, h = A(room["face"])
    sep = (ends - a) @ n
    near = (ends - a) @ F[:2].T
    sizes = A([norm(b - a), norm(h - a)])
    ortho = clip([*near.T, *(sizes - near).T])
    x, y, z = ((ends - eye) @ F.T).T
    cone = clip(
        [
            z,
            0.42 * z - 4.6 * x,
            0.42 * z + 4.6 * x,
            0.42 * z - 4.6 * y,
            1.63 * z + 4.6 * y,
        ]
    )
    # Exact finite wall interception along E to each line point.
    # Wall line p + v*e in XZ. E+t*(point-E) meets it at t=num/den.
    shadow = []
    for i, wall in enumerate(room["walls"]):
        for j, (p, q) in enumerate(zip(A(wall[:2]), A(wall[1:3]))):
            e = q - p
            w = p - eye
            det = lambda a, b: a[..., 0] * b[..., 2] - a[..., 2] * b[..., 0]
            num = det(w, e)
            if abs(num) < eps:
                continue  # radial origin wall has no isolated positive crossing
            signum = np.sign(num)
            num = abs(num)
            den = signum * det(ends - eye, e)
            across = signum * det(w, ends - eye)
            height = eye[1] * den + num * (ends - eye)[:, 1]
            part = clip([den - num, across, den - across, height, 2.05 * den - height])
            if part is not None:
                shadow.append(dict(wall=i, panel=j, interval=part))
    p0, p1 = local[:, :2]
    orient = p0[0] * p1[1] - p0[1] * p1[0]
    return dict(
        local=local,
        signed_depth=sep,
        door=cut(room["face"], *ends),
        parallel=ortho,
        eye_cone=cone,
        wall_shadow=shadow,
        signed_area2=orient,
        directed_cosine=unit(ends[1] - ends[0]) @ n,
    )


def camera():
    c = d["stages"]["retained"]["views"]["A"]["cob"]
    sections = {k: A(c[k]) for k in ("four", "reference", "seventh")}
    sections["source_seventh"] = A(d["stages"]["retained"]["replay"]["source"])
    # Earlier comparison retained in each owner's native coordinates. A reciprocal
    # re-chart is performed on every square and does not create a second owner.
    for side in previous["sides"]:
        for surface in ("screen", "seventh"):
            label = f'CR136_{side["owner"]}{side["turn"]}_{surface}'
            sections[label] = A(side[surface]["vertices"])
    circuits = {}
    for name, q in sections.items():
        F = frame(q)
        eq(norm(q[1] - q[0]), 4)
        eq(norm(q[3] - q[0]), 4)
        eq(q[[0, 2]].mean(0), q[[3, 1]].mean(0))
        eq(frame(sign(q)), F @ R)
        circuits[name] = dict(corners=q, basis=F, signed=sign(q), center=q.mean(0))
    E = A(cams["eye"])
    rows = []
    for r, prior in zip(cams["rooms"], previous["bearings"], strict=True):
        assert r["id"] == prior["id"]
        eq(r["face"], prior["va"]["vertices"])
        eq(sign(r["face"]), prior["vb"]["vertices"])
        u, v, n = frame(r["face"])
        eq(n, r["aligned"]["basis"]["reading"])
        eq(u, r["aligned"]["basis"]["transverse"])
        eq(r["first"], E + 1.5 * n)
        eq(r["arrival"]["origin"], E + 3 * n)
        eq(A(r["face"]).mean(0), E + 4.6 * n - 0.605 * v)
        eq(r["degrees"], np.degrees(np.arctan2(n[0], n[2])))
        for line, i, j in [
            ("01", 0, 1),
            ("12", 1, 2),
            ("23", 2, 3),
            ("30", 3, 0),
            ("A", 0, 2),
            ("B", 3, 1),
        ]:
            readings = {}
            for name, q in sections.items():
                ends = q[[i, j]]
                eq(norm(ends[1] - ends[0]), 4 * np.sqrt(2 if line in ("A", "B") else 1))
                eq(back(sign(ends)), ends)
                eq((sign(ends[1]) - sign(ends[0])) @ R.T, ends[1] - ends[0])
                row = under(ends, E, r, A(r["first"]))
                reverse = cut(r["face"], *ends[::-1])
                direct = row["door"]
                assert direct["kind"] == reverse["kind"]
                if "point" in direct:
                    eq(direct["point"], reverse["point"])
                    eq(direct["t"] + reverse["t"], 1)
                    row["reverse_t"] = reverse["t"]
                row["through_door"] = through(E, ends, r["face"])
                row["light_through_door"] = through(A(cams["light"]), ends, r["face"])
                opposite = {"reference": "seventh", "seventh": "reference"}.get(name)
                if opposite:
                    row["other_square_intervenes"] = through(
                        E, ends, sections[opposite]
                    )
                    if direct["kind"] == "hit":
                        row["eye_to_hit"] = cut(sections[opposite], E, direct["point"])
                row["normal_cosine"] = frame(q)[2] @ n
                # Conditioned E+tN. Plane hit is a line hit only on this segment.
                hit = cut(q, E, E + n)
                if "point" in hit:
                    D = ends[1] - ends[0]
                    t = (hit["point"] - ends[0]) @ D / (D @ D)
                    error = norm(hit["point"] - ends[0] - t * D)
                    row["aim"] = dict(
                        depth=hit["t"],
                        line_parameter=t,
                        line_gap=error,
                        on_line=bool(
                            error < eps and -eps <= t <= 1 + eps and hit["t"] > eps
                        ),
                    )
                else:
                    row["aim"] = hit
                readings[name] = row
            if line == "B":
                for name, q in sections.items():
                    area2 = sum(
                        r["sections"][name]["signed_area2"] for r in rows[-5:-1]
                    )
                    eq(area2 / 2, 16 * readings[name]["normal_cosine"])
            rows.append(
                dict(door=r["id"], line=line, indices=[i, j], sections=readings)
            )
    assert len(rows) == 48 and len({r["door"] for r in rows}) == 8
    counts = {}
    for name in sections:
        rs = [r["sections"][name] for r in rows]
        counts[name] = dict(
            nonparallel=sum("t" in r["door"] for r in rs),
            on_segment=sum(r["door"]["kind"] in ("hit", "outside_section") for r in rs),
            through_door=sum(r["through_door"] is not None for r in rs),
            door=sum(r["door"]["kind"] == "hit" for r in rs),
            parallel=sum(r["parallel"] is not None for r in rs),
            cone=sum(r["eye_cone"] is not None for r in rs),
            walls=sum(bool(r["wall_shadow"]) for r in rs),
            aimed=sum(r["aim"].get("on_line", False) for r in rs),
        )
    frames = [
        {
            k: r[k]
            for k in (
                "id",
                "degrees",
                "first",
                "threshold",
                "face",
                "aligned",
                "arrival",
                "return",
                "retained_eye",
                "conditional",
            )
        }
        for r in cams["rooms"]
    ]
    return dict(
        prior=[
            {k: s[k] for k in ("owner", "phase", "turn", "chart")}
            for s in previous["sides"]
        ],
        rooms=frames,
        eye=E,
        light=cams["light"],
        sections=circuits,
        rows=rows,
        counts=counts,
    )


def sweep(f):
    seq, fit = f["seq"], f["fit"]
    n = seq["trial_neighbour"]
    carriers = fit["carriers"]
    m = A(carriers[f["which"]]["section"]).reshape(-1, 3)
    k = "first" if f["which"] == "second" else "second"
    fixed = A(carriers[k]["section"]).reshape(-1, 3) + n["offset"]
    F = A(fit["basis"])
    up = F[0]
    flat = (m - fit["a"]) @ F.T
    margins = A(fit["inside"]) / 2 - abs(flat[:, 1:]).max(axis=0)
    eq(margins, seq["sweep"]["bore_margins"])
    assert (
        margins.min() > 0
        and seq["installed_support"] is None
        and n["installed_clear"] is None
    )
    assert seq["cob"]["release"] is None and seq["receipt"] is None
    eq(seq["cob"]["retained"]["seventh"], d["stages"]["retained"]["replay"]["carried"])
    lo, hi = seq["sweep"]["travel"]
    # Independent convex-hull SAT. All triplet normals and edge-pair cross products.
    edges = lambda p: A([a - b for a, b in combinations(p, 2)])
    normals = lambda p: [np.cross(b - a, c - a) for a, b, c in combinations(p, 3)]
    axes = np.vstack(
        [
            normals(m),
            normals(fixed),
            np.cross(edges(m)[:, None, :], edges(fixed)).reshape(-1, 3),
        ]
    )
    axes = axes[norm(axes, axis=1) > eps]
    axes /= norm(axes, axis=1)[:, None]
    x, y = axes @ m.T, axes @ fixed.T
    travel = np.outer(axes @ up, [lo, hi])
    low, high = y.min(1) - x.max(1), y.max(1) - x.min(1)
    interval = clip(np.vstack([travel - low[:, None], high[:, None] - travel]))
    if interval is None:
        assert n["translation_clear"] and seq["arrangement"] == "alongside"
    else:
        interval = lo + (hi - lo) * A(interval)
        eq(interval, n["contact_interval"], 2e-8)
        assert seq["arrangement"] == "within"
    return dict(
        which=f["which"],
        relation=seq["arrangement"],
        contact=interval,
        margins=margins,
        degrees=seq["cob"]["following"]["degrees"],
        travel=[lo, hi],
    )


def hips():
    x, y = d["poses"]["A"]
    center = A(x["sacral"])
    eq(center, y["sacral"])
    Q = rotation(x["axis"], y["degrees"])
    rows = []
    for k, other in [("left", "right"), ("right", "left")]:
        a, b = A(x["hips"][k]), A(x["hips"][other])
        moved = center + Q @ (a - center)
        eq(moved, y["hips"][k])
        eq(center + Q.T @ (moved - center), a)
        eq(sign(moved), d["poses"]["B"][1]["hips"][k])
        eq(norm(moved - y["hips"][other]), 0.35)
        assert abs(norm(moved - b) - 0.35) > eps
        rows.append(
            dict(
                selected=k,
                retained=b,
                from_point=a,
                to_point=moved,
                span=norm(moved - b),
                signed=sign([moved, b]),
                event=None,
            )
        )
    return rows


def registration():
    pivot = load("../bill-cr136/axis.json")["pivots"]
    witness = load(
        "../../../architecture/inspectioning/one-working-machine/operating-witness.json"
    )
    ribbon = witness["assembly"]["ribbon"] + witness["route"]["ribbon"][1:]
    assert len(ribbon) == 85
    source, target = ribbon[65:67]
    x = A(source["vertices"]) - source["point"]
    y = A(target["vertices"]) - target["point"]
    u, v = pivot["upper"], pivot["lower"]
    rail = []
    for angle in [u["step"], 90]:
        Q = rotation(u["axis"], angle)
        T = rotation(Q @ v["axis"], v["step"]) @ Q
        eq((x @ T.T) @ T, x)
        residual = norm(x @ T.T - y, axis=1)
        eq(residual, norm((x @ T.T - y) @ R, axis=1))
        rail.append(dict(angle=angle, errors=residual, maximum=residual.max()))
    eq([r["maximum"] for r in rail], [0.115497606, 0.092736185])
    scans = [k for k in cams["charts"]["A"]["scans"] if k["available"]]
    assert [k["station"] for k in scans] == [5]
    eq(scans[0]["camera"], [6, 6, -2])
    # Ordered square-to-square isometry at this retained phase only.
    c = d["stages"]["retained"]["views"]["A"]["cob"]
    a, b = A(c["reference"]), A(c["seventh"])
    F, G = frame(a), frame(b)
    center = a.mean(0)
    eq(center, b.mean(0))
    eq(F[0], G[0])
    Q = G.T @ F
    eq(center + (a - center) @ Q.T, b)
    eq(center + (b - center) @ Q, a)
    eq(a[[0, 3]].mean(0), b[[0, 3]].mean(0))
    eq(a[[1, 2]].mean(0), b[[1, 2]].mean(0))
    angle = np.degrees(np.arctan2(np.cross(F[1], G[1]) @ F[0], F[1] @ G[1]))
    eq(rotation(F[0], angle), Q)
    cup = d["stages"]["retained"]["views"]["A"]["collar"]["cupToCollar"]
    cloth = A(cup["transported"])
    gram = lambda q: (q[[1, 3]] - q[0]) @ (q[[1, 3]] - q[0]).T
    eq(gram(a), gram(b))
    eq(gram(cloth), np.diag([0.9216, 0.0484]))
    eq(gram(a), 16 * np.eye(2))
    eq(back(d["half"]["b"]), d["half"]["a"])
    eq(d["half"]["extent"], -0.5)
    for p in d["points"]:
        eq(norm(A(p["tip"]) - p["cob"]), 0.5)
    trial = d["pivot"]["views"]["A"]["cob"]
    eq(trial["seventh"], b)
    eq(trial["following"]["fifth"], c["following"]["fifth"])
    flat, tilted = [k["following"] for k in (c, trial)]
    eq(flat["pivot"], tilted["pivot"])
    eq(
        norm(A(flat["table"]) - flat["pivot"], axis=1),
        norm(A(tilted["table"]) - flat["pivot"], axis=1),
    )
    points = A([trial["plane"][k] for k in ("second_yt", "fifth", "tip")])
    return dict(
        rail=rail,
        camera=scans[0],
        rotation=Q,
        angle=angle,
        edge_offsets=b[:2] - a[:2],
        squared_gram=gram(b),
        cloth_gram=gram(cloth),
        points=points,
        distances=norm(points - np.roll(points, -1, axis=0), axis=1),
    )


def main():
    history = load("story.json")
    for k, course in history.items():
        assert course["actual"] is False and course["receipt"] is None
        assert [r["frame"] for r in course["stages"]] == [0, 0, 0, 0, 1]
        assert all(v["qualified"] == 0 for v in course["altered"].values())
    bound = d["room"][2]["bound"]
    assert (
        bound["same_consume_record"]
        and bound["admitted"] == d["room"][2]["admission"]["pending"]
    )
    assert (
        bound["whole"]["completed"][0]["turn"] == 3 and not bound["plain"]["completed"]
    )
    eq(bound["whole"]["floor"], bound["plain"]["ceiling"])
    for f in bound["fits"]:
        assert f["from"] == f["retained"] == 2 and f["release"] is None
        eq(f["fifth"], d["geom"]["fifth"])
    eq(bound["following"]["degrees"], 30)
    for row in d["room"]:
        assert row["confirmation"] is None and row["mounted"] is None
        assert row["admission"]["pending"] in row["consumed"]
    for row in d["station"]:
        assert (
            row["single"]["result"] == "unbutton" and row["through"]["result"] is None
        )
    out = dict(
        registration=registration(),
        camera=camera(),
        hips=hips(),
        horn=horns(),
        sweep=[sweep(x) for k in ["fits", "pivot_fits"] for x in d[k]],
        course={k: material(s) for k, s in dict(d["stages"], pivot=d["pivot"]).items()},
    )
    out.update(max_residual=max(errors), checks=len(errors))
    print(out["camera"]["counts"], out["checks"], out["max_residual"])
    (root / "matrix.json").write_text(
        json.dumps(out, default=lambda x: x.tolist(), allow_nan=False, indent=2) + "\n"
    )


if __name__ == "__main__":
    main()
