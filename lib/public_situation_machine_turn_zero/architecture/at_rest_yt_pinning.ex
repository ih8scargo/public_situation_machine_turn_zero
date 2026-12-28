defmodule PublicSituationMachineTurnZero.Architecture.AtRestYtPinning do
  @moduledoc "Signed address and fixed-point comparisons for ordinary U13 Netting."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestHeadTrial,
    AtRestRoundaboutGallery,
    CardRelationings,
    CardThreshold,
    Computatorium,
    InscriptionResolution,
    ProjectioningLaw,
    ProjectioningLawU13
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2]

  @lower 1170
  @upper 1320
  @center 1260
  @half 20
  @centers [1245, @center, 1275]
  @steps [1230, 1245, 1260, 1275]
  @monitor_front -1.010

  def ledger do
    bounds = Enum.map(@centers, &[&1 - @half, &1 + @half])
    common = [Enum.max(Enum.map(bounds, &hd/1)), Enum.min(Enum.map(bounds, &List.last/1))]
    [left, right] = common

    %{
      range: [@lower, @upper],
      centers: @centers,
      bounds: bounds,
      common: common,
      halves: [[left, @center], [@center, right]],
      flanks: [[@center - @half, left], [right, @center + @half]],
      steps: @steps,
      reverse: Enum.reverse(@steps),
      collar_common: [1270, 1280],
      four_faces: ["NEAR", "REAR", "REAR", "NEAR"],
      square_axial_opening: 15,
      world_conversion: nil
    }
  end

  def travel(address, direction)
      when is_integer(address) and address in @lower..@upper and direction in ~w(here across) do
    {:ok,
     %{
       address: address,
       from_terminal: address - @lower,
       from_upper: @upper - address,
       approach: direction,
       signed_from_u13: (address - @center) * if(direction == "here", do: -1, else: 1)
     }}
  end

  def travel(_, _),
    do:
      {:error, "Elect an address from TRUE Line 1.170 through 1.320 at one-thousandth precision."}

  def read(frame, file, %{"address" => address, "direction" => direction, "angle" => angle}) do
    with {:ok, netting} <- travel(address, direction),
         %{} = window <- bellows(angle, frame.chart) do
      signed_u13 = u13(frame.chart)
      collar = AtRestRoundaboutGallery.collar(frame.chart)

      {:ok,
       %{
         ledger: ledger(),
         head_trial: AtRestHeadTrial.read(frame.chart),
         netting: netting,
         window: window,
         u13: signed_u13,
         original: %{
           occasion: frame.occasion,
           door: frame.door,
           seat: frame.local_seat,
           table: CardRelationings.point(Computatorium.optics().structural_table, frame.chart),
           eye: frame.eye,
           bearing: frame.bearing,
           pocket: frame.first.id,
           point: frame.first.center,
           authored_term: get_in(file, [:marks, :term]),
           authored_order: get_in(file, [:marks, :ordered_addresses]),
           exact_file: get_in(file, [:placement, :source, :revision])
         },
         marks: frame.mark,
         collar: %{
           from: collar.comparison["archivedExit"],
           toward: collar.origin,
           station_rise: collar.exit_rise,
           true_line_difference:
             Enum.at(
               CardRelationings.native_point(collar.comparison["archivedExit"], frame.chart),
               1
             ) -
               @lower / 1000,
           elevation_change:
             Enum.at(CardRelationings.native_point(collar.origin, frame.chart), 1) -
               Enum.at(
                 CardRelationings.native_point(collar.comparison["archivedExit"], frame.chart),
                 1
               ),
           vector: sub(collar.origin, collar.comparison["archivedExit"]),
           inverse: sub(collar.comparison["archivedExit"], collar.origin),
           pan_transform: nil
         },
         first_missing: first_missing(file),
         receipt: nil,
         cylinder: nil,
         actual_netting: nil
       }}
    else
      {:error, _} = refusal -> refusal
      _ -> {:error, "Choose the filed 0°, 12°, 24° or 36° Bellows window."}
    end
  end

  def read(_, _, _), do: {:error, "Recover this preview's address, approach and Bellows window."}

  def bellows(angle, chart) when angle in [0, 12, 24, 36] and chart in ["A", "B"] do
    row = Enum.find(CardThreshold.source()["bellows"], &(&1["angle"] == angle))
    %{"opening" => [ll, lr, ur, _, _] = opening, "sight" => [native_from, native_to]} = row
    [left, bottom, z] = ll
    [right, top, _] = ur
    origin = [3, 1.63, -3]
    target = [3, 2.40, -1]
    ray = sub(target, origin)
    true = abs(z - @monitor_front) < 1.0e-9
    t = (@monitor_front - Enum.at(origin, 2)) / Enum.at(ray, 2)
    held = add(origin, scale(ray, t))
    lowered = add(held, [0, -0.045, 0])
    sign = &CardRelationings.point(&1, chart)

    [[_, _, near], [_, _, rear]] =
      Computatorium.native_world()["stock"][
        "cb:glass"
      ]["bounds"]

    %{
      angle: angle,
      plane: Enum.map(Enum.take(opening, 4), sign),
      width: norm(sub(lr, ll)),
      height: top - bottom,
      origin: sign.(origin),
      target: sign.(target),
      held: point_margin(held, left, right, bottom, top, sign),
      lowered: point_margin(lowered, left, right, bottom, top, sign),
      downward_trial: 0.045,
      native_depths: Enum.map([near, rear], &native_depth(native_from, native_to, &1, sign)),
      calibrated_rim: nil,
      fold_passage: nil
    }
  end

  def bellows(_, _), do: nil

  defp native_depth(from, toward, z, sign) do
    ray = sub(toward, from)
    t = (z - Enum.at(from, 2)) / Enum.at(ray, 2)
    hit = add(from, scale(ray, t))

    %{
      parameter: t,
      finite: t >= 0 and t <= 1,
      point: sign.(hit),
      inverse: sign.(sub(hit, scale(ray, t)))
    }
  end

  defp point_margin([x, y, _] = point, left, right, bottom, top, sign) do
    edges = [x - left, right - x, y - bottom, top - y]

    miss =
      Enum.zip(edges, ["left", "right", "low", "high"])
      |> Enum.flat_map(fn {v, label} ->
        if v < 0, do: [label], else: []
      end)

    %{
      point: sign.(point),
      edges: edges,
      margin: Enum.min(edges),
      uv: [(x - left) / (right - left), (y - bottom) / (top - bottom)],
      misses: miss
    }
  end

  defp u13(chart) do
    letters = InscriptionResolution.letters()

    case ProjectioningLawU13.read(ProjectioningLaw.catalogue(letters), letters) do
      %{id: id, charts: charts} ->
        Map.merge(Map.take(charts[chart], [:center, :zeroeth, :tines, :historical_inverse]), %{
          id: id
        })

      _ ->
        nil
    end
  end

  defp first_missing(%{marks: %{}, placement: %{}}),
    do:
      "The same File and ordered marks require an authorized current HEAD/TAIL and finite YT cylinder axis, radius and ends."

  defp first_missing(%{placement: %{}}),
    do:
      "Recover the exact File’s authored ordered marks before the same-occurrence HEAD/TAIL and finite YT cylinder."

  defp first_missing(_), do: "Elect the exact authorized File in the retained Pocketing."
end
