defmodule CR183SixLandinging do
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    BoundedStageOne,
    CageCensus,
    CardMotor,
    CardRelationings,
    ClaspedSections,
    ProjectioningLaw,
    ProjectioningManifold,
    SameMaterialSource,
    TheatreStanding,
    VolumetricStanding
  }

  alias PublicSituationMachineTurnZero.Floatationing.Diorama

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @epsilon 1.0e-9

  def read(input, carried_contacts) do
    %{
      build: build,
      owners: [a, b],
      cards: [a_cards, b_cards],
      writer_receipts: writer,
      holding: holding
    } = input

    true = a.id == b.id and a.outward == b.inward and b.outward == a.inward
    true = a.outward.receipt != b.outward.receipt and a.outward.term != b.outward.term
    true = a.outward.from != a.outward.toward
    true = a.outward.from == b.outward.toward and b.outward.from == a.outward.toward

    a_series = motor(a_cards, "A", :ft)
    b_series = motor(b_cards, "B", :tf)

    true =
      Enum.zip_with(a_series, b_series, fn left, right ->
        left.counterpart == right.id && right.counterpart == left.id &&
          residual(left.rail, native(right.rail, "B")) < @epsilon
      end)
      |> Enum.all?()

    %{"landinging" => landing, "crossing" => crossing} = VolumetricStanding.registration()
    nil = landing["mountedGroundwardBinding"]
    nil = crossing["localToEncompassing"]

    paired =
      [
        {a.outward, a_cards, writer, a_series, "A"},
        {b.outward, b_cards, Enum.reverse(writer), b_series, "B"}
      ]
      |> Enum.map(fn {addressed, cards, [filed | _], series, chart} ->
        binding(filed, addressed, cards, series, chart, holding, landing)
      end)

    [forward, returning] = paired
    true = residual([forward.hit.point], native([returning.hit.point], "B")) < @epsilon
    near = cage_contacts(a_series, carried_contacts)
    six_cage = Enum.find(near, &(&1.interface == "EIGHT/face/X/5/3/5"))
    [receiver_from | _] = forward.receiver
    cage_offset = dot(forward.receiver_normal, sub(six_cage.oncoming.point, receiver_from))
    true = abs(cage_offset) > @epsilon

    %{
      build: build,
      counts: %{
        native_card_faces: length(a_series ++ b_series),
        peer_rectangles_with_six_contact: 2,
        verified_candidate_card_chart_computations: length(paired),
        installed_card_local_law: 0,
        installed_card_receivers: 0,
        cage_contact_faces: 2 * length(Enum.uniq_by(near, & &1.ordinal))
      },
      scope: %{
        paired_current_authority: true,
        independent_origins_and_terms: true,
        holding: holding,
        two_distinct_receipts: true,
        material_action: nil
      },
      forward_and_return: paired,
      six_landinging:
        Map.take(
          landing,
          ~w(source bounds base top diameter height axisA axisB inverseResidual mountedGroundwardBinding)
        ),
      six_card_cage_separation: %{
        interface: six_cage.interface,
        signed_normal_clearance: cage_offset,
        distance: abs(cage_offset)
      },
      card: %{"A" => a_series, "B" => b_series},
      prepared_card_cage: near,
      native_law: law(),
      seventh_stations: seventh_stations(),
      inherited_gauge_miss: 0.756992307
    }
  end

  defp motor(cards, chart, role) do
    current = TheatreStanding.current_turn(cards)
    %{"index" => 1} = current

    rows =
      for ordinal <- 0..9 do
        {:ok, selected} = CardMotor.command(cards, role, "card", %{"ordinal" => ordinal})
        view = CardMotor.view(selected, chart)
        ^current = TheatreStanding.current_turn(selected)
        true = view.account["refused"] |> Enum.member?("receipt")
        true = view.card == CardMotor.face(ordinal, chart)
        {:ok, returned} = CardMotor.command(selected, role, "return", %{})
        true = CardMotor.view(returned, chart).card["id"] == view.card["id"]
        ^current = TheatreStanding.current_turn(returned)

        if ordinal < 9 do
          {:ok, next} = CardMotor.command(selected, role, "next", %{})

          true =
            CardMotor.view(next, chart).card["id"] == CardMotor.face(ordinal + 1, chart)["id"]
        end

        path = signed(hd(view.card["paths"]), chart)

        true =
          residual(
            path,
            if(chart == "A", do: hd(view.card["paths"]), else: hd(view.card["across"]))
          ) < @epsilon

        extent =
          path
          |> Enum.chunk_every(2, 1, :discard)
          |> Enum.sum_by(fn [p, q] -> norm(sub(q, p)) end)

        %{
          id: view.card["id"],
          counterpart: view.counterpart["id"],
          source: view.card["source"],
          ordinal: ordinal,
          rail: path,
          office: view.card["office"],
          subject: view.subject["id"],
          station: view.card["boundary"],
          extent: extent
        }
      end

    for [left, right] <- Enum.chunk_every(rows, 2, 1, :discard) do
      true = norm(sub(List.last(left.rail), hd(right.rail))) < @epsilon
    end

    true = abs(Enum.sum_by(rows, & &1.extent) - 6) < @epsilon

    order =
      for ordinal <- 9..0//-1 do
        {:ok, selected} = CardMotor.command(cards, role, "card", %{"ordinal" => ordinal})
        read = CardMotor.view(selected, chart)
        read.card["id"]
      end

    true = order == rows |> Enum.reverse() |> Enum.map(& &1.id)
    rows
  end

  defp binding(filed, addressed, cards, series, chart, holding, landing) do
    %{binding: source, turn: turn} = SameMaterialSource.read(cards)
    true = holding == turn["ship"]
    true = addressed.receipt == filed["id"] and addressed.file == filed["file"]
    true = addressed.from == filed["from"] and addressed.toward == filed["toward"]
    true = addressed.term == source.term and addressed.turn == source.turn
    true = addressed.chaining.road == source.road["registration"]
    true = addressed.station.pocketing == source.pocket
    true = addressed.station.address == turn["address"]

    %{chart: "B", corners: original, axes: axes} = addressed.receiving_geometry
    [p, q, r, s] = receiver = original |> native("B") |> signed(chart)
    normal = unit(cross(sub(q, p), sub(s, p)))
    true = norm(sub(add(q, sub(s, p)), r)) < @epsilon
    true = abs(dot(unit(sub(q, p)), unit(sub(s, p)))) < @epsilon
    true = dot(normal, direction(axes.xt, "B", chart)) |> abs() < @epsilon
    true = dot(normal, direction(axes.yt, "B", chart)) |> abs() < @epsilon
    true = dot(normal, direction(axes.receipt_normal, "B", chart)) > 1 - @epsilon

    [{card, 3, from, toward, hit}] =
      for card <- series,
          {[from, toward], segment} <-
            Enum.with_index(Enum.chunk_every(card.rail, 2, 1, :discard)),
          hit = ProjectioningManifold.incidence(receiver, from, sub(toward, from)),
          finite?(hit),
          do: {card, segment, from, toward, hit}

    6 = card.ordinal
    [6, 7] = card.station
    delta = sub(toward, from)
    back = ProjectioningManifold.incidence(receiver, toward, scale(delta, -1))
    true = finite?(back) and abs(hit.parameter + back.parameter - 1) < @epsilon
    true = abs(hit.signed + back.signed) < @epsilon
    true = norm(sub(hit.point, back.point)) < @epsilon
    true = hit.signed > 0

    # Signed local resolution in the ordered native receiver: residuals of
    # interpolating the canonical rail and reconstructing the actual UV cut.
    [u, v] = hit.uv
    from_uv = add(p, add(scale(sub(q, p), u), scale(sub(s, p), v)))
    rail_residual = norm(sub(hit.point, add(from, scale(delta, hit.parameter))))
    receiver_residual = norm(sub(hit.point, from_uv))
    true = rail_residual < @epsilon and receiver_residual < @epsilon
    angle = :math.asin(dot(unit(delta), normal)) * 180 / :math.pi()

    [x, y, z] = CardRelationings.native_point(hit.point, chart)
    [cx, base, cz] = landing["base"]
    radius = :math.sqrt((x - cx) ** 2 + (z - cz) ** 2)
    height = y - base
    clearance = landing["diameter"] / 2 - radius
    true = clearance > 0 and height > 0 and height < landing["height"]

    exterior = add(from, scale(sub(q, p), 2))
    outside = ProjectioningManifold.incidence(receiver, exterior, delta)
    before = ProjectioningManifold.incidence(receiver, from, scale(delta, -1))
    short = ProjectioningManifold.incidence(receiver, from, scale(delta, hit.parameter / 2))
    flipped = ProjectioningManifold.incidence([p, s, r, q], from, delta)
    refute_binding = dot(unit(cross(sub(s, p), sub(q, p))), normal)
    true = !outside.inside and before.parameter < 0 and short.parameter > 1
    true = flipped.signed < 0 and refute_binding < 0
    nil = ProjectioningManifold.incidence(receiver, from, [0, 0, 0])
    nil = ProjectioningManifold.incidence(receiver, from, sub(q, p))

    %{
      chart: chart,
      card: Map.drop(card, [:rail]),
      source_frame_chart: addressed.receiving_geometry.chart,
      pocketing: addressed.station.pocketing,
      address: addressed.station.address,
      turn: addressed.turn,
      ordered_segment: [from, toward],
      segment: [3, 4],
      bearing_from_face_degrees: angle,
      hit: hit,
      return: back,
      receiver: receiver,
      receiver_normal: normal,
      rail_reconstruction_residual: rail_residual,
      receiver_reconstruction_residual: receiver_residual,
      landinging: %{radius_at_contact: radius, radial_clearance: clearance, height: height},
      controls: %{
        outside: outside,
        behind: before,
        stopped_short: short,
        wrong_winding: flipped,
        stopped: nil,
        parallel: nil
      },
      disposition: "Scoped read-only candidate, verified from current authorized operands"
    }
  end

  defp cage_contacts(series, carried) do
    10 = length(carried)

    for stop <- carried do
      chart = Enum.find(series, &(&1.id == stop["card"]))
      [inward, outward] = stop["oncoming_and_reciprocal"]
      a = face(inward)
      b = face(outward)
      ^outward = a["opposite"]
      ^inward = b["opposite"]
      [p, q] = Enum.slice(chart.rail, stop["segment"], 2)
      forward = ProjectioningManifold.incidence(a["corners"], p, sub(q, p))

      reverse =
        ProjectioningManifold.incidence(
          signed(b["corners"], "B"),
          CardRelationings.point(q, "B"),
          direction(sub(p, q), "A", "B")
        )

      true =
        finite?(forward) and finite?(reverse) and
          abs(forward.parameter + reverse.parameter - 1) < @epsilon

      true = norm(sub(forward.point, stop["a"]["point"])) < @epsilon

      true =
        norm(sub(forward.point, CardRelationings.native_point(reverse.point, "B"))) < @epsilon

      %{
        ordinal: chart.ordinal,
        office: chart.office,
        interface: a["interface"],
        segment: stop["segment"],
        oncoming: forward,
        reciprocal: reverse,
        oncoming_face: inward,
        reciprocal_face: outward,
        cage: Map.take(a, ~w(office seam stitch)),
        installed: nil
      }
    end
  end

  defp law do
    by_id = Map.new(AtRestScene.read().things, &{&1.id, &1})
    phase = BoundedStageOne.phase_registration(by_id)
    law = ProjectioningLaw.read(phase)
    {:error, holds} = ProjectioningLaw.require_integrated(law)

    workshop =
      for chart <- ["A", "B"], into: %{} do
        {:ok, proof} = ProjectioningLaw.workshop_projection(law, chart)
        true = abs(proof.forward.parameter - 0.6) < @epsilon
        true = abs(proof.reverse.parameter - 0.4) < @epsilon
        {chart, Map.take(proof, [:forward, :reverse])}
      end

    valve = ClaspedSections.valve()
    position = valve.references["Station 24"]
    pan = ClaspedSections.seat_pan(position, "A")

    %{
      whole_holds: holds,
      workshop_u13: workshop,
      prepared_locking: law.u13.locking,
      native_24: %{point: position, read: pan["nativeStation24"]}
    }
  end

  defp seventh_stations do
    %{seventh: %{regions: [region | _]}, fixed: %{post: [[x, _, z] | _]}} = Diorama.build()
    [[_, level, _] | _] = points = Enum.take(region.points, 4)
    center = [x, level, z]
    radius = norm(sub(hd(points), center))
    b = signed(points, "B")
    true = residual(points, native(b, "B")) < @epsilon

    intervals =
      points
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.with_index(24)
      |> Enum.map(fn {[p, q], i} ->
        theta = :math.acos(dot(unit(sub(p, center)), unit(sub(q, center))))

        %{
          from: i,
          toward: i + 1,
          a: sub(q, p),
          b: direction(sub(q, p), "A", "B"),
          return_a: sub(p, q),
          length: norm(sub(q, p)),
          arc: radius * theta
        }
      end)

    %{
      source: region.id,
      forward: Enum.to_list(24..27),
      return: Enum.to_list(27..24//-1),
      a_points: points,
      b_points: b,
      intervals: intervals,
      sampled_length: Enum.sum_by(intervals, & &1.length),
      developed: Enum.sum_by(intervals, & &1.arc),
      within_six: region.within_six,
      mounted_binding: nil
    }
  end

  defp face(id) do
    [cage, _] = String.split(id, "/face/")
    Enum.find(CageCensus.resolve(cage)["faces"], &(&1["id"] == id))
  end

  defp finite?(hit),
    do: hit != nil and hit.inside and hit.parameter > @epsilon and hit.parameter < 1 - @epsilon

  defp signed(points, chart), do: Enum.map(points, &CardRelationings.point(&1, chart))
  defp native(points, chart), do: Enum.map(points, &CardRelationings.native_point(&1, chart))
  defp residual(a, b), do: Enum.zip_with(a, b, &norm(sub(&1, &2))) |> Enum.max()

  defp direction(vector, from, toward) do
    [zero, endpoint] = native([[0, 0, 0], vector], from) |> signed(toward)
    sub(endpoint, zero)
  end
end

