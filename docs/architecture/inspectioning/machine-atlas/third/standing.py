"""Comparative frozen poses. All new registrations stay experimental."""
from html import escape
from math import cos, dist, pi, radians, sin


def shift(point, delta):
    return [a + b for a, b in zip(point, delta)]


def rotate(point, origin, axis, angle):
    x, y, z = [a - b for a, b in zip(point, origin)]
    c, s = cos(radians(angle)), sin(radians(angle))
    offset = [x, c*y-s*z, s*y+c*z] if axis == "X" else [c*x+s*z, y, -s*x+c*z]
    return shift(origin, offset)


def standing(world, data):
    assembly = data["assembly"]
    seat = data["seat"]
    cloth = [assembly["cloth"][i] for i in (0, 2, 3, 1)]
    # One finite connection between separate stock witnesses. No mounted hinge is in the World.
    back = world["stock"]["cb:seat-back"]["bounds"]
    bridge = [[3, back[1][1], back[0][2]], [3, cloth[0][1], cloth[0][2]]]
    hinge = [cloth[0], cloth[1]]
    floor, door = (part["origin"] for part in world["gallery"][:2])
    opening = [3, floor[1], -3]
    mouth = data["reinspection"]["body"]["mouth"]
    cup = assembly["rearCup"]
    wheel = assembly["wheel"]
    horn = [wheel[0], wheel[1], wheel[2] + .12]
    radius = assembly["trialBore"]
    harbour = next(record["point"] for record in data["reinspection"]["localities"] if record["id"] == "harbor")
    frames = [
        ("Inherited comparison", 0, 0, 0, False),
        ("Particularized aperture · ONE bend", 0, 0, 0, True),
        ("Common Steering turn · +30°", 30, 0, 0, True),
        ("Independent Cloth PITTONING · +25°", 0, 25, 0, True),
        ("After further RE-STEPs · held registration", 0, 0, 0, True),
        ("Different Pocketing · +.35 X Seat trial", 0, 0, .35, True),
    ]
    poses = []
    for label, turn, pitch, travel, held in frames:
        def common(point):
            return shift(rotate(point, seat, "Y", turn), [travel, 0, 0])

        seat_lo, seat_hi = world["stock"]["cb:seat"]["bounds"]
        corners = [common([x, y, z]) for x in (seat_lo[0], seat_hi[0])
                   for y in (seat_lo[1], seat_hi[1]) for z in (seat_lo[2], seat_hi[2])]
        seat_edges = [[point, corners[i ^ bit]] for i, point in enumerate(corners)
                      for bit in (1, 2, 4) if not i & bit]
        moved = [common(rotate(point, hinge[0], "X", pitch)) for point in cloth]
        mounted = [common(point) for point in bridge]
        for point, actual in zip(hinge, moved):
            assert dist(common(point), actual) < 1e-12
        assert abs(dist(*mounted) - dist(*bridge)) < 1e-12
        assert abs(dist(moved[0], moved[2]) - dist(cloth[0], cloth[2])) < 1e-12
        opening_here = shift(opening, [travel, 0, 0])
        purchase = [shift(bridge[-1], [travel, 0, 0]), shift(opening_here, [0, .54, .31]), opening_here] if held else []
        poses.append(dict(label=label, seat=common(seat), cloth=moved, connector=mounted,
                          hinge=[common(point) for point in hinge], purchase=purchase,
                          floorOpening=opening_here, seatEdges=seat_edges, steering=turn, pitch=pitch, translate=travel))
    assert poses[1]["purchase"] == poses[4]["purchase"]

    ring = [[horn[0] + radius*cos(i*2*pi/32),
             horn[1] + radius*sin(i*2*pi/32), horn[2]] for i in range(33)]
    outer = [[horn[0] + .17*cos(i*2*pi/32),
              horn[1] + .17*sin(i*2*pi/32), horn[2]] for i in range(33)]
    return {"poses": poses, "connector": dist(*bridge), "floor": floor, "door": door,
            "cup": cup, "hook": assembly["hookProxy"], "mouth": mouth, "wheel": wheel,
            "horn": horn, "ring": ring, "outer": outer, "bore": radius,
            "hookBudget": assembly["hookBudget"], "needleOffset": assembly["needleDistanceOffHubAxis"],
            "harbor": harbour,
            "fourTrial": [[2.5, 0, -4.5], [6.5, 4, -.5]],
            "ground": data["foot"], "framedZero": world["fixed"]["zero_one"][0],
            "probeOrigin": world["eye"], "post": world["fixed"]["post"]}


def plates(root, record):
    """Retain reduced drawings from the same signed trials used in the viewer."""
    pose = record["poses"][3]
    pairs = [
        ("i-sail-cloth", "H–J · Traversaling Seat, Sail Cloth and ONE bend",
         "FOR retaining a particularized purchase through changed Regarding.",
         "Finite connector and +25° pitch are YELLOW. Rigid Cloth rotation retains both hinge endpoints.",
         [(pose["cloth"] + pose["cloth"][:1], "#17666c"), (pose["connector"], "#975215"),
          (pose["hinge"], "#975215"), (pose["purchase"], "#975215")]),
        ("m-re-sounding", "L–P · Sounding, RE-SOUNDING and retained aperture",
         "FOR differentiated COB Sounding, Human RE-SOUNDING and prospective exchange.",
         "Column cap and aperture are YELLOW. The .700 Needle-axis offset retains common-bore refusal.",
         [(record["outer"], "#975215"), (record["ring"], "#975215"),
          ([record["cup"], record["hook"]], "#17666c"), ([record["mouth"], record["horn"]], "#975215")]),
        ("f-ninth-regarding", "F–G · NINTH Regarding and particularized pointing",
         "FOR regarding available localities and returning to an independently retained purchase.",
         "Eye-to-address lines are Regarding trials. Origin of actual Appointmenting remains YELLOW.",
         [(record["post"], "#17666c"), ([record["probeOrigin"], record["harbor"]], "#975215"),
          ([record["probeOrigin"], record["door"]], "#975215")]),
    ]
    for name, title, purpose, status, paths in pairs:
        points = [[(a + (z+3)*.72, b-(z+3)*.28) for a,b,z in world_path] for world_path,_ in paths]
        xs, ys = zip(*(point for path in points for point in path))
        scale = min(650/max(max(xs)-min(xs), .1), 220/max(max(ys)-min(ys), .1))
        lines = []
        for path, (_, color) in zip(points, paths):
            coords = " ".join(f"{85+(x-min(xs))*scale:.2f},{354-(y-min(ys))*scale:.2f}" for x,y in path)
            lines.append(f'<polyline points="{coords}" fill="none" stroke="{color}" stroke-width="3"/>')
        (root / f"standing-{name}.svg").write_text(
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 850 420" role="img">'
            f'<title>{escape(title)}</title><rect width="850" height="420" fill="#f7f4ec"/>'
            f'<g fill="#193335" font-family="sans-serif"><text x="32" y="44" font-size="25">{escape(title)}</text>'
            f'<text x="32" y="76" font-size="16">{escape(purpose)}</text>'
            f'<text x="32" y="395" font-size="14">{escape(status)}</text></g>'
            f'{"".join(lines)}</svg>\n'
        )
