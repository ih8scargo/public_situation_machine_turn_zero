defmodule PublicSituationMachineTurnZero.Architecture.TraversalingPurchase do
  @moduledoc "Source-bound PRETEND aperture inheritance within a signed Groundward Holding."

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    ClaspedPassage,
    ClaspedSections,
    CollarRegistration,
    ConjointDiorama,
    ConstitutionalAlignment,
    FurnishingSurface,
    ProjectioningManifold,
    TheatreMotor
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  @optics_file Path.expand(
                 "../../../docs/architecture/constitutional-invariants/eighth-geometry-expectations.json",
                 __DIR__
               )
  @external_resource @optics_file
  @optics @optics_file |> File.read!() |> Jason.decode!()
  @inspection Path.expand("../../../docs/architecture/inspectioning/one-working-machine", __DIR__)
  @composition Path.join(@inspection, "composition.json")
  @motor Path.join(@inspection, "motor-witness.json")
  @external_resource @composition
  @external_resource @motor
  @bridge @composition
          |> File.read!()
          |> Jason.decode!()
          |> Map.fetch!("things")
          |> Enum.find(&(&1["id"] == "bridge"))
          |> get_in(["paths", Access.at(0)])
  @tube @motor |> File.read!() |> Jason.decode!() |> get_in(["composition", "tube", "receiver"])
  @zero @optics["frameAuthority"]["HEREFloor"]
  @fields ~w(waist cross)

  def medium do
    native = CivicInstrument.source()["registration"]
    c = CardThreshold.source()
    lawful = CardRelationings.source()
    continuing = CardRelationings.continuing()

    %{
      "standing" => ["MEDIUM CASE", "MEDIUM SHOE", "STEADY PLUS STEADY"],
      "source" => "THIS ONE CONSTITUTIONING HUMAN",
      "zero" => @zero,
      "groundward" => lawful["groundward"],
      "seat" => lawful["seat"],
      "sacral" => lawful["pivot"],
      "hips" => native["hips"],
      "eye" => continuing["wedging"]["eye"],
      "projectioning" => continuing["wedging"]["projector"],
      "here" => c["here"],
      "slate" => c["slate"],
      "needle" => c["tongue"]["needle"]["shaft"],
      "soundCup" => c["tongue"]["cup"]["center"],
      "machinePiece" => lawful["piece"],
      "wedging" => continuing["wedging"],
      "footing" => lawful["foot"],
      "tongue" => c["tongue"],
      "bearing" => continuing["bearing"],
      "gimbalizing" => continuing["pivot"]["lower"],
      "seventh" => c["material"]
    }
  end

  def medium_fitment do
    datum = medium()
    monitor = datum["here"]["wedging"]

    %{
      "standing" => datum["standing"],
      "groundward" => datum["groundward"],
      "seat" => datum["seat"],
      "sacral" => datum["sacral"],
      "soundCup" => datum["soundCup"],
      "monitorReference" => monitor,
      "sacralToMonitorChord" => norm(sub(monitor, datum["sacral"])),
      "needleShaft" => datum["needle"],
      "axis" => datum["gimbalizing"]["axis"]
    }
  end

  def receiving_fitment(_cards, _plane, nil, _particular), do: nil

  def receiving_fitment(cards, plane, optical, particular) do
    turns = (course(cards) || %{})["turns"] || []
    previous = List.last(turns)
    preceding_frame = ProjectioningManifold.inherited_plane(previous)

    origin =
      if previous, do: ConstitutionalAlignment.terminal(previous), else: preceding_frame["center"]

    basis = preceding_frame["basis"]
    target = optical["target"]
    bridge = List.last(@bridge)
    bridge_local = CardThreshold.chart(bridge, origin, basis)
    local = CardThreshold.chart(target, origin, basis)
    bridge_to_receiver = sub(local, bridge_local)
    recovered = CardThreshold.resolve(add(bridge_local, bridge_to_receiver), origin, basis)
    receiver = plane["pocket"]
    pan = ClaspedSections.seat_pan(target, "A")

    %{
      "from" => %{
        "turn" => (previous && previous["index"]) || 0,
        "material" => get_in(cards, ["piece", "id"]),
        "revision" => FurnishingSurface.digest(get_in(cards, ["piece", "text"]) || ""),
        "address" => previous && [previous["aperture"], previous["address"]],
        "point" => origin,
        "basis" => basis
      },
      "needle" => %{
        "office" => "prospective receiving Needle",
        "address" => [receiver["source"], receiver["sourceAddress"]],
        "point" => target,
        "needleFollows" => particular["needleFollows"],
        "basis" => plane["basis"],
        "axis" => List.last(plane["basis"]),
        "bearing" => optical["bearing"],
        "retainedFrom" => particular["retainedFrom"]
      },
      "tube" => %{
        "office" => "THROUGHBY Projectioning",
        "point" => recovered,
        "address" => [receiver["source"], receiver["sourceAddress"]],
        "basis" => plane["basis"],
        "localFrom" => local,
        "bridgeLocal" => bridge_local,
        "bridgeToReceiver" => bridge_to_receiver,
        "reciprocal" => CardRelationings.point(recovered, "B"),
        "residual" => norm(sub(target, recovered)),
        "nativeBridge" => @bridge,
        "nativeTube" => @tube["origin"],
        "nativeTubeBasis" => @tube["axes"],
        "nativeSeparation" => norm(sub(@tube["origin"], bridge)),
        "source" =>
          "composition.json#/things/bridge · motor-witness.json#/composition/tube/receiver",
        "physicalAdapterRequired" => false
      },
      "collar" => CollarRegistration.succession(turns, previous, plane, origin),
      "pan" => pan,
      "directedReceiving" => optical["directedReceiving"],
      "monitorObstruction" => optical["monitorObstruction"],
      "receivingResidual" =>
        max(norm(sub(target, plane["center"])), norm(sub(target, particular["needleFollows"]))),
      "projectedContinuationAvailable" =>
        optical["directedReceiving"] && pan["projectedContinuationAvailable"]
    }
  end

  def seam do
    c = CardThreshold.source()
    reliable = ProjectioningManifold.reliable()
    here = c["here"]
    [_, _, z] = here["center"]
    [_, [_, _, depth], _] = here["basis"]
    v = (c["slate"]["monitorPlane"] - z) / depth
    middle = CardThreshold.resolve([0, v, 0], here["center"], here["basis"])
    square = Enum.at(CardRelationings.source()["squares"], 1)
    [left, right | _] = square["boundary"]
    half = norm(sub(right, left)) / 2

    line =
      Enum.map([-half, half], &CardThreshold.resolve([&1, v, 0], here["center"], here["basis"]))

    delta = CardRelationings.continuing()["wedging"]["hingeDelta"]

    %{
      "line" => line,
      "common" => middle,
      "at" => [0, v],
      "nativeLip" => Enum.map(line, &add(&1, delta)),
      "edgeDelta" => delta,
      "discrepancy" => norm(delta),
      "sacralToSeam" => sub(middle, here["sacral"]),
      "sacralToLip" => sub(add(middle, delta), here["sacral"]),
      "depths" => Map.take(c["slate"], ~w(monitorPlane nearPlane farPlane)),
      "actualPinning" => nil,
      "reliable" => reliable
    }
  end

  def correspondence(pocket, address) do
    correspondence(pocket, address, %{})
  end

  def correspondence(pocket, address, state) do
    c = CardThreshold.source()
    datum = medium()
    reliable = ProjectioningManifold.reliable()
    landing = if pocket, do: CardThreshold.pocket_reference(pocket, address, "A")
    furnishing = get_in(state, ["piece", "furnishing"])
    material = material_ancestry(state)
    retained = state["needle_from"]

    {common, target_source} =
      cond do
        landing && furnishing && furnishing["aperture"] == pocket["key"] &&
            furnishing["address"] == address ->
          {furnishing["reference"], material["id"]}

        landing ->
          {landing["point"], landing["source"]}

        true ->
          {reliable["guide"]["origin"], "constitutional:HERE SEAM"}
      end

    table = CardRelationings.continuing()["wedging"]["chart"]["table"]
    table_origin = c["tongue"]["cup"]["centers"]["tableSurface"]
    native_table = CardRelationings.native_point(table, "B")
    corners = reliable["here"]["corners"]
    projected = reliable["monitor"]["corners"]
    preceding = current(course(state))
    from_plane = ProjectioningManifold.inherited_plane(preceding)
    bearing = get_in(state, ["views", "A", "bearing_offset"]) || 0

    next_pocket =
      if pocket && (!preceding || preceding["aperture"] != pocket["key"]),
        do: pocket,
        else: preceding && Enum.find(c["pockets"], &(&1["key"] != preceding["aperture"]))

    prospective =
      if next_pocket do
        next_address = if next_pocket == pocket, do: address, else: [0, 0]
        ProjectioningManifold.receiving(next_pocket, next_address, bearing, from_plane)
      end

    wedging_from =
      if preceding && pocket && preceding["aperture"] == pocket["key"],
        do: preceding["precedingPlane"] || reliable["here"],
        else: from_plane

    %{
      "receiving" => landing,
      "receivingAT" => if(landing, do: address),
      "pinningAT" => [0, -2],
      "pinning" => reliable["seam"],
      "tail" => ProjectioningManifold.prospective_tail(material),
      "cob" => %{
        "table" => table_origin,
        "standing" => table,
        "upFrom" => sub(table, table_origin),
        "outFrom" => sub(common, native_table),
        "native" => native_table
      },
      "framing" => %{
        "corners" => corners,
        "projected" => projected,
        "reciprocal" => Enum.map(corners, &CardRelationings.point(&1, "B")),
        "projectedReciprocal" => Enum.map(projected, &CardRelationings.point(&1, "B")),
        "return" =>
          Enum.map(
            corners,
            &(&1 |> CardRelationings.point("B") |> CardRelationings.native_point("B"))
          ),
        "basis" => reliable["here"]["basis"],
        "projectedBasis" => reliable["monitor"]["basis"]
      },
      "particular" => %{
        "appointment" => common,
        "source" => target_source,
        "common" => common,
        "reciprocal" => CardRelationings.point(common, "B"),
        "regarding" => incidence(datum["eye"], common, c["slate"]),
        "pointing" => incidence(@optics["body"]["pointingPurchase"], common, c["slate"]),
        "projectioning" => incidence(datum["projectioning"], common, c["slate"]),
        "pretendProjectioning" =>
          incidence(@optics["body"]["pretendProjectioning"], common, c["slate"]),
        "needleFollows" => common,
        "retainedFrom" => retained,
        "historicalTarget" => @optics["sourceThing"]["center"]
      },
      "wedging" => datum["wedging"]["center"],
      "sections" => ProjectioningManifold.wedging(wedging_from, common),
      "prospectivePlane" => prospective,
      "orderedExtent" => 4,
      "head" => %{"office" => "interim Head of String", "reference" => common},
      "actualPinning" => nil
    }
  end

  def appoint_needle_from(state, %{"preceding" => preceding, "holding" => holding})
      when is_integer(preceding) and is_binary(holding) do
    course = course(state)
    turn = current(course)

    if turn && course["ship"] == holding && turn["index"] == preceding &&
         get_in(state, ["pocket", "key"]) == turn["aperture"] do
      address = get_in(state, ["pocket_reference", "address"]) || [0, 0]
      reference = CardThreshold.pocket_reference(state["pocket"], address, "A")["point"]
      datum = medium()

      {:ok,
       %{
         "ship" => holding,
         "turn" => preceding,
         "aperture" => turn["aperture"],
         "address" => address,
         "reference" => reference,
         "reciprocal" => CardRelationings.point(reference, "B"),
         "nativeShaft" => datum["needle"],
         "sacral" => datum["sacral"],
         "hips" => datum["hips"],
         "material" => material_ancestry(state),
         "operation" => "PRETEND FROM Registrationing"
       }}
    else
      {:error, "Register FROM the current open Pocketing and exact TURN in this Holding."}
    end
  end

  def appoint_needle_from(_, _),
    do: {:error, "FROM requires the signed Holding and current TURN."}

  defp material_ancestry(state) do
    case state["piece"] do
      nil ->
        nil

      piece ->
        piece
        |> Map.take(~w(id source head occasion))
        |> Map.put(
          "course",
          Map.take(
            piece["furnishing"] || %{},
            ~w(from via toward turn aperture address reference)
          )
        )
    end
  end

  def course(state), do: state["traversaling_purchase"]
  def current(nil), do: nil
  def current(course), do: List.last(course["turns"])
  def index(course), do: length((course && course["turns"]) || [])

  def ordinary_projection(state, pocket, address, bearing) do
    prior = current(course(state))

    if prior && prior["aperture"] == pocket["key"] &&
         prior["address"] == address && prior["bearing"] == bearing do
      {:retained, prior["plane"]}
    else
      {:new,
       ConjointDiorama.receiving(
         pocket,
         address,
         %{"bearing_offset" => bearing},
         ProjectioningManifold.inherited_plane(prior)
       )}
    end
  end

  def open(state, data, mode \\ :opening)

  def open(state, %{"id" => id, "preceding" => preceding, "holding" => holding} = data, mode)
      when is_binary(id) and is_integer(preceding) and is_binary(holding) do
    course = course(state) || %{"ship" => holding, "turns" => []}
    prior = current(course)
    pocket = state["pocket"]
    optics = state["views"]["A"]

    cond do
      course["ship"] != holding or preceding != index(course) ->
        {:error, "Recover the exact preceding TURN and signed Groundward Holding."}

      !is_map(pocket) or pocket["key"] != id or is_nil(state["rooming"]) ->
        {:error, "Elect the appointed Pocketing before opening its WEDGING."}

      mode == :ordinary ->
        address = get_in(state, ["pocket_reference", "address"]) || [0, 0]
        bearing = data["bearing"]
        staged = data["staging"]
        optics = Map.put(optics, "interpolation", data["interpolation"])

        record =
          course
          |> authored_successor(prior, state, pocket, address, bearing, staged, optics)
          |> PublicSituationMachineTurnZero.Architecture.HornTunneling.acquired(
            staged && staged["horn"]
          )

        record =
          if staged do
            Map.put(record, "seventhStaging", %{
              "turn" => record["index"],
              "bearing" => record["bearing"],
              "staged" => staged
            })
          else
            record
          end

        {:ok, update_in(course["turns"], &(&1 ++ [record])), record}

      prior && prior["aperture"] == id ->
        {:ok, course, prior}

      true ->
        address = get_in(state, ["pocket_reference", "address"]) || [0, 0]

        election = Map.take(optics, ["bearing_offset", "interpolation" | @fields])
        elected = state["projection_from"]

        election =
          if elected && elected["turn"] == preceding,
            do: Map.put(election, "fromFace", elected["face"]),
            else: election

        turn = turn(course, prior, pocket, address, ConjointDiorama.election(state, election))
        held = ClaspedPassage.active(state)

        turn =
          if held && held["purchaseTaken"] == true do
            from = Map.put(held["receivingPurchase"], "material", held["material"])
            Map.put(turn, "claspedPurchaseFrom", from)
          else
            turn
          end

        turn = TheatreMotor.bind_opening(state, turn)
        {:ok, update_in(course["turns"], &(&1 ++ [turn])), turn}
    end
  end

  def open(_, _, _), do: {:error, "Opening requires the signed Holding and preceding TURN."}

  defp authored_successor(course, prior, state, pocket, address, bearing, staged, optics) do
    next = index(course) + 1

    pin =
      if prior,
        do: ConstitutionalAlignment.terminal(prior),
        else: ProjectioningManifold.reliable()["here"]["center"]

    case ordinary_projection(state, pocket, address, bearing) do
      {:retained, _} ->
        previous = prior["succession"] || %{}
        tunnel = previous["tunnel"] || tunnel_register(pocket, prior["index"])
        anchor = prior["anchored"]

        prior
        |> Map.delete("wholeFraming")
        |> Map.delete("seventhStaging")
        |> Map.delete("hornTunneling")
        |> update_in(["anchored", "seven"], fn seven ->
          if staged,
            do:
              AnchoredProjectioning.variance(
                anchor["developed"],
                anchor["six"],
                staged["fraction"]
              ),
            else: seven
        end)
        |> Map.put("index", next)
        |> Map.put("preceding", prior["index"])
        |> Map.put(
          "anchored",
          Map.merge(anchor, %{
            "index" => [next, pocket["key"], address],
            "preceding" => anchor["index"],
            "office" => "Accumulationing ALONG the acquired tunnel"
          })
        )
        |> Map.put("succession", %{
          "office" => "retained-tunnel",
          "tunnel" => tunnel,
          "road" => (previous["road"] || 1) + 1,
          "pin" => pin,
          "purchase" => previous["purchase"]
        })

      {:new, plane} ->
        election =
          Map.merge(optics, %{
            "bearing_offset" => bearing,
            "stagingFraction" => staged && staged["fraction"]
          })

        record =
          turn(
            course,
            prior,
            pocket,
            address,
            election
          )

        Map.put(record, "succession", %{
          "office" => "new-aperture",
          "tunnel" => tunnel_register(pocket, next),
          "road" => 1,
          "pin" => pin,
          "purchase" => if(prior, do: ConstitutionalAlignment.purchase(prior, plane))
        })
    end
  end

  defp tunnel_register(pocket, turn), do: %{"pocket" => pocket["key"], "openedAt" => turn}

  def comparison_courses do
    [first, second] = CardThreshold.source()["pockets"]

    for {ship, pockets} <- [
          {"PRETEND comparison A", [first, second]},
          {"PRETEND comparison B", [second, first, second]}
        ] do
      Enum.reduce(pockets, %{"ship" => ship, "turns" => []}, fn pocket, course ->
        turn = turn(course, current(course), pocket, [0, 0], %{"waist" => 0, "cross" => 0})
        update_in(course["turns"], &(&1 ++ [turn]))
      end)
    end
  end

  def material_course(state) do
    turn = current(course(state))
    tail = ProjectioningManifold.prospective_tail(nil)

    tail =
      case turn && turn["hornTunneling"] do
        %{"tail" => acquired, "predecessor" => previous, "source" => source} ->
          Map.merge(tail, %{
            "center" => acquired["pin"],
            "hornAddress" => acquired["address"],
            "precedingTail" => previous["address"],
            "originatingFile" => source["file"],
            "pinning" => "acquired ordinary PRETEND"
          })

        _ ->
          tail
      end

    %{
      "from" => "Groundward Fashioning Surface",
      "via" => "constitutional:HERE",
      "toward" => "Situationing Stage",
      "turn" => if(turn, do: turn["index"], else: 0),
      "aperture" => turn && turn["aperture"],
      "reference" =>
        if(turn, do: turn["origin"], else: ProjectioningManifold.reliable()["here"]["center"]),
      "address" => turn && (turn["address"] || [0, 0]),
      "extension" =>
        if(turn && get_in(state, ["pocket", "key"]) == turn["aperture"],
          do: AnchoredProjectioning.append(turn)
        ),
      "needleFrom" => state["needle_from"],
      "receivingFrom" => turn && turn["claspedPurchaseFrom"],
      "tail" => tail,
      "standing" => "Prospective PRETEND",
      "actualPinning" => nil,
      "receipt" => nil
    }
  end

  # Replay the very same SEVENTH producer for read-only signed projection.
  def seventh_transfer(origin, basis, election) do
    c = CardThreshold.source()
    pivot = CardRelationings.continuing()["pivot"]
    fraction = election["interpolation"] || 0
    seventh = Enum.find(c["material"], &(&1["fraction"] == fraction))
    [rest | _] = c["material"]
    rest_origin = Enum.zip_with(rest["corners"], fn coords -> Enum.sum(coords) / 4 end)

    deformation_basis =
      Enum.reduce(Enum.zip(@fields, [pivot["lower"]["axis"], pivot["upper"]["axis"]]), basis, fn
        {field, axis}, frame ->
          radians = (election[field] || 0) * :math.pi() / 180
          Enum.map(frame, &RoomRibbon.rotate(&1, axis, radians))
      end)

    local_seventh =
      Enum.map(seventh["corners"], &CardThreshold.chart(&1, rest_origin, c["here"]["basis"]))

    partition = get_in(election, ["surfacing", "partition"])

    carried_seventh =
      Enum.map(
        local_seventh,
        &FurnishingSurface.coupled_corner(
          &1,
          origin,
          deformation_basis,
          partition["interpolation"]
        )
      )

    {fraction, seventh, local_seventh, deformation_basis, partition, carried_seventh}
  end

  defp turn(course, previous, pocket, address, election) do
    pivot = CardRelationings.continuing()["pivot"]
    prior_plane = ProjectioningManifold.inherited_plane(previous)

    plane = ConjointDiorama.receiving(pocket, address, election, prior_plane)
    prior_plane = ConjointDiorama.departure(prior_plane, election)

    from = prior_plane["center"]
    origin = plane["center"]
    basis = plane["basis"]
    prior_basis = prior_plane["basis"]
    number = index(course) + 1
    foot = ProjectioningManifold.projected_footing(plane)

    {fraction, seventh, local_seventh, deformation_basis, partition, carried_seventh} =
      seventh_transfer(origin, basis, election)

    record = %{
      "index" => number,
      "preceding" => number - 1,
      "ship" => course["ship"],
      "aperture" => pocket["key"],
      "sourceTurn" => pocket["turn"],
      "groundwardZero" => @zero,
      "seat" => pivot["seat"],
      "sacral" => pivot["sacral"],
      "plane" => plane,
      "anchored" => AnchoredProjectioning.registration(number, previous, plane, election),
      "precedingPlane" => prior_plane,
      "address" => address,
      "bearing" => plane["bearing"],
      "origin" => origin,
      "precedingOrigin" => from,
      "offsetInPreceding" => CardThreshold.chart(origin, from, prior_basis),
      "precedingBasis" => prior_basis,
      "receivingBasis" => pocket["basis"],
      "basis" => basis,
      "regarding" => election,
      "projectedFooting" => foot["receiving"],
      "footingCorrespondence" => foot,
      "footingSource" => foot["section"],
      "footingIndex" => foot["index"],
      "reciprocal" => CardRelationings.point(origin, "B"),
      "return" => from,
      "deformation" => %{
        "office" => "SEVEN · particular PRETEND",
        "fraction" => fraction,
        "source" => seventh["corners"],
        "carried" => carried_seventh
      },
      "consequential" => false
    }

    case election["surfacing"] do
      nil ->
        record

      surface ->
        order = FurnishingSurface.normal_order(surface["depth"])

        projected_remainder =
          Enum.map(
            local_seventh,
            &FurnishingSurface.coupled_corner(
              &1,
              origin,
              deformation_basis,
              partition["projection"]
            )
          )

        record
        |> Map.put("surface", FurnishingSurface.register(surface, plane))
        |> update_in(
          ["deformation"],
          &Map.merge(&1, %{
            "signedNormal" => surface["depth"],
            "partition" => partition,
            "projectedRemainder" => projected_remainder,
            "ordered" => order,
            "reciprocalOrdered" => Enum.reverse(order),
            "reciprocalCarried" =>
              Enum.map(carried_seventh, fn point -> CardRelationings.point(point, "B") end)
          })
        )
    end
  end

  defp incidence(origin, common, slate) do
    planes = Map.take(slate, ~w(nearPlane farPlane monitorPlane))
    path = sub(common, origin)

    result =
      planes
      |> Map.put("slate", List.last(slate["center"]))
      |> Map.new(fn {name, z} ->
        dz = List.last(path)
        depth = z - List.last(origin)

        if abs(dz) < 1.0e-12 do
          {name,
           %{
             "point" => nil,
             "standing" => if(abs(depth) < 1.0e-12, do: "in plane", else: "parallel")
           }}
        else
          t = depth / dz

          {name,
           %{
             "point" => add(origin, scale(path, t)),
             "parameter" => t,
             "forward" => t >= 0,
             "standing" =>
               cond do
                 t < 0 -> "behind origin"
                 t > 1 -> "beyond target"
                 true -> "forward to target"
               end
           }}
        end
      end)

    %{"origin" => origin, "planes" => result}
  end

  defp add(a, b), do: Enum.zip_with(a, b, &Kernel.+/2)
  defp sub(a, b), do: Enum.zip_with(a, b, &Kernel.-/2)
  defp scale(v, n), do: Enum.map(v, &(&1 * n))
  defp dot(a, b), do: Enum.zip_with(a, b, &Kernel.*/2) |> Enum.sum()
  defp norm(a), do: :math.sqrt(dot(a, a))
end
