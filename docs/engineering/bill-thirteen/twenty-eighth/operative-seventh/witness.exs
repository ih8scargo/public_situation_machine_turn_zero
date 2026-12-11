# Run from the exact ffc7b8d checkout with MIX_ENV=test mix run --no-start.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  CageCensus,
  CardMotor,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  ClaspedSections,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  InauguralComingAboard,
  OrdinaryContext,
  ResponsiveApproach,
  SeatEqualization,
  SensoryRegarding,
  TheatreStanding,
  TransverseRegarding,
  VolumetricStanding
}

alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, dot: 2, norm: 1, scale: 2, unit: 1]

eps = 1.0e-9
b = &CardRelationings.point(&1, "B")
a = &CardRelationings.native_point(&1, "B")
near = fn p, q -> assert norm(sub(p, q)) < eps end

signed = fn p ->
  reciprocal = b.(p)
  near.(a.(reciprocal), p)
  %{a: p, b: reciprocal}
end

vector = fn p -> sub(b.(p), b.([0, 0, 0])) end

command = fn cards, operation, params ->
  CardMotor.command(
    cards,
    :ft,
    operation,
    Map.put(params, "holding", "operative-seventh-synthetic")
  )
end

type = fn cards, text, turn ->
  command.(cards, "ordinary_text", %{"text" => text, "turn" => turn})
end

# The one ordinary prepared context, not a geometry-only substitute.
context = fn cards, prior, face ->
  assigns = %{
    cards: cards,
    material_role: :ft,
    diorama_reading: "",
    civic_folder: nil,
    cob_ready: false,
    common_onward: false,
    theatre_face: face,
    responsive: ResponsiveApproach.initial(),
    frozen_regarding: nil,
    cage_cell: CageCensus.resolve("EIGHT/0/0/0"),
    cage_summary: CageCensus.summary(),
    sensory_state: SensoryRegarding.initial(),
    fifth_regarding: nil,
    ordinary_resource: nil
  }

  OrdinaryContext.prepare(prior, assigns, nil)
end

initial = CardMotor.initial()
{:ok, seated} = command.(initial, "inaugural_seat", %{})
{:ok, within} = command.(seated, "inaugural_within", %{"direction" => 1})
{:ok, roomed} = command.(within, "inaugural_rooming", %{"door" => "ROOMING/01"})
id = hd(InauguralComingAboard.pockets("ROOMING/01"))["key"]

{:ok, prospect} =
  InauguralComingAboard.prospect("ROOMING/01", id, [0, 0], ResponsiveApproach.initial())

assert {:error, _} =
         command.(roomed, "inaugural_confirm", %{"lock" => %{prospect | "bearing" => -179}})

{:ok, confirmed} = command.(roomed, "inaugural_confirm", %{"lock" => prospect})
assert SeatEqualization.read(confirmed)["taken"]
assert is_nil(TheatreStanding.current_turn(confirmed))

body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
medium = PublicSituationMachineTurnZero.Architecture.TraversalingPurchase.medium()
native = CivicInstrument.source()["registration"]
globe = native["cob"]["point"]
eye = body["eye"]["origin"]
near.(sub(globe, eye), [0, 4.5, 4.5])
for p <- Enum.concat(native["cob"]["paths"]), do: assert_in_delta(norm(sub(p, globe)), 0.19, eps)

table =
  List.last(
    Computatorium.ordinary_road_measures(
      FurnishingSurface.road_registration(FurnishingSurface.ordinary_proposal(confirmed))
    ).cob.rise
  )

volumes = VolumetricStanding.registration()
six = volumes["landinging"]
assert six["diameter"] == 6 && six["height"] == 6
crossing = volumes["crossing"]
assert crossing["encompassingXZ"] == [4.5, -2.5]
assert is_nil(crossing["localToEncompassing"])

before = context.(confirmed, nil, "A")
center = before.view.middle.evidence.central

assert before.view.middle.center ==
         PublicSituationMachineTurnZero.Architecture.StandingLandinging.aperture_origin()

near.(center, [3, 1.1, -1])
# Invert the existing center screen coordinate on the separately filed Monitor face.
# The projected center alone denotes a line, and does not select this plane.
center_depth_direction = [-0.35, 0.31, 1]
face_z = List.last(native["monitor"]["origin"])
projected_on_face = add(center, scale(center_depth_direction, face_z - List.last(center)))
assert_in_delta dot(center_depth_direction, [1, 0, 0.35]), 0, eps
assert_in_delta dot(center_depth_direction, [0, 1, -0.31]), 0, eps

{:ok, blank} = type.(confirmed, " ", "0")
{:ok, first} = type.(confirmed, "G", "0")
{:ok, next} = type.(first, "GO", "0")
{:ok, replacement} = type.(first, "S", "0")
{:ok, cancelled} = type.(first, "", "0")

frames =
  Enum.map(
    [
      {"AT REST", initial},
      {"RE-CLASPED and inaugural LOCK confirmed", confirmed},
      {"whitespace contrary", blank},
      {"FIRST", first},
      {"CONTINUING", next},
      {"replacement", replacement},
      {"cancelled", cancelled}
    ],
    fn {label, cards} ->
      prepared = context.(cards, before, "A")
      proposal = prepared.proposal
      road = prepared.native.road
      arrows = prepared.native.two_arrows
      seven = prepared.view.middle.seventh_reference
      text = FurnishingSurface.read(cards)["text"]
      assert is_nil(TheatreStanding.current_turn(cards))

      %{
        label: label,
        text: text,
        draft_revision: proposal["draftDigest"],
        square: FurnishingSurface.read(cards)["square"],
        turn: proposal["from"],
        authored: get_in(cards, ["inaugural_coming_aboard", "authored"]),
        first_head: get_in(cards, ["inaugural_coming_aboard", "firstHead"]),
        arrows_occasion: arrows["occasion"],
        head: arrows["head"],
        tail: arrows["tail"],
        seams: Map.take(seven["seams"], ~w(sixth seventh commonPoint)),
        proposed_draft_head: seven["cageOccupancy"]["draftHead"],
        authored_reservation: seven["cageOccupancy"]["firstHead"],
        fixed_screen: prepared.view.middle.evidence.central,
        road:
          Map.take(road, ~w(registration developed chord interval path fromFrame receivingFrame)),
        projected_yt_on_reliable_minus_v:
          dot(sub(List.last(road["path"]), hd(road["path"])), [0, 0, 1]),
        occupied_debit: nil,
        bar_variance: seven["bar"]["road"]["seven"]
      }
    end
  )

[_rest, clasped, white, issued, continued, replaced, clear] = frames
assert issued.road == clasped.road && continued.road == issued.road
assert issued.first_head["character"] == "G" && replaced.first_head == issued.first_head
assert replaced.proposed_draft_head == "S" && is_nil(clear.draft_revision)
assert white.arrows_occasion == "STAGING" && is_nil(white.authored)

first_view = context.(first, before, "A")
reciprocal_view = context.(first, before, "B")
near.(a.(reciprocal_view.view.middle.evidence.central), first_view.view.middle.evidence.central)

# An actual prospective election supplies geometric inputs independently of text length.
pocketing = %{
  "occasion" => FurnishingSurface.ordinary_occasion(next),
  "action" => "point",
  "along" => 0,
  "pivot" => 25,
  "address" => [0, 0]
}

{:ok, pointed} = command.(next, "ordinary_regarding", pocketing)
optical = context.(pointed, before, "A").native.two_arrows["head"]["prospectivePinning"]
assert is_nil(TheatreStanding.current_turn(pointed))

{:ok, elected} = command.(next, "ordinary_square", %{"index" => 3})
token = FurnishingSurface.token(elected, FurnishingSurface.ordinary_proposal(elected))
{:ok, acquired} = command.(elected, "surface_open", %{"token" => token})
turn = TheatreStanding.current_turn(acquired)
assert turn["index"] == 1
assert {:error, _} = command.(acquired, "surface_open", %{"token" => token})
{:ok, successor_draft} = type.(acquired, "N", "1")
assert TheatreStanding.current_turn(successor_draft) == turn

# Recover DOWN by a signed test of the actual inherited Bar, retaining both signs.
ref = Computatorium.reference()
state = ResponsiveApproach.initial()
proposal = FurnishingSurface.ordinary_proposal(first)
[seam_a, seam_b] = ref.seam
seam_mid = scale(add(seam_a, seam_b), 0.5)
axis = unit(sub(seam_b, seam_a))

sample_translations =
  for k <- [-TransverseRegarding.limit(), 0, TransverseRegarding.limit()] do
    at = %{state | bar_scan: k}
    arm = TransverseRegarding.waistband(ref, at, proposal)
    locked = TransverseRegarding.locked_curve(ref, at, proposal, "A")
    locked_b = TransverseRegarding.locked_curve(ref, at, proposal, "B")
    Enum.zip_with(locked.approaching, locked_b.approaching, fn p, q -> near.(a.(q), p) end)

    rotation = fn p ->
      add(arm.grip, RoomRibbon.rotate(sub(p, seam_mid), axis, arm.fold * :math.pi() / 180))
    end

    one_ahead = add(seam_mid, [0, 0, 1])
    one_behind = add(seam_mid, [0, 0, -1])

    %{
      station: k,
      degrees: arm.fold,
      grip: signed.(arm.grip),
      axis_a: axis,
      axis_b: vector.(axis),
      ahead_a: rotation.(one_ahead),
      behind_a: rotation.(one_behind),
      ahead_dy: Enum.at(sub(rotation.(one_ahead), arm.grip), 1),
      behind_dy: Enum.at(sub(rotation.(one_behind), arm.grip), 1),
      actual_road_approaching: locked.approaching
    }
  end

[minus, _, plus] = sample_translations
assert minus.behind_dy < 0 && plus.ahead_dy < 0
assert minus.ahead_dy > 0 && plus.behind_dy > 0

half_sections = CardThreshold.source()["seam"]["halfSections"]
quarter = Enum.flat_map(half_sections, & &1["path"]) |> Enum.dedup()
qu = hd(quarter)
near.(qu, crossing["localA"])
assert Enum.at(List.last(quarter), 1) < Enum.at(qu, 1)

valve = ClaspedSections.valve()
under = valve.references["Station 24"]
[xx, _, zz] = under
surface = [xx, Enum.at(Enum.at(valve.native_pan, 1), 1), zz]
expect = add(under, [0, 0.15, 0])
near.(expect, valve.flap.site)
assert_in_delta valve.native_margin, -0.15, eps
assert_in_delta valve.relieved_margin, 0.0423678656958586, eps

IO.puts(
  Jason.encode!(
    %{
      baseline: "ffc7b8de71f55165f14a887bb7c3415dbc220e52",
      rest: %{
        sixth: Map.take(six, ~w(base top axisA axisB axisEndpointsB height diameter)),
        seventh_appointed_height: 6,
        seventh_appointed_diameter: 6,
        native_seventh: nil,
        crossings: Map.take(crossing, ~w(encompassingXZ localA localB localToEncompassing))
      },
      points: %{
        seat: signed.(medium["seat"]),
        sacral: signed.(medium["sacral"]),
        eye: signed.(eye),
        chest: signed.(FurnishingSurface.chest_reference()),
        globe: signed.(globe),
        globe_address: native["cob"]["registeredAddress"],
        table_comparison: signed.(table),
        eye_to_globe: sub(globe, eye),
        screen_center_candidate: signed.(center),
        globe_to_screen_a: sub(center, globe),
        globe_to_screen_b: vector.(sub(center, globe)),
        native_monitor_face: signed.(native["monitor"]["origin"]),
        center_at_native_face: signed.(projected_on_face),
        screen_null_direction_a: center_depth_direction,
        native_eye_sacral_meeting: body["cross"],
        native_eye_sacral_residual: body["residual"]
      },
      bar: %{
        reference: Enum.map(ref.seam, signed),
        samples: sample_translations,
        native_quarter: Enum.map(quarter, signed)
      },
      authored: frames,
      explicit_pocketing_election:
        Map.take(optical, ~w(source standing point signedBearing inverseResidual refusal)),
      confirmation: Map.take(prospect, ~w(pocket address bearing)),
      acquisition: %{
        turn: turn["index"],
        material: get_in(turn, ["reciprocalSuccession", "material"]),
        preserved_during_next_draft: true,
        original_receipt: get_in(turn, ["reciprocalSuccession", "twoArrows", "result"])
      },
      pan: %{
        native_route_direction: valve.route.direction,
        positive_under_to_valve: [signed.(under), signed.(expect)],
        top_reference: signed.(surface),
        valve_minus_top: sub(expect, surface),
        positive_top_alternative: signed.(add(surface, [0, 0.15, 0])),
        ordinary_mounted_reference: before.view.middle.seventh_reference["receivingPan"],
        obstruction_margin: valve.native_margin,
        relieved_margin: valve.relieved_margin,
        closure: valve.interval
      }
    },
    pretty: true
  )
)
