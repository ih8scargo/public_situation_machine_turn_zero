defmodule PublicSituationMachineTurnZero.Architecture.CardRelationings do
  @moduledoc "Source-addressed Card succession and positive Machine Piece comparisons."
  alias PublicSituationMachineTurnZero.Architecture.CardThreshold

  @source_file Path.expand("../../../priv/grounding/twentieth/lawful-relationings.json", __DIR__)
  @external_resource @source_file
  @source @source_file |> File.read!() |> Jason.decode!()
  @continuing_file Path.expand(
                     "../../../priv/grounding/twentieth/continuing-relationings.json",
                     __DIR__
                   )
  @external_resource @continuing_file
  @continuing @continuing_file |> File.read!() |> Jason.decode!()
  @joints Map.new(@continuing["joints"], &{&1["id"], &1})
  @cards Map.new(@source["cards"], &{&1["id"], &1})
  @common ~w(card chamber waist cross distance eye hold volume tunnel return observe history square machine pose reciprocal regard re_reference return_reference joint)
  @reserved ~w(fashion select)

  def source, do: @source
  def continuing, do: @continuing
  def joint(id), do: @joints[id]
  def center, do: @continuing["wedging"]["center"]

  def references(side) do
    %{
      "seat" => @source["seat"],
      "originatingHere" => Enum.at(@source["squares"], 1)["center"],
      "commonSacral" => @source["pivot"],
      "wedgingCenter" => center(),
      "wedgingChart" => point(center(), side)
    }
  end

  def account(card, view),
    do:
      Map.merge(Map.fetch!(@cards, card["id"]), %{
        "seat" => @source["seat"],
        "pittoning" => @source["pivot"],
        "groundward" => @source["groundward"],
        "folder" => view["folder"],
        "filing" => view["filing"],
        "turn" => view["turn"],
        "accepted" => available(card["ordinal"], view["side"], view["piece"]),
        "refused" => [
          "qualified mechanical passage",
          "consequential RE-STEP",
          "receipt",
          "another Human's private ROOMING"
        ]
      })

  def available(n, side, piece) do
    (@common ++ CardThreshold.operations(side)) ++
      if(n >= 8, do: ["slice"], else: []) ++
      if(n == 9, do: ["apron"] ++ if(side == "A", do: ["file"], else: []), else: []) ++
      if(n in [0, 2, 3, 5] && side == "A",
        do: if(piece, do: @reserved, else: ["fashion"]),
        else: []
      ) ++
      if(n < 9, do: ["next"], else: [])
  end

  def point(source_point, "A"), do: source_point

  def point([x, y, z], "B") do
    chart = @source["chart"]
    d = Enum.zip_with([x, y, z], chart["native"], &Kernel.-/2)

    chart["table"]
    |> Enum.with_index()
    |> Enum.map(fn {coordinate, component} ->
      coordinate +
        Enum.sum(
          Enum.zip_with(chart["basis"], d, fn axis, amount ->
            Enum.at(axis, component) * amount
          end)
        )
    end)
  end

  def native_point(point, "A"), do: point

  def native_point(point, "B") do
    chart = @source["chart"]
    offset = Enum.zip_with(point, chart["table"], &Kernel.-/2)

    ordinates =
      Enum.map(chart["basis"], fn axis ->
        Enum.zip_with(axis, offset, &Kernel.*/2) |> Enum.sum()
      end)

    Enum.zip_with(chart["native"], ordinates, &Kernel.+/2)
  end

  def piece(optics) do
    machine = @source["piece"]
    fixed = Enum.map(machine["fixed"], fn {id, paths} -> {"piece-" <> id, paths} end)

    fitted =
      machine["fittings"]
      |> Map.drop(~w(cage human-bearing main-projection))
      |> Enum.map(fn {id, paths} -> {"yellow-" <> id, paths} end)

    fixed ++
      fitted ++
      [
        {"piece-lower", rotate(machine["lower"], optics["waist"], :lower)},
        {"piece-upper", rotate(machine["upper"], optics["cross"], :upper)}
      ]
  end

  def geometry(read) do
    n = read.card["ordinal"]

    square_geometry =
      Enum.map(@source["squares"], fn square ->
        {"square-" <> square["id"], [square["boundary"]]}
      end)

    machine = if read.state["machine"] != false, do: piece(read.optics), else: []

    continuing =
      Enum.map(@continuing["paths"], fn
        {"human-eye-ray", paths} -> {"human-eye-ray", rotate(paths, read.optics["cross"], :upper)}
        entry -> entry
      end)

    elected = read.state["pose"]

    frozen =
      if elected && @source["frozen"][elected],
        do:
          Enum.map(@source["frozen"][elected]["paths"], fn {id, paths} ->
            {"frozen-" <> id, paths}
          end),
        else: []

    foot = @source["foot"]

    round =
      if n in [6, 7, 9] || read.optics["joint"] == "footing-join" do
        [
          {"footing-coil-reference",
           [foot["coil"]["platform"] ++ [hd(foot["coil"]["platform"])]]},
          {"footing-native", [foot["native"]]},
          {"footing-one", [foot["comparison"]]},
          {"footing-tenth", [[List.last(foot["native"]), List.last(foot["comparison"])]]},
          {"diagonal-b", [@source["diagonal"]["path"]]}
        ]
      else
        []
      end

    threshold = @source["threshold"]

    ready =
      if n in [3, 5, 9] || read.optics["joint"] == "tongue-lockings" do
        [
          {"threshold-mixing", threshold["mixing"]},
          {"threshold-apertures", threshold["apertures"]},
          {"threshold-through", [threshold["through"]]},
          {"threshold-valve",
           [
             threshold["valve"]["site"]["vertices"] ++
               [hd(threshold["valve"]["site"]["vertices"])]
           ]}
        ]
      else
        []
      end

    table_cob = @source["cob"]
    native = table_cob["native"]
    delta = Enum.zip_with(table_cob["center"], native["point"], &Kernel.-/2)

    cob_paths =
      Enum.map(native["paths"], fn path ->
        Enum.map(path, &Enum.zip_with(&1, delta, fn a, b -> a + b end))
      end)

    machine ++
      square_geometry ++ continuing ++ [{"table-cob", cob_paths}] ++ round ++ ready ++ frozen
  end

  def eye(upper_degrees) do
    [[[x, y, z]]] = rotate([[@continuing["wedging"]["eye"]]], upper_degrees, :upper)
    [x, y, z]
  end

  defp rotate(paths, degrees, axis) do
    [a, b, c] = @source["pivot"]
    radians = degrees * :math.pi() / 180
    {u, v} = {:math.cos(radians), :math.sin(radians)}

    Enum.map(paths, fn path ->
      Enum.map(path, fn [x, y, z] ->
        case axis do
          :lower -> [a + (x - a) * u - (z - c) * v, y, c + (x - a) * v + (z - c) * u]
          :upper -> [x, b + (y - b) * u - (z - c) * v, c + (y - b) * v + (z - c) * u]
        end
      end)
    end)
  end
end
