defmodule PublicSituationMachineTurnZero.Architecture.AtRestNeedlePurchases do
  @moduledoc "Native selected Card profiles in an authorized prepared read, before actual Needle purchase."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @epsilon 1.0e-9
  @source "priv/grounding/eighteenth/configurationings.json"

  def read(stage, cards) do
    relation = stage.groundward_registration

    profile(cards, stage.chart)
    |> Map.merge(%{
      phase: "authorized CENTER PRETEND · native profile comparison",
      registration: stage.registration,
      grounding: %{
        reference: relation.reference,
        role: "receiving",
        supplying_file_registered:
          get_in(relation, [:supplying, :files, :acquired, :status]) == "registered",
        receiving_file_registered:
          get_in(relation, [:receiving, :files, :prepared, :status]) == "registered",
        turn: stage.turn,
        screen: stage.center.screen
      },
      e_merging_menting: %{
        office: "Projectioning TOWARD HERE",
        appointed_line: nil,
        pointer_purchase: nil,
        ordered_toes: nil,
        acquired_marks: nil
      },
      first_missing:
        "Same-occurrence selected face and ordered Toe purchases joined to the Grounding Folder/File Pointer and directed E"
    })
  end

  def profile(cards, chart) when chart in ~w(A B) do
    ordinal = cards["ordinal"]
    selected = CardMotor.face(ordinal, chart)
    other = CardMotor.face(ordinal, if(chart == "A", do: "B", else: "A"))
    view = CardMotor.view(cards, chart)
    sign = &CardRelationings.point(&1, chart)

    faces =
      Enum.map([selected, other], fn card ->
        native = card["face"]
        corners = corners(native)
        center = scale(Enum.reduce(corners, &add/2), 0.25)

        %{
          id: card["id"],
          office: card["course"],
          native_corners: corners,
          ordered_polygon: Enum.map(native, sign),
          corners: Enum.map(corners, sign),
          center: sign.(center),
          native_center: center,
          width: card["profile"]["width"]
        }
      end)

    [a, b] = faces
    normal = unit(sub(a.center, b.center))
    midpoint = scale(add(a.center, b.center), 0.5)
    direction = CardMotor.projection_depth_direction(chart, view)
    native_midpoint = scale(add(a.native_center, b.native_center), 0.5)
    native_from = sub(native_midpoint, direction)
    native_toward = add(native_midpoint, direction)
    signed_from = sign.(native_from)
    signed_toward = sign.(native_toward)

    %{
      source: @source,
      phase: "filed bounded profile · constructed affine line",
      chart: chart,
      ordinal: ordinal,
      faces:
        Enum.map(faces, fn face ->
          Map.put(face, :normal_offset, dot(sub(face.center, midpoint), normal))
        end),
      center: midpoint,
      normal: normal,
      separation: norm(sub(a.center, b.center)),
      line: %{from: signed_from, toward: signed_toward, native: [native_from, native_toward]},
      projected_line: CardMotor.project([native_from, native_toward], chart, view),
      inverse_residual:
        Enum.max(
          for face <- faces, {point, native} <- Enum.zip(face.corners, face.native_corners) do
            norm(sub(CardRelationings.native_point(point, chart), native))
          end
        ),
      finite_pair: finite_pair(faces, signed_from, signed_toward),
      actual_purchases: nil
    }
  end

  @doc "The received two-face control, independent of the filed Card and any mounted receiver."
  def prepared_section(chart) when chart in ~w(A B) do
    signed = &CardRelationings.point(&1, chart)

    faces =
      for {id, z} <- [{"one", -0.01}, {"two", 0.01}] do
        corners = [[-0.5, -0.5, z], [0.5, -0.5, z], [0.5, 0.5, z], [-0.5, 0.5, z]]
        %{id: id, corners: Enum.map(corners, signed)}
      end

    positive = section_control(faces, signed, 0.45)
    adverse = section_control(faces, signed, 0.48)

    %{
      source: "CR-284 Tail B · separate ordered .01-face finite control",
      chart: chart,
      depth: 0.02,
      degrees_from_normal: 60,
      positive: positive,
      adverse: adverse,
      mounted_receiver: nil,
      material_effect: :none
    }
  end

  defp section_control(faces, signed, entry) do
    lateral_per_depth = :math.tan(:math.pi() / 3)
    from = signed.([entry - 0.01 * lateral_per_depth, 0, -0.02])
    toward = signed.([entry + 0.03 * lateral_per_depth, 0, 0.02])

    cuts =
      Enum.map(faces, fn face ->
        %{
          face: face.id,
          forward: ProjectioningManifold.finite_incidence(face.corners, from, sub(toward, from)),
          reverse: ProjectioningManifold.finite_incidence(face.corners, toward, sub(from, toward))
        }
      end)

    %{
      entry: entry,
      second_plane_lateral: entry + 0.02 * lateral_per_depth,
      cuts: cuts,
      pair: finite_pair(faces, from, toward),
      reverse_pair: finite_pair(faces, toward, from),
      exact_return: [from, toward]
    }
  end

  @doc "Read at most one finite reciprocal incidence for each of two filed planes."
  def finite_pair(
        [%{id: _, corners: _}, %{id: _, corners: _}] = faces,
        [x, y, z] = from,
        [u, v, w] = toward
      )
      when is_number(x) and is_number(y) and is_number(z) and is_number(u) and is_number(v) and
             is_number(w) do
    hits =
      Enum.map(faces, fn face ->
        with %{inside: true, parameter: t} = forward <-
               ProjectioningManifold.finite_incidence(face.corners, from, sub(toward, from)),
             true <- t > 0 and t < 1,
             %{inside: true, parameter: t_reverse} = reverse <-
               ProjectioningManifold.finite_incidence(face.corners, toward, sub(from, toward)),
             true <- t_reverse > 0 and t_reverse < 1,
             true <- forward.signed * reverse.signed < 0,
             true <- abs(t + t_reverse - 1) < @epsilon,
             true <- norm(sub(forward.point, reverse.point)) < @epsilon do
          %{face: face.id, forward: forward, reverse: reverse}
        else
          _ -> nil
        end
      end)

    with [first, second] when not is_nil(first) and not is_nil(second) <- hits,
         true <- first.face != second.face,
         travel = norm(sub(first.forward.point, second.forward.point)),
         true <- travel > @epsilon do
      ordered = Enum.sort_by(hits, & &1.forward.parameter)

      %{
        contacts: ordered,
        return_order: Enum.map(Enum.reverse(ordered), & &1.face),
        travel: travel
      }
    else
      _ -> nil
    end
  end

  def finite_pair(_, _, _), do: nil

  # The filed face is closed and traverses each of its two straight ordered edges.
  defp corners(closed_polygon) do
    across = div(length(closed_polygon) - 1, 2)
    Enum.map([0, across - 1, across, -2], &Enum.at(closed_polygon, &1))
  end
end
