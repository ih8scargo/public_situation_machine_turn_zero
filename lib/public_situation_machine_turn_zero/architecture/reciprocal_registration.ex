defmodule PublicSituationMachineTurnZero.Architecture.ReciprocalRegistration do
  @moduledoc "Frozen reciprocal Registrationings in the inherited World. No material commands."

  alias PublicSituationMachineTurnZero.Architecture.ResponsiveApproach

  @file Path.expand("../../../priv/grounding/nineteenth-registration.json", __DIR__)
  @external_resource @file
  @source @file |> File.read!() |> Jason.decode!()
  @occasions ~w(square tamp door through alongside)
  @sides ~w(A B)
  @camera %{yaw: 0, distance: 1.0}

  def source, do: @source

  def control("left", data), do: {"regard", Map.merge(data, %{"yaw" => -20, "distance" => 0})}

  def control("right", data), do: {"regard", Map.merge(data, %{"yaw" => 20, "distance" => 0})}

  def control("near", data), do: {"regard", Map.merge(data, %{"yaw" => 0, "distance" => -0.18})}

  def control("away", data), do: {"regard", Map.merge(data, %{"yaw" => 0, "distance" => 0.18})}

  def control(operation, data), do: {operation, data}

  def initial do
    %{
      open: false,
      occasion: "square",
      plane: "grounded-HERE",
      door: "lower-door",
      presence: "approaching",
      views: %{"A" => @camera, "B" => @camera}
    }
  end

  def command(state, "pose", %{"pose" => "through"}),
    do: %{state | occasion: "through", door: "lower-door"}

  def command(state, "pose", %{"pose" => pose}) when pose in @occasions,
    do: %{state | occasion: pose}

  def command(state, "plane", %{"plane" => plane})
      when plane in ["grounded-HERE", "constitutional:HERE"],
      do: %{state | plane: plane}

  def command(state, "door", %{"id" => id}) do
    if Enum.any?(@source["doors"], &(&1["id"] == id)),
      do: %{state | door: id, occasion: "door"},
      else: state
  end

  def command(state, "presence", %{"presence" => presence})
      when presence in ["approaching", "withdrawn"],
      do: %{state | presence: presence}

  def command(state, "regard", %{"side" => side, "yaw" => yaw, "distance" => distance})
      when side in @sides and is_number(yaw) and abs(yaw) <= 90 and
             is_number(distance) and abs(distance) <= 1 do
    update_in(state.views[side], fn view ->
      %{
        yaw: :math.fmod(view.yaw + yaw + 540, 360) - 180,
        distance: (view.distance + distance) |> max(0.65) |> min(1.8)
      }
    end)
  end

  def command(state, "return-view", %{"side" => side}) when side in @sides,
    do: put_in(state.views[side], @camera)

  def command(state, "toggle", _), do: %{state | open: !state.open}
  def command(state, "return", _), do: %{initial() | open: state.open}
  def command(state, _, _), do: state

  def read(state) do
    plane = Enum.find(@source["planes"], &(&1["id"] == state.plane))
    door = Enum.find(@source["doors"], &(&1["id"] == state.door))
    offset = if state.occasion == "tamp", do: plane["v"], else: [0, 0, 0]

    tamping = %{
      where: add(plane["center"], offset),
      boundary: Enum.map(plane["boundary"], &add(&1, offset)),
      u: plane["u"],
      v: plane["v"],
      normal: plane["normal"]
    }

    extent = @source["pointer"]["extent"]
    bearing = unit(door["bearing"])
    [low, _, high, _] = door["points"]
    face = scale(add(low, high), 0.5)
    offset_from_door = if state.presence == "approaching", do: -0.75, else: -4
    upon = add(face, scale(bearing, offset_from_door * extent))
    tip = add(upon, scale(bearing, extent))
    pointer = %{cob: upon, tip: tip, extent: extent}

    landing = @source["landing"]
    a = landing["center"]
    b = reflect(a)
    bow = @source["bow"]
    mid = Enum.at(bow["points"], div(length(bow["points"]), 2))
    chord_center = scale(add(bow["from"], bow["toward"]), 0.5)
    rise = norm(sub(mid, chord_center))

    %{
      occasion: state.occasion,
      presence: state.presence,
      plane: plane,
      tamping: tamping,
      bow: %{
        sample: bow["points"],
        center: chord_center,
        native_mid: mid,
        up: add(chord_center, [0, rise, 0]),
        rise: rise
      },
      point_upon: upon,
      point_toward: face,
      receiving_threshold: door["threshold"],
      pointer: pointer,
      door: ResponsiveApproach.articulation(door, pointer),
      landings: %{
        a: a,
        b: b,
        a_path: ring(a, landing["radius"]),
        b_path: ring(b, landing["radius"])
      },
      cob: %{
        a: if(state.occasion in ["door", "through"], do: upon, else: @source["seats"]["A"]),
        b: if(state.occasion == "alongside", do: b, else: @source["seats"]["B"])
      },
      material: @source["material"],
      authority: "HELD"
    }
  end

  def reflect([x, y, z]), do: [x, y, 2 * @source["landing"]["receivingSeam"] - z]

  def layers(read) do
    square = [
      {"inherited-square", read.plane["boundary"]},
      {"tamping-plane", read.tamping.boundary},
      {"bow-native", read.bow.sample},
      {"bow-chord", [hd(read.bow.sample), List.last(read.bow.sample)]},
      {"bow-standing-up", [read.bow.center, read.bow.up]}
    ]

    door = [
      {"door-jamb", read.door.jamb},
      {"responsive-door", read.door.points},
      {"pointing-able", [read.pointer.cob, read.pointer.tip]},
      {"staging-for-standing", [read.point_upon, read.point_toward]},
      {"registered-threshold", [read.point_toward, read.receiving_threshold]}
    ]

    mixing = @source["mixing"]

    through =
      Enum.map(mixing["shape"], &{"mixing-region", &1}) ++
        Enum.map(mixing["axle"], &{"square-axle", &1}) ++
        [{"native-cylinder-rim", mixing["nativeRim"]}, {"throughing", mixing["through"]}] ++
        Enum.map(mixing["sections"], &{"finite-section", &1})

    valve_site = mixing["valve"]["site"]
    valve = {"valve-station", valve_site["vertices"] ++ [hd(valve_site["vertices"])]}
    through = through ++ [valve, {"valve-center", [valve_site["point"]]}]

    pair =
      [
        {"landing-a", read.landings.a_path},
        {"landing-b", read.landings.b_path},
        {"seat-a", [read.landings.a, @source["seats"]["A"]]},
        {"seat-b", [read.landings.b, @source["seats"]["B"]]},
        {"three-seam", @source["seam"]},
        {"two-cross", [@source["cross"]]},
        {"reciprocal-bearing", [@source["eyes"]["B"], @source["cross"]]},
        {"door-reference", [read.point_toward, read.receiving_threshold, @source["cross"]]},
        {"four-transverse-square",
         Enum.find(@source["planes"], &(&1["id"] == "constitutional:HERE"))["boundary"]}
      ] ++ meridians("cob-a", read.cob.a) ++ meridians("cob-b", read.cob.b)

    case read.occasion do
      occasion when occasion in ["square", "tamp"] ->
        square

      "door" ->
        door ++ meridians("cob-a", read.cob.a) ++ [{"landing-reference", read.landings.a_path}]

      "through" ->
        through ++ door ++ meridians("cob-a", read.cob.a)

      "alongside" ->
        pair
    end
  end

  def project(path, side, view, occasion) do
    {center, zoom} =
      case occasion do
        "through" -> {[3, 1.58, -2.0], 119}
        "door" -> {[3, 1.05, -2.6], 103}
        occasion when occasion in ["square", "tamp"] -> {[3, 1.1, -2.65], 59}
        "alongside" -> {[3, 0.8, -1], 62}
      end

    perspective = if side == "A", do: 1, else: -1
    theta = view.yaw * :math.pi() / 180
    scale = zoom / view.distance

    Enum.map(path, fn point ->
      [x, y, z] = sub(point, center)
      u = perspective * (x * :math.cos(theta) - z * :math.sin(theta))
      v = perspective * (x * :math.sin(theta) + z * :math.cos(theta))
      [300 + scale * u, 305 - scale * (0.9 * y + 0.52 * v)]
    end)
  end

  defp meridians(name, center) do
    cob = @source["cob"]

    Enum.map(cob["paths"], fn path ->
      {name, Enum.map(path, &add(center, sub(&1, cob["point"])))}
    end)
  end

  defp ring([x, y, z], radius) do
    for sample <- 0..32 do
      angle = sample * 2 * :math.pi() / 32
      [x + radius * :math.cos(angle), y, z + radius * :math.sin(angle)]
    end
  end

  defp add([x, y, z], [a, b, c]), do: [x + a, y + b, z + c]
  defp sub([x, y, z], [a, b, c]), do: [x - a, y - b, z - c]
  defp scale(point, factor), do: Enum.map(point, &(&1 * factor))
  defp norm(point), do: :math.sqrt(Enum.sum(Enum.map(point, &(&1 * &1))))
  defp unit(point), do: scale(point, 1 / norm(point))
end
