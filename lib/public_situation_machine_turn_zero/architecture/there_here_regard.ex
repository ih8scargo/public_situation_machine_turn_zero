defmodule PublicSituationMachineTurnZero.Architecture.ThereHereRegard do
  @moduledoc "Signed local points and the retained THERE–HERE opening in its own source frame."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGlass,
    CardRelationings,
    EmbodiedRegarding,
    InscriptionResolution,
    ProjectioningManifold,
    ResponsiveApproach,
    RetainedFifth,
    SameMaterialSource,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @body "EmbodiedRegarding.read/4 · seated pivot and registered hips"
  @four "ProjectioningManifold.reliable/0 · projected FOUR"
  @seam "ProjectioningManifold.reliable/0 · upper SEAM"
  @opening "civic-registration.json#/registration/inscription · the-public-bend"

  def read(cards, chart) do
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    body = EmbodiedRegarding.read(pose.human_pivot, pose.seated_plane, nil, "A")
    reliable = ProjectioningManifold.reliable()
    four = reliable["monitor"]["center"]
    seam = center(reliable["seam"])
    eye = body["eye"]
    light = body["light"]

    faces =
      ProjectioningManifold.aperture_widths(
        %{source: @body <> " · Eye", origin: eye["origin"], direction: eye["direction"]},
        %{source: @body <> " · Light", origin: light["origin"], direction: light["direction"]},
        "A"
      ).faces

    near = faces.near
    [lower, right, _, upper] = near.corners
    corner = add(add(lower, unit(sub(right, lower))), unit(sub(upper, lower)))
    near_center = center(near.corners)
    fifth = fifth(cards)
    engagingmenting = AtRestGlass.engagingmenting(cards, chart)

    points =
      [
        mark("upper-seam", "Upper SEAM center", @seam, seam, chart),
        mark(
          "nominal-four",
          "Projected FOUR center",
          @four,
          four,
          chart,
          "Reliable projected plane"
        ),
        mark(
          "monitor-stock",
          "Physical Monitor front center",
          faces.monitor_near.source,
          center(faces.monitor_near.corners),
          chart
        ),
        mark("literal-near", "Literal NEAR center", near.source, center(near.corners), chart),
        mark("seat", "Seated Standing", @body, body["seat"], chart),
        glass_mark(
          "glass-e-zero",
          "Glass E zero",
          engagingmenting.current.zero,
          engagingmenting.current.source,
          chart
        ),
        glass_mark(
          "glass-front",
          "Glass front center",
          center(engagingmenting.current.front),
          engagingmenting.current.source,
          chart
        ),
        glass_mark(
          "glass-back",
          "Glass back center",
          center(engagingmenting.current.back),
          engagingmenting.current.source,
          chart
        ),
        mark("sacral-point", "Sacral PITTONING", @body, body["sacral"], chart),
        mark("left-hip", "Left hip", @body, body["hips"]["left"], chart),
        mark("right-hip", "Right hip", @body, body["hips"]["right"], chart),
        mark("eye-origin", "Eye FOR Regarding", @body, eye["origin"], chart),
        mark("light-origin", "Light FOR Projectioning", @body, light["origin"], chart),
        mark(
          "cob-center",
          "COB center reference",
          "TraversalingPurchase.medium/0#/wedging/center",
          TraversalingPurchase.medium()["wedging"]["center"],
          chart
        ),
        mark(
          "five-point",
          "FIVE Pointing-able reference",
          fifth.source,
          fifth.point,
          chart,
          fifth.phase
        )
      ]
      |> Enum.reject(&is_nil/1)

    %{
      points: points,
      two: %{
        source: @four <> " → " <> @seam,
        up: signed([four, seam], chart),
        down: signed([seam, four], chart),
        extent: norm(sub(seam, four))
      },
      near_corner: %{
        source: near.source,
        points: signed([lower, corner], chart),
        extent: norm(sub(corner, lower)),
        toward_center: %{
          points: signed([corner, near_center], chart),
          extent: norm(sub(near_center, corner)),
          mounted: nil
        }
      },
      eye: ray(eye, chart),
      light: ray(light, chart),
      opening: opening(),
      engagingmenting: engagingmenting,
      safety: %{shared_e_receiver: nil, installed_fold: nil, joined_five_incidence: nil},
      camera_chart: %{
        origin: CardRelationings.point([0, 0, 0], chart),
        basis: Enum.map([[1, 0, 0], [0, 1, 0], [0, 0, 1]], fn axis -> vector(axis, chart) end)
      }
    }
  end

  defp glass_mark(id, label, signed_point, source, chart) do
    mark(id, label, source, CardRelationings.native_point(signed_point, chart), chart)
  end

  defp fifth(cards) do
    with %{turn: turn} <- SameMaterialSource.read(cards),
         %{purchase: %{"pointingable" => %{"source" => source, "origin" => point}}} <-
           RetainedFifth.read(cards, turn, "A") do
      %{source: source, point: point, phase: "Retained purchase · bodily contact held"}
    else
      _ -> %{source: nil, point: nil, phase: nil}
    end
  end

  def opening do
    {the, public} = InscriptionResolution.letters() |> Enum.take(9) |> Enum.split(3)
    first = opening_span(the)
    second = opening_span(public)
    e = opening_span([List.last(the)])

    %{
      source: @opening,
      first: first,
      second: second,
      e: e,
      boundary_gap: norm(sub(first.toward, second.from)),
      tangent_difference: norm(sub(first.end_tangent, second.start_tangent)),
      developed: first.developed + second.developed,
      mounted: nil,
      offices: ["T THERE", "H HERE", "E ENGAGINGMENTING"]
    }
  end

  @doc "Carry the filed opening E in both directions through its own signed SEAM frame."
  def detent_reference(chart) when chart in ~w(A B) do
    opening = opening()
    e = opening.e
    forward = signed([e.from, e.toward], chart)
    tangents = Enum.map([e.start_tangent, e.end_tangent], &vector(&1, chart))
    [first, last] = tangents
    remaining = :math.sqrt(2)

    %{
      source: opening.source,
      chart: chart,
      mark: "E",
      addresses: e.addresses,
      forward: forward,
      inverse: Enum.reverse(forward),
      forward_tangents: tangents,
      inverse_tangents: [scale(last, -1), scale(first, -1)],
      native_return: Enum.map(forward, &CardRelationings.native_point(&1, chart)),
      filed_extent: e.developed,
      appointed_seam_reference: %{
        whole: 2,
        developed: 2 - remaining,
        remaining_at_zero: remaining
      },
      mounted_receiver: nil
    }
  end

  defp opening_span(letters) do
    samples = Enum.flat_map(letters, & &1["samples"])
    first = hd(samples)
    last = List.last(samples)

    %{
      addresses: Enum.map(letters, & &1["index"]),
      from: first["point"],
      toward: last["point"],
      start_tangent: first["tangent"],
      end_tangent: last["tangent"],
      developed:
        samples
        |> Enum.chunk_every(2, 1, :discard)
        |> Enum.sum_by(fn [from, toward] -> norm(sub(toward["point"], from["point"])) end)
    }
  end

  defp mark(id, label, source, native, chart, phase \\ "Registered local point")
  defp mark(_, _, _, nil, _, _), do: nil

  defp mark(id, label, source, native, chart, phase) do
    %{
      id: id,
      label: label,
      source: source,
      native: native,
      point: CardRelationings.point(native, chart),
      phase: phase
    }
  end

  defp ray(ray, chart) do
    %{
      origin: CardRelationings.point(ray["origin"], chart),
      direction: vector(ray["direction"], chart)
    }
  end

  defp vector(value, chart),
    do: sub(CardRelationings.point(value, chart), CardRelationings.point([0, 0, 0], chart))

  defp signed(points, chart), do: Enum.map(points, &CardRelationings.point(&1, chart))
  defp center(points), do: scale(Enum.reduce(points, &add/2), 1 / length(points))
end
