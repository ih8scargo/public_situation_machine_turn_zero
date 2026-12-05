defmodule PublicSituationMachineTurnZero.Architecture.TraversalingPurchase do
  @moduledoc "Source-bound PRETEND aperture inheritance within a signed Groundward Holding."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    CivicInstrument
  }

  @optics_file Path.expand(
                 "../../../docs/architecture/constitutional-invariants/eighth-geometry-expectations.json",
                 __DIR__
               )
  @external_resource @optics_file
  @optics @optics_file |> File.read!() |> Jason.decode!()
  @zero @optics["frameAuthority"]["HEREFloor"]
  @vector_origin [0, 0, 0]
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

  def seam do
    c = CardThreshold.source()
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
      "actualPinning" => nil
    }
  end

  def correspondence(pocket, address) do
    c = CardThreshold.source()
    datum = medium()
    landing = CardThreshold.pocket_reference(pocket, address, "A")

    [receiving_u, receiving_v, receiving_depth] =
      CardThreshold.chart(landing["point"], pocket["center"], pocket["basis"])

    registered = seam()
    square = Enum.at(CardRelationings.source()["squares"], 1)
    monitor = Enum.at(CardRelationings.source()["squares"], 2)
    corners = Enum.take(square["boundary"], 4)
    projected = Enum.take(monitor["boundary"], 4)
    common = @optics["sourceThing"]["center"]
    table = CardRelationings.continuing()["wedging"]["chart"]["table"]
    table_origin = c["tongue"]["cup"]["centers"]["tableSurface"]

    cob = %{
      "table" => table_origin,
      "standing" => table,
      "upFrom" => sub(table, table_origin),
      "outFrom" => sub(landing["point"], CardRelationings.native_point(table, "B")),
      "native" => CardRelationings.native_point(table, "B")
    }

    %{
      "receiving" => landing,
      "receivingAT" => [receiving_u, receiving_v],
      "receivingDepth" => receiving_depth,
      "pinningAT" => registered["at"],
      "pinning" => registered["line"],
      "cob" => cob,
      "framing" => %{
        "corners" => corners,
        "projected" => projected,
        "reciprocal" => Enum.map(corners, &CardRelationings.point(&1, "B")),
        "projectedReciprocal" => Enum.map(projected, &CardRelationings.point(&1, "B")),
        "basis" => c["here"]["basis"],
        "projectedBasis" => c["slate"]["basis"]
      },
      "particular" => %{
        "appointment" => landing["point"],
        "common" => common,
        "reciprocal" => CardRelationings.point(common, "B"),
        "regarding" => incidence(datum["eye"], common, c["slate"]),
        "pointing" => incidence(@optics["body"]["pointingPurchase"], common, c["slate"]),
        "projectioning" => incidence(datum["projectioning"], common, c["slate"]),
        "pretendProjectioning" =>
          incidence(@optics["body"]["pretendProjectioning"], common, c["slate"]),
        "needleFollows" => landing["point"]
      },
      "wedging" => datum["wedging"]["center"],
      "orderedExtent" => 4,
      "head" => %{"office" => "interim Head of String", "reference" => landing["point"]},
      "tail" => %{
        "office" => "interim interim Tail of String",
        "reference" => registered["common"]
      },
      "actualPinning" => nil
    }
  end

  def course(state), do: state["traversaling_purchase"]
  def current(nil), do: nil
  def current(course), do: List.last(course["turns"])
  def index(course), do: length((course && course["turns"]) || [])

  def open(state, %{"id" => id, "preceding" => preceding, "holding" => holding})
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

      prior && prior["aperture"] == id ->
        {:ok, course, prior}

      true ->
        address = get_in(state, ["pocket_reference", "address"]) || [0, 0]
        turn = turn(course, prior, pocket, address, Map.take(optics, ["interpolation" | @fields]))
        {:ok, update_in(course["turns"], &(&1 ++ [turn])), turn}
    end
  end

  def open(_, _), do: {:error, "Opening requires the signed Holding and preceding TURN."}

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

    %{
      "from" => "Groundward Fashioning Surface",
      "via" => "constitutional:HERE",
      "toward" => "Situationing Stage",
      "turn" => if(turn, do: turn["index"], else: 0),
      "aperture" => turn && turn["aperture"],
      "reference" => if(turn, do: turn["origin"], else: CardThreshold.source()["here"]["center"]),
      "standing" => "Prospective PRETEND",
      "actualPinning" => nil,
      "receipt" => nil
    }
  end

  defp turn(course, previous, pocket, address, election) do
    c = CardThreshold.source()
    pivot = CardRelationings.continuing()["pivot"]
    [lower, upper] = [pivot["lower"]["axis"], pivot["upper"]["axis"]]
    prior_basis = if previous, do: previous["basis"], else: c["here"]["basis"]
    from_chart = if previous, do: previous["receivingBasis"], else: c["here"]["basis"]
    to_chart = pocket["basis"]
    origin = CardThreshold.pocket_reference(pocket, address, "A")["point"]
    from = if previous, do: previous["origin"], else: c["here"]["center"]

    [waist, cross] =
      Enum.map(@fields, fn key ->
        Map.get(election, key, 0) - (get_in(previous || %{}, ["regarding", key]) || 0)
      end)

    basis =
      Enum.map(prior_basis, fn axis ->
        axis
        |> CardThreshold.chart(@vector_origin, from_chart)
        |> CardThreshold.resolve(@vector_origin, to_chart)
        |> rotate(lower, waist)
        |> rotate(upper, cross)
      end)

    number = index(course) + 1
    hips = CivicInstrument.source()["registration"]["hips"]
    hip = if rem(number, 2) == 1, do: "left", else: "right"
    foot = CardRelationings.source()["foot"]["coil"]
    foot_local = CardThreshold.chart(foot["contact"], pivot["sacral"], c["here"]["basis"])
    fraction = election["interpolation"] || 0
    seventh = Enum.find(c["material"], &(&1["fraction"] == fraction))
    [rest | _] = c["material"]
    rest_origin = Enum.zip_with(rest["corners"], fn coords -> Enum.sum(coords) / 4 end)

    carried_seventh =
      Enum.map(seventh["corners"], fn corner ->
        corner
        |> CardThreshold.chart(rest_origin, c["here"]["basis"])
        |> CardThreshold.resolve(origin, basis)
      end)

    %{
      "index" => number,
      "preceding" => number - 1,
      "ship" => course["ship"],
      "aperture" => pocket["key"],
      "sourceTurn" => pocket["turn"],
      "groundwardZero" => @zero,
      "seat" => pivot["seat"],
      "sacral" => pivot["sacral"],
      "hip" => hip,
      "hipPurchase" => hips[hip],
      "precedingHipPurchase" => previous && previous["hipPurchase"],
      "origin" => origin,
      "precedingOrigin" => from,
      "offsetInPreceding" => CardThreshold.chart(origin, from, prior_basis),
      "precedingBasis" => prior_basis,
      "receivingBasis" => to_chart,
      "basis" => basis,
      "axes" => [[lower, waist], [upper, cross]],
      "regarding" => election,
      "projectedFooting" => CardThreshold.resolve(foot_local, origin, basis),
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
  end

  defp incidence(origin, common, slate) do
    planes = Map.take(slate, ~w(nearPlane farPlane monitorPlane))
    path = sub(common, origin)

    result =
      planes
      |> Map.put("slate", List.last(slate["center"]))
      |> Map.new(fn {name, z} ->
        t = (z - List.last(origin)) / List.last(path)
        {name, %{"point" => add(origin, scale(path, t)), "parameter" => t, "forward" => t >= 0}}
      end)

    %{"origin" => origin, "planes" => result}
  end

  defp rotate(vector, axis, degrees) do
    angle = degrees * :math.pi() / 180
    cosine = :math.cos(angle)

    add(
      add(scale(vector, cosine), scale(cross(axis, vector), :math.sin(angle))),
      scale(axis, dot(axis, vector) * (1 - cosine))
    )
  end

  defp add(a, b), do: Enum.zip_with(a, b, &Kernel.+/2)
  defp sub(a, b), do: Enum.zip_with(a, b, &Kernel.-/2)
  defp scale(v, n), do: Enum.map(v, &(&1 * n))
  defp dot(a, b), do: Enum.zip_with(a, b, &Kernel.*/2) |> Enum.sum()
  defp norm(a), do: :math.sqrt(dot(a, a))
  defp cross([x, y, z], [a, b, c]), do: [y * c - z * b, z * a - x * c, x * b - y * a]
end
