defmodule PublicSituationMachineTurnZero.Architecture.AtRestElevationings do
  @moduledoc "Source-backed 1.750 section and reversible, unmounted two-joint comparisons."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestStanchion,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    EmbodiedRegarding,
    HelicalNext,
    InscriptionResolution,
    ProjectioningLaw,
    ResponsiveApproach
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @level 1.75
  @up [0, 1, 0]
  @hinge_axis [1, 0, 0]
  @j [3, @level, 0]
  @epsilon 1.0e-9
  @ordinals ~w(ONE TWO THREE FOUR)
  @modes ~w(adjoining within)

  def read(chart, mode, degrees)
      when chart in ~w(A B) and mode in @modes and is_number(degrees) and abs(degrees) <= 45 do
    eye = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")["eyeBar"]["origin"]
    elevated = List.replace_at(eye, 1, @level)
    native = Computatorium.native_world()
    six = native["six"]
    eight = native["eight"]
    stock = native["stock"]
    a = ring(-5, -1)
    b = ring(1, 5)
    sign = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)

    %{
      chart: chart,
      mode: mode,
      degrees: degrees,
      level: @level,
      rise: @level - Enum.at(eye, 1),
      eye: sign.(eye),
      elevated: sign.(elevated),
      independent_b_eye: nil,
      reflected_eye: sign.(reflect(elevated)),
      floor_datum: sign.([3, 0, -3]),
      plane_up: vector.(@up),
      trial_ceiling_normal: vector.([0, -1, 0]),
      marked: %{"HERE" => marks(a, "A", sign), "OVER ACROSS" => marks(b, "B", sign)},
      fifth: sign.(@j),
      margin_trial: [1, 4, 1],
      address_inverse: Enum.map(a ++ b, &CardRelationings.native_point(sign.(&1), chart)),
      sections: %{
        stock_six: box_sections(six, sign, vector),
        stock_eight: box_sections(eight, sign, vector),
        reciprocal_six_trial: box_sections(reflect_box(six), sign, vector),
        reciprocal_eight_trial: box_sections(reflect_box(eight), sign, vector),
        native_six_bounds: six,
        native_eight_bounds: eight,
        mounting: nil,
        elected_ceiling: nil
      },
      courses: courses(elevated, six, eight, stock, sign, vector),
      hinges: hinges(mode, degrees, stock, sign, vector),
      relation: relation(chart, sign, vector),
      physical_owner_transport: nil
    }
  end

  def read(_, _, _), do: nil

  defp ring(z0, z1), do: [[1, @level, z0], [5, @level, z0], [5, @level, z1], [1, @level, z1]]
  defp reflect([x, y, z]), do: [x, y, -z]
  defp reflect_box([[x, y, z], [a, b, c]]), do: [[x, y, -c], [a, b, -z]]

  defp marks(corners, owner, sign) do
    Enum.zip_with(@ordinals, corners, fn ordinal, coordinates ->
      %{id: owner <> " " <> ordinal, point: sign.(coordinates), native: coordinates}
    end)
  end

  defp box_sections([[x, y0, z], [a, y1, b]], sign, vector) do
    face = fn y -> [[x, y, z], [x, y, b], [a, y, b], [a, y, z]] end

    %{
      floor: Enum.map(face.(y0), sign),
      ceiling: Enum.map(Enum.reverse(face.(y1)), sign),
      floor_normal: vector.(@up),
      ceiling_normal: vector.([0, -1, 0]),
      levels: [y0, y1],
      extent: [a - x, y1 - y0, b - z]
    }
  end

  defp courses(eye, six, eight, stock, sign, vector) do
    depths = Enum.map(CardThreshold.source()["pockets"], & &1["distance"])
    a_edges = labeled_edges(ring(-5, -1), "A")
    b_edges = labeled_edges(ring(1, 5), "B")

    for door <- ResponsiveApproach.source()["doors"] do
      [x, _, z] = door["bearing"]
      ray = unit([x, 0, z])

      %{
        door: door["id"],
        bearing: :math.atan2(x, z) * 180 / :math.pi(),
        direction: vector.(ray),
        native_direction: ray,
        a: trace(eye, ray, depths, a_edges, six, eight, stock, sign),
        b:
          Map.merge(
            trace(reflect(eye), reflect(ray), depths, b_edges, six, eight, stock, sign),
            %{
              reciprocal_six:
                find_cut(box_edges(reflect_box(six)), reflect(eye), reflect(ray), sign),
              reciprocal_eight:
                find_cut(box_edges(reflect_box(eight)), reflect(eye), reflect(ray), sign)
            }
          )
      }
    end
  end

  defp trace(from, ray, depths, edges, six, eight, stock, sign) do
    [one, two] = Enum.map(depths, &add(from, scale(ray, &1)))
    first = find_cut(edges, from, ray, sign)

    stock_cut =
      stock
      |> Enum.map(fn {id, thing} ->
        case find_cut(box_edges(thing["bounds"]), from, ray, sign) do
          nil -> nil
          cut -> Map.put(cut, :stock, id)
        end
      end)
      |> Enum.reject(&is_nil/1)
      |> Enum.min_by(& &1.depth, fn -> nil end)

    %{
      origin: sign.(from),
      local_four: first,
      native_six: find_cut(box_edges(six), from, ray, sign),
      native_eight: find_cut(box_edges(eight), from, ray, sign),
      native_stock: stock_cut,
      pockets: Enum.map([one, two], sign),
      native_pockets: [one, two],
      pocket_depths: depths,
      edge_to_two: first && List.last(depths) - first.depth,
      separation: norm(sub(two, one)),
      inverse: Enum.map([two, one, from], sign),
      installed_receiver: nil
    }
  end

  defp box_edges([[x, y0, z], [a, y1, b]]) do
    [
      {"+X", [a, y0, z], [a, y1, b]},
      {"-X", [x, y0, z], [x, y1, b]},
      {"+Z", [x, y0, b], [a, y1, b]},
      {"-Z", [x, y0, z], [a, y1, z]}
    ]
  end

  defp labeled_edges(corners, owner) do
    ids = @ordinals |> Enum.map(&(owner <> " " <> &1))

    Enum.zip_with(
      [ids, tl(ids) ++ [hd(ids)], corners, tl(corners) ++ [hd(corners)]],
      fn [a, b, from, to] -> {a <> " → " <> b, from, to} end
    )
  end

  defp find_cut(edges, from, ray, sign) do
    hits =
      for {id, a, b} <- edges,
          {axis, cross_axis} = if(abs(hd(a) - hd(b)) < @epsilon, do: {0, 2}, else: {2, 0}),
          abs(Enum.at(ray, axis)) > @epsilon,
          depth = (Enum.at(a, axis) - Enum.at(from, axis)) / Enum.at(ray, axis),
          depth > @epsilon,
          hit = add(from, scale(ray, depth)),
          within?(Enum.at(hit, cross_axis), Enum.at(a, cross_axis), Enum.at(b, cross_axis)),
          within?(Enum.at(hit, 1), Enum.at(a, 1), Enum.at(b, 1)),
          do: {depth, id, hit}

    case Enum.min_by(hits, &elem(&1, 0), fn -> nil end) do
      {depth, _, hit} ->
        faces = for {d, id, _} <- hits, abs(d - depth) < @epsilon, do: id
        %{depth: depth, faces: faces, point: sign.(hit), native: hit}

      nil ->
        nil
    end
  end

  defp within?(value, a, b), do: value >= min(a, b) - @epsilon and value <= max(a, b) + @epsilon

  defp hinges(mode, degrees, stock, sign, vector) do
    definition =
      if mode == "adjoining" do
        [{"A adjoining", -1, 0}, {"B adjoining", 1, 0}]
      else
        [
          {"A outer −Z", -5, -3},
          {"A inner +Z", -1, -3},
          {"B inner −Z", 1, 3},
          {"B outer +Z", 5, 3}
        ]
      end

    leaves = Enum.map(definition, &leaf(&1, degrees, stock, sign, vector))

    half_gap = fn {_, z, toward} ->
      abs(toward - z) * (1 - :math.cos(degrees * :math.pi() / 180))
    end

    %{
      leaves: leaves,
      seam_gaps:
        Enum.map(Enum.chunk_every(definition, 2), fn pair ->
          Enum.sum(Enum.map(pair, half_gap))
        end),
      unchanged_hinge_elevation: @level,
      fitted_hinge: nil,
      same_occurrence_stitch: nil
    }
  end

  defp leaf({id, z, toward}, degrees, stock, sign, vector) do
    hinge = [1, @level, z]
    sense = if toward > z, do: -1, else: 1
    original = [hinge, [5, @level, z], [5, @level, toward], [1, @level, toward]]

    rotate = fn point, angle ->
      add(hinge, RoomRibbon.rotate(sub(point, hinge), @hinge_axis, angle * :math.pi() / 180))
    end

    angle = sense * degrees
    moved = Enum.map(original, &rotate.(&1, angle))
    inverse = Enum.map(moved, &rotate.(&1, -angle))
    tip = List.last(original)
    step = fn fraction -> rotate.(tip, angle * fraction) end

    obstruction =
      Enum.find_value(0..60, fn n ->
        first =
          stock
          |> Enum.sort()
          |> Enum.find(fn {_, thing} -> leaf_contact?(hinge, step.(n / 60), thing["bounds"]) end)

        if first, do: %{stock: elem(first, 0), inclination: angle * n / 60}
      end)

    %{
      id: id,
      axis: vector.(@hinge_axis),
      hinge: Enum.map(Enum.take(original, 2), sign),
      before: Enum.map(original, sign),
      preview: Enum.map(moved, sign),
      inverse: Enum.map(inverse, sign),
      native_preview: moved,
      angle: angle,
      developed: abs(toward - z),
      travel: norm(sub(List.last(moved), tip)),
      restore_residual: Enum.zip_with(original, inverse, &norm(sub(&1, &2))) |> Enum.max(),
      sampled_first_contact: obstruction
    }
  end

  defp leaf_contact?([x, y, z], [_, v, w], [[lo, y0, z0], [hi, y1, z1]]) do
    {yl, yh} = interval(y, v, y0, y1)
    {zl, zh} = interval(z, w, z0, z1)
    hi >= x and lo <= 5 and max(0, max(yl, zl)) <= min(1, min(yh, zh))
  end

  defp interval(a, b, low, high) when abs(b - a) > @epsilon do
    Enum.min_max([(low - a) / (b - a), (high - a) / (b - a)])
  end

  defp interval(a, _, low, high), do: if(within?(a, low, high), do: {0, 1}, else: {1, 0})

  defp relation(chart, sign, vector) do
    letters = InscriptionResolution.letters()
    u13 = ProjectioningLaw.u13(letters)
    [ground, seat] = AtRestStanchion.reference_line("A")
    horse_trial = List.replace_at(seat, 1, @level)
    reference = HelicalNext.reference()

    %{
      horse: Enum.map([ground, seat], sign),
      horse_trial: sign.(horse_trial),
      horse_gap: @level - Enum.at(seat, 1),
      horse_to_j: norm(sub(@j, horse_trial)),
      u13: %{
        id: u13.id,
        zeroeth: Enum.map(u13.zeroeth.line, sign),
        direction: vector.(u13.zeroeth.direction),
        center: sign.(u13.center),
        above_plane: Enum.at(u13.center, 1) - @level,
        to_j: norm(sub(u13.center, @j))
      },
      civic:
        Enum.map(
          [{8, 2.914614088}, {11, 2.066528282}, {13, 0}, {16, 2.737082061}, {23, 2.132193027}],
          fn {n, displacement} ->
            row = Enum.find(letters, &(&1["index"] == n))

            %{
              id: row["id"],
              letter: row["letter"],
              ordinal: n,
              displayed: n + 1,
              center: (n - 0.5) / 25,
              supplied_reversal: displacement
            }
          end
        ),
      helix:
        Enum.map([0, 8, 14, 16], fn n ->
          x = HelicalNext.regarding_station(reference, chart, n)
          %{index: n, degrees: x.station.degrees, height: x.signed_elevation, axis: x.height_axis}
        end),
      helix_angle_trial: @level * 360,
      signed_material_to_coil_and_receiving_transform: nil,
      installed_stitch: nil,
      authored_occurrence: nil
    }
  end
end
