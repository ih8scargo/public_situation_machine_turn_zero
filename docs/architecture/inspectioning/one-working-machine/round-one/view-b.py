"""Replay the source-addressed CR-168 View B geometry and render its eight SVGs."""
import json
from math import cos, dist, hypot, pi, sin, sqrt
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from plate import BILL, ISO, STAGE_SEAL, X, Y, Z, Plate, add, box_edges, cross, dot, from_git, mul, sub
from squares import XY, XZ, ZY, chart, closed, reciprocal_window, plane_cut, unit

FOLDER = Path(__file__).parent
VIEW = "11643b9aa1a506ec9bdd71df797140e2bce7ad56"
SLIDE = "efaaca83778d9a988736d0c4b6ed8e0dd605b8d2"
VIEW_PATH = "docs/engineering/hardening-appliance-hallway/view-b-remainders/"
BELLOWS = "priv/grounding/twentieth/twentieth-c-relationings.json"


def read(file):
    return json.loads((FOLDER / file).read_text())


def ground_and_bearing(atlas, calibration, slide, old):
    points = atlas["native"]["frame"]
    native = calibration["sealed_native"]
    a, b = (native["collar"][side] for side in ("A", "B"))
    marks = native["chart_marks"]
    names = ("xtToXt", "xtTowardYt", "ytToXt", "ytTowardYt")
    directions = {}
    for name in names:
        registered = chart(a[name], marks)
        assert max(dist(p, q) for p, q in zip(registered["B"], b[name])) < 1e-10
        directions[name] = dict(registered, A=a[name], direction_A=unit(sub(a[name][1], a[name][0])),
                                extent=dist(*a[name]))
    assert a["ytToXt"] == a["xtTowardYt"][::-1]
    reverse = a["ytToXt"]
    ground = points["groundward"]
    cut = plane_cut(*reverse, ground, Y)
    back = plane_cut(*reverse[::-1], ground, Y)
    assert dist(cut["point"], ground) < 1e-10 and abs(cut["t"] + back["t"] - 1) < 1e-10
    things = atlas["native"]["things"]
    stock = things["seat-axle"]["shapes"][0]["points"]
    running_axis = [ground, points["seat"]]
    center = slide["monitorCircle"]["center"]
    normal_seed = slide["rays"]["normal"]
    monitor = slide["faces"]["monitor"]
    monitor_center = mul(add(monitor[0], monitor[2]), .5)
    monitor_to_axle = [ground[0], monitor_center[1], ground[2]]
    w = slide["rays"]["regard"][1]
    # Moving the source line to W is a parallel, adverse control with the same bearing.
    shifted = [add(p, sub(w, reverse[1])) for p in reverse]
    off = plane_cut(*shifted, ground, Y)["point"]
    assert dist(off, ground) > 1
    authored = dict(material_occurrence=None, authored_file_revision=None, owner=None,
                    holding=None, term=None)
    ledger = dict(ground=ground, axle_axis=running_axis, axle_bounds=stock,
                  ground_square=slide["faces"]["ground"], reliable_flat=slide["faces"]["here"],
                  points=points, seat_pan=things["seat"]["shapes"][0]["points"],
                  cylinder=things["groundward-cylinder"], monitor=monitor, w=w, center=center,
                  ground_from_monitor=sub(ground, w), center_from_ground=sub(center, ground),
                  center_from_axle_at_height=sub(center, [ground[0], center[1], ground[2]]),
                  fixed_monitor_normal_ray=normal_seed, forward=back, reciprocal=cut,
                  monitor_center=monitor_center, monitor_center_to_axle=monitor_to_axle,
                  translated_control_ground=off, adopted_support=None, binding=authored)
    source = from_git(STAGE_SEAL, BELLOWS)
    ledger["needle"] = source["paths"]["c-needle-origin"][0]
    ledger["voicing"] = source["paths"]["c-voice"][0]
    ledger["cup"] = calibration["sealed_native"]["body"]["soundCup"]
    ledger["cushion_trial"] = [[2.66, 1.10, -3.34], [3.34, 1.28, -2.66]]
    ledger["detached_camera"] = [6, 6, -2]
    ledger["mounted_terminal_camera"] = None
    ledger["fixed_eye_ray"] = [points["eye"], add(points["eye"], Z)]
    return {"collar": directions, "groundward": ledger, "view_b_historical_tail": old["tail"],
            "prospective_tail": old["directedRoadTail"]["tail"],
            "historic_station": old["station"], "chart_marks": marks}


def project_circle(source, eye, corners):
    origin, side, _, height = corners[:4]
    u, v = unit(sub(side, origin)), unit(sub(height, origin))
    n = unit(cross(u, v))
    projected = [reciprocal_window(eye, p, corners) for p in source]
    endpoints = [r["point"] for r in projected]
    # Invert each central projection using its original source plane and Eye.
    source_normal = unit(cross(sub(source[24], source[0]), sub(source[48], source[0])))
    lifted = [plane_cut(eye, q, source[0], source_normal)["point"] for q in endpoints]
    assert max(dist(a, b) for a, b in zip(source, lifted)) < 1e-10
    return dict(points=endpoints, finite_hits=sum(r["inside"] for r in projected),
                count=len(projected), frame=[u, v, n], projected_uv=[p["uv"] for p in projected],
                forward_t=[p["t"] for p in projected], inverse=lifted,
                inverse_error=max(dist(a, b) for a, b in zip(source, lifted)))


def ellipse_axes(eye, center, radius, face, frame):
    u, v, _ = frame
    corner = sub(face[0], eye)
    d = center[2] - eye[2]
    den = [u[2], v[2], corner[2]]
    numerators = [
        [d*u[i], d*v[i], d*corner[i]]
        for i in (0, 1)
    ]
    for i in (0, 1):
        numerators[i] = add(numerators[i], mul(den, eye[i]-center[i]))
    a, b = numerators
    q = [[a[i]*a[j]+b[i]*b[j]-radius**2*den[i]*den[j] for j in range(3)] for i in range(3)]
    xx, xy, x0 = q[0]
    _, yy, y0 = q[1]
    determinant = xx*yy-xy*xy
    origin = [(xy*y0-yy*x0)/determinant, (xy*x0-xx*y0)/determinant]
    constant = q[2][2] + x0*origin[0] + y0*origin[1]
    spread = hypot(xx-yy, 2*xy)
    eigenvalues = [(xx+yy-spread)/2, (xx+yy+spread)/2]
    axes = [sqrt(-constant/value) for value in eigenvalues]
    assert abs(axes[0]-axes[1]) > 1e-6
    return {"quadratic": q, "center_uv": origin, "semi_axes": axes}


def reciprocal(atlas, slide, body):
    center, radius = (slide["monitorCircle"][key] for key in ("center", "radius"))
    circle = [add(center, [radius*cos(2*pi*i/96), radius*sin(2*pi*i/96), 0]) for i in range(96)]
    eye = body["groundward"]["points"]["eye"]
    marks = body["chart_marks"]
    perch = atlas["native"]["things"]["ninth-perch"]
    face = perch["shapes"][0]["points"]
    same_plane = project_circle(circle, eye, face)
    assert same_plane["inverse_error"] < 1e-10
    assert max(dist(a, b) for a, b in zip(circle, same_plane["points"])) < 1e-10
    next_face = slide["faces"]["next"]
    n = unit(cross(sub(next_face[1], next_face[0]), sub(next_face[3], next_face[0])))
    denominator_center = dot(n, sub(center, eye))
    denominator_swing = radius * hypot(dot(n, X), dot(n, Y))
    den_interval = [denominator_center-denominator_swing, denominator_center+denominator_swing]
    # An unbounded projective image cannot be drawn as a closed finite ellipse.
    inclined = {"plane": next_face, "denominator_range": den_interval, "image": None}
    assert den_interval[0]*den_interval[1] > 0
    inclined["image"] = project_circle(circle, eye, next_face)
    inclined["kind"] = "bounded ellipse in the detached comparison"
    inclined["equation"] = ellipse_axes(eye, center, radius, next_face, inclined["image"]["frame"])
    circle_b = chart(circle, marks)["B"]
    eye_b = chart([eye], marks)["B"][0]
    next_b = chart(next_face, marks)["B"]
    inverse_b = project_circle(circle_b, eye_b, next_b)
    image_b = chart(inclined["image"]["points"], marks)["B"]
    assert max(dist(p, q) for p, q in zip(image_b, inverse_b["points"])) < 1e-10
    assert inverse_b["finite_hits"] == inclined["image"]["finite_hits"]
    assert max(abs(p-q) for p, q in zip(inverse_b["forward_t"], inclined["image"]["forward_t"])) < 1e-10
    inclined["B"] = inverse_b
    sample_indices = [0, 24, 48, 72]
    naked = [circle[i] for i in sample_indices]
    rays = [slide["rays"]["eye"], slide["rays"]["regard"]]
    return dict(circle_A=closed(circle), circle_B=closed(circle_b), source_center=center,
                center_B=chart([center], marks)["B"][0], radius=radius, perch_A=face,
                perch_B=chart(face, marks)["B"], perch_center=perch["origin"], coplanar=same_plane,
                inclined=inclined, rays=rays, rays_B=[chart(ray, marks)["B"] for ray in rays],
                circle_cardinal_rays=[[eye, p] for p in naked],
                chart_inverse_error=chart(circle, marks)["max_residual"], mounted_optics=None,
                historical_corner=None)


def contacts(calibration, square_data):
    straight = calibration["straight"]
    original = [straight["sections"][0]["center"], straight["sections"][-1]["center"]]
    c1 = straight["sections"][-1]["corners"]
    c1_test = reciprocal_window(*original, c1)
    normal = unit(sub(original[1], original[0]))
    assert normal == list(Z)
    bar = straight["bar"]
    nearest = [original[1][0], bar[0][1], bar[0][2]]
    gap = dist(original[1], nearest)
    near_ribbon_edge = min(dist([p[0], bar[0][1], bar[0][2]], p) for p in c1)
    directed = [straight["bar_directed_alternative"]["point"], nearest]
    boundary = calibration["calibration_boundaries"]
    assert calibration["bound_intervals"] is None and gap > 1
    return {"line": original, "sections": straight["sections"], "C1_prepared": c1_test,
            "C1_comparison_address": dist(original[0], c1_test["point"]),
            "incidence_forward_reverse": [dot(normal, c1_test["basis"][2]), -dot(normal, c1_test["basis"][2])],
            "candidate_bar": bar, "C2_nearest_frame_point": nearest,
            "C2_center_gap": gap, "C2_ribbon_edge_gap": near_ribbon_edge,
            "slewed_line_slate_refusal": straight["bar_directed_alternative"],
            "slate_normal_to_bar_refusal": straight["bar_nearest_distance"], "control_chord": directed,
            "calibration_boundary_separations": [
                {"nominal": row["nominal"], "distance_to_C1": dist(row["point"], c1_test["point"])}
                for row in boundary],
            "last_Bellows_margins": [row["opening"]["margin"] for row in square_data["optics"]["shell"]],
            "bound_intervals": None, "actual_C1": None, "actual_C2": None, "new_twist": None}


def rail():
    # This is Round FOUR's parked-track illustration, in its own coordinates.
    # No transform ties the rail to the CR-168 Groundward or material frame.
    def station(progress):
        a = pi*progress
        return [4.1 - 1.5*(1-cos(a))/2, -3.25*cos(a), 5.2*sin(a)]

    phases = [0, .5, 1]
    return {"rail": [station(i/64) for i in range(65)],
            "phases": [dict(progress=p, point=station(p), detent=p == 1) for p in phases],
            "ch_depth": [5.2*p for p in phases], "drawer_shift": [1.4*p for p in phases],
            "track_to_atlas": None, "actual_engagement": None, "authorized_click": None,
            "signed_notch": {"left": [90, 98.380192], "right": [90, 95.608990], "axis": Y}}


def evidence():
    atlas = read("measurements.json")
    calibration = read("calibration-evidence.json")
    square_data = read("squares-evidence.json")
    old = from_git(VIEW, VIEW_PATH+"staging.json")
    slide = from_git(SLIDE, BILL+"slide-xxvi.json")
    body = ground_and_bearing(atlas, calibration, slide, old)
    body["projectioning"] = reciprocal(atlas, slide, body)
    body["slide"] = {key: slide[key] for key in ("monitorCircle", "intersection", "ratio", "steps", "physicalSlide")}
    body["slide"]["squares"] = {key: slide["faces"][key] for key in ("monitor", "seamDrop", "centerTrial", "next", "origin")}
    body["slide"]["ninth_cut"] = {
        key: reciprocal_window(*slide["rays"]["eye"], polygon)
        for key, polygon in body["slide"]["squares"].items()
    }
    body["contacts"] = contacts(calibration, square_data)
    body["detent"] = rail()
    return atlas, calibration, square_data, body


def draw(atlas, calibration, squares, e):
    b, g, v, s, c, rail_data = (e[key] for key in (
        "collar", "groundward", "projectioning", "slide", "contacts", "detent"
    ))
    eye = g["points"]["eye"]
    root = g["points"]["sacral"]
    bounds = lambda key: list(box_edges(g[key]))
    native = atlas["native"]["things"]
    table = squares["table"]
    optics = squares["optics"]
    gauge = squares["gauge"]
    finish = lambda p, tail: p.finish(FOLDER, tail)

    p = Plate("A09-bearing-ancestry", "How the Bearing was found", "Collar inheritance · ordered signs")
    p.drawing("A  /  Collar, Head and Tail", [
        ("XT TO XT", "source", [b["xtToXt"]["A"]]),
        ("YT TOWARD XT", "comparison", [b["ytToXt"]["A"]]),
        ("YT TOWARD YT", "focus", [b["ytTowardYt"]["A"]]),
        ("Needle and Voicing", "reference", [g["needle"], g["voicing"]]),
        ("Seat Cushion trial", "hold", bounds("cushion_trial"))], ISO, 242)
    p.drawing("B  /  carried source lines", [
        ("XT TO XT", "source", [b["xtToXt"]["B"]]),
        ("Reversed SIX", "comparison", [b["ytToXt"]["B"]]),
        ("Separate terminal SIX", "focus", [b["ytTowardYt"]["B"]])], ISO, 242)
    p.note("XT TOWARD YT and its reciprocal", "A: (3,2.4,−3) to (3,8.4,−3) is +Y. The same SIX reverses to −Y. B carries the same directed line from the opposite end.")
    p.note("Head, Cushion, Needle and Collar", "Historical Cushion extension misses the finite interval. The authored carrier and terminal RE-STOMPING Wall pose require their own mounted registration.", "status")
    finish(p, "CollarRegistration · HeadTailRegistration · Bill XVI STAGING · CR-089 Cushion ledger")

    p = Plate("B03-groundward-axle", "Groundward plan and offset", "Fixed Seat · CENTER Axle · Monitor")
    p.drawing("A  /  Groundward plan", [
        ("Groundward FOUR", "source", [closed(g["ground_square"])]),
        ("Square Axle stock", "source", bounds("axle_bounds")),
        ("Cylinder reference", "reference", [closed(g["cylinder"]["shapes"][0]["points"])]),
        ("W and Groundward offset", "comparison", [[g["w"], g["ground"]]]),
        ("Two hips and sacral", "focus", [[pt] for pt in [*g["points"]["hips"].values(), root]]),
        ("Same bearing, shifted line", "hold", [[g["translated_control_ground"]]])], XZ)
    p.drawing("A  /  from Monitor toward Ground", [
        ("Fixed Eye ray", "reference", [g["fixed_eye_ray"]]),
        ("W→Groundward", "comparison", [[g["w"], g["ground"]]]),
        ("Monitor center to Axle", "focus", [[g["monitor_center"], g["monitor_center_to_axle"]]]),
        ("Axle through Seat", "source", [g["axle_axis"]]),
        ("Filed Cylinder reference", "focus", [closed(g["cylinder"]["shapes"][0]["points"])]),
        ("Monitor comparison", "reference", [closed(g["monitor"])])], ZY, 228)
    p.note("Use the named Monitor landmark W", "W=(3,2.4,−1), G=(3,0,−3). Signed W→G is (0,−2.4,−2). The separate Eye ray supplies its own Monitor cut.")
    p.note("Bearing needs its originating line", "Fix x and z with the filed Collar pin. Translating the same −Y bearing to W changes the Ground cut by two.", "status")
    finish(p, "Round ONE fixed body · CR-125 Groundward FOUR · native Square Axle and responsive Cylinder")

    p = Plate("B04-mounted-center", "Groundward to mounted CENTER", "Fixed axes · test of the developing appointment")
    p.drawing("A  /  signed elevation", [
        ("YT TOWARD XT SIX", "comparison", [b["ytToXt"]["A"]]),
        ("Extension to Ground", "hold", [[b["ytToXt"]["A"][1], g["ground"]]]),
        ("Square Axle and Seat", "source", [g["axle_axis"], *bounds("seat_pan")]),
        ("Sacral normal to Circle", "focus", [[root, g["center"]]]),
        ("W and reliable plane", "reference", [closed(g["monitor"]), [g["w"]]])], ZY)
    p.note("Axle incidence", "The native pin-to-Ground extension intersects at t=1.400000; reverse t=−.400000. Axle stock rises .94 and the Seat datum is 1.00.")
    p.note("Two signed constructions", "G→Circle CENTER is (0,+1.10,+2). The Axle and Circle CENTER differ by +2 in Z at the same height. Pin and receipt frame are required for a mounted CENTER.", "status")
    finish(p, "Collar signed frame · CI-001 fixed datum · HeadTailRegistration circle · Seat stock")

    p = Plate("A10-reciprocal-projection", "VIEW A and VIEW B", "FIVE–SIX–NINE · SIX–FIVE–NINE")
    p.drawing("VIEW A  /  native comparison plane", [
        ("ONE source Circle", "source", [v["circle_A"]]),
        ("NINTH finite face", "hold", [closed(v["perch_A"])]),
        ("Projectioning Crossing", "focus", [closed(native["projectioning-cross"]["shapes"][0]["points"])])], XY)
    p.drawing("VIEW B  /  reciprocal chart read", [
        ("Same Circle in B", "source", [v["circle_B"]]),
        ("Same finite NINTH in B", "hold", [closed(v["perch_B"])]),
        ("CENTER returns by inverse", "focus", [[v["center_B"]]])], (X, mul(Z, -1)), 215)
    projected = v["inclined"]["image"]
    p.drawing("Inclined NEXT  /  central image", [
        ("Source Circle", "source", [v["circle_A"]]),
        ("NEXT finite face", "reference", [closed(v["inclined"]["plane"])]),
        ("Projected ellipse", "comparison", [closed(projected["points"])]),
        ("Filed Eye rays", "hold", v["rays"])], ISO)
    axes = v["inclined"]["equation"]["semi_axes"]
    p.note("Circle preserved · image changes",
           f"Coplanar regarding preserves the Circle. Inclined NEXT trial gives semi-axes {axes[0]:.4f} and {axes[1]:.4f}. Same Eye and source plane recover each point.")
    p.note("VIEW B and chart B", "VIEW B is an appointed Regarding. The chart carries source coordinates. Owner B and EARLINE Tail B keep independent localities. Fitted TENTH and reciprocal camera mount remain open.", "status")
    finish(p, "Bill XVI View B · CR-125 Circle · finite NINTH and CI-005 NEXT · exact inverse")

    p = Plate("A11-square-over-circle", "Square OVER Circle", "Retained geometry and two signed trials")
    p.drawing("A  /  Monitor section", [
        ("Fixed radius TWO Circle", "source", [v["circle_A"]]),
        ("Original Monitor FOUR", "reference", [closed(s["squares"]["monitor"])]),
        ("Seam drop −1.30Y", "hold", [closed(s["squares"]["seamDrop"])]),
        ("Center trial +.70Y", "comparison", [closed(s["squares"]["centerTrial"])]),
        ("Eye cut toward NINTH", "focus", [[s["ninth_cut"]["monitor"]["point"]]])], XY)
    p.drawing("A  /  RE-STEPPING Framing", [
        ("Original HERE", "source", [closed(s["squares"]["origin"])]),
        ("NEXT candidate", "comparison", [closed(s["squares"]["next"])]),
        ("Eye toward NINTH", "hold", [v["rays"][0]])], ZY, 226)
    p.note("Centering trial", "Slide +.70Y, inverse −.70Y. The centered copy still misses the Eye ray by .694444. The seam drop −1.30Y has its own inverse +1.30Y.")
    p.note("Carry the 1/65 MISS", "W→sacral extension falls 1/65 beyond the Groundward edge. Retain the source Circle and the distinct native frames.", "status")
    finish(p, "CR-125 signed slide replay · original Eye→NINTH opening · unchanged Circle and source Squares")

    p = Plate("G03-ribbon-contacts", "Straight Ribbon · TWO Contacts", "C1 exit · C2 entry · both need binding")
    p.drawing("A  /  lead-in and finite Bar refusal", [
        ("Straight issued comparison", "source", [c["line"]]),
        ("Three sampled profiles", "source", [closed(row["corners"]) for row in c["sections"]]),
        ("C1 supporting-plane cut", "comparison", [[c["C1_prepared"]["point"]]]),
        ("Filed transverse Bar", "reference", [c["candidate_bar"]]),
        ("C2 comparison gap", "hold", [[c["C1_prepared"]["point"], c["C2_nearest_frame_point"]]])], ISO)
    p.drawing("A  /  forward and reverse address", [
        ("Slate and SEAM trials", "source", [closed(row["corners"]) for row in c["sections"][1:]]),
        ("Filed Bar", "reference", [c["candidate_bar"]]),
        ("Aim-at-Bar Slate MISS", "hold", [c["control_chord"]])], ZY, 220)
    p.note("C1 at trial address .40", "The held +Z line reaches the prepared C1 plane. The Bar is 1.30 below its center and 1.28 clear of the trial profile's near edge in Y.")
    p.note("C2→C1 needs the same occurrence", "Record finite directed faces and signed address ranges on one Holding and revision. J06 still has empty bound intervals. The .00 Bump origin coincidence gives no material boundary.", "status")
    finish(p, "Corrected straight Ribbon · CR-168 Head A contact schedule · native receiving course and J06")

    p = Plate("G04-reclasping-detent", "RE-CLASPING and Detent", "Historical travel · current independent qualifications")
    p.drawing("Round FOUR  /  separate rail section", [
        ("Filed rail formula", "source", [rail_data["rail"]]),
        ("0° / departure", "reference", [[rail_data["phases"][0]["point"]]]),
        ("90° / still traveling", "comparison", [[rail_data["phases"][1]["point"]]]),
        ("180° / held endpoint", "focus", [[rail_data["phases"][2]["point"]]])], ZY)
    p.note("What the historical Detent holds", "Round FOUR holds shared travel progress at 1 after both slots are composed. Deliberate release clears the hold. At progress .5 the Square is still traveling.")
    p.note("Intermediate notch", "A Regarding bearing and a bounded crossing event have independent criteria. The archived LEFT and RIGHT angular intervals do not supply a physical latch.")
    p.note("Independent native conditions", "Free Regard, PRETEND, Cross LOCK, travel, Hamburger RE-CLASPING and authorized CLICK require separate witnesses. First aperture opening and second same-Pocketing Confirmationing remain distinct.", "status")
    finish(p, "Elementary Round FOUR · Diorama source guard · Segmentation notch · RE-STEPPING inheritance")

    p = Plate("H02-conjoint-bearing", "Round ONE reciprocal Bearing", "Calibrationing · Bellows · Table · OAG")
    eye_line = optics["common_ray"]
    p.drawing("A  /  Groundward to NINTH", [
        ("Groundward FOUR", "source", [closed(g["ground_square"])]),
        ("Axle and Seat", "source", [g["axle_axis"]]),
        ("YT TOWARD XT extension", "comparison", [[g["ground"], b["ytToXt"]["A"][0]]]),
        ("Circle and NINTH", "focus", [v["circle_A"], closed(v["perch_A"])]),
        ("Bellows common aim", "reference", [eye_line]),
        ("Straight C1 and Bar gap", "hold", [c["line"], [c["C1_prepared"]["point"], c["C2_nearest_frame_point"]]])], ISO)
    nposes = table["source_poses"]
    p.drawing("A  /  Table tip and signed OAG", [
        ("Table at 0°", "source", [nposes["0"]["bounds"]["upper"]["outer"]]),
        ("Table at 90°", "comparison", [nposes["90"]["bounds"]["upper"]["outer"]]),
        ("Bar and source grips", "reference", [table["native_bar"], gauge["native_locking"]["seam"]]),
        ("Calibrationing boundaries", "focus", [[row["point"]] for row in calibration["calibration_boundaries"]]),
        ("OAG fixed-pivot trial", "hold", [gauge["same_held_pivot_trial"]["positive_trial"]["input"],
                                         gauge["same_held_pivot_trial"]["positive_trial"]["output"]])], ISO)
    p.note("Ordered pivots and retained misses", "First UP OVER, then UP AROUND ABOUT in the carried frame. Keep the native tip and Bar offices separate. Bellows 0° and 12° HIT; 24° and 36° MISS.")
    p.note("Round ONE scope", "Original Cushion ledger, Collar SIX and fixed arc have different sources. Fitted support, bearing, both material contacts, Detent and loaded COB Return remain open.", "status")
    finish(p, "One forward Plate family · common A datum · compare A09 through G04")


if __name__ == "__main__":
    atlas, calibration, square_data, result = evidence()
    (FOLDER / "view-b-evidence.json").write_text(
        json.dumps(result, ensure_ascii=False, sort_keys=True, separators=(",", ":")) + "\n"
    )
    draw(atlas, calibration, square_data, result)
