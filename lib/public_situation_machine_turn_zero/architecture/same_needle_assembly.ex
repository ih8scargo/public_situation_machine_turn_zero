defmodule PublicSituationMachineTurnZero.Architecture.SameNeedleAssembly do
  @moduledoc "Read the authenticated Road against the native SEVENTH section beside TAMPING."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleSection,
    CardRelationings,
    FurnishingSurface,
    ProjectioningManifold,
    RibbonSection,
    SeamContacts,
    SeventhStaging
  }

  alias PublicSituationMachineTurnZero.Workshop.SnailBody

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, dot: 2, sub: 2, unit: 1]

  @endpoint_tolerance 1.0e-9

  @doc "Read the same current receipt already verified by the signed TAMPING entrance."
  def read(cards, turn, native, chart) do
    receipt = turn["reciprocalSuccession"]
    road = receipt["road"]
    path = road["path"]
    point = &CardRelationings.point(&1, chart)
    frame = FurnishingSurface.geometry(0)
    corners = Enum.map(native.purchase["four"], point)
    needle = receipt["needleFrom"]

    %{
      source: "CardMotor · reciprocalSuccession · signed Road and retained opening",
      material: Map.take(receipt, ~w(turn material revision)),
      preceding_head: native.from_head,
      authored_head: receipt["authoredHead"],
      road: Map.take(road, ~w(registration developed interval)),
      needle:
        if needle do
          Map.merge(Map.take(needle, ~w(occasion preceding source)), %{
            "shaft" => Enum.map(needle["appointment"]["nativeShaft"], point),
            "pinning" => point.(needle["pinning"])
          })
        end,
      stage: SeventhStaging.observation(cards, turn["ship"]),
      seam: SeamContacts.finite_course(frame.seam, path, chart),
      bar: SeamContacts.finite_course(frame.bar, path, chart),
      ordered_opening: road_incidence(corners, Enum.map(path, point)),
      finite_road_section: finite_road_section(receipt, road, corners, frame, chart),
      terminal_road_comparison: terminal_road(road, point),
      second_yt_reference: Enum.map(native.purchase["ytTowardYt"], point),
      issued: %{
        tip_patch: nil,
        traversaling_subarc: nil,
        folded_face: nil,
        material_four: nil,
        second_yt: nil
      }
    }
  end

  @doc "Regard one authorized filed Needle and its receiver through the native opening."
  def pinning_course(
        %{
          opening: opening,
          current_file: file,
          originating_file: from,
          needle_occasion: occasion
        },
        %{needle: %{"occasion" => occasion} = needle, material: %{"turn" => turn}} = assembly,
        chart
      )
      when turn == file.turn do
    axle = AtRestAxleSection.read()
    toward = opening.references || %{}

    %{
      from: from,
      toward: file,
      opening: Map.drop(opening, [:references]),
      needle: needle,
      road_at_opening: assembly.ordered_opening,
      finite_receiving_face: %{
        xt_toward_yt: opening_incidence(toward["xtTowardYt"], opening.receiver.corners),
        reverse_regarding: opening_incidence(toward["ytToXt"], opening.receiver.corners),
        yt_toward_yt: opening_incidence(toward["ytTowardYt"], opening.receiver.corners),
        directed_yt_toward_xt: nil
      },
      stock_axle: %{
        source: axle.source,
        origin: CardRelationings.point(axle.origin, chart),
        width: axle.width,
        bore: axle.bore,
        xt_toward_yt_components: axle_components(toward["xtTowardYt"], chart, axle.basis),
        reverse_regarding_components: axle_components(toward["ytToXt"], chart, axle.basis),
        fitted_ft_tf: nil
      },
      installed_common_opening: nil,
      signed_stitch: nil,
      qualified_lanterning: nil
    }
  end

  def pinning_course(_, _, _), do: nil

  @doc "Compare a finite signed line with a named opening, preserving coplanarity and direction."
  def opening_incidence([from, toward] = line, [a, b, _, d] = corners) do
    normal = unit(cross(sub(b, a), sub(d, a)))
    depths = Enum.map(line, &dot(sub(&1, a), normal))
    hit = ProjectioningManifold.incidence(corners, from, sub(toward, from))

    disposition =
      case hit do
        nil ->
          if Enum.all?(depths, &(abs(&1) <= @endpoint_tolerance)), do: :coplanar, else: :parallel

        %{parameter: t} when t < -@endpoint_tolerance or t > 1 + @endpoint_tolerance ->
          :outside_segment

        %{inside: false} ->
          :outside_face

        %{parameter: t} when t <= @endpoint_tolerance or t >= 1 - @endpoint_tolerance ->
          :segment_endpoint

        _ ->
          :segment_interior
      end

    %{line: line, signed_depths: depths, incidence: hit, disposition: disposition}
  end

  def opening_incidence(_, _), do: nil

  defp axle_components([from, toward], chart, basis) do
    native = &CardRelationings.native_point(&1, chart)
    direction = unit(sub(native.(toward), native.(from)))
    Enum.map(basis, &dot(direction, &1))
  end

  defp axle_components(nil, _, _), do: nil

  defp terminal_road(
         %{"path" => [_, _ | _] = path, "developed" => developed, "registration" => registration},
         point
       )
       when developed >= 0.01 do
    cut = path |> Enum.reverse() |> Enum.dedup() |> SnailBody.prefix(0.01) |> Enum.reverse()

    %{
      source: registration,
      interval: [developed - 0.01, developed],
      points: Enum.map(cut, point),
      unit: "u"
    }
  end

  defp terminal_road(_, _), do: nil

  defp finite_road_section(
         %{"needleFrom" => %{}, "ribbonSection" => binding} = receipt,
         road,
         corners,
         frame,
         chart
       )
       when is_map(binding) do
    identity =
      Map.merge(RibbonSection.identity(road), Map.take(receipt, ~w(turn material revision)))

    if Map.take(binding, Map.keys(identity)) == identity do
      %{"native" => native, "source" => source} = RibbonSection.section(road)
      [leading, trailing | _] = native["faces"]
      point = &CardRelationings.point(&1, chart)

      %{
        source: source,
        binding: binding,
        chart: chart,
        leading_cap: Enum.map(leading, point),
        trailing_cap: Enum.map(trailing, point),
        ribbon_edges:
          Enum.map(native["ribbon"], fn edge ->
            points = Enum.map(edge, point)

            %{
              points: points,
              ordered_opening: road_incidence(corners, points),
              seam: SeamContacts.finite_course(frame.seam, edge, chart),
              bar: SeamContacts.finite_course(frame.bar, edge, chart)
            }
          end)
      }
    end
  end

  defp finite_road_section(_, _, _, _, _), do: nil

  # The filed Road can end on the receiving square. Keep an endpoint
  # comparison distinct from a finite through-hit on a segment interior.
  defp road_incidence(corners, path) do
    for {[from, toward], index} <- path |> Enum.chunk_every(2, 1, :discard) |> Enum.with_index(),
        %{} = hit <- [ProjectioningManifold.incidence(corners, from, sub(toward, from))],
        hit.inside,
        hit.parameter >= -@endpoint_tolerance and hit.parameter <= 1 + @endpoint_tolerance do
      extent =
        if hit.parameter > @endpoint_tolerance and hit.parameter < 1 - @endpoint_tolerance,
          do: "segment interior",
          else: "segment endpoint"

      Map.merge(hit, %{segment: index, extent: extent})
    end
  end
end
