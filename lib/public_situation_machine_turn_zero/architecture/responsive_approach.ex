defmodule PublicSituationMachineTurnZero.Architecture.ResponsiveApproach do
  @moduledoc "Registered geometry for Regarding and RE-Seating. No material commands."
  @file Path.expand("../../../priv/grounding/eighteenth/responsive-registration.json", __DIR__)
  @external_resource @file
  @source @file |> File.read!() |> Jason.decode!()
  alias PublicSituationMachineTurnZero.Architecture.{
    Bearingings,
    Computatorium,
    InstrumentedSurfacing,
    TransverseRegarding
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  @pi :math.pi()

  def source, do: @source

  def control("regard-toward-xt", _), do: {"roundabout", %{"delta" => -24}}
  def control("regard-toward-yt", _), do: {"roundabout", %{"delta" => 24}}
  def control("left", _), do: {"roundabout", %{"delta" => -24}}
  def control("right", _), do: {"roundabout", %{"delta" => 24}}
  def control("near", _), do: {"draw", %{"delta" => -0.18}}
  def control("away", _), do: {"draw", %{"delta" => 0.18}}

  def control("pivot-human-from", _),
    do: {"pivot-human", %{"delta" => -Computatorium.opening_degrees()}}

  def control("pivot-human-toward", _),
    do: {"pivot-human", %{"delta" => Computatorium.opening_degrees()}}

  def control(operation, values), do: {operation, values}

  def initial do
    %{
      yaw: 0,
      distance: 1,
      table_tilt: 0,
      human_pivot: 0,
      bar_scan: 0,
      curvature_lock: "from",
      inscription_scale: "closed",
      inscription_index: 0,
      road_aperture: "whole",
      surface_address: nil,
      seated_plane: "monitorPlane",
      locality: nil,
      selected: nil,
      phase: "regarding",
      pointer: nil,
      lock: nil,
      apron: false,
      consoles: false,
      return_to: nil
    }
  end

  def restore(saved) do
    original = initial()

    if is_map(saved) do
      for {key, default} <- original, into: %{} do
        value = Map.get(saved, Atom.to_string(key), Map.get(saved, key, default))

        value =
          case {key, value} do
            {:pointer, %{"cob" => cob, "tip" => tip, "extent" => extent}} ->
              %{cob: cob, tip: tip, extent: extent}

            {:return_to, %{"yaw" => yaw, "distance" => distance}} ->
              %{yaw: yaw, distance: distance}

            {:lock, %{"id" => id, "locality" => locality, "bearing" => bearing}} ->
              %{id: id, locality: locality, bearing: bearing}

            _ ->
              value
          end

        {key, value}
      end
    else
      original
    end
  end

  def command(state, "road-aperture", %{"extent" => extent}) when extent in ["whole", "footing"],
    do: %{state | road_aperture: extent}

  def command(state, "point", %{"x" => x, "y" => y})
      when is_number(x) and is_number(y) and x >= 0 and x <= 600 and y >= 0 and y <= 600 do
    cursor = unproject(x, y, state)
    perimeter = perimeter(state)

    cob =
      perimeter
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.map(fn [a, b] -> closest(a, b, cursor) end)
      |> Enum.min_by(&distance(&1, cursor))

    [cx, _, cz] = cob
    [ux, _, uz] = cursor
    center = origin(state)

    toward =
      if :math.sqrt((ux - cx) * (ux - cx) + (uz - cz) * (uz - cz)) > 1.0e-8,
        do: cursor,
        else: center

    [tx, _, tz] = unit(sub(toward, cob))
    extent = @source["pointer"]["extent"]
    y = if state.locality == "lower-door", do: 0.5215, else: 1.025
    pointer = %{cob: [cx, y, cz], tip: [cx + tx * extent, y, cz + tz * extent], extent: extent}
    %{state | pointer: pointer, phase: "approaching"}
  end

  def command(state, "roundabout", %{"delta" => delta})
      when is_number(delta) and abs(delta) <= 90,
      do: sweep(state, delta)

  def command(state, "draw", %{"delta" => delta}) when is_number(delta) and abs(delta) <= 1,
    do: %{state | distance: clamp(state.distance + delta, 0.65, 1.8), phase: "regarding"}

  def command(state, "tip-table", %{"delta" => delta})
      when is_number(delta) and abs(delta) <= 90,
      do: %{state | table_tilt: clamp(state.table_tilt + delta, 0, 90)}

  def command(state, "pivot-human", %{"delta" => delta})
      when is_number(delta) and abs(delta) <= 90,
      do: %{state | human_pivot: clamp(state.human_pivot + delta, 0, 90)}

  def command(state, "bar-regarding", %{"station" => station}) when is_binary(station) do
    limit = TransverseRegarding.limit()

    case Integer.parse(station) do
      {index, ""} when abs(index) <= limit -> %{state | bar_scan: index}
      _ -> state
    end
  end

  def command(state, "curvature-lock", %{"reference" => reference})
      when reference in ["from", "toward"],
      do: %{state | curvature_lock: reference}

  def command(state, "surface-address", %{"address" => address}) when is_binary(address) do
    if address in InstrumentedSurfacing.addresses(),
      do: %{state | surface_address: address},
      else: state
  end

  def command(state, "seated-plane", %{"datum" => datum})
      when datum in ["nearPlane", "monitorPlane", "farPlane"],
      do: %{state | seated_plane: datum}

  def command(state, "monitor-scroll", %{"direction" => direction}) when direction in [-1, 1] do
    planes = ~w(nearPlane monitorPlane farPlane)
    index = Enum.find_index(planes, &(&1 == state.seated_plane))
    %{state | seated_plane: Enum.at(planes, clamp(index + direction, 0, 2))}
  end

  def command(state, "inscription-resolution", %{"scope" => scope})
      when scope in ["closed", "whole", "word", "letter", "interval"],
      do: %{state | inscription_scale: scope}

  def command(state, "inscription-letter", %{"letter" => value}) when is_binary(value) do
    case Integer.parse(value) do
      {index, ""} when index in 0..24 -> %{state | inscription_index: index}
      _ -> state
    end
  end

  def command(state, "elect", %{"id" => id}) do
    if Enum.any?(doors(state), &(&1["id"] == id)) or
         (id == "lower-door" and state.locality == nil) do
      %{state | selected: id, lock: nil, phase: "selectioning"}
    else
      state
    end
  end

  def command(%{locality: nil} = state, "arrive", %{"id" => id}) when is_binary(id) do
    if Enum.any?(@source["doors"], &(&1["id"] == id)) do
      state
      |> command("elect", %{"id" => id})
      |> command("lock", %{"id" => id})
      |> command("advance", %{"id" => id})
      |> Map.put(:return_to, Map.take(state, [:yaw, :distance]))
    else
      state
    end
  end

  def command(state, "lock", %{"id" => id}) when is_binary(id) do
    subject = Enum.find(@source["doors"] ++ [@source["cylinder"]], &(&1["id"] == id))

    if state.selected == id && subject do
      %{
        state
        | lock: %{id: id, locality: subject["threshold"], bearing: subject["bearing"]},
          phase: "clasping"
      }
    else
      state
    end
  end

  def command(state, "advance", %{"id" => id}) when is_binary(id) do
    if state.lock && id == state.selected && id == state.lock.id do
      %{state | locality: id, pointer: nil, phase: "re-seated", yaw: 0, distance: 1}
    else
      state
    end
  end

  def command(state, "apron", _), do: %{state | apron: !state.apron, consoles: true}
  def command(state, "consoles", _), do: %{state | consoles: !state.consoles}

  def command(%{return_to: %{} = preceding} = state, "return", _),
    do: Map.merge(%{initial() | seated_plane: state.seated_plane}, preceding)

  def command(state, "return", _), do: %{initial() | seated_plane: state.seated_plane}
  def command(state, _, _), do: state

  def sweep(state, delta) do
    updated = %{state | yaw: wrap(state.yaw + delta)}
    [a, _, c] = origin(updated)
    [dx, dz] = rotate(0, 1, -updated.yaw)
    reach = if updated.locality == "lower-door", do: 0.51, else: 5.2
    [[x, y]] = project([[a + reach * dx, 0, c + reach * dz]], updated)

    updated
    |> command("point", %{"x" => clamp(x, 0, 600), "y" => clamp(y, 0, 600)})
    |> Map.put(:phase, "sweeping")
  end

  def tamping(state) do
    [x, z] = rotate(0, 1, -state.yaw)
    %{reading: [x, 0, z], transverse: [z, 0, -x], degrees: 90}
  end

  def next_operation(state, id) do
    cond do
      state.lock && state.lock.id == id && state.selected == id -> "advance"
      state.selected == id -> "lock"
      true -> "elect"
    end
  end

  def rooming(id) do
    index = Enum.find_index(@source["doors"], &(&1["id"] == id))

    if index != nil do
      door = Enum.at(@source["doors"], index)
      locality = command(initial(), "arrive", %{"id" => id})
      room = rooming_section(locality)

      Map.merge(door, %{
        "thresholdSource" => "responsive-registration.json#/doors/#{index}/threshold",
        "floorSource" => "responsive-registration.json#/floor/#{index}",
        "floor" => room.floor,
        "table" => room.table_point,
        "tablePath" => room.table,
        "tableSource" => room.table_source,
        "qualification" => "Surveyed ROOMING and reversible PRETEND Table"
      })
    end
  end

  def doors(%{locality: nil}), do: @source["doors"]
  def doors(%{locality: "lower-door"}), do: [@source["cylinder"]]
  def doors(%{locality: id}), do: Enum.filter(@source["doors"], &(&1["id"] == id))

  def perimeter(%{locality: nil}), do: @source["floor"]

  def perimeter(%{locality: "lower-door"}) do
    # Standing comparison from the exact native threshold and finite reach,
    # on the horizontal plane at the bottom of the Cylinder's filed profile.
    door = @source["cylinder"]
    [a, b | _] = door["points"]
    [x, y, z] = a
    [u, _, _] = b
    reach = @source["pointer"]["extent"]
    [a, b, [u, y, z - reach], [x, y, z - reach], a]
  end

  def perimeter(%{locality: id}) do
    index = Enum.find_index(@source["doors"], &(&1["id"] == id))
    a = Enum.at(@source["floor"], index)
    b = Enum.at(@source["floor"], index + 1)
    [a, b, @source["origin"], a]
  end

  def origin(%{locality: nil}), do: @source["origin"]
  def origin(%{locality: "lower-door"}), do: @source["cylinder"]["threshold"]
  def origin(state), do: doors(state) |> hd() |> Map.fetch!("threshold")

  def rooming_section(%{locality: id} = state) when is_binary(id) and id != "lower-door" do
    [door] = doors(state)
    [a, b, inside, _] = perimeter(state)
    [door_a, door_b | _] = door["points"]

    [entry_a, entry_b] =
      if distance(a, door_a) + distance(b, door_b) <=
           distance(a, door_b) + distance(b, door_a),
         do: [door_a, door_b],
         else: [door_b, door_a]

    floor = [inside, a, entry_a, entry_b, b, inside]
    lift = &add(&1, [0, door["height"], 0])

    sides =
      [[entry_a, a, inside], [inside, b, entry_b]]
      |> Enum.map(fn side -> side ++ Enum.map(Enum.reverse(side), lift) ++ [hd(side)] end)

    table = @source["table"]
    center = table["point"]
    # A reversible PRETEND placement of the source tabletop over the elected floor.
    placement = add(scale(add(add(a, b), inside), 1 / 3), [0, 1.025, 0])
    table_path = table["paths"] |> hd() |> Enum.map(&add(placement, sub(&1, center)))

    %{
      floor: floor,
      sides: sides,
      threshold: door["threshold"],
      landinging: door["first"],
      table: table_path,
      table_point: placement,
      table_source: table["filing"]
    }
  end

  def rooming_section(_), do: nil

  def table_section(state, room) do
    source = @source["table"]
    path = if room, do: room.table, else: hd(source["paths"])
    pivot = if room, do: room.table_point, else: source["point"]
    axis = Bearingings.zeroeth("A")["axis"]

    %{point: pivot, axis: axis, path: tilted_table(path, pivot, axis, state.table_tilt)}
  end

  @doc "Read the filed Table rim pairs in the same reversible placement as its displayed rim."
  def table_boundaries(state, %{table_point: pivot} = room) do
    source = @source["table"]
    [upper, upper_inner, lower, lower_inner] = source["paths"]
    section = table_section(state, room)
    offset = sub(pivot, source["point"])

    pose = fn rim ->
      rim
      |> Enum.map(&add(&1, offset))
      |> tilted_table(pivot, section.axis, state.table_tilt)
    end

    %{
      source: source["filing"],
      upper: %{outer: pose.(upper), inner: pose.(upper_inner)},
      lower: %{outer: pose.(lower), inner: pose.(lower_inner)}
    }
  end

  defp tilted_table(path, pivot, axis, degrees) do
    radians = degrees * @pi / 180
    Enum.map(path, &add(pivot, RoomRibbon.rotate(sub(&1, pivot), axis, radians)))
  end

  def articulation(door, pointer) do
    [a, b, _, d] = door["points"]
    axis = unit(sub(d, a))
    closed = sub(b, a)
    hinge = add(a, scale(sub(d, a), 0.5))
    midpoint = add(hinge, scale(closed, 0.5))

    {angle, gap} =
      if pointer do
        gap = distance(pointer.tip, midpoint)
        toward = sub(pointer.tip, hinge)
        signed = :math.atan2(dot(axis, cross(closed, toward)), dot(closed, toward))
        reach = door["width"] + pointer.extent
        {clamp(signed, -@pi / 4, @pi / 4) * clamp(1 - gap / reach, 0, 1), gap}
      else
        {0, nil}
      end

    points =
      if angle == 0 do
        door["points"]
      else
        rotate_point = fn p ->
          v = sub(p, a)

          rotated =
            add(
              add(scale(v, :math.cos(angle)), scale(cross(axis, v), :math.sin(angle))),
              scale(axis, dot(axis, v) * (1 - :math.cos(angle)))
            )

          add(a, rotated)
        end

        [^a, ^b, c, ^d] = door["points"]
        [a, rotate_point.(b), rotate_point.(c), d]
      end

    %{
      id: door["id"],
      points: points ++ [hd(points)],
      jamb: [a, d],
      angle: angle * 180 / @pi,
      gap: gap,
      width: door["width"],
      height: door["height"],
      bearing: door["bearing"],
      source: door["source"]
    }
  end

  def door_readbacks(state), do: Enum.map(doors(state), &articulation(&1, state.pointer))

  @doc "Read the surveyed Gallery through a view pivot about a fixed owner-local origin."
  def fixed_gallery_plan(state, [x, _, z]) do
    %{
      phase: state.phase,
      yaw: state.yaw,
      parked_yaw: get_in(state, [:return_to, :yaw]),
      doors:
        for %{"threshold" => [u, _, v] = threshold} = door <- @source["doors"] do
          [dx, dz] = rotate(u - x, v - z, state.yaw)
          [rx, rz] = rotate(dx, dz, -state.yaw)

          %{
            id: door["id"],
            source: door["source"],
            threshold: threshold,
            surveyed_bearing: door["bearing"],
            presented: [dx, dz],
            inverse_residual: distance([x + rx, 0, z + rz], [u, 0, v])
          }
        end
    }
  end

  def project(path, state) do
    [a, 0, c] = ground(origin(state))
    scale = pixels(state) / state.distance

    Enum.map(path, fn [x, y, z] ->
      [u, v] = rotate(x - a, z - c, state.yaw)
      [300 + scale * u, 394 - scale * (0.95 * y + 0.49 * v)]
    end)
  end

  def cob_base(%{pointer: %{tip: tip}}, true), do: tip
  def cob_base(%{pointer: %{cob: anchor}}, false), do: anchor

  def cob_base(state, leading?) do
    reach =
      if leading?,
        do: scale(tamping(state).reading, @source["pointer"]["extent"]),
        else: [0, 0, 0]

    add(add(origin(state), [0, 0.52, 0]), reach)
  end

  def cob(state, native, leading? \\ false) do
    base = cob_base(state, leading?)
    point = project([base], state) |> hd()

    paths =
      Enum.map(native["paths"], fn strand ->
        strand |> Enum.map(&add(base, sub(&1, native["point"]))) |> project(state)
      end)

    {point, paths}
  end

  def door_ground(door, state) do
    [a, b | _] = door.points
    project([ground(scale(add(a, b), 0.5))], state) |> hd()
  end

  def square(paths, office) do
    pivot = hd(@source["screens"]["hinge"])

    Enum.map(paths, fn corners ->
      Enum.map(corners, fn [x, y, z] ->
        [a, b, c] = pivot

        case office do
          :apron -> [300 + 88 * (x - a - 2), 285 - 62 * (y - b) + 45 * (z - c)]
          :consoling -> [300 + 88 * (x - a - 2), 300 - 75 * (y - b) + 20 * (z - c)]
        end
      end)
    end)
  end

  def cabinet do
    screens = @source["screens"]
    [across, up, _] = screens["basis"]
    center = screens["cabinetCenter"]

    Enum.map(screens["cabinet"], fn path ->
      Enum.map(path, fn world ->
        offset = sub(world, center)
        [300 + 68 * dot(offset, across), 310 - 68 * dot(offset, up)]
      end)
    end)
  end

  def ray(state) do
    %{reading: [x, _, z]} = tamping(state)
    [[300, 303], [300 + 98 * x, 303 - 98 * z]]
  end

  def receive_path(door, state) do
    # A read-only path from the inherited threshold toward the finite tip.
    parent = Enum.find(doors(state), &(&1["id"] == door.id))

    if state.pointer && door.gap && door.gap < door.width + state.pointer.extent do
      [parent["first"], parent["threshold"], state.pointer.tip]
    end
  end

  defp unproject(x, y, state) do
    [a, 0, c] = ground(origin(state))
    scale = pixels(state) / state.distance
    [u, v] = rotate((x - 300) / scale, (394 - y) / (0.49 * scale), -state.yaw)
    [a + u, 0, c + v]
  end

  defp pixels(%{locality: "lower-door"}), do: 235
  defp pixels(_), do: 37
  defp ground([x, _, z]), do: [x, 0, z]

  defp rotate(x, z, yaw) do
    theta = yaw * @pi / 180
    [x * :math.cos(theta) - z * :math.sin(theta), x * :math.sin(theta) + z * :math.cos(theta)]
  end

  defp closest(a, b, p) do
    a = ground(a)
    edge = sub(ground(b), a)
    add(a, scale(edge, clamp(dot(sub(p, a), edge) / dot(edge, edge), 0, 1)))
  end

  defp wrap(value), do: value - 360 * Float.floor((value + 180) / 360)
  defp clamp(value, low, high), do: max(low, min(high, value))
  defp add([a, b, c], [x, y, z]), do: [a + x, b + y, c + z]
  defp sub(v, w), do: add(v, scale(w, -1))
  defp scale([a, b, c], n), do: [a * n, b * n, c * n]
  defp dot([a, b, c], [x, y, z]), do: a * x + b * y + c * z
  defp cross([a, b, c], [x, y, z]), do: [b * z - c * y, c * x - a * z, a * y - b * x]

  defp distance(a, b) do
    delta = sub(a, b)
    :math.sqrt(dot(delta, delta))
  end

  defp unit(v) do
    case dot(v, v) do
      squared when squared == 0 -> [0, 0, 1]
      squared -> scale(v, 1 / :math.sqrt(squared))
    end
  end
end
