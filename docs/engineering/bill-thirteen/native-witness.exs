# Run from the exact inspected checkout with mix run --no-start.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  ClaspedSections,
  Computatorium,
  EmbodiedRegarding,
  FurnishingSurface,
  InscriptionResolution,
  ProjectioningManifold,
  ResponsiveApproach,
  RoadRelationings,
  SeamContacts,
  SituatedCamera,
  TheatreStanding
}

reference = Computatorium.reference()
rail = Computatorium.vertical_rail()
ninth = Computatorium.ninth_join()
assert Enum.map(rail.stations, & &1.index) == Enum.to_list(0..9)

assert Enum.map(rail.stations, & &1.predecessor) ==
         [nil | Enum.map(Enum.take(rail.stations, 9), & &1.id)]

assert ninth.down_for_regarding == [[4.5, 8, 0], [4.5, 6.5, 1.5]]
assert ninth.reciprocal == Enum.reverse(ninth.down_for_regarding)
assert is_nil(ninth.fitted_mount)

responsive = ResponsiveApproach.initial()

camera =
  for scan <- [0, 5, 0], do: SituatedCamera.read(reference, %{responsive | bar_scan: scan}, "A")

assert Enum.map(camera, & &1.available) == [false, true, false]
assert camera |> Enum.map(& &1.material) |> Enum.uniq() |> length() == 1
assert camera |> Enum.map(& &1.camera) |> Enum.uniq() == [[6, 6, -2]]

pocket = hd(CardThreshold.source()["pockets"])
optics = EmbodiedRegarding.receiving(pocket, [0, 0], 9, "A")
assert optics["directedReceiving"]
refute optics["monitorThrough"]
assert optics["eye"]["origin"] != optics["projection"]["origin"]

valve = ClaspedSections.valve()
pan = ClaspedSections.seat_pan(valve.route.toward, "A")["nativeStation24"]
assert_in_delta pan["margin"], -0.15, 1.0e-9
refute pan["occupiedPassageAvailable"]
seam = SeamContacts.read(reference.seam, "A")
assert seam["distinctContacts"] == 1

holding = "bill-thirteen-isolated-diagnostic"

{:ok, seated} =
  CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => holding})

{:ok, drafted} =
  FurnishingSurface.ordinary_draft(seated, %{"text" => "Synthetic Road", "turn" => "0"})

regard = fn cards, data ->
  CardMotor.command(
    cards,
    :ft,
    "ordinary_regarding",
    Map.put(data, "occasion", FurnishingSurface.ordinary_occasion(cards))
  )
end

point = %{"action" => "point", "along" => 0, "pivot" => 9, "address" => [0.2, 0.1]}
{:ok, pointed} = regard.(drafted, point)
{:ok, returned} = regard.(pointed, %{"action" => "return"})
assert is_nil(TheatreStanding.current_turn(returned))
assert FurnishingSurface.read(returned)["text"] == "Synthetic Road"
refute FurnishingSurface.ordinary_proposal(returned)["opticalPurchase"]

{:ok, elected} = CardMotor.command(pointed, :ft, "ordinary_square", %{"index" => 3})
proposal = FurnishingSurface.ordinary_proposal(elected)
election = %{"holding" => holding, "token" => FurnishingSurface.token(elected, proposal)}
assert {:error, _} = CardMotor.command(elected, :tf, "surface_open", election)
{:ok, acquired} = CardMotor.command(elected, :ft, "surface_open", election)
%{"index" => 1, "reciprocalSuccession" => receipt} = TheatreStanding.current_turn(acquired)
assert {:error, _} = CardMotor.command(acquired, :ft, "surface_open", election)
road = receipt["road"]
assert road == FurnishingSurface.road_registration(proposal)
assert road["addresses"] == Enum.map(1..25, &"inscription-letter-#{&1}")
assert length(InscriptionResolution.curved_cages()) == 25
[a, b] = receipt["conJointing"]["weave"]
assert a["toward"] == b["from"]
assert b["chart"]["chartResidual"] < 1.0e-9
inverse = Enum.map(receipt["faceB"], &CardRelationings.native_point(&1, "B"))
assert inverse == receipt["inverseToA"]

inverse_residual =
  Enum.zip_with(List.flatten(receipt["faceA"]), List.flatten(inverse), &abs(&1 - &2))
  |> Enum.max()

assert inverse_residual < 1.0e-9
assert length(RoadRelationings.read(elected, proposal, road, "A")["points"]) == 8

report = %{
  rail: rail,
  ninth: ninth,
  camera:
    Enum.map(
      camera,
      &Map.take(&1, [:available, :camera, :material, :aperture_parameter, :tamping_parameter])
    ),
  optics: Map.take(optics, ~w(target eye projection invariantCamera monitorObstruction)),
  groundward: TheatreStanding.groundward_landing(),
  cylinder: Map.take(reference.cylinder, ~w(id center axis threshold radius height)),
  floor: TheatreStanding.referent("floor"),
  cross: CivicInstrument.source()["cross"],
  seam: reference.seam,
  monitor: ProjectioningManifold.reliable()["monitor"],
  pan: pan,
  prospective_tail: proposal["tail"],
  receipt:
    Map.take(receipt, ~w(turn predecessor material revision bearing pinning writing needles)),
  road:
    Map.take(
      road,
      ~w(identity path addresses fromFrame receivingFrame bearing developed chord interval registration)
    ),
  j05_j06: Enum.map([a, b], &Map.take(&1, ~w(id chart))),
  inverse_max_component_residual: inverse_residual,
  prospective_return: %{material_turn: nil, authored_draft_retained: true},
  refusals: %{other_role: true, stale_election: true}
}

IO.puts(Jason.encode!(report, pretty: true))
