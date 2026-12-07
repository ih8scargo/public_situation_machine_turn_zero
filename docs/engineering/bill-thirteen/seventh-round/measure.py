"""Recompute the native quarter hit and shared-U comparisons from a Sixth capture."""
import json
import math
import sys


def delta(a, b):
    return [x - y for x, y in zip(a, b, strict=True)]


def at_plane(origin, direction, z):
    parameter = (z - origin[2]) / direction[2]
    return parameter, [a + parameter * b for a, b in zip(origin, direction, strict=True)]


def close(a, b):
    assert math.isclose(a, b, abs_tol=1e-12)


with open(sys.argv[1], encoding="utf-8") as source:
    capture = json.load(source)

courses = []
for viewport in capture["viewports"]:
    report = viewport["acquiredRibbon"]["sixthReading"]["report"]
    crossing = next(row["measurements"] for row in report["rows"] if row["id"] == "P3")
    minimum, maximum = crossing["aperture"][0], crossing["aperture"][2]
    quarter = crossing["approachingPinning"]
    step = delta(quarter["toward"], quarter["origin"])
    parameter, quarter_hit = at_plane(quarter["origin"], step, minimum[2])
    close(parameter, 1)
    assert quarter_hit == crossing["center"]

    eye = crossing["eye"]
    tail = crossing["heldTailPointing"]
    tail_origin = delta(tail["terminal"], tail["direction"])
    assert tail_origin[0::2] == eye["origin"][0::2]
    close(tail["direction"][0] / tail["direction"][2],
          eye["direction"][0] / eye["direction"][2])
    eye_t, eye_hit = at_plane(eye["origin"], eye["direction"], minimum[2])
    tail_t, tail_hit = at_plane(tail_origin, tail["direction"], minimum[2])

    def local(point):
        return [(point[i] - minimum[i]) / (maximum[i] - minimum[i]) for i in (0, 1)]

    eye_uv, tail_uv = local(eye_hit), local(tail_hit)
    close(eye_uv[0], tail_uv[0])
    assert eye_uv[1] != tail_uv[1]
    assert eye_uv[0] > 1
    close(eye_uv[0], eye["finite"]["uv"][0])
    close(tail_uv[0], tail["incidence"]["uv"][0])
    comparator = crossing["tailComparator"]
    width = report["section"]["width"]
    close(comparator["width"], 0.12)
    close(width, 0.36)
    occupied_edges = [[quarter_hit[0] + sign * width / 2, *quarter_hit[1:]] for sign in (-1, 1)]
    traces = crossing["traceIncidences"]
    hits = [sum(segment["withinInterval"] for segment in trace)
            for trace in [traces["centerline"], *traces["ribbonEdges"]]]
    assert hits == [0, 0, 0]

    courses.append({"viewport": [viewport["width"], viewport["height"]],
                    "quarter": {"parameter": parameter, "point": quarter_hit, "uv": local(quarter_hit)},
                    "eye": {"parameter": eye_t, "uv": eye_uv},
                    "tail": {"parameter": tail_t, "uv": tail_uv},
                    "trace_hits": hits, "prepared_comparator": comparator,
                    "registered_carrier_width": width,
                    "centered_carrier_reference_edges": occupied_edges,
                    "actual_mount": quarter["actualMount"]})

print(json.dumps({"build": capture["build"], "courses": courses}, indent=2))
