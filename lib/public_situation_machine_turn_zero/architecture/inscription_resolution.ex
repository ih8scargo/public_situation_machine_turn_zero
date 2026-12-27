defmodule PublicSituationMachineTurnZero.Architecture.InscriptionResolution do
  # Geometry reconciliation: Curved letter source retains its version; ordinal correspondence does not appoint a physical metric transform.
  # Current authority: docs/architecture/geometry/README.md; see impact-ledger.md.
  @moduledoc """
  THE/PUBLIC bend, PUBLIC/SITUATION face, N twist purchase and MACHINE return.
  Relations follow the Human's inscription scheme; arc planes, radii and width
  are trial drawing parameters. The physical twist angle remains unappointed.
  This derived projection does not rewrite Standing or an appointed instrument.
  """
  @words [{"THE", 0}, {"PUBLIC", 3}, {"SITUATION", 9}, {"MACHINE", 18}]
  @radius 1.6
  @half_width 0.18

  alias PublicSituationMachineTurnZero.Architecture.{AnchoredProjectioning, CivicInstrument}
  alias PublicSituationMachineTurnZero.Workshop.{OneCubicalDoorway, SnailBody}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @faces [[0, 1, 2, 3], [4, 7, 6, 5], [0, 4, 5, 1], [1, 5, 6, 2], [2, 6, 7, 3], [3, 7, 4, 0]]
  @source "civic-registration.json#/registration/inscription/letters"

  def road_identity, do: "ribbon-source-25"
  def letters, do: CivicInstrument.source()["registration"]["inscription"]["letters"]

  def curved_cages do
    source = letters()
    count = length(source)
    Enum.map(source, &curved_cage(&1, count))
  end

  @doc "Resolve one native cage through the same producer as the ordered whole inscription."
  def curved_cage(id) when is_binary(id) do
    source = letters()

    with %{} = letter <- Enum.find(source, &(&1["id"] == id)) do
      curved_cage(letter, length(source))
    end
  end

  def leading_cage do
    source = letters()
    curved_cage(hd(source), length(source))
  end

  defp curved_cage(letter, count) do
    samples =
      Enum.map(
        letter["samples"],
        &Map.merge(&1, %{"address" => &1["purchase"] / count, "projected" => &1["point"]})
      )

    cage(letter, samples, nil)
  end

  def cages(transported, basis) do
    Enum.zip_with(transported, letters(), fn letter, original ->
      cage(original, letter["samples"], basis)
    end)
  end

  @doc "Resolve a selected transported occurrence against the same ordered source as the whole cage."
  def transported_cage(%{"id" => id, "samples" => samples}, basis) do
    original = Enum.find(letters(), &(&1["id"] == id))
    cage(original, samples, basis)
  end

  defp cage(letter, samples, basis) do
    half = OneCubicalDoorway.unit_half_extent()
    original = letter["samples"]
    source_middle = Enum.at(original, div(length(original), 2))
    source_width = norm(sub(List.last(source_middle["edges"]), hd(source_middle["edges"]))) / 2

    chart = fn field ->
      {frames, _} =
        samples
        |> Enum.with_index()
        |> Enum.map_reduce(nil, fn {sample, index}, previous ->
          source_sample =
            Enum.at(original, round(index * (length(original) - 1) / (length(samples) - 1)))

          point = sample[field]
          source_across = sub(List.last(source_sample["edges"]), hd(source_sample["edges"]))
          a = Enum.at(samples, max(0, index - 1))[field]
          b = Enum.at(samples, min(length(samples) - 1, index + 1))[field]

          tangent =
            if norm(sub(b, a)) > 1.0e-10,
              do: unit(sub(b, a)),
              else: (basis && Enum.at(basis, 1)) || source_sample["tangent"]

          preferred = previous || (basis && hd(basis)) || source_across
          transverse = sub(preferred, scale(tangent, dot(preferred, tangent)))

          across =
            if norm(transverse) > 1.0e-9,
              do: unit(transverse),
              else: transverse_axis(tangent, basis)

          normal = unit(cross(tangent, across))
          local = fn u, v -> add(point, add(scale(across, u), scale(normal, v))) end

          {%{
             "address" => sample["address"],
             "origin" => point,
             "basis" => [tangent, across, normal],
             "rim" =>
               for(
                 {x, y} <- [{-half, -half}, {half, -half}, {half, half}, {-half, half}],
                 do: local.(x, y)
               ),
             "ribbon" => [local.(-source_width, 0), local.(source_width, 0)],
             "faceOrigin" => local.(0, half)
           }, across}
        end)

      [from, toward] = [hd(frames), List.last(frames)]
      middle = Enum.at(frames, div(length(frames), 2))
      ends = from["rim"] ++ toward["rim"]

      sides =
        frames
        |> Enum.chunk_every(2, 1, :discard)
        |> Enum.flat_map(fn [a, b] ->
          points = a["rim"] ++ b["rim"]
          Enum.map(Enum.drop(@faces, 2), &Enum.map(&1, fn i -> Enum.at(points, i) end))
        end)

      %{
        "from" => Map.take(from, ~w(address origin basis)),
        "toward" => Map.take(toward, ~w(address origin basis)),
        "faces" =>
          Enum.map(Enum.take(@faces, 2), &Enum.map(&1, fn i -> Enum.at(ends, i) end)) ++ sides,
        "materialFace" => Enum.map(frames, &Enum.take(&1["rim"], -2)),
        "centerline" => Enum.map(frames, & &1["origin"]),
        "ribbon" => frames |> Enum.map(& &1["ribbon"]) |> Enum.zip_with(&Function.identity/1),
        "leadingToe" => from["faceOrigin"],
        "trailingToe" => toward["faceOrigin"],
        "glyph" => %{"point" => middle["faceOrigin"], "basis" => middle["basis"]}
      }
    end

    %{
      "id" => letter["id"],
      "word" => letter["word"],
      "letter" => letter["letter"],
      "index" => letter["index"],
      "source" => @source,
      "allocation" => List.duplicate([-half, half], 3),
      "interval" => [hd(samples)["address"], List.last(samples)["address"]],
      "native" => chart.("point"),
      "projection" => chart.("projected")
    }
  end

  defp transverse_axis(tangent, basis) do
    axes = basis || [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
    axis = Enum.min_by(axes, &abs(dot(tangent, &1)))
    unit(sub(axis, scale(tangent, dot(axis, tangent))))
  end

  def transport(path, developed, divisions, chart \\ nil) when divisions in [2, 4, 8] do
    letters = identities()
    count = length(letters)
    path = Enum.dedup(path)

    Enum.map(letters, fn letter ->
      from = (letter["index"] - 1) / count
      toward = letter["index"] / count

      samples =
        for step <- 0..divisions do
          address = from + (toward - from) * step / divisions
          point = address_point(path, developed * address)

          %{
            "address" => address,
            "point" => point,
            "projected" =>
              if(chart,
                do: AnchoredProjectioning.lettering_point(point, address, chart),
                else: point
              )
          }
        end

      [a, b | _] = samples

      letter
      |> Map.put("samples", samples)
      |> Map.put("interval", [from, toward])
      |> Map.put("tangent", if(developed > 0, do: unit(sub(b["point"], a["point"]))))
      |> Map.put(
        "projectedTangent",
        if(developed > 0, do: unit(sub(b["projected"], a["projected"])))
      )
    end)
  end

  defp address_point([point], _), do: point
  defp address_point(path, length), do: List.last(SnailBody.prefix(path, length))

  def model do
    letters =
      Enum.map(identities(), fn %{"index" => index} = letter ->
        Map.put(letter, "samples", Enum.map(0..8, &sample(index - 1 + &1 / 8)))
      end)

    %{
      "version" => "inscription-resolution-v1",
      "source" => "Human-supplied THE/PUBLIC/SITUATION/MACHINE scheme, 2026-11-03",
      "relations" => [
        relation("the-public-bend", ["THE", "PUBLIC"], "XT toward XT", nil),
        relation(
          "public-situation-face",
          ["PUBLIC", "SITUATION"],
          "XT toward YT",
          "the-public-bend"
        ),
        relation("situation-n-twist", ["SITUATION"], nil, "public-situation-face"),
        relation("machine-return", ["MACHINE"], "YT toward YT", "situation-n-twist")
      ],
      "letters" => letters,
      "twist" => %{
        "relation" => "situation-n-twist",
        "letter_id" => "inscription-letter-18",
        "purchase" => 18,
        "angle" => nil,
        "handedness" => nil,
        "status" => "purchase established; physical twist unresolved"
      },
      "end_bearing" => "XT toward XT",
      "geometry" => %{
        "status" => "trial arc embedding; not metric calibration or an appointed twist",
        "radius" => @radius,
        "half_width" => @half_width,
        "spatial_closure" => false
      }
    }
  end

  defp identities do
    for {word, offset} <- @words,
        {letter, position} <- Enum.with_index(String.graphemes(word), 1) do
      index = offset + position

      %{
        "id" => "inscription-letter-#{index}",
        "index" => index,
        "letter" => letter,
        "word" => word,
        "relations" => memberships(word) ++ if(index == 18, do: ["situation-n-twist"], else: [])
      }
    end
  end

  defp relation(id, words, bearing, through),
    do: %{"id" => id, "words" => words, "bearing" => bearing, "through" => through}

  defp memberships("THE"), do: ["the-public-bend"]
  defp memberships("PUBLIC"), do: ["the-public-bend", "public-situation-face"]
  defp memberships("SITUATION"), do: ["public-situation-face"]
  defp memberships("MACHINE"), do: ["machine-return"]

  # Tangent-continuous trial arcs. Frame transport is continuous through N;
  # it does not add an unappointed material roll at the twist purchase.
  defp sample(purchase) do
    {point, tangent, across} =
      cond do
        purchase <= 9 ->
          a = purchase / 9 * :math.pi() / 2

          {[@radius * :math.sin(a), 0.0, @radius * (1 - :math.cos(a))],
           [:math.cos(a), 0.0, :math.sin(a)], [0.0, 1.0, 0.0]}

        purchase <= 18 ->
          a = (purchase - 9) / 9 * :math.pi() / 2

          {[@radius, @radius * (1 - :math.cos(a)), @radius * (1 + :math.sin(a))],
           [0.0, :math.sin(a), :math.cos(a)], [0.0, :math.cos(a), -:math.sin(a)]}

        true ->
          a = (purchase - 18) / 7 * :math.pi() / 2

          {[@radius * (2 - :math.cos(a)), @radius * (1 + :math.sin(a)), 2 * @radius],
           [:math.sin(a), :math.cos(a), 0.0], [0.0, 0.0, -1.0]}
      end

    %{
      "purchase" => purchase,
      "point" => point,
      "tangent" => tangent,
      "edges" =>
        Enum.map([-1, 1], fn sign ->
          Enum.zip_with(point, across, &(&1 + sign * @half_width * &2))
        end)
    }
  end
end
