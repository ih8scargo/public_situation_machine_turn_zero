"""Reproduce the detached CR-177 plate from commit-pinned public witnesses."""
import argparse
import json
from math import pi
from pathlib import Path
import re
import sys

import numpy as np

sys.dont_write_bytecode = True
from plate import from_git, git
from squares import window_cut

ROOT = Path(__file__).parent
ATLAS = "docs/architecture/inspectioning/one-working-machine/round-one/"
GOBBS = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/"
BASE = "689d131317b598d255daec239464ac915d81090b"
SERVED = "3f39f8df6a424f528c6796a1d8fda2e52177bc00"
CANDIDATE = "fc9b1c10cee303c5c1371107b84d191d73069fd9"
NATIVE_RETURN = "6013332ed5144dd78393527532f4a4f411764567"
PRINT = "5b261e35cacaa1d3acd0246893ec6283984d3cb3"
FURNISHING = "8d265cf0897d8212807779563a22966ca5375d84"
RECEIVING = "f36a39f3d86299745d4bdeb7044bc01bfbc1d2c8"
SOURCE = {
    "world": (SERVED, "docs/architecture/inspectioning/machine-atlas/source-world.json"),
    "coil": (SERVED, "docs/architecture/inspectioning/one-working-machine/operating-witness.json"),
    "sixByFourRefs": (BASE, ATLAS + "cr173-eight-bars.json"),
    "bellows": (SERVED, "priv/grounding/twentieth/twentieth-c-relationings.json"),
    "diorama": ("621953e4adc7a9d8f26f24c6fc0bf655521ef706", ATLAS + "cr171.json"),
    "configuration": (SERVED, "priv/grounding/eighteenth/configurationings.json"),
    "lawful": (SERVED, "priv/grounding/twentieth/lawful-relationings.json"),
    "catalogue": (SERVED, "priv/grounding/twentieth/card-sources.json"),
    "cups": (CANDIDATE, GOBBS + "cr175/evidence.json"),
    "road": (NATIVE_RETURN, GOBBS + "cr176-junction/evidence.json"),
    "reference": ("ee38fe460d4026696dbb51f8616fdf7ae26d532f", GOBBS + "cr174-yt-evidence.json"),
}
EPS = 1e-9
AB = np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]])
SHIFT = np.array([3, 5.02, .4])
FLAT = np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]])  # columns +X, -Z, +Y
UPRIGHT = np.eye(3)  # columns +X, +Y, +Z
ORIGIN = np.array([0, 2.4, -.75])


def equal(a, b):
    return np.allclose(a, b, atol=EPS, rtol=0)


def signed(points):
    return np.asarray(points) @ AB.T + SHIFT


def back(points):
    return (np.asarray(points) - SHIFT) @ AB


def box_face(bounds, index):
    x0, y0, z0 = bounds[0]
    x1, y1, z1 = bounds[1]
    z = (z0, z1)[index]
    return np.array([[x0, y0, z], [x1, y0, z], [x1, y1, z], [x0, y1, z]])


def finite(ray, boundary):
    forward = window_cut(*ray, boundary)
    if forward is None:
        return {"kind": "parallel or coplanar"}
    reverse = window_cut(*ray[::-1], boundary)
    b = window_cut(*signed(ray), signed(boundary))
    assert equal(forward["t"], b["t"]) and equal(forward["normalized_uv"], b["normalized_uv"])
    assert equal(forward["t"] + reverse["t"], 1)
    assert equal(back(b["point"]), forward["point"])
    return {
        "kind": "HIT" if forward["inside"] and forward["within_segment"] else "MISS",
        "t": forward["t"], "reverseT": reverse["t"], "uv": forward["normalized_uv"],
        "point": forward["point"], "finiteFace": forward["inside"], "finiteSegment": forward["within_segment"],
    }


def surfacing(data):
    witness = data["sixByFourRefs"]
    monitor = data["world"]["stock"]["cb:monitor"]["bounds"]
    front, rear = box_face(monitor, 0), box_face(monitor, 1)
    underside = [front[0], front[1], rear[1], rear[0]]
    measured = [6, 4]
    assert np.linalg.det(FLAT) == np.linalg.det(UPRIGHT) == 1
    local = np.array([[0, 0, 0], [6, 0, 0], [6, 4, 0], [0, 4, 0]])
    controls = np.array([[.75, .75, 0], [.75, .75, .125], [3, 2, .25], [6, 4, .4]])
    flat, upright = controls @ FLAT.T + ORIGIN, controls @ UPRIGHT.T + ORIGIN
    assert equal((flat - ORIGIN) @ FLAT, controls)
    assert equal((upright - ORIGIN) @ UPRIGHT, controls)
    assert equal(flat[0][[0, 2]], flat[1][[0, 2]]) and equal(upright[0][:2], upright[1][:2])
    assert upright[0][2] < upright[1][2]
    assert not equal((upright[1] - ORIGIN)[:2].tolist() + [0], controls[1])
    source = data["bellows"]["bellows"][3]
    ray = np.asarray(source["sight"])
    front_hit = finite(ray, front)
    rear_hit = finite(ray, rear)
    target = finite(ray, source["section"][:4])
    bottom = finite(ray, underside)
    assert front_hit["kind"] == rear_hit["kind"] == target["kind"] == "HIT"
    assert bottom["kind"] == "MISS"
    assert equal(front_hit["t"], .797912844) and equal(target["t"], 1)
    assert front_hit["t"] < rear_hit["t"] < target["t"]
    assert equal(front_hit["point"], source["nativeOcclusion"])
    five = data["cups"]["cupping"]
    fifth_ray = [ray[0], five["purchasingFIVE"]]
    fifth_face = finite(fifth_ray, five["purchasingPlane"])
    assert fifth_face["kind"] == "MISS"
    a,b,_,d = np.asarray(five["purchasingPlane"])
    u,v = b-a,d-a
    normal = np.cross(u,v)
    delta = np.asarray(five["purchasingFIVE"])-a
    historical = dict(uv=[delta@u/(u@u),delta@v/(v@v)], signedNormal=delta@normal/np.linalg.norm(normal))
    assert equal(historical["uv"],[2.535285713229743,1.4428090415820634])
    assert equal(historical["signedNormal"],2.7733409404626834)
    return dict(
        origin=ORIGIN, spans=measured, area=24, flatBasis=FLAT, uprightBasis=UPRIGHT,
        flatCorners=local @ FLAT.T + ORIGIN, uprightCorners=local @ UPRIGHT.T + ORIGIN,
        exampleMarks=[{"id": key, "local": q, "flat": a, "upright": b}
                      for key, q, a, b in zip(("M0", "M1", "M2", "M3"), controls, flat, upright)],
        eye=ray[0], seat=witness["native"]["a"]["seat"], camera=witness["native"]["a"]["camera"],
        stanchion=witness["native"]["fixed"]["post"], gallery=[
            dict(id=key, surveyYaw=value["survey_yaw"], regular=value["selection"]["regular"],
                 center=np.mean([c["A"] for c in value["door"]], axis=0))
            for key,value in witness["bugs"].items()],
        lattice=[dict(id=name+"07", center=source_row["structural_center"]["A"], foot=source_row["foot"]["A"],
                      head=source_row["head"]["A"], margin=min(source_row["margins"]),
                      eligible=min(source_row["margins"])>=0,
                      installed=witness["bugs"]["ROOMING/07"]["mount"])
                 for name in ("T","W") for source_row in [witness["bugs"]["ROOMING/07"][name]]],
        monitor=dict(bounds=monitor, front=front, rear=rear, underside=underside),
        optical=dict(address="ROOMING/07 · Bellows 36°", ray=ray, front=front_hit, rear=rear_hit,
                     underside=bottom, target=target),
        five=dict(point=five["purchasingFIVE"], plane=five["purchasingPlane"], priorPointPlacement=historical,
                  directedCandidate=fifth_face,
                  preparedTWO=five["preparedTWO"], rearCupAlongRegard=five["rearCupAlongRegard"],
                  measuredCupPoints=five["measuredReceiverPoints"], nativeReceiver=None),
    )


def helix(data):
    samples = np.array(data["coil"]["assembly"]["coil"])
    pitch = samples[0] - samples[96]
    rows = []
    for index in range(17):
        winding, ordinal = divmod(index, 8)
        source_sample = 96 - 12 * ordinal
        point = samples[source_sample] + winding * pitch
        rows.append(dict(index=index, winding=winding, ordinal=ordinal, sample=source_sample,
                         degrees=index * 45, A=point, B=signed(point)))
    assert equal(pitch,[0,1,0])
    assert equal(rows[0]["A"][[0,2]], rows[8]["A"][[0,2]])
    assert equal(rows[8]["A"] - rows[0]["A"], pitch)
    assert all(equal(back(row["B"]),row["A"]) for row in rows)
    return dict(stations=rows,pitch=pitch,stationOffset=pitch/8,actualGaugeBinding=None)


def stations(data):
    native = data["diorama"]["station"]
    rows = []
    for ordinal, (a,b) in enumerate(zip(native["full_vii_A"]["path"], native["full_vii_B"]["path"]),24):
        assert equal(signed(a),b) and equal(back(b),a)
        rows.append(dict(index=ordinal,A=a,B=b))
    a = np.array([r["A"] for r in rows[:4]])
    delta = np.diff(a,axis=0)
    reverse = np.diff(a[::-1],axis=0)
    assert equal(reverse,-delta[::-1])
    assert equal(np.linalg.norm(delta,axis=1).sum(), native["length"])
    assert equal(1.3 * 3 * pi / 16, native["circular_length"])
    assert equal(rows[-1]["A"], native["seam28"])
    assert equal(native["blocked24"]["nativeStation24"]["margin"],-.15)
    assert not equal(rows[0]["A"], native["blocked24"]["nativeStation24"]["point"])
    return dict(chartSource="cb:EIGHT-region-7 · fixed SIX", law=native["full_vii_A"]["law"],
                forward=rows[:4], reverse=rows[:4][::-1], forwardDeltas=delta, reverseDeltas=reverse,
                boundary28=rows[-1], chordLength=native["length"], developedCircular=native["circular_length"],
                pan24=native["blocked24"]["nativeStation24"], nativeCardBinding=None)


def card_inventory(data, monitor):
    live = data["configuration"]["configuration"]
    law = data["lawful"]
    claims = {row["id"]: row for row in law["cards"]}
    actual = {(row["course"],row["ordinal"]):row for row in live}
    modules = "lib/public_situation_machine_turn_zero/architecture/"
    motor = git("show", SERVED + ":" + modules + "card_motor.ex")
    law_reader = git("show", SERVED + ":" + modules + "projectioning_law.ex")
    geometry_reader = git("show", SERVED + ":" + modules + "projectioning_manifold.ex")
    assert 'def face(n, "A"), do: Map.fetch!(@cards, {n, "here"})' in motor
    assert 'def face(n, "B"), do: Map.fetch!(@cards, {n, "across"})' in motor
    assert "CardRelationings.account(card" in motor
    assert "signed_open_faces: nil" in law_reader
    assert "signed_cage_mount: nil" in law_reader
    assert "clear_forward_line: nil" in law_reader
    assert "monitor" in geometry_reader
    assert len(live) == len(actual) == len(claims) == 20
    assert set(claims) == {row["id"] for row in live}
    rows, back_index = [], {}
    for course in ("here","across"):
        face = "A" if course=="here" else "B"
        reverse_face = "across" if course=="here" else "here"
        for ordinal in range(10):
            found = actual[course,ordinal]
            ident = found["id"]
            claim = claims[ident]
            following = actual.get((course,ordinal+1))
            previous = actual.get((course,ordinal-1))
            counterpart = actual[reverse_face,ordinal]
            assert found["source"] == claim["source"]
            assert claim["previous"] == (previous["id"] if previous else None)
            assert claim["reciprocal"] == counterpart["id"] and claims[counterpart["id"]]["reciprocal"] == ident
            path = np.array(found["paths"][0])
            a = [path[0],path[-1]]
            b = signed(a)
            assert equal(back(b),a)
            assert equal(found["across"][0],signed(path))
            assert equal(back(found["across"][0]),path)
            assert found["span"] == 1 and found["boundary"] == [ordinal,ordinal+1]
            chord = finite(a,monitor["front"])
            local = found["register"]
            back_index.setdefault(local,[]).append(ident)
            rows.append(dict(id=ident,face=face,locality=local,ordinal=ordinal, title=found["title"],
                previous=claim["previous"], next=following["id"] if following else None,
                counterpart=counterpart["id"], source=claim["source"], bearing=claim["bearing"],
                localityBoundary=found["boundary"], sharedSourceEndpoints=[claim["from"],claim["toward"]],
                displayedPathEndpoints=dict(A=a,B=b), displayedDeltaA=a[1]-a[0],
                sameEndpointsAsFiledLaw=equal([claim["from"],claim["toward"]],a),
                finiteMonitorDiagnostic=chord, productionReceiverBinding=None,
                consumer="CardMotor.face/view → CardRelationings.account/geometry",
                installedLawBinding=None))
    for local, identities in back_index.items():
        assert len(identities)==2 and claims[identities[0]]["reciprocal"]==identities[1]
    a0,b0 = rows[0],rows[10]
    assert a0["ordinal"]==b0["ordinal"] and a0["id"]!=b0["id"]
    assert equal(a0["displayedPathEndpoints"]["A"],b0["displayedPathEndpoints"]["A"])
    wrong_chart = back(a0["displayedPathEndpoints"]["A"])
    wrong_chart_residual = float(np.max(np.linalg.norm(wrong_chart - a0["displayedPathEndpoints"]["A"],axis=1)))
    swapped = rows[1]
    assert a0["locality"] != swapped["locality"] and a0["id"] not in back_index[swapped["locality"]]
    assert wrong_chart_residual > 0
    return dict(faces=rows,byLocality=back_index,localityCount=len(back_index),
                faceCount=len(rows),wrongChartResidual=wrong_chart_residual,
                lawBoundary=dict(source=modules+"projectioning_law.ex", obligations=["CI-085","CI-086"],
                                 signedOpenFaces=None, clearForwardLine=None, signedCageMount=None),
                nativeGeometry=dict(source=modules+"projectioning_manifold.ex", stockSource=SOURCE["world"]),
                geometryScope="finite front Monitor chord diagnostic, independently of native consumer",
                control="same ordinal across A/B has different face IDs; Pan24, VII24, helical 0–16 and rail-line/0–9 are separate namespaces")


def road(data):
    witness, original = data["road"], data["reference"]
    assert witness["fullStandingEqual"] and witness["before"] == witness["after"]
    assert witness["before"]["turn"]==0 and witness["before"]["receipt"] is None
    assert all(value is None for value in witness["sourceComparisons"].values())
    assert witness["nativeGaugeArrival"] is None
    prepared = witness["prepared"]
    head = prepared["head"]["projected"]
    plane = prepared["signed_corners"]["A"]
    projected = finite([head["point"],head["toward"]],plane)
    assert projected["kind"]=="HIT" and equal(projected["t"],1)
    assert equal(projected["uv"],[.5,.5])
    compare = original["chain"]["steps"][0]
    assert compare["receipt"]["turn"]==1
    assert compare["roomRevisions"]==[2,3,4] and compare["account"]["issued"]==1
    return dict(occurrence="fresh isolated native /01 Pocketing /02", address=prepared["address"],
                pocket=prepared["pocket"], preparedRoad=prepared["reservation"]["developed"],
                preparedInterval=prepared["reservation"]["interval"], projectedHead=projected,
                preparedHeadLine=[head["point"],head["toward"]], preparedPlane=plane,
                firstRefusal=witness["firstRefusal"], sequence=witness["before"]["sequence"],
                turn=witness["before"]["turn"], rowRevision=witness["before"]["revision"],
                markCount=prepared["mark_count"], acquiredReceipt=witness["before"]["receipt"],
                station=witness["nativeGaugeStation"], nativeArrival=None, effectiveTick=None,
                controls=witness["sourceComparisons"],
                filedFirstCR174=dict(turn=compare["receipt"]["turn"],issued=compare["account"]["issued"],
                                     roomRevisions=compare["roomRevisions"], preSweepSequence=8))


def enc(obj):
    if isinstance(obj,(np.ndarray,np.generic)):
        return obj.tolist()
    raise TypeError(type(obj))


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--write",action="store_true")
    args=p.parse_args()
    data={key:from_git(*ref) for key,ref in SOURCE.items()}
    plate=surfacing(data)
    result=dict(sources=SOURCE,plate=plate,helix=helix(data),VII=stations(data),
                cards=card_inventory(data,plate["monitor"]),road=road(data),
                cups=[
                    dict(fromOwner="Constitutioning Human", toOwner="Gobbs", office="Human Cup · appointment",
                         source=PRINT, file="Conjoint CR-177 PRINT", preceding="Inspectioning-er one-junction furnishing",
                         precedingRevision=FURNISHING, electedScope="One isolated /02 read and qualified election if available",
                         nativeTerm=None,nativeMark=None,nativeReceivingFrame=None),
                    dict(fromOwner="Gobbs", toOwner="Constitutioning Human", office="Gobbs Cup · furnishing back",
                         source=NATIVE_RETURN,file="Native /02 first-refusal Return",preceding="Gobbs one-junction Receiving",
                         precedingRevision=RECEIVING,electedScope="Return the prepared /02 and first refusal",
                         nativeTerm=None,nativeMark=None,nativeReceivingFrame=None)])
    assert result["cups"][0]["fromOwner"]==result["cups"][1]["toOwner"]
    assert result["cups"][0]["source"]!=result["cups"][1]["source"]
    text=json.dumps(result,default=enc,allow_nan=False,indent=2)+"\n"
    packet=json.dumps(result,default=enc,allow_nan=False,separators=(",",":")).replace("<","\\u003c")
    html=ROOT/"cr177-six-by-four.html"
    body=html.read_text()
    output,count=re.subn(r'(<script id="data" type="application/json">).*?(</script>)',
                          lambda match:match[1]+packet+match[2],body,flags=re.S)
    assert count==1
    ledger=ROOT/"cr177-six-by-four.json"
    if args.write:
        ledger.write_text(text)
        html.write_text(output)
    else:
        assert ledger.read_text()==text and body==output
    print("CR-177 · signed projection, finite optics and FIVE, helix, VII inverse, twenty faces, and native first refusal checked")


if __name__=="__main__":
    main()
