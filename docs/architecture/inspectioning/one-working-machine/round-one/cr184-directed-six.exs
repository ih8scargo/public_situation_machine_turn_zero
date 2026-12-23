defmodule CR184DirectedSix do
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    AtRestTableGauge,
    BoundedStageOne,
    CageCensus,
    CardMotor,
    CardRelationings,
    ConditionalCorrespondencing,
    FurnishingSurface,
    ProjectioningLaw,
    ProjectioningManifold,
    SameMaterialSource,
    TheatreStanding,
    VolumetricStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @epsilon 1.0e-9

  def read(%{build: build, owners: [left, right], cards: [here, there], default_motor: defaults}) do
    true = left.id == right.id and left.outward == right.inward and right.outward == left.inward
    true = left.outward.receipt != right.outward.receipt
    true = left.outward.term != right.outward.term
    true = left.outward.from == right.outward.toward and left.outward.toward == right.outward.from

    refs = VolumetricStanding.registration()
    nil = refs["landinging"]["mountedGroundwardBinding"]
    nil = refs["crossing"]["localToEncompassing"]

    rails =
      Map.new([{"A", :ft, here}, {"B", :tf, there}], fn {chart, role, cards} ->
        {chart, rail(cards, chart, role, 6)}
      end)

    pairs = [
      {left.outward, {here, left}, {there, right}, Enum.at(defaults, 1)},
      {right.outward, {there, right}, {here, left}, Enum.at(defaults, 0)}
    ]

    bouts =
      for {outward, {origin_cards, origin}, {receiving_cards, recipient}, incoming_views} <- pairs do
        saved_origin(outward, origin_cards)

        default =
          verify_current_receipt(origin_cards, origin, receiving_cards, recipient, outward)

        square = ordered_square(outward.receiving_geometry)

        outcomes =
          for chart <- ["A", "B"], into: %{} do
            face = rails[chart]
            receiver = signed(square.a, chart)
            native = resolve(face.path, receiver, chart)
            enrolled = Enum.find(incoming_views, &(&1.chart == chart))
            true = enrolled.resolution.occurrence.receipt == outward.receipt
            true = enrolled.resolution.finite_receiver == receiver
            true = enrolled.resolution.law == native

            [p, q] = native.directed_rail
            d = sub(q, p)
            stop = native.hit.point
            from_direction = unit(sub(stop, p))
            returned_direction = unit(sub(stop, q))
            true = abs(dot(from_direction, returned_direction) + 1) < @epsilon

            %{
              rail: face,
              native_local: native,
              square: receiver,
              toward_from_first_end: from_direction,
              toward_from_second_end: returned_direction,
              normal_component: dot(unit(d), direction(square.normal_a, "A", chart))
            }
            |> then(&{chart, &1})
          end

        a = outcomes["A"].native_local
        b = outcomes["B"].native_local
        true = abs(a.hit.parameter + b.hit.parameter - 1) < @epsilon
        true = norm(sub(a.hit.point, hd(native([b.hit.point], "B")))) < @epsilon

        %{
          binding: %{
            same_directed_record: true,
            exact_file_term_road_and_station: true,
            independent_origin: true,
            addressed: outward.station,
            turn: outward.turn
          },
          entering_owner_selection: default,
          square: square,
          faces: outcomes,
          adverse: rail_controls(rails["A"].path, square)
        }
      end

    [first, second] = bouts

    comparison = %{
      directed_receipts_distinct: true,
      corresponding_record_max_corner_residual: 0,
      cross_receipt_corner_separation: residual(first.square.a, second.square.a),
      cross_receipt_contact_separation:
        norm(
          sub(first.faces["A"].native_local.hit.point, second.faces["A"].native_local.hit.point)
        )
    }

    %{
      build: build,
      pairs: bouts,
      comparison: comparison,
      nearby_offices: nearby_offices(here, refs),
      invariant: %{
        a_source: refs["landinging"]["source"],
        base: refs["landinging"]["base"],
        top: refs["landinging"]["top"],
        radius: refs["landinging"]["diameter"] / 2,
        camera: FurnishingSurface.geometry(0).camera,
        actual_elected_mount: nil,
        physical_pull: nil
      }
    }
  end

  defp saved_origin(occurrence, cards) do
    %{turn: turn, binding: binding} = SameMaterialSource.read(cards)

    true =
      occurrence.term == binding.term and occurrence.chaining.road == binding.road["registration"]

    true = occurrence.turn == turn["index"] and occurrence.station.address == turn["address"]
  end

  defp verify_current_receipt(here, origin, there, recipient, outgoing) do
    params = %{"chart" => "A", "ordinal" => 6}
    request = Map.merge(params, %{"direction" => "outward", "receipt" => outgoing.receipt})

    %{refusal: _} =
      ConditionalCorrespondencing.motor_view(here, %{tuple_ships: origin}, "personal", request)

    origin_read =
      ConditionalCorrespondencing.motor_view(
        here,
        %{tuple_ships: origin},
        "personal",
        Map.put(params, "direction", "outward")
      )

    true = origin_read.resolution.occurrence.receipt == origin.inward.receipt

    reply =
      ConditionalCorrespondencing.motor_view(
        there,
        %{tuple_ships: recipient},
        "personal",
        Map.put(params, "receipt", outgoing.receipt)
      )

    true = reply.resolution.occurrence.receipt == outgoing.receipt

    %{
      wrong_direction_receipt_refused: true,
      default_uses_inward_on_entering_build: true,
      matching_peer_inward_resolves: true
    }
  end

  defp ordered_square(%{chart: "B", corners: [_, _, _, _] = already_b, axes: axes}) do
    [p, q, r, s] = a = native(already_b, "B")
    b = already_b
    normal = unit(cross(sub(q, p), sub(s, p)))
    edge_lengths = Enum.zip_with(a, tl(a) ++ [p], &norm(sub(&2, &1)))
    true = Enum.all?(edge_lengths, &(abs(&1 - 4) < @epsilon))
    true = norm(sub(add(q, sub(s, p)), r)) < @epsilon
    true = abs(dot(unit(sub(q, p)), unit(sub(s, p)))) < @epsilon
    true = dot(direction(normal, "A", "B"), axes.receipt_normal) > 1 - @epsilon

    %{
      a: a,
      b: b,
      edge_lengths: edge_lengths,
      normal_a: normal,
      opposing_normal_a: scale(normal, -1),
      normal_b: axes.receipt_normal,
      source_axes: axes,
      centroid_a: scale(add(p, r), 0.5),
      inverse_residual: residual(a, native(signed(a, "B"), "B")),
      mounted_purchase_points: nil
    }
  end

  defp rail(cards, chart, role, ordinal) do
    {:ok, selected} = CardMotor.command(cards, role, "card", %{"ordinal" => ordinal})
    view = CardMotor.view(selected, chart)
    true = TheatreStanding.current_turn(selected) == TheatreStanding.current_turn(cards)
    true = view.card == CardMotor.face(ordinal, chart)

    %{
      id: view.card["id"],
      office: view.card["office"],
      source: view.card["source"],
      station: view.card["boundary"],
      path: signed(hd(view.card["paths"]), chart),
      subject: view.subject["id"]
    }
  end

  defp resolve(path, rectangle, chart) do
    {:ok, operation} = ProjectioningLaw.six_local_projection(path, rectangle, chart)
    true = operation.scope == "Regarding" and operation.segment == [3, 4]
    true = operation.hit.inside and operation.inverse_residual < @epsilon
    operation
  end

  defp rail_controls(path, %{a: [p, q, r, s] = square, normal_a: normal}) do
    [from, toward] = Enum.slice(path, 3, 2)
    d = sub(toward, from)
    basis = sub(q, p)
    outside = ProjectioningManifold.incidence(square, add(from, scale(basis, 2)), d)
    before = ProjectioningManifold.incidence(square, from, scale(d, -1))
    nil = ProjectioningManifold.incidence(square, from, basis)
    nil = ProjectioningManifold.incidence(square, from, [0, 0, 0])
    true = !outside.inside and before.parameter < 0
    winding = unit(cross(sub(s, p), sub(q, p)))
    true = dot(winding, normal) < 0
    wrong = ProjectioningManifold.incidence([p, s, r, q], from, d)

    %{
      outside: outside,
      behind: before,
      parallel: nil,
      stopped: nil,
      wrong_winding: %{signed_candidate: wrong, matches_receipt_normal: false},
      physical_pull: nil
    }
  end

  defp nearby_offices(cards, refs) do
    proposal = FurnishingSurface.ordinary_proposal(cards)
    native = VolumetricStanding.read(cards, proposal, %{})

    phase =
      AtRestScene.read().things |> Map.new(&{&1.id, &1}) |> BoundedStageOne.phase_registration()

    law = ProjectioningLaw.read(phase)
    {:error, holds} = ProjectioningLaw.require_integrated(law)

    workshop =
      for chart <- ["A", "B"], into: %{} do
        {:ok, passing} = ProjectioningLaw.workshop_projection(law, chart)
        {chart, Map.take(passing, [:forward, :reverse])}
      end

    %{
      cards: Enum.map([0, 3, 4, 5, 7], &rail(cards, "A", :ft, &1)),
      sixth: native["sixth"],
      fifth_source: Map.take(FurnishingSurface.fifth_projection(), [:point, :axis, :angle]),
      seventh:
        Map.take(
          native["seventh"],
          ~w(reliable particularized receivingFrame sections historicalArc nativeCylinder)
        ),
      seventh_rail_on_prepared_frame:
        scan(rail(cards, "A", :ft, 7).path, native["seventh"]["receivingFrame"]["corners"]),
      adjacent_three_five: adjacent_three_five(cards),
      whole_law_holds: holds,
      u13_workshop: workshop,
      gauge_prepared: AtRestTableGauge.toy_station(),
      previous_acquired_road_miss: 0.756992307,
      installed_groundward_mount: refs["landinging"]["mountedGroundwardBinding"]
    }
  end

  defp adjacent_three_five(cards) do
    from = rail(cards, "A", :ft, 3)
    toward = rail(cards, "A", :ft, 5)
    shared = CageCensus.resolve("EIGHT/4/2/4")
    oncoming = Enum.find(shared["faces"], &(&1["id"] == "EIGHT/4/2/4/face/X/-1"))
    outgoing = Enum.find(shared["faces"], &(&1["id"] == "EIGHT/4/2/4/face/Z/1"))
    [three] = check_pair(from, oncoming, 7)
    [five] = check_pair(toward, outgoing, 3)

    %{
      cell: shared["id"],
      three: three,
      five: five,
      distinct_stops_distance: norm(sub(three.forward.point, five.forward.point)),
      appointed_cross_card_join: nil
    }
  end

  defp check_pair(rail, face, segment) do
    [peer_id, _] = String.split(face["opposite"], "/face/")
    peer = Enum.find(CageCensus.resolve(peer_id)["faces"], &(&1["id"] == face["opposite"]))
    true = peer["opposite"] == face["id"]
    [from, toward] = Enum.slice(rail.path, segment, 2)
    a = ProjectioningManifold.incidence(face["corners"], from, sub(toward, from))
    [start, finish] = signed([toward, from], "B")
    b = ProjectioningManifold.incidence(signed(peer["corners"], "B"), start, sub(finish, start))
    true = a.inside && b.inside && abs(a.parameter + b.parameter - 1) < @epsilon
    true = norm(sub(a.point, CardRelationings.native_point(b.point, "B"))) < @epsilon
    [%{face: face["id"], reciprocal_face: peer["id"], segment: segment, forward: a, return_b: b}]
  end

  defp scan(path, square) do
    path
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.with_index()
    |> Enum.flat_map(fn {[from, toward], index} ->
      hit = ProjectioningManifold.incidence(square, from, sub(toward, from))

      if hit && hit.inside && hit.parameter > 0 && hit.parameter < 1,
        do: [%{segment: index, hit: hit}],
        else: []
    end)
  end

  defp native(points, chart), do: Enum.map(points, &CardRelationings.native_point(&1, chart))
  defp signed(points, chart), do: Enum.map(points, &CardRelationings.point(&1, chart))
  defp residual(a, b), do: Enum.zip_with(a, b, &norm(sub(&1, &2))) |> Enum.max()

  defp direction(vector, from, toward) do
    [zero, basis] = [[0, 0, 0], vector] |> native(from) |> signed(toward)
    sub(basis, zero)
  end
end

