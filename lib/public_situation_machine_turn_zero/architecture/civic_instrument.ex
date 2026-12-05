defmodule PublicSituationMachineTurnZero.Architecture.CivicInstrument do
  @moduledoc "Source-bound Civic Instrument readback and projection."
  @file Path.expand("../../../priv/grounding/eighteenth/civic-registration.json", __DIR__)
  @external_resource @file
  @source @file |> File.read!() |> Jason.decode!()

  def source, do: @source

  def reference do
    @source["registration"]["monitor"]["seatOffset"]
  end

  def regard(election) when election in ["reference", "approach", "withdraw"] do
    distance =
      case election do
        "reference" -> reference()
        "approach" -> reference() * 0.75
        "withdraw" -> reference() * 1.5
      end

    width = hd(@source["registration"]["monitor"]["stock"])
    focal = 102 * reference()
    center = @source["specimen"]["plane"]["center"]

    put = fn [x, y, z] ->
      [a, b, c] = center
      gain = focal / (distance + 0.32 * (z - c))
      [300 + gain * (x - a + 0.35 * (z - c)), 303 - gain * (y - b - 0.26 * (z - c))]
    end

    rings = @source["specimen"]["projection"]
    ribs = Enum.map(0..3, fn index -> Enum.map(rings, &Enum.at(&1, index)) end)
    paths = Enum.map(rings, &(&1 ++ [hd(&1)])) ++ ribs ++ @source["specimen"]["strokes"]

    projected = Enum.map(paths, &Enum.map(&1, put))
    xs = for path <- projected, [x, _y] <- path, do: x
    {left, right} = Enum.min_max(xs)

    %{
      election: election,
      distance: distance,
      angle: :math.atan(width / (2 * distance)) * 360 / :math.pi(),
      optical_span: right - left,
      paths: projected
    }
  end

  def plot(paths, office) do
    Enum.map(paths, fn path ->
      Enum.map(path, fn [x, y, z] ->
        case office do
          :theatre ->
            [300 + 37 * (x - 3), 363 - 35 * y - 18 * (z + 2)]

          :cob ->
            [300 + 405 * (x - 3 + 0.24 * (z - 1.5)), 328 - 405 * (y - 6.13 + 0.21 * (z - 1.5))]

          :card ->
            [83 + 17 * (x - 3.8), 99 - 12 * y - 8 * z]
        end
      end)
    end)
  end

  def cross_paths do
    [cx, cy, _] = @source["cross"]["point"]

    @source["cross"]["paths"]
    |> Enum.drop(1)
    |> Enum.map(fn path ->
      Enum.map(path, fn [x, y, _] -> [300 + 68 * (x - cx), 303 - 68 * (y - cy)] end)
    end)
  end

  def inscription do
    Enum.map(@source["registration"]["inscription"]["letters"], fn letter ->
      Enum.map(letter["samples"], &inscription_point(&1["point"]))
    end)
  end

  def caged_inscription do
    Enum.map(@source["registration"]["inscription"]["letters"], fn letter ->
      samples = letter["samples"]
      [near, far] = samples |> Enum.map(& &1["edges"]) |> Enum.zip_with(&Function.identity/1)
      outline = near ++ Enum.reverse(far) ++ [hd(near)]

      %{
        id: letter["id"],
        index: letter["index"],
        word: letter["word"],
        letter: letter["letter"],
        outline: Enum.map(outline, &inscription_point/1),
        center: Enum.map(samples, &inscription_point(&1["point"]))
      }
    end)
  end

  defp inscription_point([x, y, z]),
    do: [300 + 38 * (x - 0.65 * z), 160 + 38 * (-y - 0.32 * z)]

  def points(points),
    do: Enum.map_join(points, " ", fn point -> Enum.map_join(point, ",", &to_string/1) end)
end
