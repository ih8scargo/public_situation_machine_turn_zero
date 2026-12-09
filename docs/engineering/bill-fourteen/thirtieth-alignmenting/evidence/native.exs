# Read-only executable. Run on the exact e384826 checkout with its compiled dev beams.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  CageCensus,
  CardMotor,
  CardRelationings,
  Computatorium,
  FurnishingSurface,
  HeadTailRegistration,
  InauguralComingAboard,
  OriginatingStanding,
  ProjectioningManifold,
  ResponsiveApproach,
  SeventhStaging,
  SituatedCamera,
  StandingLandinging,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.SnailBody
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

candidate = "e384826060146fbc6b1d967ba479c1c58e369a52"
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^candidate = String.trim(head)

command = fn state, operation, data ->
  CardMotor.command(state, :ft, operation, Map.put(data, "holding", "synthetic"))
end

step = fn state, operation, data ->
  {:ok, next} = command.(state, operation, data)
  next
end

return = fn point ->
  b = CardRelationings.point(point, "B")
  inverse = CardRelationings.native_point(b, "B")
  residual = norm(sub(point, inverse))
  true = residual < 1.0e-9
  %{a: point, b: b, inverse: inverse, residual: residual}
end

rest = CardMotor.initial()
scene = AtRestScene.read()
reference = Computatorium.reference()
reliable = ProjectioningManifold.reliable()
registration = Computatorium.registration()
originating = OriginatingStanding.read()
survey = ResponsiveApproach.source()
[door | _] = survey["doors"]
[left, right | _] = door["points"]
old_y = Enum.at(left, 1)
lower = Enum.min(Enum.map(reliable["monitor"]["corners"], &Enum.at(&1, 1)))
[_, center_y, _] = reliable["monitor"]["center"]
4 = reliable["monitor"]["extent"]
true = abs(lower + 2 - center_y) < 1.0e-9
true = abs(door["width"] - 2) > 1
nil = door["installed"]

seam = Enum.find(scene.things, &(&1.id == "working-seam"))
bar = Enum.find(scene.things, &(&1.id == "transverse-bar"))
true = seam.shapes == [%{kind: :line, points: reference.seam}]
[bar_from, bar_toward] = hd(bar.shapes).points
true = norm(sub(bar_toward, bar_from)) < seam.registration.extent
true = registration.optics.displacement == [0, 3, 0]
nil = registration.intervening.fitted_mount
camera = SituatedCamera.read(reference, ResponsiveApproach.initial(), "A")
true = originating["p1"]["seatedToCage"].parameter < 0
false = originating["p1"]["seatedToCage"].inside

start = [300, 300]

swirl =
  for n <- 0..64,
      do: [300 + 100 * :math.cos(n * :math.pi() / 32), 300 + 100 * :math.sin(n * :math.pi() / 32)]

1 = abs(InauguralComingAboard.signed_swirl(swirl, start))
true = abs(InauguralComingAboard.signed_swirl([[0, 50], [50, 50]], start)) < 1
{:error, _} = InauguralComingAboard.within(rest, 1)
{:ok, seated, _, _} = InauguralComingAboard.seat(rest)
{:ok, within, _, _} = InauguralComingAboard.within(seated, 1)
{:ok, surveyed, _, _} = InauguralComingAboard.elect_rooming(within, %{"door" => door["id"]})
[pocket | _] = InauguralComingAboard.pockets(door["id"])
[] = InauguralComingAboard.pockets("ROOMING/03")
approach = ResponsiveApproach.initial()
{:ok, lock} = InauguralComingAboard.prospect(door["id"], pocket["key"], [0, 0], approach)
{:error, _} = InauguralComingAboard.prospect(door["id"], pocket["key"], [2, 0], approach)
{:error, _} = InauguralComingAboard.confirm(surveyed, Map.put(lock, "bearing", -999))
{:ok, confirmed, _, _} = InauguralComingAboard.confirm(surveyed, lock)
nil = TheatreStanding.current_turn(confirmed)
true = get_in(confirmed, ["native", "A", :locality]) == door["id"]
{:ok, closed, _, _} = InauguralComingAboard.close_rooming(surveyed)
nil = InauguralComingAboard.elected_rooming(closed)
{:error, _} = InauguralComingAboard.elect_rooming(within, %{"door" => "ROOMING/99"})

prepared =
  rest
  |> step.("ordinary_aboard", %{})
  |> step.("ordinary_text", %{"text" => "microwave", "turn" => "0"})
  |> step.("ordinary_square", %{"index" => 3})

image_digest = FurnishingSurface.digest("synthetic payload marker, no photograph")
draft = FurnishingSurface.ordinary_proposal(prepared)

{:error, _} =
  command.(prepared, "ordinary_image", %{"revision" => "obsolete", "image_digest" => image_digest})

with_metadata =
  step.(prepared, "ordinary_image", %{
    "revision" => draft["draftDigest"],
    "image_digest" => image_digest
  })

proposal = FurnishingSurface.ordinary_proposal(with_metadata)
road = FurnishingSurface.road_registration(proposal)
prospective = HeadTailRegistration.read(proposal, road, nil)
nil = TheatreStanding.current_turn(with_metadata)
{:error, _} = SeventhStaging.admit(%{"seventh_staging" => %{"occasion" => 1}}, nil, proposal)
{:ok, nil} = SeventhStaging.admit(%{}, nil, proposal)
token = FurnishingSurface.token(with_metadata, proposal)
acquired = step.(with_metadata, "surface_open", %{"token" => token})
%{"index" => 1, "reciprocalSuccession" => receipt} = TheatreStanding.current_turn(acquired)
{:error, _} = command.(acquired, "surface_open", %{"token" => token})
image = acquired["piece"]["appointedImage"]
true = image["digest"] == image_digest
true = Enum.sort(Map.keys(image)) == ~w(digest office revision)
eye = ResponsiveApproach.restore(get_in(acquired, ["native", "A"]))
current = FurnishingSurface.ordinary_proposal(acquired)
a = StandingLandinging.read(acquired, eye, current, "A")
b = StandingLandinging.read(acquired, eye, current, "B")
true = a.ribbon_section["identity"] == b.ribbon_section["identity"]
true = a.ribbon_section["identity"] == receipt["ribbonSection"]
true = prospective["head"] == receipt["headTail"]["head"]
true = prospective["tail"] == receipt["headTail"]["tail"]
cage = HeadTailRegistration.selected_cell(CageCensus.resolve([7, 7, 7]))
nil = cage["latticeToCarrier"]
nil = prospective["seam"]["commonPoint"]
nil = prospective["carrier"]["thickness"]

helix = SnailBody.reference_arc()
axis = reliable["guide"]["axis"]

points =
  [door["threshold"], pocket["center"], registration.optics.invariant_camera] ++
    reliable["here"]["corners"] ++ prospective["carrier"]["nativeToes"]

result = %{
  candidate: candidate,
  scope:
    "Native functions and synthetic CardMotor only; no Repo, physical fit, capture or durable filing.",
  a_at_rest: %{
    scene_revision: scene.geometry_revision,
    center: scene.center,
    count: length(scene.things),
    seam: seam.registration,
    bar_extent: norm(sub(bar_toward, bar_from)),
    reliable: Map.take(reliable, ~w(here monitor staging)),
    six: Computatorium.native_world()["six"]
  },
  b_approach: %{
    surveyed: Enum.map(survey["doors"], &Map.take(&1, ~w(id width height installed))),
    sampled_lower_edge: [left, right],
    sampled_ground_y: old_y,
    threshold_from_survey_origin: norm(sub(door["threshold"], survey["origin"])),
    pick: Map.take(lock, ~w(door pocket address)),
    confirmed_material_turn: nil,
    wrong_lock_refused: true,
    off_footprint_refused: true,
    unsurveyed_refused: true,
    centered_comparison: %{
      aperture_lower_y: lower,
      aperture_center_y: center_y,
      door_height: 2,
      actual_survey_mount: nil
    }
  },
  c_section: %{
    intervening: registration.intervening,
    optics: registration.optics,
    axle: Computatorium.native_world()["stock"]["cb:square-axle"],
    p1: originating["p1"]
  },
  d_reciprocal: %{
    angle_budget_degrees: [135, 45, 180],
    common_axis: nil,
    material_intervals:
      Map.take(Computatorium.measures(), [
        :footing_turn,
        :opening,
        :footing_here,
        :footing_there,
        :re_step_here,
        :re_step_over_across
      ]),
    camera_sample: camera,
    fold_witness: originating["squares"],
    transverse_axis: axis
  },
  e_pocketing: %{
    center: pocket["center"],
    basis: pocket["basis"],
    spans: Enum.map(pocket["halfSpans"], &(&1 * 2)),
    prospect: Map.take(proposal["plane"], ~w(center basis extent)),
    constituted_cube_mount: nil
  },
  f_two_takings: %{
    metadata_fields: Enum.sort(Map.keys(image)),
    stale_image_refused: true,
    turn_before: nil,
    guarded_turn_after: 1,
    image_blob_receipt: nil,
    repeat_refused: true
  },
  g_material: %{
    returns: Enum.map(points, return),
    same_binding: true,
    source_specimen: a.ribbon_section["sourceSpecimen"],
    analytic_helix: %{
      version: helix.version,
      length: helix.length,
      samples: length(helix.samples)
    },
    missing: %{carrier_thickness: nil, same_seam: nil, lattice_to_carrier: nil}
  },
  h_continuation: %{
    survey_can_close: true,
    other_room_has_same_writer: false,
    unresolved_stage_refused: true
  }
}

IO.puts(Jason.encode!(result, pretty: true))
