defmodule PublicSituationMachineTurnZero.Architecture.AtRestClosure do
  @moduledoc "The finite Footing comparison bound to the held ON-ON occasion."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestEncompassing,
    AtRestFootings,
    AtRestSuccessor,
    AtRestStationRegistration,
    AtRestStorybooking,
    CardRelationings,
    CardThreshold,
    CommonPittoning,
    Computatorium,
    FootingPassage,
    InauguralComingAboard,
    ProjectioningManifold,
    ResponsiveApproach,
    TheatreStanding,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @relations ~w(from through toward)
  @footings ~w(first second)
  @arrangements ~w(alongside within)
  @epsilon 1.0e-9

  def begin(cards, holding, election) do
    receipt = get_in(cards, ["inaugural_coming_aboard", "evidence"])

    pocket =
      Enum.find(
        InauguralComingAboard.pockets(receipt["door"]),
        &(&1["key"] == election.subject.pocket)
      )

    with %{} = pocket <- pocket do
      footings = AtRestFootings.read(cards)
      successor = AtRestSuccessor.read(cards, holding)
      fit = fit(successor, footings, pocket)
      encompassing = AtRestEncompassing.read(cards, election)
      pockets = InauguralComingAboard.pockets(receipt["door"])
      adjacent = Enum.find(pockets, &(&1["key"] != pocket["key"]))
      cob = AtRestStorybooking.cob(cards, election.regarding_side)
      held = Map.take(election.subject, [:source, :revision, :file, :pocket, :address, :turn])

      {:ok,
       %{
         fit: fit,
         following: AtRestStorybooking.following(cards, election.regarding_side),
         held_cob: held_cob(cob),
         held: held,
         framing: %{offices: successor.offices, landinging: successor.recorded_landing},
         footing_framing: %{extent: footings.extent, signed_intervals: footings.signed_intervals},
         from_here: election.instrument.from_here,
         six: election.instrument.six,
         origin_station: election.approach.bar_scan,
         side: election.side,
         native: footings.native,
         relations: [0 | Enum.map(footings.footings, & &1.station)],
         hold: "from",
         reclasp: false,
         selected: nil,
         half: 0,
         arrangement: nil,
         pocket_pair: [pocket, adjacent],
         reservation: reserve(encompassing.road),
         facets: reciprocal_facets(pockets, pocket, encompassing.road),
         facet_direction: nil,
         body_regard: false,
         head_turn: 0,
         preceding: preceding(TheatreStanding.current_turn(cards)),
         receiving_boundary:
           receiving_boundary(
             receipt["door"],
             pocket,
             successor,
             fit,
             election.instrument.light,
             machine_piece(holding, held, election, encompassing, cob)
           ),
         approach: light_approach(fit, pocket, election.instrument),
         opening: successor.opening,
         ceiling: successor.ceiling,
         encompassing: encompassing,
         letter: 1
       }}
    else
      _ -> {:error, "The held ON-ON subject needs an elected Pocketing in the signed ROOMING."}
    end
  end

  def operate(%{reclasp: false} = state, %{"action" => "hold", "value" => relation})
      when relation in @relations,
      do: {:ok, %{state | hold: relation}}

  def operate(%{reclasp: false} = state, %{
        "action" => "shift",
        "relation" => relation,
        "delta" => delta
      })
      when relation in @relations and delta in [-1, 1] do
    index = Enum.find_index(@relations, &(&1 == relation))
    stations = List.update_at(state.relations, index, &(&1 + delta))

    cond do
      relation == state.hold ->
        {:error, "The held #{String.upcase(relation)} reference cannot move."}

      hd(stations) < 0 || List.last(stations) >= length(state.native) ||
          Enum.uniq(Enum.sort(stations)) != stations ->
        {:error, "The relative movement would leave the ordered native interval."}

      true ->
        {:ok,
         %{
           state
           | relations: stations,
             selected: nil,
             half: 0,
             facet_direction: nil,
             body_regard: false
         }}
    end
  end

  def operate(%{reclasp: false} = state, %{"action" => "reclasp"}),
    do: {:ok, %{state | reclasp: true}}

  def operate(state, %{"action" => "letter", "value" => address}) when is_integer(address) do
    if Enum.any?(state.encompassing.letters, &(&1["index"] == address)),
      do: {:ok, %{state | letter: address}},
      else: {:error, "Elect a native inscription-letter address from this held Road."}
  end

  def operate(state, %{"action" => "arrange", "value" => relation})
      when relation in @arrangements,
      do:
        {:ok,
         %{
           state
           | arrangement: relation,
             selected: nil,
             half: 0,
             facet_direction: nil,
             body_regard: false
         }}

  def operate(%{arrangement: relation, selected: selected} = state, %{
        "action" => "facet",
        "value" => direction
      })
      when relation in @arrangements and selected in @footings and
             direction in ~w(toward135 toward45),
      do: {:ok, %{state | facet_direction: direction, body_regard: false}}

  def operate(state, %{"action" => "body"}),
    do: {:ok, %{state | body_regard: !state.body_regard, facet_direction: nil, head_turn: 0}}

  def operate(%{body_regard: true} = state, %{"action" => "head", "value" => turn})
      when turn in ["0", "25"],
      do: {:ok, %{state | head_turn: String.to_integer(turn)}}

  def operate(state, %{"action" => "fit", "value" => which}) when which in @footings do
    if state.fit.carriers[which].centered_clear,
      do: {:ok, %{state | selected: which, half: 0, facet_direction: nil, body_regard: false}},
      else: {:error, "This centered source section leaves the finite collar bore."}
  end

  def operate(state, %{"action" => "fit", "value" => "coincident"}) do
    %{segment_a: first, segment_b: second} = state.fit.interference
    {:error, "Coincident Footings occupy the shared section at #{first} and #{second}."}
  end

  def operate(state, %{"action" => "fit", "value" => "offset"}) do
    %{offset_margin: margin, thickness: offset} = state.fit

    {:error,
     "The first carrier shifted #{offset} along the receiving V axis interferes with both collars (margin #{Float.round(margin, 6)})."}
  end

  def operate(%{selected: selected, half: half} = state, %{"action" => "half"})
      when selected in @footings and half < 2,
      do: {:ok, %{state | half: half + 1}}

  def operate(_state, %{"action" => "entry"}),
    do:
      {:error,
       "Successor entry remains held. The appointed Machine Piece needs the two phase-specific Cushion footprints and the signed finite Needle–Collar contact in this File, TERM and TURN. Projectioning requires its installed Screen and forward Ray/Light WIDTH."}

  def operate(%{reclasp: true}, %{"action" => action})
      when action in ["hold", "shift", "reclasp"],
      do:
        {:error,
         "RE-CLASPING is prepared. Return to the held ON-ON source before re-referencing."}

  def operate(_, _),
    do: {:error, "Elect one centered Footing and stay within the two HALF approach."}

  def read(state) do
    state
    |> Map.drop([:native, :approach, :pocket_pair])
    |> Map.put(:relations, Enum.map(state.relations, &Enum.at(state.native, &1)))
    |> Map.put(:light, Enum.at(state.approach, state.half))
    |> Map.put(:sequence, sequence(state))
    |> Map.update!(:receiving_boundary, fn boundary ->
      Map.put(boundary, :carrier, get_in(state.fit, [:carriers, state.selected, :address]))
    end)
  end

  @doc "Read an existing authorized Footing operation or refusal against its own prior state."
  def operation_read(before, result, action) do
    chart = before.side

    points = &operation_points(&1, action, chart)

    scope =
      Map.merge(before.held, %{
        stations: before.relations,
        settings_before: settings(before),
        geometry_source:
          if(action == "head",
            do: "AtRestEncompassing · filed prepared Head Regard",
            else: "AtRestFootings.read/1 · signed native Footing coordinates"
          )
      })

    case result do
      {:ok, after_state} ->
        scope =
          Map.merge(scope, %{
            after_stations: after_state.relations,
            settings_after: settings(after_state)
          })

        AtRestStationRegistration.out_read(
          scope,
          chart,
          action,
          points.(before),
          points.(after_state)
        )

      {:error, reason} ->
        AtRestStationRegistration.held_read(scope, chart, action, points.(before), reason)
    end
    |> Map.put(:operation_scope, :prepared_on_on)
    |> Map.put(:settings_return, settings(before))
  end

  defp operation_points(state, "head", chart) do
    pose = state.encompassing.body.regards[state.head_turn]
    points = [pose["sacral"], pose["eye"]["origin"], pose["hips"]["left"], pose["hips"]["right"]]
    Enum.map(points, &CardRelationings.point(&1, chart))
  end

  defp operation_points(state, _action, chart) do
    Enum.map(state.relations, fn index ->
      state.native |> Enum.at(index) |> Map.fetch!(:point) |> CardRelationings.point(chart)
    end)
  end

  defp settings(state) do
    Map.take(state, [
      :arrangement,
      :body_regard,
      :facet_direction,
      :half,
      :head_turn,
      :hold,
      :letter,
      :reclasp,
      :selected
    ])
  end

  defp held_cob(nil), do: nil

  defp held_cob(cob),
    do: Map.take(cob, [:turn, :opening, :pin, :head, :tail, :phase, :yt_toward_yt, :seventh])

  defp machine_piece(holding, held, election, encompassing, retained_cob) do
    subject = election.subject
    piece = TraversalingPurchase.medium()["machinePiece"]
    point = &CardRelationings.point(&1, election.regarding_side)

    %{
      appointment: "Constitutioning Human Machine Piece",
      source: piece["id"],
      holding: holding,
      binding: held,
      chart: election.regarding_side,
      fittings:
        piece["fittings"]
        |> Map.take(~w(sail needle collar human-bearing main-projection))
        |> Map.new(fn {name, lines} ->
          {name, Enum.map(lines, &Enum.map(&1, point))}
        end),
      ribbon_cap: Enum.map(subject.section, point),
      prepared_receiver: Enum.map(subject.receiver["corners"] || [], point),
      aperture_widths:
        ProjectioningManifold.aperture_widths(
          election.instrument.eye,
          election.instrument.light,
          election.regarding_side
        ),
      projection:
        if(held.source["roadRegistration"] == encompassing.road["registration"],
          do: encompassing.projection
        ),
      retained_common_pittoning:
        if(retained_cob,
          do: %{
            turn: retained_cob.turn,
            intersection: CommonPittoning.read(retained_cob.reference, retained_cob.seventh)
          }
        ),
      signed_loaded_purchase: nil,
      installed_screen: nil,
      mounted_ray_light_width: nil
    }
  end

  defp preceding(nil), do: nil

  defp preceding(turn), do: Map.take(turn, ~w(index revision material pocket succession))

  defp reserve(%{"interval" => [from, toward]} = road) do
    mid = (from + toward) / 2

    %{
      source: road["identity"],
      registration: road["registration"],
      interval: [from, toward],
      here: [from, mid],
      projection_toward_here: [toward, mid],
      developed: road["developed"],
      remainder: road["developed"] - (toward - from)
    }
  end

  defp sequence(%{arrangement: arrangement, selected: selected} = state)
       when arrangement in @arrangements and selected in @footings do
    other = Enum.find(@footings, &(&1 != selected))
    standing = state.fit.carriers[other]
    incoming = state.fit.carriers[selected]
    [pocket, adjacent] = state.pocket_pair
    sweep = sweep(incoming, state.fit)

    neighbour =
      FootingPassage.neighbour(
        arrangement,
        standing,
        incoming,
        state.fit,
        sweep.travel,
        pocket,
        adjacent
      )

    %{
      arrangement: arrangement,
      pocketing: %{
        standing: neighbour.standing_pocket,
        approaching: neighbour.incoming_pocket,
        parent: neighbour.parent
      },
      framing: %{
        footings: state.footing_framing,
        cob: %{line: state.encompassing.relations.receiving, centered_six: state.six},
        larger: state.framing,
        next_footing: %{
          address: incoming.address,
          sections: neighbour.poses.incoming,
          receipt: nil
        }
      },
      cob: %{
        from: state.held.turn,
        retained: state.held_cob,
        head:
          CardRelationings.point(
            state.encompassing.body.head["projected"]["point"],
            state.following.chart
          ),
        tail:
          CardRelationings.point(
            state.encompassing.body.retained_tail["point"],
            state.following.chart
          ),
        interval: state.reservation.interval,
        following: state.following,
        prior_pocket: pocket["key"],
        toward: if(arrangement == "within", do: pocket["key"], else: adjacent["key"]),
        outstanding: arrangement == "within",
        release: nil
      },
      held: state.held,
      preceding: state.preceding,
      standing: %{
        address: standing.address,
        source: standing.source,
        interval: state.reservation.here,
        pose: nil
      },
      incoming: %{
        address: incoming.address,
        source: incoming.source,
        interval: state.reservation.projection_toward_here,
        direction: "UP FROM DOWN UNDER FROM HERE · THROUGHBY Projectioning TOWARD HERE"
      },
      sweep: sweep,
      trial_neighbour: neighbour,
      occupied_preceding: state.fit.interference,
      installed_support: nil,
      same_door_qualified: false,
      receipt: nil
    }
  end

  defp sequence(_), do: nil

  # A continuous straight translation of the two inlet sections. Swept bounds are
  # conservative against named stationary stock and carry no installed Standing pose.
  defp sweep(incoming, fit) do
    [up | _] = fit.basis
    corners = Enum.concat(incoming.section)
    axial = Enum.map(corners, &dot(sub(&1, fit.a), up))
    {low, high} = Enum.min_max(axial)
    travel = [-fit.thickness - high, fit.thickness - low]

    swept =
      for displacement <- travel, corner <- corners, do: add(corner, scale(up, displacement))

    %{
      travel: travel,
      bounds: Enum.map(bounds(swept), &Tuple.to_list/1),
      bore_margins: incoming.margins,
      nearest_stock: nearest_stock(swept),
      installed_standing_clear: nil
    }
  end

  defp reciprocal_facets(pockets, pocket, road) do
    other = Enum.find(pockets, &(&1["key"] != pocket["key"]))
    [_, v, _] = pocket["basis"]
    [u_span, v_span] = pocket["halfSpans"]
    pivot = pocket["center"]
    axis = [0, -1, 0]
    left = RoomRibbon.rotate([1, 0, 0], axis, :math.pi() / 4)
    right = RoomRibbon.rotate(left, axis, :math.pi() / 2)
    a = facet(pivot, [left, v, cross(left, v)], u_span, v_span)
    b = facet(pivot, [right, v, cross(right, v)], u_span, v_span)
    displaced = add(sub(pivot, left), scale(v, 2 * v_span))

    %{
      source: reserve(road),
      axis: axis,
      originals:
        Enum.map([pocket, other], &Map.take(&1, ~w(key center footprint basis halfSpans))),
      native_separation: norm(sub(other["center"], pivot)),
      line: [sub(pivot, scale(v, v_span)), add(pivot, scale(v, v_span))],
      toward135: %{
        from: a,
        toward: b,
        origin: sub(pivot, left),
        hit: ProjectioningManifold.incidence(b.corners, sub(pivot, left), left)
      },
      toward45: %{
        from: b,
        toward: a,
        origin: sub(pivot, right),
        hit: ProjectioningManifold.incidence(a.corners, sub(pivot, right), right)
      },
      displaced_control: ProjectioningManifold.incidence(b.corners, displaced, left),
      inverse_residual: norm(sub(left, RoomRibbon.rotate(right, axis, -:math.pi() / 2))),
      occupied_passage: nil
    }
  end

  defp facet(pivot, basis, u, v),
    do: %{
      basis: basis,
      corners:
        Enum.map(
          [[-u, -v, 0], [u, -v, 0], [u, v, 0], [-u, v, 0]],
          &CardThreshold.resolve(&1, pivot, basis)
        )
    }

  defp receiving_boundary(door, pocket, successor, fit, light, piece) do
    survey = ResponsiveApproach.rooming(door)
    [_, %{opening: mouth}, _] = fit.interfaces
    [floor_a, ceiling_a] = fit.normals.a
    [floor_b, ceiling_b] = fit.normals.b
    reciprocal = Enum.map(mouth, &CardRelationings.point(&1, "B"))
    returned = Enum.map(reciprocal, &CardRelationings.native_point(&1, "B"))

    %{
      door: Map.take(survey, ~w(id floorSource thresholdSource)),
      pocket: pocket["key"],
      passage: FootingPassage.boundary(survey, fit, light),
      shared: %{
        ceiling:
          successor.ceiling
          |> Map.take([:a, :b, :qualification])
          |> Map.put(:receiving_normal, %{a: ceiling_a, b: ceiling_b}),
        flooring:
          successor.opening
          |> Map.take([:a, :b, :mounted_entry])
          |> Map.put(:receiving_normal, %{a: floor_a, b: floor_b}),
        separation: norm(sub(successor.ceiling.a, successor.opening.a)),
        trial_mouth: %{
          a: mouth,
          b: reciprocal,
          returned: returned,
          residual: mouth |> Enum.zip_with(returned, &norm(sub(&1, &2))) |> Enum.max()
        }
      },
      support: %{
        machine_piece: piece,
        stock: fit.nearest_stock,
        installed: fit.mounted,
        receipt: fit.receipt
      },
      light: %{
        source: light.source,
        origin: light.origin,
        direction: light.direction,
        incidence: ProjectioningManifold.incidence(mouth, light.origin, light.direction)
      }
    }
  end

  defp fit(successor, footings, pocket) do
    %{floor: floor, ceiling: boundary} = successor.frame
    {basis, signed_carriers} = AtRestSuccessor.inlet(successor.frame, footings.footings, pocket)
    [up | _] = basis
    place = &CardThreshold.resolve(&1, boundary, basis)
    [u, v] = pocket["halfSpans"]
    [first | _] = footings.footings
    stock = first.trial.thickness

    carriers =
      Map.new(Enum.zip(@footings, signed_carriers), fn {key, carrier} ->
        flat = Enum.concat(carrier.vertices)
        margins = for {span, axis} <- [{u, 1}, {v, 2}], do: span - max_abs(flat, axis, 0)

        {key,
         carrier
         |> Map.drop([:vertices])
         |> Map.merge(%{margins: margins, centered_clear: Enum.all?(margins, &(&1 > @epsilon))})}
      end)

    first_vertices = signed_carriers |> hd() |> Map.fetch!(:vertices) |> Enum.concat()

    interfaces =
      for w <- [-stock, 0, stock] do
        %{
          opening: frame_edges(w, u, v, place),
          outside: frame_edges(w, u + stock, v + stock, place)
        }
      end

    %{
      authority: "cd17d508f7e84965afe9a6ce66a3fb50ead3b183 · Footing inlet trial",
      a: boundary,
      b: CardRelationings.point(boundary, "B"),
      floor: floor,
      basis: basis,
      inside: [2 * u, 2 * v],
      outside: [2 * (u + stock), 2 * (v + stock)],
      thickness: stock,
      contact_area: 4 * ((u + stock) * (v + stock) - u * v),
      normals: %{a: [up, scale(up, -1)], b: [vector(up, "B"), vector(scale(up, -1), "B")]},
      axial_intervals: [[-stock, 0], [0, stock]],
      interfaces: interfaces,
      nearest_stock: nearest_stock(Enum.flat_map(interfaces, & &1.outside)),
      carriers: carriers,
      offset_margin: v - max_abs(first_vertices, 2, stock),
      interference: footings.interference,
      mounted: nil,
      receipt: nil
    }
  end

  defp frame_edges(w, u, v, place),
    do: Enum.map([[w, -u, -v], [w, u, -v], [w, u, v], [w, -u, v]], place)

  defp bounds(points), do: Enum.zip_with(points, &Enum.min_max/1)

  defp nearest_stock(points) do
    axes = bounds(points)

    Computatorium.native_world()["stock"]
    |> Enum.map(fn {id, %{"bounds" => [low, high]}} ->
      distances =
        Enum.zip_with([axes, low, high], fn [{a, b}, lo, hi] -> max(0, max(lo - b, a - hi)) end)

      %{id: id, bound_separation: norm(distances)}
    end)
    |> Enum.min_by(& &1.bound_separation)
  end

  defp max_abs(points, axis, offset),
    do: points |> Enum.map(&abs(Enum.at(&1, axis) + offset)) |> Enum.max()

  defp vector(delta, chart),
    do: sub(CardRelationings.point(delta, chart), CardRelationings.point([0, 0, 0], chart))

  defp light_approach(fit, pocket, instrument) do
    [up, xt | _] = fit.basis
    reliable = ProjectioningManifold.reliable()
    span = norm(sub(fit.a, fit.floor))

    for extent <- [1, 0.5, 0] do
      point = add(fit.a, scale(up, -extent))
      direction = unit(sub(point, instrument.light.origin))
      projected_up = dot(direction, up)

      crossing =
        ProjectioningManifold.incidence(
          instrument.crossing.corners,
          instrument.light.origin,
          direction
        )

      four =
        ProjectioningManifold.incidence(
          reliable["here"]["corners"],
          instrument.light.origin,
          direction
        )

      %{
        a: point,
        b: CardRelationings.point(point, "B"),
        local_height: dot(sub(point, fit.floor), up) / span,
        light_origin: instrument.light.origin,
        yaw: degrees(:math.atan2(dot(direction, xt), dot(direction, pocket["signedRay"]))),
        pitch: degrees(:math.atan2(projected_up, norm(sub(direction, scale(up, projected_up))))),
        crossing: crossing,
        four: four,
        qualified: false
      }
    end
  end

  defp degrees(radians), do: radians * 180 / :math.pi()
end
