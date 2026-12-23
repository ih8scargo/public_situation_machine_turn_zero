defmodule CR186TwoHere do
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    BoundedStageOne,
    CardRelationings,
    GroundwardUpstanding,
    ProjectioningLaw,
    SameMaterialSource,
    VolumetricStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @epsilon 1.0e-9

  def read(build, [a, b], [a_room, b_room], [a_public, b_public], [a_cards, b_cards]) do
    true = a.outward == b.inward and b.outward == a.inward and a.id == b.id
    true = a.outward.receipt != b.outward.receipt and a.outward.term != b.outward.term
    true = a.outward.file != b.outward.file
    owner_a = origin(a_room, a_public, a_cards, a.outward)
    owner_b = origin(b_room, b_public, b_cards, b.outward)
    true = owner_a.source_identity != owner_b.source_identity

    passage =
      for {ship, from, toward} <- [{a, owner_a, owner_b}, {b, owner_b, owner_a}] do
        record = ship.outward
        true = from.source_identity == record.from and toward.source_identity == record.toward
        %{chart: "B", corners: b} = record.receiving_geometry
        a = native(b)
        {u, v, center} = mid_square(a)
        true = inverse(a, b) < @epsilon
        a_course = canonical_six()
        b_course = signed(a_course)
        {:ok, a_hit} = ProjectioningLaw.six_local_projection(a_course, a, "A")
        {:ok, b_hit} = ProjectioningLaw.six_local_projection(b_course, b, "B")
        true = abs(a_hit.hit.parameter + b_hit.hit.parameter - 1) < @epsilon
        true = inverse([a_hit.hit.point], [b_hit.hit.point]) < @epsilon
        true = abs(a_hit.hit.signed + b_hit.hit.signed) < @epsilon
        relative = sub(a_hit.hit.point, center)
        uv = a_hit.hit.uv
        [uvx, uvy] = uv
        true = abs(dot(relative, u) / 4 + 0.5 - uvx) < @epsilon
        true = abs(dot(relative, v) / 4 + 0.5 - uvy) < @epsilon

        %{
          source_pathway_and_bearinging_stay_with_origin: true,
          origin_bearinging: from.bearinging,
          retained_road: from.road,
          both_holding_rooms_distinct: true,
          ordered_receiver: %{"A" => a, "B" => b},
          receiver_center: %{"A" => center, "B" => hd(signed([center]))},
          center_local_coordinate: [0.5, 0.5],
          six_from_center: %{u: dot(relative, u), v: dot(relative, v), distance: norm(relative)},
          recipient_retained_here_to_prepared_center_a: sub(center, toward.here_a),
          reciprocal_six: %{"A" => a_hit, "B" => b_hit},
          mounted_receiver: nil
        }
      end

    [left, right] = passage

    true =
      norm(sub(left.reciprocal_six["A"].hit.point, right.reciprocal_six["A"].hit.point)) >
        @epsilon

    refs = VolumetricStanding.registration()
    landing = refs["landinging"]
    nil = landing["mountedGroundwardBinding"]
    nil = refs["crossing"]["localToEncompassing"]

    %{
      build: build,
      two_directions: passage,
      retained_here: [
        Map.delete(owner_a, :source_identity),
        Map.delete(owner_b, :source_identity)
      ],
      same_native_world_here_positions: norm(sub(owner_a.here_a, owner_b.here_a)) < @epsilon,
      same_native_world_six_contact: false,
      groundward:
        Map.take(landing, ~w(source base top bounds diameter height mountedGroundwardBinding)),
      independent_same_occurrence_u13_join: nil,
      u13: u13(),
      rounding: rounding()
    }
  end

  defp origin(room, standing, cards, record) do
    frame = room["frame"]
    one = frame["one"]
    %{binding: actual, turn: turn} = SameMaterialSource.read(cards)
    true = actual.term == record.term and actual.road["registration"] == record.chaining.road
    true = actual.file == Map.take(record.file, ~w(id revision))
    true = actual.turn == record.turn and turn["ship"] == frame["holding"]
    true = turn["bearing"] == turn["reciprocalSuccession"]["bearing"]
    true = turn["succession"]["pin"] == turn["reciprocalSuccession"]["pinning"]
    true = inverse([one["pointA"]], [one["pointB"]]) < @epsilon

    %{
      source_identity: frame["identity"],
      here_a: one["pointA"],
      here_b: one["pointB"],
      here_source: one["source"],
      folder: Map.take(standing["folder"] || %{}, ~w(id label)),
      file: Map.take(record.file, ~w(id folder)),
      turn: actual.turn,
      predecessor: actual.predecessor,
      bearinging: turn["bearing"],
      road: Map.take(actual.road, ~w(interval developed)),
      current_pin_matches_receipt: true,
      current_holding: frame["holding"]
    }
  end

  defp mid_square([p, q, r, s]) do
    edges = [sub(q, p), sub(r, q), sub(s, r), sub(p, s)]
    true = Enum.all?(edges, &(abs(norm(&1) - 4) < @epsilon))
    u = unit(sub(q, p))
    v = unit(sub(s, p))
    true = abs(dot(u, v)) < @epsilon
    {u, v, scale(add(p, r), 0.5)}
  end

  defp canonical_six do
    PublicSituationMachineTurnZero.Architecture.CardMotor.face(6, "A")["paths"] |> hd()
  end

  defp u13 do
    phase =
      AtRestScene.read().things |> Map.new(&{&1.id, &1}) |> BoundedStageOne.phase_registration()

    law = ProjectioningLaw.read(phase)
    {:error, whole} = ProjectioningLaw.require_integrated(law)
    reading = law.u13
    0.5 = reading.normalized_center

    workshops =
      for chart <- ~w(A B), into: %{} do
        {:ok, cuts} = ProjectioningLaw.workshop_projection(law, chart)
        true = abs(cuts.forward.parameter - 0.6) < @epsilon
        true = abs(cuts.reverse.parameter - 0.4) < @epsilon
        {chart, Map.take(cuts, [:forward, :reverse])}
      end

    %{
      registration:
        Map.take(reading, [:id, :office, :center, :normalized_center, :zeroeth, :tines, :locking]),
      workshop: workshops,
      actual_u13_to_here_registration: nil,
      whole_law_refusal: whole
    }
  end

  defp rounding do
    a = GroundwardUpstanding.plate("A")
    b = GroundwardUpstanding.plate("B")

    %{
      bump_candidates: a.resounding.echo_cups,
      comparison_a: a.circle,
      comparison_b: b.circle,
      invariance: a.circle.radius == b.circle.radius,
      installed_bump_to_rounding_binding: nil
    }
  end

  defp native(points), do: Enum.map(points, &CardRelationings.native_point(&1, "B"))
  defp signed(points), do: Enum.map(points, &CardRelationings.point(&1, "B"))
  defp inverse(a, b), do: Enum.zip_with(a, native(b), &norm(sub(&1, &2))) |> Enum.max()
end

