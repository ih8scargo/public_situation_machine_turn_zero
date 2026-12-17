"""Detached, deterministic comparisons. Run from the repository root."""
import argparse
from dataclasses import asdict, dataclass
import hashlib
import json
import math
from pathlib import Path
import subprocess

JS = Path("assets/js/elementary_opening.js")
COURSE = Path("docs/visual-witnesses/cob-alongside/course-contract.json")
DT = 1 / 120
RADIUS = .10
OFFSETS = [(-.22, -.22), (-.22, .22), (.22, -.22), (.22, .22)]
NATIVE = """
import {readFileSync} from 'node:fs';
const load = (p)=>readFileSync(p, 'utf8');
const m = await import('data:text/javascript;base64,' + Buffer.from(load(process.argv[1])).toString('base64'));
const {course,stick} = JSON.parse(load(process.argv[2]));
const start = {distance:0,velocity:0,reverse:false,attached:false};
const steps = (state, command, count) => {
  for (let i=0;i<count;i++) state = m.treadmillStep(state,course,command,1/120);
  return state;
};
const drive=steps(start, 'working', 120);
const pose=m.companionPose(course, course.length*.5, stick);
const wheels=m.companionWheels(course, pose.distance, stick);
const wheelAtStart=m.companionWheels(course,0,stick);
const wheelAtEnd=m.companionWheels(course,course.length,stick);
const steer=m.companionWheels(course,pose.distance,stick,1);
const dot=(a,b)=>a.reduce((sum,v,i)=>sum+v*b[i],0);
const sub=(a,b)=>a.map((v,i)=>v-b[i]);
console.log(JSON.stringify({
  course:{length:course.length,stations:course.stations,stopping_sheet_station:course.signs[1].distance,
    sample_count:course.samples.length},
  settings:m.treadmillSettings, drive,
  release:steps(drive,'rest',60),
  brake:steps(drive,'brake',60),
  reverse:steps({...drive,reverse:true},'strong',120),
  sheet:steps({...drive,attached:true,distance:course.signs[1].distance},'strong',240),
  station_stop:steps({...drive,distance:course.stations[0]-.01},'working',24),
  fixed_shouldered_camera:m.shoulderFrame(pose), pose,wheels,
  extremes:{first:wheelAtStart,last:wheelAtEnd},
  right_steer_delta:dot(sub(steer[0].contact,wheels[0].contact),wheels[0].right),
  replay_equal:JSON.stringify(steps(start,'working',120))===JSON.stringify(drive)
}));
"""


def native():
    replay = json.loads(subprocess.check_output(
        ["node", "--input-type=module", "-e", NATIVE, str(JS), str(COURSE)], text=True))
    assert replay["replay_equal"]
    assert len({wheel["id"] for wheel in replay["wheels"]}) == 4
    assert replay["release"]["distance"] > replay["drive"]["distance"]
    assert replay["release"]["velocity"] > replay["brake"]["velocity"] == 0
    assert replay["reverse"]["velocity"] < 0
    assert replay["sheet"]["velocity"] == replay["station_stop"]["velocity"] == 0
    assert all(math.isclose(wheel["radius"], .1) for wheel in replay["wheels"])
    return replay


@dataclass(frozen=True)
class Surface:
    id: str
    traction: float
    tack: float
    rolling: float
    compliance: float
    roughness: float = 0
    period: float = .8
    initial_gap: float = -.02

    def __post_init__(self):
        values = (self.traction, self.tack, self.rolling, self.compliance, self.roughness)
        if not all(math.isfinite(x) and 0 <= x <= 1 for x in values):
            raise ValueError("surface coefficients outside detached unit range")
        if not math.isfinite(self.period) or self.period <= 0 or not math.isfinite(self.initial_gap):
            raise ValueError("invalid period or gap")


DRY = Surface("uniform", .85, .08, .03, .02)
SLICK = Surface("slick", .30, .02, .01, .02)
TACKY = Surface("tacky", .80, .30, .10, .02)
ROUGH = Surface("rough-compliant", .75, .07, .04, .035, .009)
GAP = Surface("separated", .85, .08, .03, .02, initial_gap=.02)


def evolve(state, purchase, field):
    """Four-contact kinematic toy with no mass, load or measured friction law."""
    x, speed, target = state
    target = max(-2.4, min(2.4, target + purchase * DT))
    contacts = []
    for fore, side in OFFSETS:
        s = x + fore
        surface = field(s, side)
        # Fixed sinusoid phase = 0. The compliance term produces only a proxy lift.
        height = surface.roughness * math.sin(math.tau * s / surface.period)
        gap = surface.initial_gap - height
        engaged = gap <= 0
        lift = max(0, -gap) * surface.compliance if engaged else 0
        contacts.append({
            "surface": surface.id,
            "s": s,
            "engaged": engaged,
            "profile_height": height,
            "compliance_proxy": lift,
            "drive_gain": surface.traction if engaged else 0,
            "resistance": surface.tack + surface.rolling if engaged else 0,
            "fore": fore,
            "side": side,
        })

    # Each of four nominal slots contributes equally. Missing support refuses
    # the qualification, while still furnishing a well-defined adverse preview.
    gain = sum(c["drive_gain"] for c in contacts) / 4
    resistance = sum(c["resistance"] for c in contacts) / 4
    force = purchase * gain
    proposed = max(-2.4, min(2.4, speed + force * DT))
    speed_next = math.copysign(max(0, abs(proposed) - DT * resistance), proposed) if proposed else 0
    x_next = x + (speed + speed_next) * DT / 2
    for c in contacts:
        c["wheel_rate_proxy"] = target / RADIUS if c["engaged"] else None
        c["slip_proxy"] = target - speed_next if c["engaged"] else None
    lateral_drive_proxy = sum(c["side"] * c["drive_gain"] * purchase for c in contacts) / 4
    return (x_next, speed_next, target), {
        "x": x_next, "speed": speed_next, "command_acceleration": purchase,
        "reference_speed": target, "lateral_drive_proxy": lateral_drive_proxy,
        "status": "detached support comparison" if all(c["engaged"] for c in contacts)
                  else "refused: missing contact",
        "contacts": contacts,
    }


def constant(surface):
    return lambda s, side: surface


def experiment(field, commands, initial=(0, 0, 0)):
    state = initial
    history = []
    for index, cmd in enumerate(commands, 1):
        state, sample = evolve(state, cmd, field)
        history.append({"tick": index, **sample})
    result = history[-1]
    return {
        "last": result,
        "peak_abs_slip_proxy": max(abs(c["slip_proxy"] or 0) for s in history for c in s["contacts"]),
        "peak_abs_lateral_drive_proxy": max(abs(s["lateral_drive_proxy"]) for s in history),
        "surface_combinations": sorted({tuple(c["surface"] for c in s["contacts"]) for s in history}),
        "refused_ticks": sum(s["status"].startswith("refused") for s in history),
        "maximum_abs_speed": max(abs(s["speed"]) for s in history),
        "trace_sha256": hashlib.sha256(json.dumps(history, sort_keys=True).encode()).hexdigest()
    }


def matrix():
    commands = [.9] * 240 + [0] * 120
    cases = {
        "uniform": (constant(DRY), commands),
        "slippery": (constant(SLICK), commands),
        "tacky": (constant(TACKY), commands),
        "differential": (lambda s, side: SLICK if side < 0 else DRY, commands),
        "adjoining_transition": (lambda s, side: DRY if s < .65 else SLICK, commands),
        "rough_compliant": (constant(ROUGH), commands),
        "reversal": (constant(DRY), [.9] * 120 + [-1.5] * 240),
        "zero": (constant(DRY), [0] * 240),
        "lost_front_right": (lambda s, side: GAP if side > 0 and s > .1 else DRY, commands),
    }
    results = {name: experiment(*case) for name, case in cases.items()}
    assert all(results[name] == experiment(*case) for name, case in cases.items())
    assert results["zero"]["last"]["x"] == results["zero"]["last"]["speed"] == 0
    assert results["uniform"]["last"]["x"] > results["slippery"]["last"]["x"]
    assert results["uniform"]["last"]["x"] > results["tacky"]["last"]["x"]
    assert results["uniform"]["peak_abs_lateral_drive_proxy"] == 0
    assert results["differential"]["peak_abs_lateral_drive_proxy"] > 0
    assert len(results["adjoining_transition"]["surface_combinations"]) >= 3
    assert results["reversal"]["last"]["speed"] < 0
    assert results["lost_front_right"]["refused_ticks"] > 0
    assert results["rough_compliant"]["last"]["contacts"][0]["compliance_proxy"] > 0
    try:
        Surface("bad", 1.1, 0, 0, 0)
    except ValueError:
        pass
    else:
        raise AssertionError("invalid Surfacing accepted")
    return results


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    output = {
        "source_digests": {str(path): digest(path) for path in (JS, COURSE)},
        "scope": "native rehearsal exports plus separate parameterized toy",
        "native": native(),
        "detached": {
            "dt": DT, "randomness": "none", "profile_phase": 0,
            "offsets_fore_side": OFFSETS, "radius_native_reference": RADIUS,
            "parameters": [asdict(s) for s in [DRY, SLICK, TACKY, ROUGH, GAP]],
            "scenarios": matrix(),
        },
    }
    encoded = json.dumps(output, indent=2) + "\n"
    if args.output:
        args.output.write_text(encoded)
    else:
        print(encoded, end="")


if __name__ == "__main__":
    main()
