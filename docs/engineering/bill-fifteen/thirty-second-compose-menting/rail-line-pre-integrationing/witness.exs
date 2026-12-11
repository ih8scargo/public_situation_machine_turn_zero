defmodule RailLinePreIntegrationingWitness do
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBodilySection,
    AtRestBoundedFurnishing,
    AtRestScene,
    CardMotor,
    CardRelationings,
    Computatorium,
    NinthPerch,
    ProjectioningManifold,
    RailContinuity,
    TheatreStanding,
    VolumetricStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  @build "f04d1012ec2abf51ed56e91e8b205d55ba45f9ab"
  @epsilon 1.0e-10

  def inspect do
    {@build <> "\n", 0} = System.cmd("git", ["rev-parse", "HEAD"])
    {"", 0} = System.cmd("git", ["status", "--porcelain", "--untracked-files=no"])

    initial = CardMotor.initial()
    world = Computatorium.native_world()
    signed_six = VolumetricStanding.registration()["landinging"]
    [cx, _, cz] = signed_six["base"]
    four = ProjectioningManifold.reliable()["here"]
    distances = Enum.map(four["corners"], fn [x, _, z] -> norm([x - cx, z - cz]) end)
    two = AtRestBodilySection.pinning()
    true = Enum.count(distances, &(&1 > signed_six["diameter"] / 2)) == 2
    stations = Computatorium.vertical_rail().stations
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    toy = AtRestBoundedFurnishing.read("toy", initial, sources, nil)
    gauge = AtRestBoundedFurnishing.read("gauge", initial, sources, nil)
    rail_a = RailContinuity.read(initial, "A")
    rail_b = RailContinuity.read(initial, "B")

    true = length(stations) == 10
    true = is_nil(rail_a.chaining) and is_nil(rail_b.chaining)
    true = rail_a.strings == [] and rail_b.strings == []
    true = toy.rail.station == Enum.at(stations, 3)

    true =
      toy.rail.sight == [NinthPerch.read().origin, toy.rail.station.point, toy.rail.table.point]

    true = is_nil(toy.rail.mounted_rail_transfer)

    %{
      build: @build,
      native_cards: Enum.map(0..9, &pair(initial, &1)),
      directed_chords: Enum.map([{3, 1}, {5, 6}], &directed_chord/1),
      standing_rail: stations,
      ordinary_rail_three: Map.take(toy.rail, [:station, :sight, :table, :mounted_rail_transfer]),
      ordinary_gauge: Map.take(gauge.gauge, [:address, :source, :station]),
      initial_rail_chaining: rail_a.chaining,
      independent_election: elected_regarding(initial),
      signed_bounds: %{
        eight: world["eight"],
        six: Map.take(signed_six, ~w(base top diameter tangencies axisA axisB inverseResidual)),
        four: Map.take(four, ~w(center basis extent corners)),
        four_plan_corner_distances_from_six_axis: distances,
        prepared_pocketing_two: Map.take(two, [:face, :normal, :purchase, :inverse_residual]),
        ninth: NinthPerch.read().origin
      }
    }
  end

  defp pair(initial, ordinal) do
    {:ok, elected} = CardMotor.command(initial, :ft, "card", %{"ordinal" => ordinal})
    a = CardMotor.view(elected, "A")
    b = CardMotor.view(elected, "B")
    true = a.card["id"] == b.card["returnTo"] and b.card["id"] == a.card["returnTo"]
    true = a.from.seat == b.from.seat and a.authority == "HELD" and b.authority == "HELD"

    %{
      ordinal: ordinal,
      a: face(a),
      b: face(b),
      a_origin_in_b: CardRelationings.point(a.cob.upon, "B"),
      a_half_tip_in_b: CardRelationings.point(a.cob.toward, "B"),
      selected_card_paths_equal: a.card["paths"] == b.card["paths"],
      common_seated_locality: a.from.seat
    }
  end

  defp face(view) do
    half = norm(sub(view.cob.upon, view.cob.toward))
    true = abs(half - 0.5) < @epsilon
    back = view.cob.toward |> CardRelationings.point("B") |> CardRelationings.native_point("B")
    residual = norm(sub(back, view.cob.toward))
    true = residual < @epsilon

    view.card
    |> Map.take(~w(id returnTo object source))
    |> Map.merge(%{
      paired_eye: view.from.eye,
      cob_origin: view.cob.upon,
      cob_toward: view.cob.toward,
      half_extent: half,
      chart_inverse_residual: residual
    })
  end

  defp directed_chord({from, toward}) do
    entry = fn ordinal ->
      ordinal |> CardMotor.face("A") |> Map.fetch!("paths") |> hd() |> hd()
    end

    [a_from, a_toward] = Enum.map([from, toward], entry)
    [b_from, b_toward] = Enum.map([a_from, a_toward], &CardRelationings.point(&1, "B"))
    a_direction = sub(a_toward, a_from)
    b_direction = sub(b_toward, b_from)
    extent = norm(a_direction)
    true = abs(extent - norm(b_direction)) < @epsilon
    true = Enum.zip_with(b_direction, sub(b_from, b_toward), &+/2) |> norm() < @epsilon

    %{
      from: from,
      toward: toward,
      a: [a_from, a_toward],
      b: [b_from, b_toward],
      a_direction: a_direction,
      b_direction: b_direction,
      extent: extent,
      scope: "Comparison chord between native Card anchors. No authored material consumed."
    }
  end

  defp elected_regarding(initial) do
    {:ok, three} = CardMotor.command(initial, :ft, "card", %{"ordinal" => 3})
    {:ok, adjusted} = CardMotor.command(three, :ft, "waist", %{"delta" => 90})
    {:ok, one} = CardMotor.command(adjusted, :ft, "card", %{"ordinal" => 1})
    {:ok, recall} = CardMotor.command(one, :tf, "history", %{"index" => adjusted["sequence"]})
    {:ok, returned} = CardMotor.command(recall, :tf, "return", %{})
    {:error, _} = CardMotor.command(recall, :tf, "history", %{"index" => 999})

    true = CardMotor.view(one, "A").previous["ordinal"] == 0
    true = CardMotor.view(recall, "B").card["ordinal"] == 3
    true = CardMotor.view(recall, "B").optics["waist"] == initial["views"]["B"]["waist"]
    true = returned["views"]["B"] == initial["views"]["B"]
    true = returned["views"]["A"] == adjusted["views"]["A"]
    true = Enum.all?(returned["events"], &(&1["consequential"] == false))
    true = initial["versions"] == returned["versions"]
    true = is_nil(TheatreStanding.current_turn(returned))

    %{
      actual_prior_election: adjusted["ordinal"],
      current_election: one["ordinal"],
      displayed_ordinal_predecessor: CardMotor.view(one, "A").previous["ordinal"],
      recalled_b_subject_ordinal: CardMotor.view(recall, "B").card["ordinal"],
      held_a_waist: returned["views"]["A"]["waist"],
      recalled_b_waist: CardMotor.view(recall, "B").optics["waist"],
      b_return_is_native_at_rest: returned["views"]["B"] == initial["views"]["B"],
      absent_history_refused: true,
      independent_regarding_moves: returned["sequence"],
      material_versions: length(returned["versions"]),
      material_turn: TheatreStanding.current_turn(returned)
    }
  end
end

IO.puts(Jason.encode!(RailLinePreIntegrationingWitness.inspect(), pretty: true))
