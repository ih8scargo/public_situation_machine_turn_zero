"""Generate the independent signed PRETEND surfaces, witnesses and section plate."""

from dataclasses import dataclass
from html import escape
from itertools import pairwise
from math import atan2, cos, degrees, dist, radians, sin, sqrt
from pathlib import Path
import argparse
import json


def add(a, b):
    return tuple(x + y for x, y in zip(a, b))


def sub(a, b):
    return tuple(x - y for x, y in zip(a, b))


def scale(a, s):
    return tuple(x * s for x in a)


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def cross(a, b):
    x, y, z = a
    i, j, k = b
    return (y * k - z * j, z * i - x * k, x * j - y * i)


def unit(v):
    return scale(v, 1 / sqrt(dot(v, v)))


def to_b(p):
    x, y, z = p
    return (x + 3, z + 5.02, 0.4 - y)


def from_b(p):
    x, y, z = p
    return (x - 3, 0.4 - z, y - 5.02)


def vector_b(v):
    x, y, z = v
    return (x, z, -y)


def rounded(value):
    if isinstance(value, dict):
        return {key: rounded(item) for key, item in value.items()}
    if isinstance(value, (list, tuple)):
        return [rounded(item) for item in value]
    if isinstance(value, float):
        return round(value, 12)
    return value


@dataclass(frozen=True)
class Leaf:
    start: tuple
    end: tuple
    bow: float
    narrow: float
    wide: float
    height: float

    def section(self, t, hand=1, twist=0):
        """Return named edges and an oriented cross-section in the appointed direction."""
        derivative = add(sub(self.end, self.start), (hand * self.bow * (1 - 2 * t), 0, 0))
        center = add(add(self.start, scale(sub(self.end, self.start), t)),
                     (hand * self.bow * t * (1 - t), 0, 0))
        tangent = unit(derivative)
        across = unit(cross((0, 1, 0), tangent))
        up = cross(tangent, across)
        rotated = add(scale(across, cos(twist)), scale(up, sin(twist)))
        section_up = cross(tangent, rotated)
        width = self.narrow + t * (self.wide - self.narrow)
        left = add(center, scale(rotated, -width / 2))
        right = add(center, scale(rotated, width / 2))
        corners = [add(edge, scale(section_up, vertical * self.height / 2))
                   for edge, vertical in [(left, -1), (right, -1), (right, 1), (left, 1)]]
        return dict(t=t, center=center, tangent=tangent, across=rotated, up=section_up,
                    left=left, right=right, width=width, height=self.height, corners=corners)


def reciprocal(section):
    """Transport every point and vector into B, preserving the original edge identities."""
    result = dict(section)
    for key in ("center", "left", "right"):
        result[key] = to_b(section[key])
    for key in ("tangent", "across", "up"):
        result[key] = vector_b(section[key])
    result["corners"] = [to_b(point) for point in section["corners"]]
    return result


def plane_contact(origin, direction, z):
    s = (z - origin[2]) / direction[2]
    return add(origin, scale(direction, s))


def aperture_check(section, slit):
    """Intersect all four corner rays with both faces of the same finite trial."""
    x, y, z = slit["center"]
    width, height, depth = (slit[key] for key in ("width", "height", "depth"))
    result = []
    for plane in (z + depth / 2, z - depth / 2):
        cuts = [plane_contact(point, section["tangent"], plane) for point in section["corners"]]
        clearance = min(min(width / 2 - abs(cx - x), height / 2 - abs(cy - y))
                        for cx, cy, _ in cuts)
        result.append(dict(z=plane, cuts=cuts, signed_clearance=clearance))
    return result


def surface_sections(leaf, hand):
    """Sample the signed surface and check the seam orientation as it is traversed."""
    s = [leaf.section(index / 40, hand) for index in range(41)]
    b = [reciprocal(section) for section in s]
    inverse_error = max(dist(a, from_b(c)) for sa, sb in zip(s, b)
                        for a, c in zip(sa["corners"], sb["corners"]))
    assert inverse_error < 1e-10
    assert all(dot(cross(row["across"], row["up"]), row["tangent"]) > 1 - 1e-12
               for row in s + b)
    assert all(right["width"] > left["width"] for left, right in pairwise(s))
    sweep = sum(dist(a["center"], b["center"]) for a, b in pairwise(s))
    chord = dist(leaf.start, leaf.end)
    assert sweep > chord

    d = abs(leaf.end[2] - leaf.start[2])
    # With constant dz/dt, plan curvature is at most 2|bow| / d².
    offset_bound = leaf.wide * abs(leaf.bow) / (d * d)
    assert offset_bound < 1
    for edge in ("left", "right"):
        assert all((right[edge][2] - left[edge][2]) * (leaf.end[2] - leaf.start[2]) > 0
                   for left, right in pairwise(s))
    return dict(A=s, B=b, inverse_max_corner_error=inverse_error,
                sampled_developed_extent=sweep, endpoint_chord=chord,
                planar_offset_curvature_bound=offset_bound)


def ordered_material(browser, pair, yaw, selected):
    build = browser["build"]
    actual = browser["result"]
    phases = actual["trace"]
    assert [phase["turn"] for phase in phases] == [0, 0, 0, 1, 1, 1, 1]
    assert {phase["markCount"] for phase in phases} == {31}
    marked = actual["marks"]
    auth = phases[4]["addressRows"]
    assert [row["address"] for row in auth] == list(range(1, 32))
    assert all(phase["term"] == marked["revision"] for phase in phases)
    identities = [(row["address"], row["identity"], row["glyph"]) for row in auth]
    assert identities == [(row["address"], row["identity"], row["mark"]) for row in marked["marks"]]
    assert len({row["identity"] for row in auth}) == 31
    assert auth[0]["glyph"] == auth[11]["glyph"] == "A"
    assert auth[0]["identity"] != auth[11]["identity"]
    assert auth[0]["predecessor"] is None and auth[-1]["successor"] is None
    assert auth[0]["authored_head"] and auth[0]["position"] is not None
    assert all(row["position"] is None for row in auth[1:])
    assert all(row["transverse_letter_orientation"] is None for row in auth)
    assert browser["otherOwnerRemainedAtEnteringStanding"]
    assert selected["build"] == build and selected["term"] == marked["revision"]
    assert selected["chartFirst"] == "B"
    assert selected["reciprocalDebit"] == 0 and selected["exactReturnAndReload"]
    assert [row["address"] for row in selected["rows"]] == [1, 12, 16, 31]
    assert all(row["identity"] == auth[row["address"] - 1]["identity"] for row in selected["rows"])

    assert pair["build"] == yaw["build"] == build
    assert pair["independent"]["marks"]["count"] == 17
    assert pair["independent"]["marks"]["revision"] != marked["revision"]
    assert {row["marks"] for row in yaw["retained"]} == {17, 31}
    assert all(row["incrementalDebit"] == 0 and row["sameFileTermLetterAndBudget"]
               and row["exactReturnAndReload"] for row in yaw["retained"])
    assert {row["first"] for row in yaw["witnesses"]} == {"A", "B"}
    assert all(row["exactReturn"] and row["ordinaryStateUnchanged"]
               for row in yaw["witnesses"])
    return dict(selected=auth[0], ordered_reservation=auth, ordinary_selections=selected,
                repeated_A_addresses=[row["address"] for row in auth if row["glyph"] == "A"],
                authored_source=marked["source"], term=marked["revision"],
                phases=[{key: val for key, val in row.items() if key != "addressRows"} for row in phases],
                reciprocal_view=yaw["witnesses"], reciprocal_receipts=yaw["retained"],
                independent_17_term=pair["independent"]["marks"]["revision"],
                other_owner_unchanged=True, road=marked["road"], read_scope="Ordinary NINTH")


def section_at_z(curve, z):
    for a, b in pairwise(curve):
        if (a[2] - z) * (b[2] - z) <= 0 and a[2] != b[2]:
            return plane_contact(a, sub(b, a), z)
    raise ValueError(f"No bracketed crossing at z={z}")


def finite_margin(point, face):
    origin, right, _, top = face
    scores = []
    for edge in (sub(right, origin), sub(top, origin)):
        along = dot(sub(point, origin), unit(edge))
        scores.append(min(along, sqrt(dot(edge, edge)) - along))
    return min(scores)


def read_forward_construction(peer, native):
    """Reconstruct XXVI's filed forward geometry from the opposite end."""
    assert peer["executable"] == native["build"]
    returning = peer["leaves"]["returning"]
    issuing = peer["leaves"]["issuing"]
    reverse = list(reversed(returning["A"]))
    residual = max(dist(pa, from_b(pb)) for a, b in zip(reverse, reversed(returning["B"]))
                   for pa, pb in zip(a["corners"], b["corners"]))
    assert residual < 1e-10
    assert all(b["width"] < a["width"] for a, b in pairwise(reverse))
    root = reverse[-1]
    assert root["center"] == peer["slit"]["center"] == issuing["A"][0]["center"]
    assert root["center"] == peer["voicing_feeder"]["A"][-1]
    root_margin = min(finite_margin(point, peer["slit"]["A"]) for point in root["corners"])
    assert abs(root_margin - .06) < 1e-10
    slate = native["planes"]["slate"]
    z = slate[0][2]
    issuing_rows = issuing["A"]
    centerline = [row["center"] for row in issuing_rows]
    center = section_at_z(centerline, z)
    straight = plane_contact(centerline[0], sub(centerline[-1], centerline[0]), z)
    cuts = [section_at_z([row["corners"][i] for row in issuing_rows], z) for i in range(4)]
    margins = [finite_margin(cut, slate) for cut in cuts]
    assert sum(margin < 0 for margin in margins) == 2
    assert finite_margin(center, slate) > 0 > finite_margin(straight, slate)
    assert abs(min(margins) + .310110453) < 1e-9
    return dict(commit="bee77627c04c47a46db7e36579b541c666ab0d34",
                endpoints=[reverse[0]["center"], root["center"]],
                widths=[reverse[0]["width"], root["width"]],
                B_to_A_corner_residual=residual, reverse_root_margin=root_margin,
                common_trial_throat=root["center"], keyboard_center_sample_cut=center,
                keyboard_center_sample_margin=finite_margin(center, slate),
                keyboard_chord_cut=straight, keyboard_chord_margin=finite_margin(straight, slate),
                keyboard_rail_cuts=cuts, keyboard_rail_margins=margins,
                exact_bodily_mount=peer["native"]["exact_mounted_voicing_origin"])


def read_native_increment(candidate, browser):
    build = "43037f322c4c7b1529bfc7cec62959cc84a07ff5"
    assert browser["build"] == build
    a, b = candidate["A"], candidate["B"]
    r = a["hands"]["directed"]["returning"]
    rb = b["hands"]["directed"]["returning"]
    backward = list(reversed(r["stations"]))
    mate = list(reversed(rb["stations"]))
    error = max(dist(pa, from_b(pb)) for u, v in zip(backward, mate)
                for pa, pb in zip(u["section"], v["section"]))
    assert error < 1e-10
    assert all(v["width"] < u["width"] for u, v in pairwise(backward))
    forward = r["finite"]["slit"]["center"][0]
    inverse = r["reverse_finite"]["slit"]["center"][0]
    assert dist(forward["point"], inverse["point"]) < 1e-10
    assert abs(forward["signed"] + inverse["signed"]) < 1e-10
    slab = a["hands"]["directed"]["issuing"]["finite"]["slate"]
    assert slab["center"][0]["inside"]
    assert [bool(track) for track in slab["four_corner_tracks"]] == [False, True, True, False]
    assert slab["sampled_edge_clearance"] is None
    assert a["physical_transfer"] is a["physical_twist"] is None
    assert all(row["leaves"] and row["exactReturnAndReload"] and row["incrementalDebit"] == 0
               for row in browser["retained"])
    return dict(build=build, tested_as="Gobbs working increment", paired_corner_inverse=error,
                endpoints=[backward[0]["center"], backward[-1]["center"]],
                widths=[backward[0]["width"], backward[-1]["width"]],
                slit={"reference": a["references"]["slit"], "forward": forward, "inverse": inverse,
                      "sampled_margin": r["finite"]["slit"]["sampled_edge_clearance"]},
                keyboard_slate=slab, connected_selected_receipts=browser["retained"])


def construct(native, archived, material, peer):
    seat = tuple(native["points"]["seat"])
    mouth = tuple(native["points"]["mouth"])
    x, y, seat_z = seat
    slit = dict(center=(x, y + .55, -1.15), width=.42, height=1.36, depth=.12,
                status="PRETEND rectangular finite opening, independently adjustable")
    issuing = Leaf(mouth, (x + .30, 1.86, -1.35), 2.32, .12, .76, .055)
    returning = Leaf(slit["center"], (x - .30, 1.23, seat_z - .90), -2.72, .16, .88, .055)
    leaves = {name: {mode: surface_sections(leaf, sign) for mode, sign in
                     (("paired", 1), ("reflected_bow", -1))}
              for name, leaf in (("ISSUING FORTH", issuing), ("RETURNING", returning))}

    forward = leaves["RETURNING"]["paired"]["A"]
    reverse = [dict(row, tangent=scale(row["tangent"], -1), across=scale(row["across"], -1),
                    travel_left=row["right"], travel_right=row["left"])
               for row in reversed(forward)]
    assert all(b["width"] < a["width"] for a, b in pairwise(reverse))
    assert all(row["left"] == old["left"] and row["right"] == old["right"]
               and dot(row["tangent"], old["tangent"]) < -.99999
               for row, old in zip(reverse, reversed(forward)))

    middle = returning.section(.5)
    signed_width = dot(sub(middle["right"], middle["left"]), middle["across"])
    reversed_width = dot(sub(middle["left"], middle["right"]), middle["across"])
    collapsed = scale(add(middle["right"], middle["left"]), .5)
    assert signed_width > 0 and reversed_width < 0 and dist(collapsed, middle["center"]) < 1e-10
    twist = returning.section(.5, twist=radians(30))
    assert dist(middle["center"], twist["center"]) == 0
    assert dist(middle["right"], twist["right"]) > .1

    cuts = {}
    for mode, sign in (("paired", 1), ("reflected_bow", -1)):
        r = returning.section(0, sign)
        straight = returning.section(0, 0)
        test = aperture_check(r, slit)
        other = aperture_check(straight, slit)
        tilt = degrees(atan2(r["tangent"][0], -r["tangent"][2]))
        cuts[mode] = dict(incidence_degrees_from_normal=tilt, curved=test, chord=other,
                          signed_axis_shift_on_positive_face=
                          plane_contact(r["center"], r["tangent"], -1.09)[0] -
                          plane_contact(straight["center"], straight["tangent"], -1.09)[0])
    assert cuts["paired"]["signed_axis_shift_on_positive_face"] > 0
    assert cuts["reflected_bow"]["signed_axis_shift_on_positive_face"] < 0

    # Find the material profile at the A Seat's z plane, separately for all four edges.
    seat_cut = {}
    for mode, sign in (("paired", 1), ("reflected_bow", -1)):
        intersections = []
        for index in range(4):
            low, high = 0., 1.
            for _ in range(48):
                t = (low + high) / 2
                if returning.section(t, sign)["corners"][index][2] > seat_z:
                    low = t
                else:
                    high = t
            intersections.append(returning.section((low + high) / 2, sign)["corners"][index])
        seat_cut[mode] = dict(A=intersections, B=[to_b(p) for p in intersections])

    separation = dist(slit["center"], native["points"]["slate"])
    displacement = dist(seat, from_b(add(to_b(seat), (.25, 0, 0))))
    assert abs(displacement - .25) < 1e-10
    source = archived["independent_fixture_for_prepared_cage"]
    assert native["sections"]["selected_bodily_origin"] is None
    assert abs(native["sections"]["sample_min_cap_margin"] + .840109401) < 1e-9
    return dict(native=native, comparison_slit=slit, leaves=leaves, reverse_toward_here={
        "A": reverse, "B": [dict(reciprocal(row), travel_left=to_b(row["travel_left"]),
                                travel_right=to_b(row["travel_right"])) for row in reverse]},
        seat_section=seat_cut, same_slit_tangent_comparison=cuts, signed_controls=dict(
            crossed_edge_width=reversed_width, width_as_appointed=signed_width,
            crossing_continuity_collapses_at=middle["center"], seat_displacement_error=displacement,
            same_center_twist_degrees=30, twist_moves_right_edge=dist(twist["right"], middle["right"]),
            reciprocal_determinant=1, x_reflection_determinant=-1,
            ribbon_width=.040, opening_width=.015, ribbon_shortage=.025,
            trial_slit_to_native_slate_center_separation=separation,
            physical_loading_extent=None, mounted_support=None,
            gathering_reservation_to_narrowing=None, furnishing_reservation_to_widening=None),
        separate_prepared_N=dict(normal_separation=source["normal_separation"],
                                 bounded_shaft_minimum=source["bounded_shaft_minimum"],
                                 signed=source["exact_successor_signed_read"]),
        independent_archive_controls=archived["inherited_exact_controls"], material=material,
        independent_inverse_of_forward_construction=read_forward_construction(peer, native))


def plate(model):
    lines = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1120 930" role="img"'
             ' aria-labelledby="title desc">',
             '<title id="title">CR-164 · Two curved leaves TOWARD HERE</title>',
             '<desc id="desc">Plan and reciprocal plan, longitudinal elevation through the fixed'
             ' body datum, and transverse section at Seat. Solid curves are one PRETEND hand;'
             ' dashed curves retain the same endpoints with opposite bow. The center Slit is a'
             ' finite trial. Native Slate, Cage, Eye, Seat and Sacral are independent references.</desc>',
             '<rect width="1120" height="930" fill="#f5f3ed"/>',
             '<defs><marker id="arrow" viewBox="0 0 10 10" markerWidth="7" markerHeight="7"'
             ' refX="8" refY="5" orient="auto-start-reverse"><path d="M0 0L10 5L0 10z"'
             ' fill="#172733"/></marker></defs>',
             '<g font-family="system-ui,sans-serif" fill="#172733">']

    def label(x, y, value, size=14, weight=450, color="#172733"):
        lines.append(f'<text x="{x:.1f}" y="{y:.1f}" font-size="{size}" '
                     f'font-weight="{weight}" fill="{color}">{escape(value)}</text>')

    def shape(points, project, stroke, fill="none", width=2, dashed=False, close=False, arrow=False):
        coords = " ".join(f"{u:.2f},{v:.2f}" for u, v in map(project, points))
        kind = "polygon" if close else "polyline"
        dash = ' stroke-dasharray="7 6"' if dashed else ""
        marker = ' marker-end="url(#arrow)"' if arrow else ""
        lines.append(f'<{kind} points="{coords}" stroke="{stroke}" stroke-width="{width}"'
                     f' fill="{fill}" stroke-linejoin="round"{dash}{marker}/>')

    def panel(x, y, title, subtitle):
        lines.append(f'<rect x="{x}" y="{y}" width="521" height="354" rx="13"'
                     ' fill="#fffdf7" stroke="#d4d4c8"/>')
        label(x + 19, y + 31, title, 18, 680)
        label(x + 19, y + 53, subtitle, 13)

    def dot_label(p, project, value, dx=7, dy=-8):
        x, y = project(p)
        lines.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="3.5" fill="#172733"/>')
        label(x + dx, y + dy, value, 12)

    def swept(chart, project):
        for name, stroke, fill in (("ISSUING FORTH", "#086d67", "#c8e5db"),
                                    ("RETURNING", "#a93d2f", "#f0d1bc")):
            pair = model["leaves"][name]["paired"][chart]
            reflected = model["leaves"][name]["reflected_bow"][chart]
            shape([s["left"] for s in pair] + [s["right"] for s in reversed(pair)],
                  project, stroke, fill, close=True)
            shape([s["center"] for s in reflected], project, stroke, dashed=True)
            if name == "RETURNING":
                shape([s["center"] for s in pair[29:39]], project, "#172733", arrow=True)
                shape([s["center"] for s in model["reverse_toward_here"][chart][15:26]],
                      project, "#172733", dashed=True, arrow=True)
            else:
                shape([s["center"] for s in pair[15:26]], project, "#172733", arrow=True)

    native = model["native"]
    points = native["points"]
    slit = model["comparison_slit"]
    x, y, z = slit["center"]
    trial = [(x + u * slit["width"] / 2, y, z + v * slit["depth"] / 2)
             for u, v in [(-1, -1), (1, -1), (1, 1), (-1, 1)]]
    label(35, 49, "CR-164   Two curved leaves TOWARD HERE", 33, 700)
    label(36, 77, "Independent signed comparison with the fixed Seat · native references and PRETEND sections", 15)
    label(36, 108, "Teal  ISSUING FORTH", 14, 690, "#086d67")
    label(236, 108, "Rust  RETURNING", 14, 690, "#a93d2f")
    label(428, 108, "Solid arrows  appointed travel      Dashed arrow  reverse check      Dashed curves  alternative bow", 13)

    for chart, offset in (("A", 32), ("B", 569)):
        panel(offset, 130, f"{chart} · plan", "Native +X right · outward +Z in A / +Y in B up")
        if chart == "A":
            project = lambda p: (offset + 257 + (p[0] - 3) * 108, 427 - (p[2] + 3.9) * 77)
            transform = lambda p: p
        else:
            project = lambda p: (offset + 257 + (p[0] - 6) * 108, 427 - (p[1] - 1.12) * 77)
            transform = to_b
        shape([transform(p) for p in native["planes"]["slate"][:2]], project, "#47576e", width=4)
        shape([transform(p) for p in trial], project, "#795da8", "#efe5f6", close=True)
        swept(chart, project)
        shape([transform(p) for p in trial], project, "#795da8", close=True)
        for name, text, dx, dy in [("seat", "Seat", 10, 14), ("mouth", "Mouth", 11, -9),
                                    ("cage", "Cage cap", 7, -6), ("slate", "Slate", 13, -10)]:
            dot_label(transform(points[name]), project, text, dx, dy)
        dot_label(transform(slit["center"]), project, "Slit trial", -66, 24)
        label(offset + 19, 469, "Wide BEHIND at bottom · narrow THROUGH at top", 13)

    panel(32, 501, "A · longitudinal elevation", "Y up · Z out right · section heights shown with centerlines")
    longitudinal = lambda p: (99 + (p[2] + 4.25) * 125, 802 - p[1] * 59)
    for name, stroke in [("ISSUING FORTH", "#086d67"), ("RETURNING", "#a93d2f")]:
        stations = model["leaves"][name]["paired"]["A"]
        shape([s["corners"][0] for s in stations], longitudinal, stroke, width=1)
        shape([s["corners"][3] for s in stations], longitudinal, stroke, width=1)
        shape([s["center"] for s in stations], longitudinal, stroke)
    shape([(x, y - slit["height"] / 2, z), (x, y + slit["height"] / 2, z)],
          longitudinal, "#795da8", width=4, dashed=True)
    shape([native["planes"]["slate"][0], native["planes"]["slate"][-1]],
          longitudinal, "#47576e", width=4)
    shape([(3, 0, -3), (3, 3.2, -3)], longitudinal, "#788493", dashed=True)
    for name, text, dx, dy in [("seat", "Seat", 8, 12), ("sacral", "Sacral", -57, 8),
                                ("eye", "Eye", -32, -8), ("mouth", "Mouth", 8, -9),
                                ("slate", "Slate", 7, -9), ("center", "CENTER", 7, 14)]:
        dot_label(points[name], longitudinal, text, dx, dy)
    label(53, 835, "Slate stands upright in its own native plane. The Slit trial stands apart.", 12)

    panel(569, 501, "A · transverse cut at the Seat", "X right · Y up · Z = −3 · fixed plane through both trial hands")
    transverse = lambda p: (830 + (p[0] - 3) * 175, 806 - p[1] * 111)
    shape([(3, 0, -3), (3, 2, -3)], transverse, "#788493", dashed=True)
    shape(model["seat_section"]["paired"]["A"], transverse, "#a93d2f", "#f0d1bc", close=True)
    shape(model["seat_section"]["reflected_bow"]["A"], transverse, "#a93d2f",
          close=True, dashed=True)
    dot_label(points["eye"], transverse, "Eye")
    dot_label(points["seat"], transverse, "Seat", 7, 18)
    dot_label(points["center"], transverse, "CENTER")
    label(590, 835, "The alternative moves the cut across the fixed Seat datum.", 12)
    label(36, 892, "Slit dimensions and both surface hands are PRETEND. Actual bodily origin, support and loading are open.", 14, 600)
    lines.append("</g></svg>")
    return "\n".join(lines) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("native", "archive", "browser", "pair", "yaw", "selected", "peer",
                 "candidate", "candidate_browser", "output", "svg"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    native, archive, browser, pair, yaw, selected, peer = (
        json.loads(path.read_text()) for path in
        (args.native, args.archive, args.browser, args.pair, args.yaw, args.selected, args.peer)
    )
    assert archive["build"] == browser["build"] == native["build"]
    model = construct(native, archive, ordered_material(browser, pair, yaw, selected), peer)
    model["gobbs_native_increment"] = read_native_increment(
        json.loads(args.candidate.read_text()), json.loads(args.candidate_browser.read_text())
    )
    args.output.write_text(json.dumps(rounded(model), ensure_ascii=False, indent=2) + "\n")
    args.svg.write_text(plate(model))


if __name__ == "__main__":
    main()
