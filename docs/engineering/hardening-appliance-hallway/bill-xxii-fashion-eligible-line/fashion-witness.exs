defmodule BillFashionEligibleLineWitness do
  @moduledoc "Isolated prepared witnesses on the inherited native producers. No material writer is used."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestApertureFacing,
    AtRestNativeIII,
    AtRestTableGauge,
    CardRelationings,
    CardThreshold,
    FurnishingSurface,
    InauguralComingAboard,
    ProjectioningManifold,
    RoomingFashion,
    SeamContacts,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding
  alias PublicSituationMachineTurnZero.Grounding.SeventeenthReference

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2]

  def run(a, b) do
    a_cards = Grounding.diorama_standing(a.token).cards
    b_cards = Grounding.diorama_standing(b.token).cards
    nil = TheatreStanding.current_turn(a_cards)
    nil = TheatreStanding.current_turn(b_cards)

    %{first: %{sequence: _} = origin, successor: %{} = successor} =
      AtRestNativeIII.locative_receipts(b_cards)

    plan = FurnishingSurface.ordinary_proposal(b_cards)
    {before, expected} = opening(b)
    ground = FurnishingSurface.geometry(FurnishingSurface.read(b_cards)["pivot"])
    [first, second] = pockets = InauguralComingAboard.pockets(InauguralComingAboard.prepared())
    native = native_domain(pockets)

    # Keep distinct owners and saved File records. Reuse the exact opening, not fabricated credentials.
    {issue, _} = opening(a)
    true = issue.frame != before.frame
    true = issue.file["id"] != before.file["id"]
    nil = Grounding.here_engaging(b.token, "foreign-holding", expected, "A")
    nil = Grounding.here_engaging(b.token, "personal", List.replace_at(expected, 2, -1), "A")
    nil = before.aperture_facing.approach.aperture.through_along
    nil = before.aperture_facing.authored.aperture.through_along

    local = hypotheses(b_cards, plan, first, second, native)
    selected = prepared_variants(b_cards, plan)
    true = Enum.any?(selected, &(&1.accepted and &1.address == [0, -0.47]))
    true = Enum.any?(selected, &(not &1.accepted and &1.address == [0, -0.48]))
    true = Enum.any?(selected, &(&1.accepted and not &1.matches_saved_Two))

    # Authoring and projection controls are read against copied cards. The ordinary snapshot remains unchanged.
    envelope = FurnishingSurface.read(b_cards)

    {:ok, revised_cards} =
      FurnishingSurface.ordinary_draft(b_cards, %{
        "text" => "Second synthetic authored order",
        "turn" => "0",
        "draft_source" => envelope["draftSource"],
        "expected_occasion" => FurnishingSurface.ordinary_occasion(b_cards)
      })

    revised = FurnishingSurface.ordinary_proposal(revised_cards)
    true = revised["draftDigest"] != plan["draftDigest"]
    true = FurnishingSurface.road_registration(revised)["path"] == before.road.native

    projections =
      for index <- 0..4 do
        copy = regard(b_cards, "interpolate", %{"index" => index})
        {:ok, cards} = copy
        road = FurnishingSurface.road_registration(FurnishingSurface.ordinary_proposal(cards))
        true = road["path"] == before.road.native
        %{index: index, same_native_path: true, phase: 0}
      end

    {after_read, ^expected} = opening(b)
    true = before == after_read
    nil = after_read.material_receipt
    nil = after_read.holding_zeroes.tail.actual_pinning
    nil = after_read.tone
    0 = after_read.new_occupancy

    %{
      application: "dc240e4bfe4e21a0bb9faaf75564796b52e3bd3d",
      natural_source: native,
      locative: %{
        first_address: origin.address,
        successor_address: successor["address"],
        saved_file_scopes_distinct: true,
        receiver_phase: before.seventh.phase,
        local_receiving_chart: before.receiver,
        saved_two_point: before.two.point,
        outer_wall: ground.pivot_lower,
        wall_pivot: ground.pivot,
        old_road: before.road.native,
        old_parallel: before.aperture_facing.approach.stock,
        old_wall_and_two: before.aperture_facing.approach.aperture,
        table_transverse: before.fifth.transverse_pair,
        holding_zero_points: [before.holding_zeroes.head.point, before.holding_zeroes.tail.point],
        new_file_revision_same_native_road: true,
        projection_cases: projections,
        exact_readback: true,
        wrong_holding_and_stale_revision_refused: true,
        material_receipt: after_read.material_receipt,
        occupancy: after_read.new_occupancy
      },
      next_locative_prospect: next_locative_prospect(),
      lawful_pointing_comparators: selected,
      mathematical_only: local
    }
  end

  defp next_locative_prospect do
    profile = CR058HarborFixture.profile()
    cards = Grounding.diorama_standing(profile.token).cards
    binding = InauguralComingAboard.successor_candidate(cards)

    chooser = fn address ->
      InauguralComingAboard.successor_prospect(
        cards,
        Map.merge(binding, %{"address" => address, "placement" => "from-within"})
      )
    end

    {:ok, lower} = chooser.([0, -0.47])
    {:error, _} = chooser.([0, -0.48])

    {:ok, staged, _, _} =
      InauguralComingAboard.confirm_successor(cards, %{
        "holding" => "personal",
        "expected_sequence" => cards["sequence"],
        "face" => "A",
        "lock" => lower
      })

    {:ok, frame} =
      RoomingFashion.frame(
        staged,
        "personal",
        FurnishingSurface.digest(profile.owner <> ":personal")
      )

    proposed = FurnishingSurface.ordinary_proposal(staged)
    true = lower["address"] == proposed["address"]
    true = frame["two"]["address"] != proposed["address"]
    nil = TheatreStanding.current_turn(staged)

    %{
      first_address: frame["one"]["address"],
      ordinary_frame_two_address: frame["two"]["address"],
      prospective_successor_address: lower["address"],
      prospective_height: Enum.at(lower["through"]["toward"], 1),
      prepared_address_mismatch: true,
      outside_stock_guard_refused: true,
      lock_checked_on_copy: true,
      material_receipt: lower["materialReceipt"]
    }
  end

  defp opening(profile) do
    {:ok, state} = Grounding.read(profile.token)
    expected = [state["scope"], state["revision"], state["cardMotor"]["sequence"]]

    {%{} = opening, ^expected} =
      {Grounding.here_engaging(profile.token, "personal", expected, "A"), expected}

    {opening, expected}
  end

  defp regard(cards, action, data) do
    FurnishingSurface.ordinary_regarding(
      cards,
      Map.merge(
        %{"occasion" => FurnishingSurface.ordinary_occasion(cards), "action" => action},
        data
      )
    )
  end

  defp prepared_variants(cards, saved) do
    for along <- [-1, 0],
        address <- [[0, 0], [-0.47, -0.47], [0, -0.47], [0.47, -0.47], [0, -0.48], [0, 0.47]],
        pivot <- [0, 9, 45, 90],
        monitor <- ~w(nearPlane monitorPlane farPlane) do
      scope = %{along: along, address: address, pivot: pivot, monitor: monitor}

      case regard(cards, "point", %{
             "along" => along,
             "address" => address,
             "pivot" => pivot,
             "view" => %{"monitor" => monitor}
           }) do
        {:ok, prepared} ->
          proposal = FurnishingSurface.ordinary_proposal(prepared)
          path = FurnishingSurface.road_registration(proposal)["path"]
          true = Enum.min(Enum.map(path, &Enum.at(&1, 1))) >= 1.536 - 1.0e-9
          true = proposal["from"] == saved["from"]

          Map.merge(scope, %{
            accepted: true,
            plane_center: proposal["plane"]["center"],
            road_floor: Enum.min(Enum.map(path, &Enum.at(&1, 1))),
            matches_saved_Two:
              proposal["address"] == saved["address"] && proposal["pocket"] == saved["pocket"],
            authoring_frame_present: is_map(proposal["authoringFrame"])
          })

        {:error, reason} ->
          Map.merge(scope, %{accepted: false, refusal: reason})
      end
    end
  end

  defp native_domain(pockets) do
    source = CardThreshold.source()
    [half_u, half_v] = source["address"]["stockHalf"]
    half = source["address"]["addressHalf"]
    u_bound = half - half_u
    v_bound = half - half_v
    true = SeventeenthReference.bounded_address?([u_bound, v_bound])
    false = SeventeenthReference.bounded_address?([u_bound, v_bound + 0.000001])
    departure = ProjectioningManifold.inherited_plane(nil)["center"]

    rows =
      Enum.map(pockets, fn pocket ->
        bounds =
          for u <- [-u_bound, u_bound], v <- [-v_bound, v_bound] do
            {:ok, _, _, native} =
              CardThreshold.change(%{"pocket" => pocket}, "A", "particularize", %{
                "u" => u,
                "v" => v
              })

            native["point"]
          end

        [u, v, _] = pocket["basis"]
        [0, 1, 0] = v
        true = abs(Enum.at(u, 1)) < 1.0e-10

        true =
          Enum.all?(bounds, fn [x, y, z] ->
            x > Enum.at(departure, 0) && y < Enum.at(departure, 1) && z > Enum.at(departure, 2)
          end)

        %{
          pocket: pocket["ordinal"],
          center: pocket["center"],
          stock_padded_address_bounds: [[-u_bound, u_bound], [-v_bound, v_bound]],
          y_bounds: bounds |> Enum.map(&Enum.at(&1, 1)) |> Enum.min_max() |> Tuple.to_list(),
          corners: bounds
        }
      end)

    halves = source["seam"]["halfSections"]
    station_points = [hd(hd(halves)["path"]) | Enum.map(halves, &List.last(&1["path"]))]
    first = hd(station_points)
    chord = sub(List.last(station_points), first)
    reference = ProjectioningManifold.chord_basis(chord)
    coefficients = Enum.map(station_points, &CardThreshold.chart(&1, first, reference))

    true =
      Enum.all?(coefficients, fn [u, v, d] ->
        abs(u) < 1.0e-10 && v >= -1.0e-10 && d >= -1.0e-10 && d <= norm(chord) + 1.0e-10
      end)

    %{
      pockets: rows,
      road_departure: departure,
      normalized_trace_coefficients: coefficients,
      native_chord_length: norm(chord),
      authored_floor_for_entire_TURN_ZERO_domain: 1.536,
      wall_ceiling: 1.10,
      minimum_remaining_clearance: 0.436
    }
  end

  defp hypotheses(cards, plan, _first, second, native) do
    plane = Map.take(plan["plane"], ~w(center basis corners))

    base = %{
      plane: plane,
      here: hd(hd(native.pockets).corners),
      phase: %{office: "numeric hypothesis"}
    }

    [x, _, z] = plane["center"]
    wall = [4.0, 0.5, -1.0]
    exit = [x, 0.5, z]
    delta = sub(exit, wall)
    start = sub(wall, scale(delta, 0.4))
    tail = add(exit, scale(delta, 0.25))
    positive = [start, tail]
    negative = Enum.reverse(positive)
    on_edge = List.replace_at(wall, 0, 5.0)
    edge_delta = sub(exit, on_edge)
    edge = [sub(on_edge, scale(edge_delta, 0.4)), add(exit, scale(edge_delta, 0.25))]
    rising = [start, List.replace_at(tail, 1, 0.75)]

    numerical_road = fn path ->
      %{
        "path" => path,
        "registration" => "isolated geometry control",
        "bearing" => plan["bearing"]
      }
    end

    read = fn path, chart ->
      AtRestApertureFacing.read(cards, base, numerical_road.(path), nil, chart)
    end

    a = read.(positive, "A")
    b = read.(positive, "B")
    joint = a.authored.aperture.through_along
    inverse = b.authored.aperture.through_along
    true = a.width_preserved and b.width_preserved
    4.0 = a.width * 1.0
    true = norm(sub(joint.entry.point, wall)) < 1.0e-9
    true = norm(sub(joint.exit.point, exit)) < 1.0e-9
    true = norm(sub(joint.entry.point, inverse.inverse.toward)) < 1.0e-9
    true = norm(sub(joint.exit.point, inverse.inverse.from)) < 1.0e-9
    nil = read.(negative, "A").authored.aperture.through_along
    nil = read.(edge, "A").authored.aperture.through_along
    nil = read.(rising, "A").authored.aperture.through_along
    nil = a.inter_ship_passage
    %{} = plan["authoringFrame"]
    [_u, v_span] = second["halfSpans"]
    [_, y0, _] = second["center"]
    v_required = (0.5 - y0) * CardThreshold.source()["address"]["addressHalf"] / v_span
    false = SeventeenthReference.bounded_address?([0, v_required])
    upper_limit_v = (1.10 - y0) * CardThreshold.source()["address"]["addressHalf"] / v_span
    bar = SeamContacts.finite_course(FurnishingSurface.geometry(0).bar, positive, "A")
    gauge = SeamContacts.finite_course(AtRestTableGauge.gauge().section, positive, "A")
    0 = bar["distinctContacts"]
    0 = gauge["distinctContacts"]

    %{
      start: start,
      tail: tail,
      wall: wall,
      two: exit,
      chart_B: Enum.map(positive, &CardRelationings.point(&1, "B")),
      required_current_pocket_v_for_same_height: v_required,
      upper_limit_current_pocket_v_for_any_horizontal_crossing: upper_limit_v,
      local_width: a.width,
      native_positive: joint,
      reciprocal_positive: inverse,
      opening_context_carries_no_join: is_nil(a.inter_ship_passage),
      reversed_boundary_rising_refused: true,
      bar: bar,
      fixed_gauge: gauge,
      material_election: nil,
      prospective_authority: nil
    }
  end
end

{_, profiles} =
  Code.eval_file(Path.join(File.cwd!(), "test/browser/gobbs_here_engaging_fixture.exs"))

output = BillFashionEligibleLineWitness.run(profiles[:first], profiles[:second])
File.write!(System.fetch_env!("PSM_FASHION_WITNESS"), Jason.encode!(output, pretty: true))
