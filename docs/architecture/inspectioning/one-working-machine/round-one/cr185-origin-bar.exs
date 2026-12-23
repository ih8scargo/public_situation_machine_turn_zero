defmodule CR185OriginBar do
  alias PublicSituationMachineTurnZero.Architecture.{
    CageCensus,
    CardMotor,
    CardRelationings,
    Computatorium,
    EmbodiedRegarding,
    FurnishingSurface,
    ProjectioningManifold,
    ResponsiveApproach,
    TheatreStanding,
    TransverseRegarding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2]

  @epsilon 1.0e-9

  def read(build, [a, b], [a_to_b, b_to_a]) do
    true = a_to_b.registration != b_to_a.registration
    true = a_to_b.projected_hailing.from.rooming == b_to_a.projected_hailing.toward.rooming
    true = a_to_b.projected_hailing.toward.rooming == b_to_a.projected_hailing.from.rooming

    [reference_frame_a, reference_frame_b] =
      for chart <- ["A", "B"], do: instrument(chart)

    true = inverse(reference_frame_a.registry_bar, reference_frame_b.registry_bar) < @epsilon
    true = inverse(reference_frame_a.working_bar, reference_frame_b.working_bar) < @epsilon
    true = inverse(reference_frame_a.working_seam, reference_frame_b.working_seam) < @epsilon

    a_read = trace_cards(a, b_to_a)
    b_read = trace_cards(b, a_to_b)

    %{
      build: build,
      origin_instrument: %{"A" => reference_frame_a, "B" => reference_frame_b},
      chart_face_counts: %{
        underlying_source_available: 20,
        read_only_native_bar_producer_executed: 20,
        separately_bound_conjoint_consumer: 0,
        card_pairs_per_owner: 10,
        unique_local_law_entering: 2,
        finite_regarding_entering: 2,
        approaching_entering: 2,
        outgoing_entering: 2,
        mounted: 0
      },
      native_owner_card_sequences: [a_read, b_read],
      signed_hailing: [hailing(a_to_b), hailing(b_to_a)],
      next_two_candidate: two_contact(a, a_to_b, b_to_a),
      installed_joint: nil,
      inherited_acquired_gauge_miss: 0.756992307
    }
  end

  defp instrument(chart) do
    zero = CardMotor.native_subject(CardMotor.face(0, "A"))
    reference = Computatorium.reference()
    ground = reference.ground
    recover = &EmbodiedRegarding.read(&1, "monitorPlane", nil, chart)
    rest = recover.(0)
    moved = recover.(9)
    fixed = ~w(seat sacral flatMonitor light camera)
    true = Map.take(rest, fixed) == Map.take(moved, fixed)
    true = rest["sacral"] == point(zero["point"], chart)
    true = rest["eye"]["direction"] != moved["eye"]["direction"]
    true = rest["hips"] != moved["hips"]
    true = rest["cross"] != moved["cross"]

    native_bar = TheatreStanding.bar_reference()
    native_center = midpoint(native_bar)
    two = CardMotor.native_subject(CardMotor.face(2, "A"))
    true = norm(sub(native_center, two["point"])) < @epsilon
    native_five = FurnishingSurface.fifth_projection()
    true = abs(native_five.angle - :math.pi() / 4) < @epsilon
    five_point = point(native_five.point, chart)
    table = point(native_five.table.center, chart)

    five = %{
      zero: point(native_five.zero, chart),
      table: table,
      axis: vector(native_five.axis, chart),
      angle: native_five.angle,
      offset: vector(native_five.offset, chart),
      point: five_point
    }

    true = norm(sub(five_point, add(table, five.offset))) < @epsilon
    posture = ~w(hips hipRegistration eye sacralRay cross prospectiveReturn)

    %{
      ground_zero: point(ground, chart),
      native_zero_source: CardMotor.face(0, chart)["source"],
      source_groundward_zero: five.zero,
      fixed: Map.take(rest, fixed),
      at_zero_degrees: Map.take(rest, posture),
      at_nine_degrees: Map.take(moved, posture),
      rotation_axis: rest["axis"],
      native_two_cross: point(two["point"], chart),
      registry_bar: signed(native_bar, chart),
      working_bar: signed(reference.bar, chart),
      working_seam: signed(reference.seam, chart),
      bar_plane_offset: vector(sub(midpoint(reference.bar), native_center), chart),
      registry_extent: distance(native_bar),
      working_seam_extent: distance(reference.seam),
      five: five,
      mounted_tenth: nil
    }
  end

  defp trace_cards(cards, addressed_hailing) do
    current = TheatreStanding.current_turn(cards)
    %{"index" => 1} = current
    base = FurnishingSurface.ordinary_proposal(cards)
    signed_pocket = Map.take(base, ~w(from pocket address draftDigest holdingCourse))
    base_prospect = Map.take(base, ~w(plane wedgings))
    reference = Computatorium.reference()
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    scan = ResponsiveApproach.command(pose, "bar-regarding", %{"station" => "1"})
    reverse_scan = ResponsiveApproach.command(pose, "bar-regarding", %{"station" => "-1"})
    ^scan = ResponsiveApproach.command(scan, "bar-regarding", %{"station" => "6"})

    charts =
      for {chart, role} <- [{"A", :ft}, {"B", :tf}], into: %{} do
        projected = addressed_hailing.projected_hailing.charts[chart]
        true = norm(sub(projected.own_two, point(base["plane"]["center"], chart))) < @epsilon
        true = inverse(base["plane"]["corners"], projected.receiving_screen, chart) < @epsilon
        zero = TransverseRegarding.locked_curve(reference, %{scan | bar_scan: 0}, base, chart)
        comparison = TransverseRegarding.locked_curve(reference, reverse_scan, base, chart)
        expected = TransverseRegarding.locked_curve(reference, scan, base, chart)
        fixed_from = hd(expected.approaching)
        true = norm(sub(hd(zero.approaching), fixed_from)) < @epsilon
        true = norm(sub(hd(comparison.approaching), fixed_from)) < @epsilon

        true =
          norm(sub(List.last(comparison.approaching), List.last(expected.approaching))) > 0.01

        card_reads =
          for ordinal <- 0..9 do
            {:ok, selected} = CardMotor.command(cards, role, "card", %{"ordinal" => ordinal})
            view = CardMotor.view(selected, chart)
            ^current = TheatreStanding.current_turn(selected)
            proposal = FurnishingSurface.ordinary_proposal(selected)
            ^signed_pocket = Map.take(proposal, ~w(from pocket address draftDigest holdingCourse))
            ^base_prospect = Map.take(proposal, ~w(plane wedgings))
            ^expected = TransverseRegarding.locked_curve(reference, scan, proposal, chart)
            geometry = CardMotor.geometry(view)

            %{
              id: view.card["id"],
              ordinal: ordinal,
              selection_sequence: selected["sequence"],
              bearing: view.regarding.bearing,
              origin: %{seat: view.from.seat, sacral_purchase: view.from.purchase},
              own_two: projected.own_two,
              source_reconstruction: true,
              pointed_prospect: pointed_prospect(selected, chart, proposal, current),
              draws_bar: Enum.any?(geometry, fn {name, _} -> name == "bar" end)
            }
          end

        reverse =
          for ordinal <- 9..0//-1 do
            {:ok, selected} = CardMotor.command(cards, role, "card", %{"ordinal" => ordinal})
            ^current = TheatreStanding.current_turn(selected)
            CardMotor.view(selected, chart).card["id"]
          end

        true = reverse == Enum.map(Enum.reverse(card_reads), & &1.id)
        true = Enum.all?(card_reads, &(&1.origin == hd(card_reads).origin))

        {chart,
         %{
           forward: card_reads,
           return: reverse,
           fixed_bar_from: fixed_from,
           positive:
             Map.take(expected, [:axis, :approaching, :returning, :degrees, :station, :road]),
           negative:
             Map.take(comparison, [:axis, :approaching, :returning, :degrees, :station, :road]),
           zero: Map.take(zero, [:axis, :approaching, :degrees, :station, :road])
         }}
      end

    true = inverse(charts["A"].positive.approaching, charts["B"].positive.approaching) < @epsilon

    %{
      turn: 1,
      source_fields_preserved: true,
      input_card_sequence: cards["sequence"],
      charts: charts
    }
  end

  defp pointed_prospect(selected, chart, proposal, current) do
    request = %{
      "action" => "point",
      "along" => 0,
      "address" => proposal["address"],
      "pivot" => 9,
      "occasion" => FurnishingSurface.ordinary_occasion(selected),
      "holding" => proposal["holdingCourse"]
    }

    {:error, _} =
      CardMotor.command(selected, :ft, "ordinary_regarding", %{request | "occasion" => "stale"})

    case CardMotor.command(selected, :ft, "ordinary_regarding", request) do
      {:ok, aimed} ->
        ^current = TheatreStanding.current_turn(aimed)
        true = aimed["piece"] == selected["piece"]
        newer = FurnishingSurface.ordinary_proposal(aimed)
        keys = ~w(from draftDigest pocket address holdingCourse)
        true = Map.take(newer, keys) == Map.take(proposal, keys)
        optical = newer["opticalPurchase"]
        true = optical["directedReceiving"]

        %{
          status: "prepared",
          degrees: optical["pivot"],
          bearing: newer["bearing"],
          target: point(optical["target"], chart),
          retained_turn: true
        }

      {:error, refusal} ->
        %{status: "refused", reason: refusal}
    end
  end

  defp hailing(reading) do
    native = reading.projected_hailing
    "FIVE · Purchasing Surfacing" = native.from.office
    "TENTH · addressed Hailing" = native.toward.office
    "own TWO" = native.toward.regarding_from
    true = native.from.rooming != native.toward.rooming
    [a, b] = [native.charts["A"], native.charts["B"]]
    true = inverse([a.from_five, a.own_two], [b.from_five, b.own_two]) < @epsilon
    b_screen = b.receiving_screen
    aim = ProjectioningManifold.incidence(b_screen, b.from_five, sub(b.own_two, b.from_five))
    true = aim.inside and abs(aim.parameter - 1) < @epsilon
    nil = reading.finite_following.common_forward_point

    %{
      chart_a: a,
      chart_b: b,
      from: native.from.office,
      toward: native.toward.office,
      receiving_from: native.toward.regarding_from,
      turns: [native.from.turn, native.toward.turn],
      distinct_frames: true,
      prospective_line_to_two_center: aim,
      actual_three_retained: reading.finite_following.cuts,
      actual_common_forward_point: nil,
      mounted_tenth_seam: nil
    }
  end

  defp two_contact(cards, forward, backward) do
    {:ok, selected} = CardMotor.command(cards, :ft, "card", %{"ordinal" => 2})
    view = CardMotor.view(selected, "A")
    rail = hd(view.card["paths"])
    [p, q] = Enum.slice(rail, 1, 2)

    face =
      CageCensus.resolve("EIGHT/3/1/3")["faces"]
      |> Enum.find(&(&1["id"] == "EIGHT/3/1/3/face/Z/1"))

    other =
      CageCensus.resolve("EIGHT/3/1/4")["faces"]
      |> Enum.find(&(&1["id"] == face["opposite"]))

    a = ProjectioningManifold.incidence(face["corners"], p, sub(q, p))
    [start, finish] = signed([q, p], "B")
    b = ProjectioningManifold.incidence(signed(other["corners"], "B"), start, sub(finish, start))
    true = a.inside and b.inside and abs(a.parameter + b.parameter - 1) < @epsilon
    true = inverse([a.point], [b.point]) < @epsilon

    across =
      for x <- [forward, backward] do
        receiver = x.projected_hailing.charts["A"].receiving_screen

        hits =
          for [from, toward] <- Enum.chunk_every(rail, 2, 1, :discard),
              hit = ProjectioningManifold.incidence(receiver, from, sub(toward, from)),
              hit && hit.inside && hit.parameter > 0 && hit.parameter <= 1,
              do: hit

        hits
      end

    %{
      id: view.card["id"],
      office: view.card["office"],
      face: face["id"],
      reciprocal_face: face["opposite"],
      oncoming: a,
      reverse_b: b,
      separate_actual_hailing_screens: across,
      installed_local_receiver: nil
    }
  end

  defp point(p, chart), do: CardRelationings.point(p, chart)
  defp signed(ps, chart), do: Enum.map(ps, &point(&1, chart))

  defp inverse(a, b, chart \\ "B"),
    do:
      Enum.zip_with(a, b, &norm(sub(&1, CardRelationings.native_point(&2, chart)))) |> Enum.max()

  defp midpoint([a, b]), do: scale(add(a, b), 0.5)
  defp distance([a, b]), do: norm(sub(a, b))
  defp vector(v, chart), do: sub(point(v, chart), point([0, 0, 0], chart))
end

