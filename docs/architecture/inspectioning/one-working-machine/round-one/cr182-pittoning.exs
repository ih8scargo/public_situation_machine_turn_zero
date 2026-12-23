defmodule CR182Pittoning do
  alias PublicSituationMachineTurnZero.Grounding

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    CageCensus,
    CardMotor,
    CardRelationings,
    ClosingFraming,
    CommonPittoning,
    Computatorium,
    DirectedSleeve,
    FurnishingSurface,
    ProjectioningManifold,
    ReceivedHailing,
    ResponsiveApproach,
    TheatreStanding,
    TraversalingPurchase,
    TransverseRegarding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @tolerance 1.0e-9

  def run(build, entrance, expected, receipt, prior) do
    "B" = receipt["receiving"]["chart"]
    0 = receipt["receiving"]["turn"]
    1 = receipt["issuing"]["turn"]
    nil = get_in(receipt, ~w(optical_approach finite_following common_forward_point))

    cards = Grounding.diorama_standing(entrance).cards
    {:ok, before} = Grounding.read(entrance)
    opening = Grounding.here_engaging(entrance, "personal", expected, "B")
    ~w(NINTH SEVENTH FIFTH TWO) = opening.route

    true =
      Enum.zip_with(opening.receiver.corners, receipt["receiving"]["screen"], &norm(sub(&1, &2)))
      |> Enum.all?(&(&1 < @tolerance))

    geometry = Computatorium.reference()
    positive = selection(cards, geometry, opening, receipt)
    ^cards = Grounding.diorama_standing(entrance).cards
    {:ok, ^before} = Grounding.read(entrance)
    native = receipt["reference_bar"]["reference"]
    fixed_bar = bar(native)
    square = squares(fixed_bar, geometry.bar)
    cross = crossing()
    depth = stopping(receipt)

    prepared_edge = prior["ledging"]
    true = prepared_edge["interface"] == "EIGHT/face/Z/4/3/1"

    true =
      abs(prepared_edge["forward_a"]["parameter"] + prepared_edge["reverse_b"]["parameter"] - 1) <
        @tolerance

    %{
      build: build,
      actual_hailing: %{
        turns: [1, 0],
        native_opening_route: opening.route,
        exact_receiver_corners: true
      },
      receipt_bar: fixed_bar,
      references: %{
        on_on: %{
          a: geometry.bar,
          b: sign(geometry.bar),
          extent: length_of(geometry.bar),
          station_limit: TransverseRegarding.limit()
        },
        working_seam: %{
          a: geometry.seam,
          b: sign(geometry.seam),
          extent: length_of(geometry.seam)
        },
        on_on_to_receipt_axes_dot: dot(direction(geometry.bar), direction(native["here"])),
        prepared_square_closing: square,
        prepared_crossing: cross,
        same_occurrence_pittoning_mount: nil
      },
      selection: positive,
      stopped_source_depth: depth,
      retained_screen_uv:
        Map.new(receipt["optical_approach"]["finite_following"]["cuts"], fn {id, cut} ->
          {id, Map.take(cut["hit"], ~w(parameter uv inside))}
        end),
      same_rows_during_measurement: true,
      ledging: ledging(prepared_edge, positive.locked_curve_a.approaching),
      carried_card_contacts: length(prior["card_cage_contacts"]),
      effective_gauge_miss: 0.756992307
    }
  end

  defp bar(%{"here" => [first, last] = a, "over_across" => b, "chord" => 6} = native) do
    true = inverse_residual(a, b) < @tolerance
    center = midpoint(a)
    true = abs(norm(sub(center, first)) - 3) < @tolerance
    true = abs(norm(sub(last, center)) - 3) < @tolerance

    %{
      source: native["source"],
      a: a,
      b: b,
      direction_a: direction(a),
      direction_b: direction(b),
      inverse_residual: inverse_residual(a, b),
      comparison_halves_a: [[first, center], [center, last]],
      comparison_halves_b: [sign([first, center]), sign([center, last])],
      chord: 6,
      independently_furnished_halves: native["independent_partial_sources"]
    }
  end

  defp squares(bar, on_on) do
    [floor, oncoming, reciprocal, ceiling] = ClosingFraming.offices()
    true = oncoming.a.center == reciprocal.a.center
    true = dot(oncoming.a.normal, reciprocal.a.normal) == -1
    true = dot(oncoming.b.normal, reciprocal.b.normal) == -1
    true = Enum.sort(oncoming.a.corners) == Enum.sort(reciprocal.a.corners)

    intervals =
      Enum.zip_with(
        [floor, oncoming, reciprocal],
        [oncoming, reciprocal, ceiling],
        &norm(sub(&2.a.center, &1.a.center))
      )

    true = intervals == [6, 0, 6]
    [start, finish] = [floor.a.center, ceiling.a.center]
    advance = sub(finish, start)
    hit = ProjectioningManifold.incidence(oncoming.a.corners, start, advance)
    back = ProjectioningManifold.incidence(reciprocal.a.corners, finish, scale(advance, -1))
    [start_b, finish_b] = sign([start, finish])

    forward_b =
      ProjectioningManifold.incidence(oncoming.b.corners, start_b, sub(finish_b, start_b))

    true =
      Enum.all?([hit, back, forward_b], &(&1.inside and abs(&1.parameter - 0.5) < @tolerance))

    [bar_start, bar_end] = bar.a
    [bar_start_b, bar_end_b] = bar.b
    path = sub(bar_end, bar_start)
    bar_cut = ProjectioningManifold.incidence(oncoming.a.corners, bar_start, path)

    bar_return =
      ProjectioningManifold.incidence(
        reciprocal.b.corners,
        bar_end_b,
        sub(bar_start_b, bar_end_b)
      )

    true = bar_cut.inside and bar_cut.parameter > 0 and bar_cut.parameter < 1
    true = bar_return.inside and abs(bar_cut.parameter + bar_return.parameter - 1) < @tolerance
    true = inverse_residual([bar_cut.point], [bar_return.point]) < @tolerance
    [short_start, short_end] = on_on

    nil =
      ProjectioningManifold.incidence(
        oncoming.a.corners,
        short_start,
        sub(short_end, short_start)
      )

    %{
      offices: [floor, oncoming, reciprocal, ceiling],
      ordered_intervals: intervals,
      oncoming: hit,
      reciprocal: back,
      oncoming_b: forward_b,
      reference_bar_cut_a: bar_cut,
      reference_bar_return_b: bar_return,
      on_on_parallel_cut: nil,
      acquisition: nil
    }
  end

  defp crossing do
    thing = Enum.find(AtRestScene.read().things, &(&1.id == "projectioning-crossing"))
    a = ProjectioningManifold.crossing_regard(thing, "A")
    b = ProjectioningManifold.crossing_regard(thing, "B")
    true = inverse_residual(a.circuit, b.circuit) < @tolerance
    true = a.edge_extent == 4

    %{
      source: a.source,
      a: a.diagonals,
      b: b.diagonals,
      square_extent: a.edge_extent,
      installed_crossing: a.installed_crossing
    }
  end

  defp selection(cards, reference, opening, receipt) do
    base = FurnishingSurface.ordinary_proposal(cards)

    request = %{
      "action" => "point",
      "along" => 0,
      "address" => base["address"],
      "pivot" => 9,
      "occasion" => FurnishingSurface.ordinary_occasion(cards),
      "holding" => "personal"
    }

    {:ok, selected} = CardMotor.command(cards, :ft, "ordinary_regarding", request)

    {:error, _} =
      CardMotor.command(cards, :ft, "ordinary_regarding", %{request | "occasion" => "stale"})

    {:error, _} =
      CardMotor.command(cards, :ft, "ordinary_regarding", %{request | "address" => [1, 1]})

    {:error, _} = CardMotor.command(cards, :tf, "ordinary_regarding", request)
    true = TheatreStanding.current_turn(selected) == TheatreStanding.current_turn(cards)

    proposal = FurnishingSurface.ordinary_proposal(selected)

    true =
      Map.take(base, ~w(from pocket address draftDigest holdingCourse)) ==
        Map.take(proposal, ~w(from pocket address draftDigest holdingCourse))

    "directed optical election" = proposal["bearingSource"]
    true = is_map(proposal["authoringFrame"])
    optical = proposal["opticalPurchase"]
    true = optical["directedReceiving"]
    true = optical["eye"]["origin"] != optical["projection"]["origin"]

    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    scan = ResponsiveApproach.command(pose, "bar-regarding", %{"station" => "1"})
    scan = ResponsiveApproach.command(scan, "curvature-lock", %{"reference" => "from"})
    ^scan = ResponsiveApproach.command(scan, "bar-regarding", %{"station" => "6"})
    a = TransverseRegarding.locked_curve(reference, scan, proposal, "A")
    b = TransverseRegarding.locked_curve(reference, scan, proposal, "B")
    true = inverse_residual(a.approaching, b.approaching) < @tolerance
    true = a.returning == Enum.reverse(a.approaching)
    true = b.returning == Enum.reverse(b.approaching)
    true = a.road.fraction == 0.2
    nil = opening.material_receipt

    screen = proposal["plane"]["corners"]
    signed_screen = sign(screen)

    rays =
      Map.new(
        [{"eye", optical["eye"]}, {"light", optical["projection"]}],
        fn {name, ray} ->
          native = ProjectioningManifold.incidence(screen, ray["origin"], ray["direction"])
          [start, stop] = sign([ray["origin"], add(ray["origin"], ray["direction"])])
          reciprocal = ProjectioningManifold.incidence(signed_screen, start, sub(stop, start))
          true = inverse_residual([native.point], [reciprocal.point]) < @tolerance
          {name, %{pocket: ray["receiving"], screen_a: native, screen_b: reciprocal}}
        end
      )

    {_, _, _, _, _, selected_seventh} =
      TraversalingPurchase.seventh_transfer(
        proposal["plane"]["center"],
        proposal["plane"]["basis"],
        proposal["control"]
      )

    sources = receipt["receiving"]["traces"]
    original = trace(sources, opening.seventh.corners)

    true =
      Enum.zip_with(sources, original, fn archived, replay ->
        abs(archived["hit"]["parameter"] - replay.hit.parameter) < @tolerance and
          archived["interval"] == replay.interval
      end)
      |> Enum.all?()

    selected_traces = trace(sources, sign(selected_seventh))
    selected_gap = ReceivedHailing.depth_gap(selected_traces, receipt["bounds"])

    optical_approach = receipt["optical_approach"]
    retained = optical_approach["approaching"]

    retained_recut =
      ReceivedHailing.finite_following(
        signed_screen,
        ray(optical_approach["furnished_ray_in_approaching_chart"]),
        %{"eye" => ray(retained["ray"]), "light" => ray(retained["light"])}
      )

    common = CommonPittoning.read(opening.receiver.corners, opening.seventh.corners)

    %{
      turn: proposal["from"],
      pocket: proposal["pocket"],
      address: proposal["address"],
      pivot: 9,
      prior_bearing: base["bearing"],
      signed_bearing_a: proposal["bearing"],
      signed_bearing_b: -proposal["bearing"],
      wedging_source: a.source,
      axis_source: a.axis_source,
      locked_curve_a: Map.take(a, [:approaching, :returning, :axis, :degrees, :station, :road]),
      locked_curve_b: Map.take(b, [:approaching, :returning, :axis, :degrees, :station, :road]),
      original_screen_b: opening.receiver.corners,
      selected_screen_b: signed_screen,
      independent_rays: rays,
      retained_hailing_rays_on_selected_screen: retained_recut,
      offered_traces_on_replayed_seventh: original,
      offered_traces_on_selected_seventh: selected_traces,
      selected_gap: selected_gap,
      selected_seventh_b: sign(selected_seventh),
      monitor: optical["monitorObstruction"],
      common_original_screen_seventh: common,
      controls: ~w(stale_occasion outside_pocket wrong_role outside_bar_station),
      actual_tail_pinning: nil,
      accepted_interval: nil
    }
  end

  defp ledging(carried, path) do
    face =
      CageCensus.resolve("EIGHT/3/1/3")["faces"]
      |> Enum.find(&(&1["interface"] == carried["interface"]))

    comparisons =
      path
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.map(fn [from, toward] ->
        hit = ProjectioningManifold.incidence(face["corners"], from, sub(toward, from))

        %{
          line: [from, toward],
          hit: hit,
          interior: hit != nil and hit.inside and hit.parameter > 0 and hit.parameter < 1
        }
      end)

    carried
    |> Map.take(~w(interface forward_a reverse_b edge appointed_physical_edge))
    |> Map.put("wedging_on_same_face", comparisons)
  end

  defp trace(offers, corners) do
    Enum.map(offers, &DirectedSleeve.trace(&1["from"], &1["toward"], corners, "B"))
  end

  defp stopping(receipt) do
    bounds = receipt["bounds"]
    traces = receipt["receiving"]["traces"]

    inputs =
      Enum.map(traces, fn row ->
        %{
          interval: row["interval"],
          hit: %{inside: row["hit"]["inside"], parameter: row["hit"]["parameter"]}
        }
      end)

    native = ReceivedHailing.depth_gap(inputs, bounds)
    true = abs(native.distance - receipt["receiving_gap"]["distance"]) < @tolerance
    "before" = native.side
    [lo, hi] = bounds

    reversed =
      Enum.map(inputs, fn row -> put_in(row, [:hit, :parameter], 1 - row.hit.parameter) end)

    reverse_gap = ReceivedHailing.depth_gap(reversed, [-hi, -lo])
    "after" = reverse_gap.side
    true = abs(reverse_gap.distance - native.distance) < @tolerance
    %{bounds: bounds, native: native, reverse_signed_coordinate: reverse_gap, traces: traces}
  end

  defp ray(%{"origin" => origin, "direction" => direction}) do
    %{origin: origin, direction: direction}
  end

  defp direction([a, b]), do: unit(sub(b, a))
  defp length_of([a, b]), do: norm(sub(b, a))
  defp midpoint([a, b]), do: scale(add(a, b), 0.5)
  defp sign(points), do: Enum.map(points, &CardRelationings.point(&1, "B"))

  defp inverse_residual(a, b) do
    Enum.zip_with(a, b, &norm(sub(&1, CardRelationings.native_point(&2, "B"))))
    |> Enum.max()
  end
end

