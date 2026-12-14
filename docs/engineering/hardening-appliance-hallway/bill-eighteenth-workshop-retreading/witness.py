"""Recompute the native optical, signed-frame and Gauge comparisons from Git."""
import json
import math
import subprocess

EXECUTABLE = "1dc0fdf707dd51b071fc262f7cc29af160364da2"


def source(path):
    return json.loads(subprocess.check_output(["git", "show", f"{EXECUTABLE}:{path}"]))


def subtract(a, b):
    return tuple(x - y for x, y in zip(a, b))


def chart(point, origin, basis):
    return tuple(math.fsum(x * y for x, y in zip(subtract(point, origin), axis))
                 for axis in basis)


def resolve(point, origin, basis):
    return tuple(o + math.fsum(c * axis[i] for c, axis in zip(point, basis))
                 for i, o in enumerate(origin))


def close(a, b):
    assert math.dist(a, b) < 1e-12, (a, b)


def main():
    architecture = "docs/architecture/constitutional-invariants/"
    earlier = source(architecture + "eighth-geometry-expectations.json")
    native = source("priv/grounding/twentieth/continuing-relationings.json")["wedging"]
    theatre = source("priv/grounding/eighteenth/configurationings.json")["things"]
    registered = source("priv/grounding/twentieth/twentieth-c-relationings.json")
    eye, projector = native["eye"], native["projector"]
    pointing = earlier["body"]["pointingPurchase"]
    offsets = [eye[1] - native["nativeSeat"][1],
               pointing[1] - native["nativeSeat"][1], projector[1] - 3]
    close(offsets, [.63, .63, .63])
    dx, dy, dz = subtract(projector, eye)
    prepared = math.degrees(math.atan2(dy, math.hypot(dx, dz)))
    resolutioned = math.degrees(math.atan2(1, math.sqrt(2)))
    print(f"Offsets {tuple(round(offset, 12) for offset in offsets)}")
    print(f"Prepared {prepared:.9f}°, resolutioned {resolutioned:.9f}°, delta {resolutioned-prepared:+.9f}°")

    preceding, successor = registered["pockets"]
    original_eye = preceding["sourceEye"]
    old_chart = chart(original_eye, preceding["center"], preceding["basis"])
    target = chart(original_eye, successor["center"], successor["basis"])
    composed = chart(resolve(old_chart, preceding["center"], preceding["basis"]),
                     successor["center"], successor["basis"])
    close(target, composed)
    close(resolve(target, successor["center"], successor["basis"]), original_eye)
    print("Successor chart of preceding Eye:", tuple(round(value, 12) for value in target))
    print(f"Eye distance to successor prepared center: {math.dist(original_eye, successor['center']):.12f}")

    seam = registered["seam"]
    assert seam["eighth"] == -45
    sections = seam["halfSections"]
    assert [section["extent"] for section in sections] == [.5, 1, 1.5, 2, 2.5]
    bar = theatre["bar"]["paths"][0]
    close(bar[0], [1.8, 2.4, -1])
    close(bar[1], [4.2, 2.4, -1])
    close(sections[0]["path"][0], [(a + b) / 2 for a, b in zip(*bar)])
    for index, section in enumerate(sections):
        assert all(point[0] == 3 for point in section["path"])
        if index:
            close(sections[index - 1]["path"][-1], section["path"][0])
        print("Gauge terminal", section["extent"], section["path"][-1])

    ground = [3, 0, -3]
    sacral = theatre["sacral"]["point"]
    t = 1.28 / sacral[1]
    extension = tuple(a + t * (b - a) for a, b in zip(ground, sacral))
    close(extension, [3, 1.28, -3.2036363636363636])
    print("Groundward–sacral comparison at y=1.28:", tuple(round(value, 12) for value in extension))


if __name__ == "__main__":
    main()
