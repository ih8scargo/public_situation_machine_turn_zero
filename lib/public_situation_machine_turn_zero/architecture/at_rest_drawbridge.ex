defmodule PublicSituationMachineTurnZero.Architecture.AtRestDrawbridge do
  @moduledoc "Owner-local, prospective OAG comparison with filed Glass and HALF references."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBodilyReadiness,
    AtRestHalfPassageway,
    AtRestInauguralHolding,
    AtRestRoundaboutGallery,
    AtRestStagePlate,
    AtRestTableGauge,
    AtRestYtPinning,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @lower 1.17
  @upper 1.32
  @midpoint 1.275

  def read(cards, owner, holding, gallery, params) when is_binary(owner) and is_binary(holding) do
    touch = get_in(cards, ~w(inaugural_coming_aboard firstTouch))
    registration = AtRestInauguralHolding.read(cards, %{}, owner, nil, nil)
    chart = params["chart"]

    with true <- registration.continuing,
         %{"holding" => ^holding, "occasion" => occasion} <- touch,
         ^holding <- params["holding"],
         ^occasion <- params["occasion"],
         true <- chart in ~w(A B),
         station when is_integer(station) and station in 24..28 <- params["station"],
         %{door: door} <- gallery,
         {:ok, choice} <- choice(params),
         {:ok, passage} <- AtRestHalfPassageway.read(touch, chart, params, choice),
         {:ok, readiness} <- AtRestBodilyReadiness.read(touch, chart, choice, params["regarding"]) do
      mark = AtRestStagePlate.standing_cob(cards, "A")
      sign = &CardRelationings.point(&1, chart)
      slice_offset = if choice, do: choice.elevation - @midpoint, else: 0
      {preview, delta} = compare(mark.tip, choice, chart)
      bar = get_in(touch, ["inauguralRegistrations", "pair", Access.at(1)])

      {:ok,
       %{
         chart: chart,
         session: "Current signed owner",
         occasion: occasion,
         door: door,
         station: Enum.find(AtRestRoundaboutGallery.stations(chart), &(&1.station == station)),
         authored_i: bar && bar["authoredOccurrence"],
         seat: get_in(touch, ["inauguralRegistrations", "pair", Access.at(0), "seat", chart]),
         bar: get_in(bar, ["two", chart]),
         camera: camera(gallery, chart),
         table: table(chart),
         actual: if(mark.pointer_elected, do: sign.(mark.tip)),
         reference: sign.(mark.tip),
         source: mark.source,
         preview: preview,
         render:
           preview && %{from: mark.tip, toward: CardRelationings.native_point(preview, chart)},
         choice: choice,
         signed_delta: delta,
         u13_interval: AtRestYtPinning.ledger(),
         bridge: %{lower: @lower, upper: @upper, sixth: 1.23, midpoint: @midpoint},
         bellows: bellows_slices(chart, slice_offset, not is_nil(choice)),
         halves: halves(touch, chart),
         passage: passage,
         readiness: readiness,
         material_step: nil,
         receiving_face: nil
       }}
    else
      {:error, _} = error -> error
      _ -> {:error, "Recover the same owner’s current, unrelinquished FIRST TOUCH and Holding."}
    end
  end

  def read(_, _, _, _, _), do: {:error, "A recognized, current Holding is required."}

  defp choice(%{"operation" => op}) when op in ~w(read withhold back re-clasp),
    do: {:ok, nil}

  defp choice(%{"operation" => "preview", "elevation" => elevation, "direction" => direction})
       when is_number(elevation) and direction in ~w(here across) do
    cond do
      elevation < @lower -> {:error, "Below 1.17. The original COB mark remains."}
      elevation > @upper -> {:error, "Above 1.32. The original COB mark remains."}
      true -> {:ok, %{elevation: elevation, direction: direction}}
    end
  end

  defp choice(_), do: {:error, "Choose a finite elevation and HERE or OVER ACROSS."}

  defp compare(_, nil, _), do: {nil, nil}

  defp compare([x, y, z], choice, chart) do
    up = choice.elevation - y
    sense = if choice.direction == "across", do: 1, else: -1

    {CardRelationings.point([x, choice.elevation, z], chart),
     %{up: up, directed: sense * up, vector: ClaspedSections.vector([0, up, 0], chart)}}
  end

  defp halves(touch, chart) do
    refs =
      Enum.map(touch["halves"] || [], fn row ->
        %{
          office: row["id"],
          extent: row["extent"],
          source: row["preparedReference"]["source"],
          endpoints: row["preparedReference"][chart],
          actual: row["actualEndpoint"]
        }
      end)

    chain = get_in(touch, ["chaining", chart])

    %{
      offices: refs,
      inverse: chain && Enum.reverse(chain),
      shared: chain && Enum.at(chain, 1),
      prepared_one: chain && Enum.sum(Enum.map(refs, & &1.extent)),
      chord: chain && norm(sub(List.last(chain), hd(chain))),
      curved_comparison: curved_comparison(),
      road: nil,
      entered_half: nil,
      first_missing:
        "An ordered finite Road receipt supporting the entering HALF at this shared reference."
    }
  end

  defp table(chart) do
    marks = Enum.take(AtRestTableGauge.table_marks(), 5)

    %{
      marks:
        Enum.map(marks, &Map.update!(&1, :point, fn p -> CardRelationings.point(p, chart) end)),
      spans:
        marks
        |> tl()
        |> Enum.chunk_every(2, 1, :discard)
        |> Enum.map(fn [from, toward] -> norm(sub(toward.point, from.point)) end)
    }
  end

  defp curved_comparison do
    rows = CardThreshold.source()["bellows"]
    paths = Enum.map(rows, &List.last(&1["sight"]))
    [seed, second | _] = paths
    step = (Enum.at(rows, 1)["angle"] - hd(rows)["angle"]) * :math.pi() / 180
    radius = norm(sub(second, seed)) / (2 * :math.sin(step / 2))
    span = (List.last(rows)["angle"] - hd(rows)["angle"]) * :math.pi() / 180

    %{
      developed: radius * span,
      chord: norm(sub(List.last(paths), seed)),
      source: "twentieth-c-relationings.json#/bellows/0–3"
    }
  end

  defp camera(gallery, chart) do
    %{eye: eye, toward: toward} = gallery.regarding
    sign = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    direction = unit(sub(toward, eye))

    %{
      eye: sign.(eye),
      toward: sign.(toward),
      glass: Enum.map(glass_faces(), &cut(&1, eye, direction, sign, vector))
    }
  end

  defp glass_faces do
    [[x0, y0, near], [x1, y1, far]] = Computatorium.native_world()["stock"]["cb:glass"]["bounds"]

    for {name, z, normal} <- [{"NEAR", near, [0, 0, -1]}, {"REAR", far, [0, 0, 1]}] do
      {name, [[x0, y0, z], [x1, y0, z], [x1, y1, z], [x0, y1, z]], normal}
    end
  end

  def bellows_slices(chart, offset, preview?) do
    sign = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    faces = glass_faces()

    Enum.zip_with(
      CardThreshold.source()["bellows"],
      ["Bellows 0", "Bellows 1", "Bellows 2", "YT"],
      fn row, office ->
        [from, toward] = row["sight"]
        sight = unit(sub(toward, from))
        original = Enum.map(faces, &cut(&1, from, sight, sign, vector))
        tilted = unit(sub(add(toward, [0, offset, 0]), from))

        %{
          office: office,
          index: row["index"],
          degrees: row["angle"],
          source: "CardThreshold.source/0 · bellows[#{row["index"]}]",
          from: sign.(from),
          filed_elevation: Enum.at(toward, 1),
          section: Enum.map(Enum.take(row["section"], 4), sign),
          opening: Enum.map(Enum.take(row["opening"], 4), sign),
          direction: vector.(sight),
          original: original,
          preview:
            if(office == "YT" and preview?,
              do: Enum.map(faces, &cut(&1, from, tilted, sign, vector))
            ),
          returned: original,
          actual_yield: nil
        }
      end
    )
  end

  defp cut({name, corners, normal}, from, direction, sign, vector) do
    hit = ProjectioningManifold.finite_incidence(corners, from, direction)

    %{
      face: name,
      source: "source-world.json#/stock/cb:glass",
      normal: vector.(normal),
      direction: vector.(direction),
      boundary: Enum.map(corners, sign),
      incidence: hit && %{hit | point: sign.(hit.point), signed: dot(normal, direction)},
      return: hit && sign.(sub(hit.point, scale(direction, hit.parameter)))
    }
  end
end
