defmodule PublicSituationMachineTurnZero.Architecture.RibbonOrientation do
  @moduledoc "Signed source orientation, historical axial alternatives and scoped finite marking."

  alias PublicSituationMachineTurnZero.Architecture.{CardRelationings, CardThreshold}
  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, dot: 2, norm: 1, sub: 2, unit: 1]

  @branch Path.expand("../../../docs/architecture/inspectioning/one-working-machine", __DIR__)
  @composition Path.join(@branch, "composition.json")
  @interval Path.join(@branch, "return-interval.json")
  @external_resource @composition
  @external_resource @interval
  @marked @composition
          |> File.read!()
          |> Jason.decode!()
          |> Map.fetch!("things")
          |> Enum.find(&(&1["id"] == "letter-g"))
  @local Enum.map(hd(@marked["paths"]), fn point ->
           CardThreshold.chart(point, @marked["frame"]["origin"], @marked["frame"]["axes"])
         end)
  @archive @interval |> File.read!() |> Jason.decode!()

  def marking(%{"glyph" => glyph}, "G") do
    %{
      "letter" => "G",
      "source" =>
        "composition.json#/things/letter-g · source-local marking on the elected carrier",
      "origin" => glyph["point"],
      "normal" => List.last(glyph["basis"]),
      "points" => Enum.map(@local, &CardThreshold.resolve(&1, glyph["point"], glyph["basis"]))
    }
  end

  def marking(_, _), do: nil

  def read(cage, face, clasp) do
    native = cage["native"]
    projected = cage["projection"]
    historical_mark = marking(native, "G")

    %{
      "source" => cage["source"],
      "interval" => cage["interval"],
      "originating" => orientation(native, face),
      "interpolationing" => orientation(projected, face),
      "clasping" => %{
        "datedRegardings" => clasp,
        "entrance" => native["from"],
        "exit" => native["toward"],
        "transportedSectionAngle" =>
          signed_roll(native["from"]["basis"], native["toward"]["basis"]),
        "installedAxialTurn" => nil,
        "orderedToes" => [native["leadingToe"], native["trailingToe"]]
      },
      "historicalG" => directed_history(face),
      "comparisonMark" => historical_mark
    }
  end

  def directed_history(face) when face in ["A", "B"] do
    [positive, negative] = @archive["candidates"]
    plain = Enum.map(positive["frames"], &Map.put(&1, "across", &1["base"]))

    %{
      "source" => @archive["source"],
      "purchase" => @archive["twist"]["purchase"],
      "reference" => historic_run(plain, face),
      "positive" => historic_run(positive["frames"], face),
      "negative" => historic_run(negative["frames"], face)
    }
  end

  defp historic_run(frames, face) do
    sign = &CardRelationings.point(&1, face)
    specimen = Enum.at(frames, 5)
    tangent = specimen["tangent"]
    across = specimen["across"]
    normal = cross(tangent, across)

    points =
      Enum.map(@local, &CardThreshold.resolve(&1, specimen["point"], [tangent, across, normal]))

    %{
      "endToes" => [hd(frames)["point"], List.last(frames)["point"]],
      "sections" =>
        Enum.map(frames, fn section ->
          section
          |> Map.take(~w(purchase roll tangent across normal point))
          |> Map.put("rollDegrees", section["roll"] * 180 / :math.pi())
        end),
      "marker" => points,
      "regardedMarker" => Enum.map(points, sign),
      "inverseMarker" => Enum.map(points, &CardRelationings.native_point(sign.(&1), face))
    }
  end

  defp orientation(section, side) do
    sign = &CardRelationings.point(&1, side)
    vector = &sub(sign.(&1), sign.([0, 0, 0]))
    [%{"basis" => [tangent, transverse, normal]}, _] = [section["from"], section["toward"]]
    native = [section["leadingToe"], section["trailingToe"]]

    %{
      "tangent" => vector.(tangent),
      "transverse" => vector.(transverse),
      "normal" => vector.(normal),
      "toes" => Enum.map(native, sign),
      "nativeToes" => native,
      "inverseToes" => Enum.map(native, &CardRelationings.native_point(sign.(&1), side))
    }
  end

  defp signed_roll([from_t, from_u, _], [to_t, to_u, _]) do
    axis = cross(from_t, to_t)
    magnitude = norm(axis)
    cosine = dot(from_t, to_t)

    if magnitude > 1.0e-9 || cosine > 0 do
      transported =
        if magnitude > 1.0e-9 do
          RoomRibbon.rotate(from_u, unit(axis), :math.atan2(magnitude, cosine))
        else
          from_u
        end

      :math.atan2(dot(to_t, cross(transported, to_u)), dot(transported, to_u)) * 180 / :math.pi()
    end
  end
end
