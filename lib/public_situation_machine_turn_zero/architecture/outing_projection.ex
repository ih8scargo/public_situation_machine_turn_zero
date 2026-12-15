defmodule PublicSituationMachineTurnZero.Architecture.OutingProjection do
  @moduledoc "Read-only Projectioning of an exact acquired section in an appointed receiver chart."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    CardThreshold,
    FurnishingSurface,
    ProjectioningManifold,
    RibbonOrientation,
    RibbonSection
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @epsilon 1.0e-9

  def read(file, receipt, grant, receiver, face, yaw)
      when face in ["A", "B"] and is_number(yaw) do
    with %{"reference" => reference, "holding" => origin, "turn" => turn, "material" => material}
         when origin != receiver <- file,
         %{"audience" => ^receiver, "reference" => ^reference, "origin" => ^origin} <- grant,
         %{"turn" => ^turn, "material" => ^material, "road" => %{} = road, "revision" => revision} <-
           receipt,
         ^revision <- grant["revision"],
         %{"source" => frame_source, "eye" => eye, "basis" => basis, "occluders" => occluders} <-
           grant["comparison"],
         true <- is_binary(frame_source) && point?(eye) && basis?(basis) && panes?(occluders) do
      [_, up | _] = basis
      regarding = Enum.map(basis, &RoomRibbon.rotate(&1, up, yaw * :math.pi() / 180))
      section = RibbonSection.section(road)["native"]
      cap = Enum.at(section["faces"], if(face == "A", do: 0, else: 1))
      cap_b = Enum.map(cap, &CardRelationings.point(&1, "B"))
      [a, b, c | _] = cap_b
      normal = cross(sub(b, a), sub(c, b))
      facing = dot(normal, sub(eye, a)) > @epsilon
      from = cap_b |> Enum.reduce([0, 0, 0], &add/2) |> scale(1 / length(cap_b))
      direction = sub(eye, from)

      points =
        (cap ++ [section["leadingToe"], section["trailingToe"]])
        |> Enum.map(&point_record(&1, eye, regarding, facing, occluders))

      cap_readback = Enum.take(points, 4)
      [leading, trailing] = Enum.drop(points, 4)
      mark = RibbonOrientation.marking(section, file["head"])

      mark =
        if mark do
          visual = Enum.map(mark["points"], &point_record(&1, eye, regarding, facing, occluders))
          Map.put(mark, "readback", visual)
        end

      {:ok,
       %{
         "file" => Map.take(file, ~w(reference holding turn material digest)),
         "revision" => revision,
         "identity" => RibbonSection.identity(road),
         "receiver" => receiver,
         "face" => face,
         "common" => CardRelationings.source()["chart"],
         "bearing" => %{
           "office" => "FROM OVER ACROSS TOWARD HERE",
           "from" => from,
           "toward" => eye,
           "direction" => direction,
           "length" => norm(direction),
           "receiverReturn" => scale(direction, -1)
         },
         "receiverFrame" => %{"source" => frame_source, "eye" => eye, "basis" => regarding},
         "receiverBinding" =>
           FurnishingSurface.digest(
             :erlang.term_to_binary({frame_source, eye, basis, occluders}, [:deterministic])
           ),
         "points" => points,
         "cap" => %{
           "normal" => normal,
           "visible" => Enum.all?(cap_readback, & &1["visible"]),
           "vertices" => cap_readback
         },
         "toes" => %{"leading" => leading, "trailing" => trailing},
         "mark" => mark,
         "receipt" => nil
       }}
    else
      _ -> refusal(file, receipt, grant, receiver)
    end
  end

  def read(_, _, _, _, _, _), do: {:error, "Select a registered visible face and Bearing."}

  defp refusal(file, receipt, grant, receiver) do
    cond do
      !is_map(grant) || grant["audience"] != receiver || grant["origin"] != file["holding"] ||
          grant["origin"] == receiver ->
        {:error, "The receiver has no scoped appointment for this Presentationing."}

      grant["reference"] != file["reference"] || grant["revision"] != receipt["revision"] ||
        file["turn"] != receipt["turn"] || file["material"] != receipt["material"] ->
        {:error, "The scoped reference no longer addresses the exact acquired material revision."}

      is_nil(grant["comparison"]) ->
        {:error, "The addressed Tuple Ships lack a registered common receiver correspondence."}

      true ->
        {:error, "The common receiver frame is incompatible with the signed transverse chart."}
    end
  end

  defp point_record(source, eye, basis, facing, occluders) do
    point = CardRelationings.point(source, "B")
    [x, y, depth] = local = CardThreshold.chart(point, eye, basis)
    direction = sub(point, eye)

    occluded =
      Enum.any?(occluders, fn pane ->
        case ProjectioningManifold.incidence(pane, eye, direction) do
          %{inside: true, parameter: parameter} ->
            parameter > @epsilon && parameter < 1 - @epsilon

          _ ->
            false
        end
      end)

    limitation =
      cond do
        !facing -> "opposite face"
        depth <= @epsilon -> "behind the receiver"
        occluded -> "finite obstruction"
        true -> nil
      end

    visible = is_nil(limitation)

    inverse =
      local
      |> CardThreshold.resolve(eye, basis)
      |> CardRelationings.native_point("B")

    %{
      "origin" => source,
      "transverse" => point,
      "local" => local,
      "projection" => if(visible, do: [x / depth, y / depth]),
      "inverse" => inverse,
      "inverseResidual" => norm(sub(inverse, source)),
      "occluded" => occluded,
      "limitation" => limitation,
      "visible" => visible
    }
  end

  defp point?([x, y, z]), do: Enum.all?([x, y, z], &is_number/1)
  defp point?(_), do: false

  defp basis?([u, v, w]) do
    Enum.all?([u, v, w], fn vec -> point?(vec) && abs(norm(vec) - 1) < @epsilon end) &&
      norm(sub(cross(u, v), w)) < @epsilon
  end

  defp basis?(_), do: false

  defp panes?(panes) when is_list(panes),
    do:
      Enum.all?(panes, &(is_list(&1) && length(&1) == 4 && Enum.all?(&1, fn p -> point?(p) end)))

  defp panes?(_), do: false
end
