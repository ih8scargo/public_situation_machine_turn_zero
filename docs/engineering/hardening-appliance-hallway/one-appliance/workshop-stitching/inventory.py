"""Exact Workshop inventory and source-level review classifications."""

import csv
from pathlib import PurePosixPath
import re
import subprocess
import sys

BUILD = "241d61a88a580ba00dc1bfe206568cb56e92a969"
BACKEND = "lib/public_situation_machine_turn_zero/workshop"
FRONTEND = "assets/js/workshop"
GROUPS = {
    "direct / Groundward, Seat or passage": """
      alongside_staging co_building co_building_geometry coming_aboard_appliance
      coming_aboard_machine cubical_construction double_passage_study gallery_course
      geometry_exploration groundside here_wedging janusite_inheritance layering_zero
      layering_zero_opening layering_zero_securing material_ribbon one_cubical_doorway
      opening_slice_projection rail_recovery room_from_here room_ribbon room_toy_box
      snail_body snail_furnishing_constraints snail_gallery_registration snail_near_monitor
      snail_weave snail_weave_geometry string_ribbon string_ribbon_geometry three_four_study
      wedging_geometry
    """,
    "direct / signed Regarding producer": """
      bearing_registration_study calibration inspection lanterning letter_transform_inspection
      paired_motor projection shared_face_study tuple_excursion_inheritance
    """,
    "context / historical or generic producer": """
      common_material_registration draw_out geometry legacy_geometry legacy_v1 legacy_v2
      rehearsal snail_emergence steeling surfacing wedging_rehearsal
    """,
}
BROWSER_DIRECT = set("""
    apparatus civic-gesture coming_aboard_composition common_material direct-arrival
    eighteenth-theatre fifteenth-appliance aperture arriving diorama lanterning
    commissioning_90544 fourteenth_machine gallery_registration human_machine layering_zero
    machine_composition originating-theatre projection reciprocal-regarding regarding
    regarding_stands seventeenth-b-regarding seventeenth-d-frozen seventeenth-e-atlas
    seventeenth-f-regarding seventeenth-regarding seventh-bar seventh-sounding sheet-augmentation
    sixteenth-observationing sixteenth-offices snail_body snail_weave table-plane-regarding
    toy-box-opening wedging_room
""".split())


def git(*args):
    return subprocess.check_output(["git", *args], text=True)


writer = csv.writer(sys.stdout, lineterminator="\n")
writer.writerow(["path", "git_blob", "inspection", "stitching_relevance", "public_source_signatures"])
classified = {name: group for group, names in GROUPS.items() for name in names.split()}

for row in git("ls-tree", "-r", BUILD, "--", BACKEND, FRONTEND, BACKEND + ".ex").splitlines():
    header, path = row.split("\t")
    git_blob = header.split()[-1]
    source = git("show", BUILD + ":" + path)
    name = PurePosixPath(path).stem

    if path.endswith(".ex"):
        methods = re.findall(r"^  def(?:macro)? (\w[\w!?]*)", source, flags=re.M)
        group = "context / Workshop root and compatibility shell" if name == "workshop" else classified.pop(name)
    else:
        methods = re.findall(r"^export (?:default )?(?:function|class|const) (\w+)", source, flags=re.M)
        group = ("direct / workshop presentation or control" if name in BROWSER_DIRECT
                 else "context / transport, décor or auxiliary consumer")
    writer.writerow([path, git_blob, "source inspected", group, " | ".join(dict.fromkeys(methods))])

assert not classified, sorted(classified)
