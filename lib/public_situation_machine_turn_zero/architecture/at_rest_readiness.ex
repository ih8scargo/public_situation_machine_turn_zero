defmodule PublicSituationMachineTurnZero.Architecture.AtRestReadiness do
  @moduledoc "Source comparisons for the already-authorized AT REST study."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNeedlePurchases,
    CardMotor,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    ProjectioningManifold,
    TraversalingPurchase
  }

  alias PublicSituationMachineTurnZero.Floatationing.Diorama

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @region Enum.find(Diorama.build().seventh.regions, &(&1.stations == [24, 28]))

  def read(stage, cards) do
    supplying = stage.oag_station.issuing.turn
    receiving = stage.turn
    prepared = if stage.hairpin.traversaling, do: stage.succession.next_turn
    retained = Enum.map(TraversalingPurchase.course(cards)["turns"] || [], & &1["index"])

    %{
      scope: "authorized CENTER PRETEND readback",
      registration: stage.registration,
      chart: stage.chart,
      line: projection_line(cards, stage.chart),
      framing: framing(stage.chart),
      needle_purchases: AtRestNeedlePurchases.read(stage, cards),
      turns: %{
        furnishing: turn_states(supplying, nil),
        receiving: turn_states(receiving, prepared, retained)
      },
      re_clasping: nil,
      acquisition: nil
    }
  end

  @doc "Read the recognized owner's ordinary NINTH readiness without an incoming Hailing."
  def local(groundward, cards, restep, chart) when chart in ["A", "B"] do
    current = get_in(groundward, [:turn])
    file = get_in(groundward, [:files, :prepared])

    prepared =
      with %{status: "registered", revision: revision} <- file,
           %{
             prepared: %{
               preceding: ^current,
               documented_source: %{"descriptor" => %{"revision" => ^revision}}
             }
           } <-
             restep,
           true <- is_integer(current) do
        current + 1
      else
        _ -> nil
      end

    retained =
      if is_integer(current),
        do: Enum.map(TraversalingPurchase.course(cards)["turns"] || [], & &1["index"]),
        else: []

    %{
      chart: chart,
      owner_local: true,
      ready_to_regard: is_integer(current),
      ready_to_restep: nil,
      material_acquired: is_binary(get_in(groundward, [:material])),
      turns: turn_states(current, prepared, retained)
    }
  end

  def projection_line(cards, chart) when chart in ~w(A B) do
    view = CardMotor.view(cards, chart)
    [first | _] = hd(view.card["paths"])
    direction = CardMotor.projection_depth_direction(chart, view)
    second = add(first, direction)
    [projected, counterpart] = CardMotor.project([first, second], chart, view)
    sign = &CardRelationings.point(&1, chart)
    up = ClaspedSections.vector(Computatorium.axes().up, chart)
    out = ClaspedSections.vector(Computatorium.axes().out, chart)
    signed = ClaspedSections.vector(direction, chart)
    face = Enum.map(ProjectioningManifold.reliable()["monitor"]["corners"], sign)
    cut = ProjectioningManifold.incidence(face, sign.(first), signed)

    monitor =
      if cut,
        do:
          Map.put(cut, :segment_interior, cut.inside and cut.parameter > 0 and cut.parameter < 1)

    %{
      source: view.card["id"],
      phase: "Card affine comparison · constructed second depth",
      chart: chart,
      bearing: view.regarding.bearing,
      origin: sign.(view.regarding.center),
      native_points: [first, second],
      points: Enum.map([first, second], sign),
      projected: [projected, counterpart],
      direction: signed,
      return_direction: scale(signed, -1),
      separation: norm(direction),
      up: dot(signed, up),
      out: dot(signed, out),
      return_up: -dot(signed, up),
      return_out: -dot(signed, out),
      projection_residual: norm(sub(projected, counterpart)),
      inverse_residual: Enum.max(Enum.map([first, second], &inverse_residual(&1, chart))),
      monitor_comparison: monitor,
      mounted: nil
    }
  end

  def framing(chart) when chart in ~w(A B) do
    [first_number, boundary] = @region.stations
    sign = &CardRelationings.point(&1, chart)
    points = Enum.with_index(@region.points, first_number)

    rows =
      Enum.map(points, fn {point, address} ->
        office =
          case address do
            24 -> "ordinary Computering and near Aperture reference"
            27 -> "third prepared stage boundary"
            28 -> "Crossing and RE-CLASPING reference"
            _ -> "FOR PRETENDING"
          end

        %{address: address, point: sign.(point), native: point, office: office}
      end)

    segments =
      Enum.map(Enum.chunk_every(rows, 2, 1, :discard), fn [from, toward] ->
        %{from: from.address, toward: toward.address, chord: norm(sub(toward.point, from.point))}
      end)

    first = hd(rows)
    last = List.last(rows)
    displacement = sub(last.point, first.point)
    native_displacement = sub(last.native, first.native)

    %{
      source: @region.id,
      boundary: boundary,
      chart: chart,
      points: rows,
      segments: segments,
      return_order: Enum.map(Enum.reverse(rows), & &1.address),
      displacement: displacement,
      inverse_residual: Enum.max(Enum.map(@region.points, &inverse_residual(&1, chart))),
      chord: norm(displacement),
      chord_sum: Enum.sum_by(segments, & &1.chord),
      up_rise: dot(native_displacement, Computatorium.axes().up),
      allocation: %{interpolationing: 3, projectioning: 1, binding: nil},
      qualified_corner: nil
    }
  end

  @doc "Report a disclosed current TURN and an eligible sourced prepared comparison without inferring a history."
  def turn_states(current, prepared, retained \\ []) do
    for index <- 0..2 do
      standing =
        cond do
          index == current -> "current"
          index in retained and index < current -> "retained"
          index == prepared and index == current + 1 -> "prepared"
          true -> "unavailable"
        end

      %{index: index, standing: standing, acquired_by_view: false}
    end
  end

  defp inverse_residual(point, chart) do
    returned = point |> CardRelationings.point(chart) |> CardRelationings.native_point(chart)
    norm(sub(point, returned))
  end
end
