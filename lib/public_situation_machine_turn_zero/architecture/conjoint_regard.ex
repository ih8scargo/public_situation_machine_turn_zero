defmodule PublicSituationMachineTurnZero.Architecture.ConjointRegard do
  @moduledoc """
  On-demand NINTH Card comparisons. A door supplies a conditional pose only.
  The optical, material and WEDGING reads share neither a writer nor a clock.
  """

  alias PublicSituationMachineTurnZero.TupleProjectioning

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRegarding,
    AtRestStorybooking,
    CardRelationings,
    ClaspedSections,
    CollarRegistration,
    Computatorium,
    ConjointZero,
    HelicalNext,
    NinthPerch,
    ProjectioningManifold,
    ResponsiveApproach,
    SituatedCamera,
    StorybookingCourse,
    TheatreStanding,
    TransverseRegarding,
    TraversalingPurchase,
    UpstandingRegarding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [sub: 2, cross: 2, unit: 1, norm: 1]

  @tolerance 1.0e-9

  def doors do
    ResponsiveApproach.source()["doors"]
    |> Enum.with_index(fn d, i ->
      %{id: d["id"], index: i, source: "responsive-registration.json#/doors/#{i}"}
    end)
  end

  def valid?(nil, _), do: true

  def valid?(%{"door" => id, "index" => i, "source" => source, "extent" => extent} = request, 9)
      when map_size(request) == 4 and is_integer(i) and i >= 0 and is_binary(extent) and
             byte_size(extent) <= 32 do
    Enum.at(doors(), i) == %{id: id, index: i, source: source}
  end

  def valid?(_, _), do: false

  defp signed(points, chart), do: Enum.map(points, &CardRelationings.point(&1, chart))
  defp hit(face, from, direction), do: ProjectioningManifold.incidence(face, from, direction)

  defp camera(door, chart, eye, cloth) do
    [x, _, z] = normal = door["bearing"]
    id = door["id"]
    yaw = :math.atan2(x, z) * 180 / :math.pi()

    aimed =
      Enum.reduce(1..2, ResponsiveApproach.initial(), fn _, pose ->
        ResponsiveApproach.command(pose, "roundabout", %{"delta" => yaw / 2})
      end)

    pose = ResponsiveApproach.tamping(aimed)
    arrived = ResponsiveApproach.command(aimed, "arrive", %{"id" => id})
    back = ResponsiveApproach.command(arrived, "return", %{})
    [a, b, _, d] = door["points"]
    v = unit(sub(d, a))

    [u, v, n] =
      basis = Enum.map([pose.transverse, v, pose.reading], &ClaspedSections.vector(&1, chart))

    from = CardRelationings.point(eye, chart)
    face = signed(door["points"], chart)

    with true <- norm(sub(unit(sub(b, a)), pose.transverse)) < @tolerance,
         true <- norm(sub(cross(u, v), n)) < @tolerance,
         true <- norm(sub(pose.reading, normal)) < @tolerance,
         %{id: ^id, bearing: ^normal} <- arrived.lock,
         true <- {back.yaw, back.distance} == {aimed.yaw, aimed.distance} do
      %{
        id: id,
        yaw: yaw,
        from: from,
        first: CardRelationings.point(door["first"], chart),
        threshold: CardRelationings.point(door["threshold"], chart),
        face: face,
        basis: basis,
        opening: hit(face, from, n),
        prepared: hit(cloth, from, n),
        lock: %{
          bearing: ClaspedSections.vector(arrived.lock.bearing, chart),
          locality: CardRelationings.point(arrived.lock.locality, chart)
        },
        arrival: Map.take(arrived, [:phase, :yaw, :distance]),
        return: Map.take(back, [:yaw, :distance]),
        tuple_segment: nil,
        cloth_role: nil,
        mounted: nil
      }
    else
      _ -> nil
    end
  end

  defp station_readings(h, chart, z) do
    gallery = h.roundabout.spatial

    HelicalNext.regarding(h, chart).stations
    |> Enum.map(fn station ->
      match =
        Enum.find_index(gallery, fn row ->
          norm(sub(row.a, station.point.a)) < @tolerance
        end)

      Map.merge(station, %{
        gallery: match,
        step: Enum.find(z.paired_extent.intervals, &(&1.to == station.index))
      })
    end)
  end

  # A gauge election is confined to this read. The accepted extent is never
  # applied to the authored Road or inferred from the highlighted station.
  defp gauge(cards, chart, extent) do
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))

    if source = UpstandingRegarding.source(cards, pose) do
      command = &UpstandingRegarding.apply(source, &1, &2, &3)

      selected =
        UpstandingRegarding.initial()
        |> command.("grip", %{"token" => source["token"]})
        |> command.("face", %{"face" => chart})
        |> command.("elect", %{"wedging" => "SEVEN"})

      state =
        if extent == "", do: selected, else: command.(selected, "gauge", %{"extent" => extent})

      result = UpstandingRegarding.read(source, state)["gauge"]

      if result do
        Map.take(result, ~w(available entered particular enVizionizing))
        |> Map.put("refusal", state.refusal)
      end
    end
  end

  defp section(chart, screen, seventh) do
    perch = NinthPerch.reciprocal_regard()
    origin = CardRelationings.point(perch.from, chart)
    ground = if chart == "A", do: perch.direction, else: perch.directionB
    region = StorybookingCourse.through_section(origin, seventh, screen)

    %{
      from: origin,
      rail: ground,
      rail_hit: hit(seventh, origin, ground),
      region: region && Map.take(region, [:polygon, :area, :transit, :endpoint, :inverse]),
      selected_ray: nil,
      table_mount: nil
    }
  end

  defp transport(nil, _), do: nil

  defp transport(collar, camera) do
    cup = collar["cupToCollar"]

    %{
      opened: collar["openedAt"],
      source: cup["sailclothSource"],
      points: cup["transported"],
      inverse: cup["inverseResidual"],
      basis: cup["collarBasis"],
      conditional: camera && hit(cup["transported"], camera.from, List.last(camera.basis)),
      references: Map.take(collar, ~w(xtToXt xtTowardYt ytTowardYt ytToXt)),
      residual: collar["pinning"]["directionResidual"]
    }
  end

  # Read the furnished opening. Retention refers back to that opening, never
  # to a fresh approximation from the Camera, gauge or current aspect ratio.
  defp furnished(turns, t, chart, s) do
    with %{"office" => office, "tunnel" => %{"openedAt" => i, "pocket" => p} = register} <-
           t["succession"],
         true <- p == t["aperture"],
         %{"aperture" => ^p, "ship" => ship} = opened <- Enum.find(turns, &(&1["index"] == i)),
         true <- ship == t["ship"] and opened["succession"]["tunnel"] == register,
         true <- opened["succession"]["office"] == "new-aperture",
         true <-
           (office == "new-aperture" and i == t["index"]) or
             (office == "retained-tunnel" and i < t["index"] and
                Enum.any?(
                  turns,
                  &(&1["index"] == t["preceding"] and &1["succession"]["tunnel"] == register)
                )),
         true <-
           opened["plane"] == t["plane"] and
             opened["deformation"]["carried"] == t["deformation"]["carried"],
         true <- opened["anchored"]["six"] == t["anchored"]["six"] do
      datum = s["machineDatum"]

      %{
        opened: i,
        office: office,
        screen: signed(opened["plane"]["corners"], chart),
        invariant: Enum.map(datum["sixth"], fn row -> %{key: row["key"], face: row[chart]} end),
        source: datum["sixthSource"],
        chord: opened["anchored"]["six"],
        transfer: nil,
        independent_b: nil,
        along_through: nil
      }
    else
      _ -> nil
    end
  end

  # The ray comes from AtRestRegarding. Its terminal section and the
  # addressed aperture are different finite targets.
  defp corners(%{approaches: approaches, corners: [a, b, _, d]}, chart) do
    for row <- AtRestRegarding.standings(chart) do
      trial = approaches[row.id]

      margin =
        case trial.hit do
          %{uv: [u, v]} -> min(min(u, 1 - u) * norm(sub(b, a)), min(v, 1 - v) * norm(sub(d, a)))
          _ -> nil
        end

      %{
        id: row.id,
        source: row.source,
        vertices: row.signed,
        size: [row.width, row.height],
        corner: row.through.signed_focus,
        boundary: row.through.hit,
        from: CardRelationings.point(trial.eye, chart),
        toward: CardRelationings.point(trial.focus, chart),
        receiver: trial.hit,
        margin: margin
      }
    end
  end

  defp corners(_, _), do: []

  # Only the current HeldPurchase supplies both ordered sections. A prepared
  # receiver, a door hit or a FOUR projection cannot satisfy this contract.
  defp occurrence(
         %{
           chart: chart,
           receiver: %{phase: "acquired", chart: chart, corners: screen, identity: identity},
           purchase: %{state: "acquired", chart: chart, turn: index, seventh: seventh} = held
         },
         cards,
         camera,
         extent
       ) do
    t = TheatreStanding.current_turn(cards)

    with %{"index" => ^index, "reciprocalSuccession" => r} <- t,
         true <-
           identity.turn == index and identity.material == r["material"] and
             identity.draft_revision == r["revision"],
         true <- held.phase == AtRestStorybooking.phase(t),
         true <- identity.pocket == t["aperture"] and identity.address == t["address"],
         true <- screen == signed(t["plane"]["corners"], chart),
         true <- seventh == signed(t["deformation"]["carried"], chart) do
      s = r["stringingCustody"]
      tail = s["humanDatum"]["tail"]["charts"][chart]
      turns = cards["traversaling_purchase"]["turns"]
      tunnel = furnished(turns, t, chart, s)
      reference = if tunnel, do: CollarRegistration.acquired(turns, t, chart)

      %{
        turn: index,
        phase: held.phase,
        tunnel: tunnel,
        clip: section(chart, screen, seventh),
        cloth: transport(reference, camera),
        tail: Map.take(tail, ~w(from point direction)),
        gauge: gauge(cards, chart, extent),
        accounts: %{
          revision: s["term"],
          table_door: get_in(cards, ["piece", "ordinaryTable", "door"]),
          pocket: s["pocket"],
          address: s["receiver"]["address"],
          letter: s["sourceLetter"]["cage"],
          marks: r["authoredMarks"]["count"],
          stringing: s["stringing"],
          developed: s["chaining"]["road"]["developed"],
          secured: s["chaining"]["physicalSecuring"],
          terminal: CardRelationings.point(s["chaining"]["terminal"], chart)
        }
      }
    else
      _ -> nil
    end
  end

  defp occurrence(_, _, _, _), do: nil

  def attach(reading, request, cards, h) do
    chart = reading.chart
    m = TraversalingPurchase.medium()
    [outline] = m["machinePiece"]["fittings"]["sail"]
    cloth = signed(Enum.take(outline, 4), chart)
    d = Enum.at(ResponsiveApproach.source()["doors"], request["index"])
    camera = camera(d, chart, h.eye, cloth)
    z = ConjointZero.regard(m, h, NinthPerch.read(), %{}, nil, chart)
    fixed = Computatorium.reference()
    limit = TransverseRegarding.limit()

    scans =
      for i <- -limit..limit do
        pose =
          ResponsiveApproach.command(ResponsiveApproach.initial(), "bar-regarding", %{
            "station" => to_string(i)
          })

        SituatedCamera.read(fixed, pose, chart)
      end

    current = occurrence(reading, cards, camera, request["extent"])

    authorized =
      current != nil or (chart == "A" and match?(%{phase: "prepared"}, reading[:receiver]))

    map = %{
      chart: chart,
      source: request["source"],
      corners: if(authorized, do: corners(reading[:receiver], chart), else: []),
      camera: camera,
      axes: Enum.map([[1, 0, 0], [0, 1, 0], [0, 0, 1]], &ClaspedSections.vector(&1, chart)),
      openings:
        Enum.map(ResponsiveApproach.source()["doors"], fn door ->
          %{id: door["id"], face: signed(door["points"], chart)}
        end),
      cloth: cloth,
      fixed: hd(scans).camera,
      visible_bar: for(scan <- scans, scan.available, do: scan.station),
      tuple: Enum.map(TupleProjectioning.table().rows, fn row -> Enum.at(row, 2).text end),
      zero: Map.take(z, [:lower, :upper, :signed_resolution]),
      offset: z.paired_extent.offset,
      ground: CardRelationings.point(m["groundward"], chart),
      machine:
        CardRelationings.point(hd(Computatorium.native_world()["fixed"]["zero_one"]), chart),
      seat: CardRelationings.point(m["seat"], chart),
      stations: station_readings(h, chart, z),
      gauge_station_binding: h.gauge_station_binding,
      current: current
    }

    Map.put(reading, :conjoint, map)
  end
end
