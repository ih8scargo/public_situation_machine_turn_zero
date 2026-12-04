"""Exercise the Ninth Constructioning Gate in a disposable local checkout."""

import json
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory


SOURCE = Path(__file__).resolve().parents[3]
CI = Path("docs/architecture/constitutional-invariants")
ORDINARY = Path(
    "docs/architecture/inspectioning/one-working-machine/engineering-storybooking/"
    "follow-the-material/steering"
)
EIGHTH = "4d0738317bdd3875db2c9468a7b8a1238442677a"
GOVERNING = "885e34efa6288e259414961ed10263298ea3e01a"


def verify(checkout):
    def gate(checkpoint=GOVERNING):
        return subprocess.run(
            ["node", str(CI / "constructioning-gate.mjs"), "preflight", checkpoint],
            cwd=checkout, text=True, capture_output=True,
        )

    def refuse(path, diagnostic, replace=lambda data: data + b"\n"):
        target = checkout / path
        original = target.read_bytes()
        altered = replace(original)
        assert altered != original, path
        if altered is None:
            target.unlink()
        else:
            target.write_bytes(altered)
        try:
            result = gate()
            assert result.returncode != 0 and diagnostic in result.stderr, result.stderr
        finally:
            target.write_bytes(original)
        print(f"Refused {path} · {diagnostic}")

    def edit_json(edit):
        def replace(data):
            value = json.loads(data)
            edit(value)
            return json.dumps(value).encode()
        return replace

    intact = gate()
    assert intact.returncode == 0, intact.stderr
    print(intact.stdout.strip())
    refuse(CI / "expectations-v8.json", "independent Eighth source or expectation changed")
    refuse(CI / "expectations-v9.json", "independent Ninth source or expectation changed")
    refuse(CI / "ninth-relationing-review.json", "independent Ninth source or expectation changed")
    refuse(CI / "ninth-geometry-witness.json", "independent Ninth source or expectation changed")
    refuse(ORDINARY / "browser-eighth-ordinary.mjs", "independent Eighth source or expectation changed")
    refuse(
        Path("lib/public_situation_machine_turn_zero/architecture/ninth_conjoint.ex"),
        "changed-source inventory differs",
        lambda _: None,
    )
    refuse(
        CI / "register.json", "inherited constitutional records changed",
        edit_json(lambda data: data["records"][0].update(canonicalName="Different originating identity")),
    )
    refuse(
        CI / "round.json", "mandatory Ninth witness removed",
        edit_json(lambda data: data["verification"].remove("ninth-connected-phoenix-ft-tf")),
    )
    refuse(
        CI / "round.json", "retain the appointed Ninth successor",
        edit_json(lambda data: data.update(appointedRegister="originating-relationings/8")),
    )
    refuse(
        CI / "round.json", "publication path scope changed",
        edit_json(lambda data: data["allowedPaths"].append("assets/js/")),
    )
    refuse(Path(".github/workflows/constitutional-gate.yml"), "protected assurance mechanism changed")
    substitute = gate(EIGHTH)
    assert substitute.returncode != 0 and "actual governing Machine checkpoint" in substitute.stderr
    print("Refused substitute governing checkpoint")


def main():
    inventory = json.loads((SOURCE / CI / "ninth-changed-sources.json").read_text())
    with TemporaryDirectory(prefix="psm-ninth-gate-refusals-") as directory:
        checkout = Path(directory) / "candidate"
        subprocess.run(
            ["git", "clone", "--quiet", "--shared", "--no-checkout", str(SOURCE), str(checkout)],
            check=True,
        )
        subprocess.run(["git", "checkout", "--quiet", "--detach", EIGHTH], cwd=checkout, check=True)
        for source in inventory["sources"]:
            path = Path(source["path"])
            target = checkout / path
            if source["status"] == "D":
                target.unlink()
            else:
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(SOURCE / path, target)
        verify(checkout)


if __name__ == "__main__":
    main()
