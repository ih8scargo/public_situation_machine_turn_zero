#!/usr/bin/env python3
"""Recompute source-bound Regarding and check the prepared discrete records."""

import argparse
import hashlib
import json
import math
import os
from pathlib import Path
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = next(path for path in HERE.parents if (path / ".git").exists())
GOBBS = "013942b10c77cb81edd2c8deac38f082f5b4cee9"
EARLINE = "fa933c5b69e82556ea3f913a6043acaa290aab26"
BUILD = "8c2b314ea5561a92af8418faed06af4f6a9ba247"
EPS = 2e-12
SOURCES = {}


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT)


def source(label, revision, path):
    address = f"{revision}:{path}"
    content = git("show", address)
    SOURCES[label] = {"commit": revision, "path": path, "blob": git("rev-parse", address).decode().strip(),
                      "sha256": hashlib.sha256(content).hexdigest()}
    return content


def vector(a, b):
    return [x-y for x, y in zip(a, b)]


def transform(p):
    return [p[0]+3, p[2]+5.02, .4-p[1]]


def native_perch():
    env = {**os.environ, "ERL_FLAGS": os.environ.get("ERL_FLAGS", "+S 4:4")}
    script = """
    Application.load(:public_situation_machine_turn_zero)
    alias PublicSituationMachineTurnZero.Architecture.{ConjointZero, NinthPerch}
    frame = %{"identity" => "synthetic inspection", "two" => %{"pointA" => [3, 1.63, -2.5]},
              "antecedent" => %{"material" => nil}}
    draft = %{"id" => "prepared witness", "digest" => "synthetic", "binding" => "synthetic"}
    head = ConjointZero.head_comparison(frame, draft)
    tail = ConjointZero.tail_comparison(frame, %{"headComputation" => head})
    result = NinthPerch.read() |> Map.take([:optics, :aperture])
    IO.puts(Jason.encode!(Map.put(result, :synthetic_prepared, %{head: head, tail: tail})))
    """
    return json.loads(subprocess.check_output(
        ["elixir", "-pa", "_build/test/lib/*/ebin", "-e", script], cwd=ROOT, env=env))


def optical(packet):
    result = {}
    for office in ("eye", "aimed_light", "reciprocal_eye", "five_control"):
        ray = packet["optics"][office]
        start, end = ray["from"], ray["toward"]
        delta = vector(end, start)
        for hit in ray["hits"]:
            assert math.dist(hit["point"], [x + y*hit["parameter"] for x, y in zip(start, delta)]) < EPS
            assert hit["inside"] == all(-EPS <= component <= 1+EPS for component in hit["uv"])
        result[office] = {"origin_A": start, "target_A": end, "origin_B": transform(start),
                          "target_B": transform(end), "range": math.dist(start, end),
                          "through": ray["through"], "finite_sections": ray["hits"]}
    assert result["eye"]["origin_A"] != result["aimed_light"]["origin_A"]
    assert result["eye"]["through"] and result["aimed_light"]["through"]
    return result


def station_pair(native):
    tables = {}
    for chart, data in native.items():
        p = data["zero"]["paired_extent"]
        eye, light, offset, stations = (p[key] for key in
                                        ("ray_origin", "lantern_reference_origin", "offset", "stations"))
        assert len(stations) == 17 and len(p["intervals"]) == 16
        assert math.dist(offset, vector(light, eye)) < EPS
        errors, same_target = [], []
        for s in stations:
            target, moved = s["ray_target"], s["offset_target"]
            assert math.dist(vector(moved, target), offset) < EPS
            assert abs(math.dist(target, eye)-math.dist(moved, light)) < EPS
            assert abs(s["same_target_optical_extent"] - math.dist(target, light)) < EPS
            same_target.append([math.dist(target, eye), math.dist(target, light)])
        for a, b in zip(stations, stations[1:]):
            errors.append(math.dist(vector(b["ray_target"], a["ray_target"]),
                                    vector(b["offset_target"], a["offset_target"])))
        assert max(errors) < EPS and p["mounted_lanterning"] is None
        tables[chart] = {"offset": offset, "centers": [s["ray_target"] for s in stations],
                         "matched_offset_step_error": max(errors), "same_target_ranges": same_target,
                         "transverse_vectors": [s["transverse"] for s in stations],
                         "installed_lanterning": None}
    assert all(math.dist(transform(a), b) < EPS for a, b in zip(tables["A"]["centers"], tables["B"]["centers"]))
    return tables


def main():
    args = argparse.ArgumentParser(description=__doc__)
    args.add_argument("--native", action="store_true", help="rerun compiled NinthPerch against exact source")
    args.add_argument("--zero", type=Path, help="current read-only browser results")
    args.add_argument("--earline", type=Path, help="fresh replay of Earline's read-only driver")
    args.add_argument("--check", action="store_true", help="check byte-identical output")
    opts = args.parse_args()
    path = HERE / "evidence.json"
    prior = json.loads(path.read_text()) if path.exists() else {}
    qualification = json.loads(source("Gobbs signed measurements", GOBBS,
         "docs/engineering/hardening-appliance-hallway/gobbs-two-zero-pittoning/qualification.json"))
    overlay = json.loads(source("Earline proposed Invariance cross-references", EARLINE,
         "docs/architecture/inspectioning/earline-toy-box-sweep/proposed-overlay.json"))
    assert overlay["officeCount"] == len(overlay["proposals"]) == 7
    for office in overlay["proposals"]:
        for record in office["sourceAuthority"] + office["currentEvidence"]:
            ref = git("rev-parse", record["commit"] + ":" + record["path"]).decode().strip()
            assert ref == record["blob"]
    for directory, file in [("architecture", "ninth_perch.ex"), ("architecture", "conjoint_zero.ex"),
                            ("architecture", "theatre_motor.ex"), ("architecture", "rooming_fashion.ex"),
                            ("grounding", "pocketing.ex"), ("grounding", "cabinet.ex")]:
        source(file, BUILD, f"lib/public_situation_machine_turn_zero/{directory}/{file}")
    if opts.native:
        assert not git("diff", "--name-only", BUILD, "HEAD", "--", "lib", "priv", "config", "mix.exs")
    packet = native_perch() if opts.native else prior["native_perch"]
    proofs = packet["synthetic_prepared"]
    assert proofs["tail"]["headComparison"] == proofs["head"]["comparisonReceipt"]
    assert proofs["head"]["comparisonReceipt"] != proofs["tail"]["comparisonReceipt"]
    assert all(qualification["discrete"][field] is None for field in ("actualHeadConfirmation", "actualInterimInterimPinning",
                                                   "actualTailPinning", "actualTailElevation"))
    result = {"sources": SOURCES, "executable": BUILD, "native_perch": packet,
              "finite_rays": optical(packet), "lanterning_offset_comparison": station_pair(qualification["native"]),
              "synthetic_discrete_prepared": proofs, "published_discrete_holds": qualification["discrete"],
              "earline_proposed_witnesses": [{"office": p["office"], "dependencies": p["dependencies"]}
                                             for p in overlay["proposals"]]}
    for label, file in [("live_zero", opts.zero), ("fresh_earline_driver", opts.earline)]:
        if file:
            result[label] = json.loads(file.read_text())
        elif label in prior:
            result[label] = prior[label]
    rendered = json.dumps(result, indent=2, ensure_ascii=False, sort_keys=True) + "\n"
    if opts.check:
        assert path.read_text() == rendered
    else:
        path.write_text(rendered)
    print("Exact optics, 17 signed stations, independent Head/Tail, and seven source-bound CI proposals passed.")


if __name__ == "__main__":
    main()
