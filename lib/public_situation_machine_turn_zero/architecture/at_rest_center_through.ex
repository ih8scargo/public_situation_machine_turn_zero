defmodule PublicSituationMachineTurnZero.Architecture.AtRestCenterThrough do
  @moduledoc "Signed Gallery, Screen and COB readbacks of the current accepted Harbor."

  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    AtRestBodilySection,
    AtRestConjoint,
    AtRestStationRegistration,
    Bearingings,
    BowStringRegard,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    Computatorium,
    FurnishingSurface,
    ProjectioningManifold,
    SameMaterialSource,
    TransverseCircuit
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @epsilon 1.0e-9
  @targets ~w(center lower-left lower-right upper-right upper-left)

  def valid_target?(target), do: target in @targets

  @doc "The five addressed Regard points of the registered four-corner Surfacing."
  def five_targets(%{center: center, corners: corners}) do
    Enum.zip_with(@targets, [center | corners], &%{id: &1, point: &2})
  end

  def read(clip, cards, holding, stage, target) do
    %{chart: chart, grounded: groundward, surface: five, groundward_incidence: incidence} = clip
    gallery = incidence.gallery
    bow = BowStringRegard.read(TransverseCircuit.longhouse_wall(), chart)
    retained = retained(cards, holding, clip.turn, bow, chart)
    near = incidence.near
    screen = bow.screen

    rows =
      Enum.zip_with(five_targets(five), [screen.center | screen.corners], fn target,
                                                                             screen_point ->
        %{
          id: target.id,
          five: comparison(gallery.threshold, target.point, near, five, chart),
          screen: comparison(gallery.threshold, screen_point, near, screen, chart)
        }
      end)

    fixed = AtRestConjoint.reliable_six(AtRestBodilySection.read().seat)
    wall = Enum.find(Computatorium.registration().inscriptions, &(&1.id == "yt-to-xt"))
    selected = Enum.find(rows, &(&1.id == target))

    %{
      office: "CENTER THROUGH CENTER · signed optical Regard",
      chart: chart,
      turn: clip.turn,
      receiver: clip.receiver,
      registration: clip.registration,
      gallery: Map.take(gallery, [:id, :threshold, :threshold_source, :table, :table_source]),
      centers: %{
        groundward: Map.take(groundward, [:source, :center]),
        five: Map.take(five, [:source, :center]),
        full_screen: Map.take(screen, [:source, :center]),
        projected_four_center: screen.projected_four,
        screen_edge_midpoint: bow.triangle.edge_midpoint
      },
      rows: rows,
      selected: selected,
      out_reading: point_regard(clip, five, selected, chart),
      bow: bow_read(bow, retained, near, five, chart),
      reference_six: course(fixed["path"], fixed["office"], chart),
      yt_to_xt: course(wall.points, wall.source, chart),
      particular: %{
        retained: retained && retained.course,
        acquired_pinning: retained && retained.pinning,
        prospective: prospective(cards, stage, chart),
        selected_comparison:
          line(five.center, clip.clip.tip, "Accepted FIVE · " <> clip.clip.choice, chart)
      },
      cob: cob_read(retained, five, groundward, gallery, near, clip)
    }
  end

  defp point_regard(clip, five, %{id: id, five: %{ray: %{endpoints: [_, toward]}}}, chart) do
    scope =
      clip
      |> Map.take([:registration, :receiver, :pathway, :term, :turn])
      |> Map.merge(%{face: five.source, target: id})

    AtRestStationRegistration.out_read(scope, chart, :particular_regard, [five.center], [toward])
  end

  defp point_regard(_, _, _, _), do: nil

  defp comparison(from, toward, near, face, chart) do
    %{
      ray: line(from, toward, face.source, chart),
      near: encounters(near, from, toward),
      far: encounters(face, from, toward)
    }
  end

  defp encounters(face, from, toward) do
    %{
      source: face.source,
      forward: cut(face.corners, from, toward),
      reciprocal: cut(face.corners, toward, from)
    }
  end

  defp cut([a, b, _, d] = corners, from, toward) do
    direction = sub(toward, from)

    case ProjectioningManifold.incidence(corners, from, direction) do
      nil ->
        normal = unit(cross(sub(b, a), sub(d, a)))

        status =
          cond do
            norm(direction) < @epsilon -> "coincident endpoints"
            abs(dot(sub(from, a), normal)) < @epsilon -> "coplanar"
            true -> "parallel MISS"
          end

        %{status: status}

      %{parameter: t, uv: uv, inside: interior} = read ->
        face =
          cond do
            interior -> "interior"
            Enum.all?(uv, &(&1 >= -@epsilon and &1 <= 1.0 + @epsilon)) -> "boundary"
            true -> "outside"
          end

        domain =
          cond do
            t < -@epsilon -> "behind origin"
            abs(t) <= @epsilon -> "at origin"
            t > 1.0 + @epsilon -> "beyond endpoint"
            abs(t - 1.0) <= @epsilon -> "at endpoint"
            true -> "within segment"
          end

        Map.merge(read, %{
          face: face,
          domain: domain,
          status: face <> " · " <> domain,
          finite: face != "outside" and t >= -@epsilon and t <= 1.0 + @epsilon
        })
    end
  end

  defp bow_read(bow, retained, near, prepared, chart) do
    [from, center] = bow.bow_string.center_return
    original = bow.bow_string.original_return
    original_end = List.last(original)

    %{
      stock: bow.bow_string,
      triangle: bow.triangle,
      full_screen: bow.screen,
      appointed_return: line(from, center, bow.screen.source, chart),
      reference_cut: encounters(bow.screen, from, center),
      stock_reverse_chord: encounters(bow.screen, from, original_end),
      stock_reverse_encounters:
        original
        |> Enum.chunk_every(2, 1, :discard)
        |> Enum.with_index()
        |> Enum.flat_map(fn {[a, b], index} ->
          case cut(bow.screen.corners, a, b) do
            %{finite: true} = encounter -> [Map.put(encounter, :segment, index + 1)]
            _ -> []
          end
        end),
      near_four_cut: encounters(near, from, center),
      recorded_screen:
        if(retained,
          do: %{
            screen: retained.screen,
            reference_cut: encounters(retained.screen, from, center),
            own_center_comparison:
              comparison(from, retained.screen.center, bow.screen, retained.screen, chart)
          }
        ),
      accepted_five_cut: encounters(prepared, from, center),
      support: nil,
      refusal: "A supported own Bow String and its signed paired Arc PINNINGs remain unbound."
    }
  end

  defp retained(cards, holding, index, bow, chart) do
    with %{turn: %{"ship" => ^holding, "index" => ^index} = turn, binding: binding} <-
           SameMaterialSource.read(cards),
         %{"path" => [_, _ | _] = path, "interval" => interval, "source" => source} <-
           FurnishingSurface.acquired_road(turn) do
      reading = BowStringRegard.with_recorded(bow, turn, chart)

      %{
        screen: reading.own_screen,
        pinning:
          case AcquiredTail.course(cards, turn, chart) do
            %{pin: pin, current: current, roundabout: roundabout} ->
              Map.merge(
                line(pin, current.tail, "AcquiredTail.course/3 · filed PIN → Tail", chart),
                %{
                  phase: current.phase,
                  turn: current.turn,
                  support: roundabout && roundabout.supported_return
                }
              )

            _ ->
              nil
          end,
        course:
          Map.merge(course(path, source, chart), %{
            phase: "recorded · qualified computational /02 Road",
            term: binding.term,
            turn: index,
            interval: interval
          })
      }
    else
      _ -> nil
    end
  end

  defp prospective(cards, stage, chart) do
    with %{succession: %{road: registration, phase: phase, next_turn: next}} <- stage,
         %{} = proposal <- FurnishingSurface.ordinary_proposal(cards),
         %{
           "path" => [_, _ | _] = path,
           "interval" => interval,
           "registration" => ^registration,
           "source" => source
         } <- FurnishingSurface.road_registration(proposal) do
      Map.merge(course(path, source, chart), %{phase: phase, turn: next, interval: interval})
    else
      _ -> nil
    end
  end

  defp cob_read(retained, prepared, groundward, gallery, near, %{chart: chart} = clip) do
    axes = Computatorium.axes()
    up = unit(ClaspedSections.vector(axes.up, chart))
    out = unit(ClaspedSections.vector(axes.out, chart))
    here = ProjectioningManifold.reliable()["here"]
    prepared_here = CardRelationings.point(here["center"], chart)
    screen = retained && retained.screen
    maximum = maximum_offset(chart, up)

    current =
      clip
      |> Map.take([:registration, :receiver, :pathway, :term, :turn])
      |> Map.put(:reference, maximum.reference)

    %{
      office: "Human COB · BOBBINING STRINGING · OAG Regarding",
      elevation_offices: %{
        near_prepared: %{
          reference: line(gallery.threshold, prepared.center, gallery.threshold_source, chart),
          target_source: prepared.source,
          elevation: elevation(sub(prepared.center, gallery.threshold), up),
          qualification: :prepared
        },
        near_actual: %{
          scope: current,
          origin: gallery.threshold,
          origin_source: gallery.threshold_source,
          reference: elevation_reference(gallery.threshold, near, up, out, chart),
          first_missing: :same_owner_actual_near_approach,
          required: "same-owner actual Near approach and finite aperture incidence",
          actual: nil
        },
        down_under_originating_actual: %{
          scope: current,
          origin: groundward.center,
          origin_source: groundward.source,
          reference: elevation_reference(groundward.center, screen || prepared, up, out, chart),
          first_missing: :same_owner_down_under_originating_face,
          required: "same-owner actual Down-Under origin-to-face elevation and incidence",
          actual: nil
        },
        down_under_upstanding_actual: %{
          scope: current,
          prepared_origin: prepared_here,
          prepared_origin_source: "ProjectioningManifold.reliable/0#/here",
          reference: elevation_reference(prepared_here, prepared, up, out, chart),
          first_missing: :mounted_upstanding_receiver,
          required: "same-owner mounted UPSTANDING reference and measured finite incidence",
          actual: nil
        }
      },
      comparison:
        if(retained) do
          actual = retained.screen
          delta = sub(prepared.center, actual.center)

          %{
            actual: Map.take(actual, [:center, :source, :phase, :turn]),
            pretend: %{center: prepared.center, source: prepared.source, phase: "prepared"},
            line:
              line(
                actual.center,
                prepared.center,
                "Recorded Screen → prepared FIVE centers",
                chart
              ),
            up: dot(delta, up),
            out: dot(delta, out),
            reciprocal_up: dot(scale(delta, -1), up),
            reciprocal_out: dot(scale(delta, -1), out),
            normal_to_five: dot(delta, List.last(prepared.basis)),
            elevation_origin: groundward.center,
            actual_elevation: elevation(sub(actual.center, groundward.center), up),
            pretend_elevation: elevation(sub(prepared.center, groundward.center), up)
          }
        end,
      maximum_offset: maximum,
      endpoint_inquiry: fifth_endpoint_comparison(chart),
      parameter: nil,
      cushioning: nil,
      refusal:
        "The COB's own paired actual/PRETEND elevation endpoints, finite support and lawful interpolation parameter remain unbound."
    }
  end

  defp elevation_reference(from, face, up, out, chart) do
    direction = sub(face.center, from)

    %{
      qualification: :registered_reference,
      target_source: face.source,
      line: line(from, face.center, face.source, chart),
      up: dot(direction, up),
      out: dot(direction, out),
      elevation: elevation(direction, up),
      reciprocal: %{
        up: dot(scale(direction, -1), up),
        out: dot(scale(direction, -1), out),
        elevation: elevation(scale(direction, -1), up)
      },
      incidence: if(is_list(Map.get(face, :corners)), do: encounters(face, from, face.center))
    }
  end

  @doc "Read the appointed fixed-origin ONE reference and the filed 45-degree FOOT comparison."
  def maximum_offset(chart, up) when chart in ~w(A B) do
    %{"ground" => ground, "sacral" => sacral} = CardThreshold.source()["here"]
    %{"native" => native, "comparison" => [from, toward]} = CardRelationings.source()["foot"]
    sign = &CardRelationings.point(&1, chart)
    xt_path = Computatorium.native_world()["fixed"]["zero_one"] |> Enum.take(2) |> Enum.map(sign)
    [first, last] = Enum.map([from, toward], sign)
    diagonal = sub(last, first)
    orthogonal_out = unit(sub(diagonal, scale(up, dot(up, diagonal))))
    scale_reference = Enum.at(sacral, 1) - Enum.at(ground, 1)
    unit_remainder = 1 - 1 / :math.sqrt(2)
    reference = "CR-292 · YT axle UPON XT ZERO · ONE maximum"

    %{
      reference: reference,
      authority: "d19ae9cdd8ae48c7d04f614bf8b5ab7dd21a56b1",
      chart: chart,
      appointment: %{maximum: "ONE", normalized: 1.0},
      pivot: %{
        office: "XT ZERO",
        axle: "YT",
        point: nil,
        axis: nil,
        fixed_xt_zero: %{
          point: hd(xt_path),
          path: xt_path,
          return: Enum.reverse(xt_path),
          source: "source-world.json#/fixed/zero_one/0–1"
        },
        known_foot_reference: first,
        separate_sacral: sign.(sacral),
        first_missing: :same_occurrence_xt_zero_point_and_yt_axle_axis
      },
      axes: %{up: up, orthonormal_out: orthogonal_out},
      source: "lawful-relationings.json#/foot · CardThreshold.source/0#/here",
      foot: %{
        native_nine_tenths: Enum.map(native, sign),
        unit_comparison: [first, last],
        direction: diagonal,
        return: [last, first],
        reverse: scale(diagonal, -1),
        native_return: Enum.map([first, last], &CardRelationings.native_point(&1, chart))
      },
      comparison:
        for degrees <- [0, 22.5, 45] do
          angle = degrees * :math.pi() / 180
          height = :math.cos(angle)
          extent = :math.sin(angle)
          direction = add(scale(up, height), scale(orthogonal_out, extent))

          %{
            degrees: degrees,
            up: height,
            out: extent,
            remainder: 1 - height,
            direction: direction,
            reciprocal: %{up: -height, out: -extent, direction: scale(direction, -1)}
          }
        end,
      unit_remainder: unit_remainder,
      conditional: %{
        extent: scale_reference * unit_remainder,
        scale_reference: scale_reference,
        components_at_45: scale_reference / :math.sqrt(2),
        scale_office: :sacral_height
      },
      limiting_reference: %{origin_office: "XT ZERO", maximum: "ONE", parameter: nil},
      installed_metric: nil,
      first_missing: :compatible_signed_monitor_run_and_scale
    }
  end

  defp elevation(direction, up) do
    height = dot(direction, up)
    horizontal = norm(sub(direction, scale(up, height)))
    if norm(direction) > @epsilon, do: :math.atan2(height, horizontal) * 180 / :math.pi()
  end

  @doc "Read the appointed ordered .01 structural references from the same FIVE."
  def fifth_endpoint_comparison(chart) do
    five = FurnishingSurface.fifth_projection(chart)
    extent = 0.01
    rotated = add(five.point, scale(unit(five.offset), extent))
    unrotated = add(five.point, scale(five.outward, extent))
    delta = sub(rotated, unrotated)

    %{
      source: five.source <> " · structural rotated offset and ZERO→Table OUT",
      unit: "EX-TENT",
      from: five.point,
      extent: extent,
      rotated: rotated,
      unrotated: unrotated,
      delta: delta,
      reciprocal: scale(delta, -1),
      magnitude: norm(delta)
    }
  end

  defp course(path, source, chart) do
    %{"path" => signed, "chord" => chord, "developed" => developed} = Bearingings.arc(path, chart)

    Map.merge(line(hd(signed), List.last(signed), source, chart), %{
      path: signed,
      reciprocal_path: Enum.reverse(signed),
      developed: developed,
      chord: chord
    })
  end

  defp line(from, toward, source, chart) do
    displacement = sub(toward, from)

    inverse = fn point ->
      restored = point |> CardRelationings.native_point(chart) |> CardRelationings.point(chart)
      norm(sub(point, restored))
    end

    %{
      source: source,
      endpoints: [from, toward],
      reciprocal: [toward, from],
      displacement: displacement,
      reciprocal_displacement: scale(displacement, -1),
      extent: norm(displacement),
      inverse: max(inverse.(from), inverse.(toward))
    }
  end
end
