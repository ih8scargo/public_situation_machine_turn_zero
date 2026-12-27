defmodule PublicSituationMachineTurnZero.Architecture.AtRestFiveAttachment do
  @moduledoc "The recipient-local material evidence boundary for an existing authorized B58."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGoldRing,
    AtRestStationRegistration,
    AtRestRibbonRegistration,
    ClaspedSections,
    ProjectioningManifold,
    CardRelationings,
    CardThreshold,
    DirectedHarbor,
    FirstXtLineage
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [dot: 2, norm: 1, sub: 2]

  @requirements [
    %{
      id: "material_point",
      evidence: "Human-authored particular material point through the authorized CENTER"
    },
    %{
      id: "material_datum",
      evidence: "Same authored Line's signed original placement origin and basis"
    },
    %{
      id: "ordered_vertices",
      evidence: "Four ordered native material vertices and directed finite face basis"
    },
    %{
      id: "seat_transform",
      evidence: "Native placement into this Seat/Stanchion with signed chart inverses"
    },
    %{id: "support", evidence: "Source-bound finite supported contact and material occurrence"}
  ]

  @doc "Build the held material read only from the revalidated ordinary election and its local FOUR."
  def read(
        %{
          holding: holding,
          screen: screen,
          registration: registration,
          course: course,
          term: term,
          turn: turn,
          road: road
        } = surface,
        %{
          "id" => receipt,
          "grant" => grant,
          "extent" => extent,
          "screen" => screen,
          "receiving" => %{"course" => course, "term" => term, "road" => road}
        },
        %{
          chart: chart,
          center: %{point: center, screen: screen},
          registration: registration,
          turn: turn
        } = stage,
        cards,
        first_missing
      )
      when is_binary(holding) and is_binary(receipt) and chart in ~w(A B) do
    seat = seat(cards, holding, center, chart)
    original = if seat, do: stage[:authorized_original_placement]
    point = original && original.point
    datum = original && original.datum

    missing =
      Enum.reject([{"material_point", point}, {"material_datum", datum}], &elem(&1, 1))
      |> Enum.map(&elem(&1, 0))

    next = if seat, do: List.first(missing) || "ordered_vertices", else: "authenticated_seat"
    point_status = operand("material_point", point)
    datum_status = operand("material_datum", datum)

    %{
      phase: if(seat, do: "Seat authenticated · material held", else: "unavailable"),
      first_missing:
        case next do
          "authenticated_seat" -> "Authenticated inaugural Seat event for this Holding."
          "ordered_vertices" -> "Ordered native material vertices and the directed finite face."
          _ -> first_missing
        end,
      receipt: receipt,
      grant: grant,
      extent: extent,
      recipient:
        Map.take(surface, [
          :holding,
          :file,
          :file_revision,
          :saved_revision,
          :course,
          :frame,
          :term,
          :turn,
          :road,
          :screen,
          :registration
        ]),
      chart: chart,
      seat: seat,
      prepared_center: %{
        point: center,
        screen: screen,
        registration: registration,
        disposition: AtRestStationRegistration.known(:authorized_prepared_geometry, :held)
      },
      material_contract: %{
        status: "held",
        disposition: point_status,
        datum_disposition: datum_status,
        requirements: @requirements,
        first_missing: next,
        original_missing: missing,
        original_required: ["material_point", "material_datum"],
        pointing: nil,
        toe_stitchings: nil
      },
      material_point: point,
      material_datum: datum,
      authored_occurrence: original && original.occurrence,
      source_material_faces: if(point && datum, do: material_section(stage, extent)),
      ordered_vertices: nil,
      seat_transform: nil,
      support: nil
    }
  end

  def read(_, _, _, _, _), do: nil

  # J06 furnishes the selected outer faces in each owner's local frame. The
  # receiving coordinates are already resolved and must not be signed again.
  defp material_section(
         %{
           registration: registration,
           path: %{
             selected_section: %{
               registration: registration,
               authored_extent: extent,
               source_order: order,
               ordered_ends: %{near: near, far: far},
               inverse_residual: residual
             }
           }
         },
         extent
       )
       when is_number(residual) and residual >= 0 and residual < 1.0e-9 do
    near_points = Enum.map(near, & &1.receiving)
    far_points = Enum.map(far, & &1.receiving)

    with %{normal: near_normal} <- ProjectioningManifold.finite_basis(near_points),
         %{normal: far_normal} <- ProjectioningManifold.finite_basis(far_points) do
      %{
        source: "SameMaterialCourse.selected_faces/5 · acquired J06 source section",
        order: order,
        extent: extent,
        frame: :receiving_local,
        faces: [
          %{address: :near, vertices: near_points, normal: near_normal},
          %{address: :far, vertices: far_points, normal: far_normal}
        ],
        inverse_residual: residual,
        mounted_face: nil
      }
    end
  end

  defp material_section(_, _), do: nil

  @doc "Carry the exact accepted source section through the selected FIVE into the material refusal."
  def course(
        %{
          "id" => receipt,
          "grant" => grant,
          "screen" => screen,
          "extent" => extent,
          "road" => road,
          "binding" => %{"term" => term}
        },
        %{
          registration: registration,
          center: %{screen: screen},
          path: %{
            term: term,
            road: road,
            file: file,
            receipt: cartridge,
            selected_section:
              %{
                registration: registration,
                authored_extent: extent,
                source_order: order
              } = section
          }
        } = stage,
        %{
          receipt: receipt,
          grant: grant,
          extent: extent,
          recipient: %{screen: screen, registration: registration},
          material_contract: %{first_missing: missing}
        } = attachment
      ) do
    %{
      reference: DirectedHarbor.seal({receipt, grant, registration, extent, term, road, order}),
      scope: :prepared_frame_correspondence,
      source: %{file: file, term: term, road: road, grant: grant, extent: extent},
      authored_placement: authored_placement(stage, attachment, section),
      bunting_reference: bunting_reference(stage, attachment),
      ribbon_joint:
        AtRestRibbonRegistration.selected_joint(
          get_in(stage, [:station_registration, :ribbon_registration]),
          attachment
        ),
      section: section,
      content_receipt: cartridge,
      gauge_stationing: gauge_stationing(stage, registration, screen, term, road, extent),
      seventh_bridge: seventh_bridge(stage, attachment, registration, screen, term, road, extent),
      five: %{receipt: receipt, screen: screen, seat: attachment.seat},
      first_missing: missing,
      prepared_center: attachment[:prepared_center],
      actual_material: operand("material_point", attachment[:material_point]),
      actual_datum: operand("material_datum", attachment[:material_datum]),
      material_point: attachment[:material_point],
      material_datum: attachment[:material_datum],
      source_material_faces: attachment[:source_material_faces],
      mounted_e: nil,
      acquisition: nil,
      restep: :held
    }
  end

  def course(_, _, _), do: %{first_missing: "selected_section_or_seat_binding", restep: :held}

  @doc "Inspect the Door ONE join only after the receiver's ordinary FIVE is revalidated."
  def door_read(%{chart: chart, receipt: receipt, purchase_section: section}, native) do
    course = section.engaging_menting
    mounting = get_in(section, [:zero_i, :purchasing_surface, :five_mounting])
    held = AtRestGoldRing.card_purchase(native, chart)
    touch = native.first_touch

    source =
      if course[:material_point] && course[:material_datum] do
        %{
          receipt: receipt,
          scope: course.authored_placement.scope,
          mark: course.authored_placement.authored_occurrence,
          point: course.material_point,
          datum: course.material_datum
        }
      end

    with %{state: :held, occasion: occasion, pocket: pocket} <- held,
         %{"occasion" => ^occasion, "holding" => holding} <- touch,
         %{receipt: ^receipt, recipient: %{holding: ^holding}, seat: %{occasion: ^occasion}} <-
           mounting do
      placement = door_coordinates(source, course, held, pocket, chart)

      %{
        held: Map.take(held, [:door, :point, :datum, :face, :line, :address, :original_chart]),
        source: source,
        pocket: pocket,
        seat_occasion: occasion,
        placement: placement,
        fifth_point: nil,
        first_missing:
          if(placement,
            do: placement.first_missing,
            else: :authorized_material_point_and_datum
          )
      }
    else
      _ ->
        %{
          held: if(held.state == :held, do: Map.take(held, [:door, :point, :datum, :address])),
          source: source,
          fifth_point: nil,
          first_missing: if(held.state == :held, do: :same_seat_occasion, else: :held_door_cross)
        }
    end
  end

  defp door_coordinates(
         %{point: point, datum: datum, mark: %{}},
         %{section: %{} = section} = course,
         held,
         pocket,
         chart
       ) do
    %{origin: origin, basis: basis, four: corners} = held.face
    local = CardThreshold.chart(point, origin, basis)
    returned = CardThreshold.resolve(local, origin, basis)
    [u, v, signed_gap] = local
    [a, b, _, d] = corners
    width = norm(sub(b, a))
    height = norm(sub(d, a))
    uv = [u / width, v / height]
    closed = Enum.all?(uv, &(&1 >= -1.0e-9 and &1 <= 1.0 + 1.0e-9))
    native_point = CardRelationings.native_point(returned, chart)

    %{
      qualification: :original_in_signed_receiver_coordinates,
      chart: chart,
      source: %{
        section: course.reference,
        order: section.source_order,
        datum: datum.reference,
        original_normal: datum.normal,
        ordered_faces: course[:source_material_faces]
      },
      receiver: %{
        door: held.door,
        face: held.face.source,
        pocket: pocket,
        datum: held.datum,
        ordered_four: corners,
        origin: origin,
        basis: basis
      },
      forward: %{
        point: point,
        local: local,
        uv: uv,
        signed_gap: signed_gap,
        normal_dot: dot(datum.normal, List.last(basis))
      },
      inverse: %{
        local: local,
        returned: returned,
        native: native_point,
        residual: norm(sub(returned, point))
      },
      finite:
        cond do
          not closed -> :outside_face
          abs(signed_gap) > 1.0e-9 -> :off_face
          Enum.all?(uv, &(&1 > 1.0e-9 and &1 < 1.0 - 1.0e-9)) -> :interior
          true -> :boundary
        end,
      mounted_transform: nil,
      first_missing: :authorized_same_occurrence_door_receiving_mate
    }
  end

  defp door_coordinates(_, _, _, _, _), do: nil

  @doc "Display the authorized original beside, and separate from, the held Door purchase."
  def door_card_read(%{chart: source_chart} = five, native, chart) do
    join = door_read(five, native)
    course = five.purchase_section.engaging_menting

    source =
      if join.source do
        %{point: point, datum: datum, mark: mark} = join.source
        original = CardRelationings.native_point(point, source_chart)
        signed = CardRelationings.point(original, chart)
        inverse = CardRelationings.native_point(signed, chart)
        returned = CardRelationings.point(inverse, source_chart)

        native_normal =
          sub(
            CardRelationings.native_point(datum.normal, source_chart),
            CardRelationings.native_point([0, 0, 0], source_chart)
          )

        %{
          mark: mark,
          point: signed,
          normal: ClaspedSections.vector(native_normal, chart),
          datum: datum.reference,
          term: get_in(course, [:source, :term]),
          road: get_in(course, [:source, :road]),
          section: course[:reference],
          source_extent: get_in(course, [:source, :extent]),
          inverse: inverse,
          returned_point: returned,
          residual: norm(sub(returned, point))
        }
      end

    %{
      chart: chart,
      source_chart: source_chart,
      original: source,
      receiving_five: five.receipt,
      seat_matches: Map.has_key?(join, :seat_occasion),
      placement: join[:placement],
      fifth_point: join.fifth_point,
      first_missing: join.first_missing
    }
  end

  defp authored_placement(
         %{
           chart: chart,
           center: %{point: point, corners: corners} = center,
           path: path,
           direction: direction,
           turn: turn
         } = stage,
         attachment,
         section
       ) do
    scope = %{
      author: direction.from,
      recipient: direction.toward,
      source: Map.take(path, [:file, :term, :road, :receipt, :bearing]),
      extent: section.authored_extent,
      order: section.source_order,
      screen: center.screen,
      registration: stage.registration,
      five_receipt: attachment.receipt,
      grant: attachment.grant,
      receiving_turn: turn
    }

    %{
      scope: scope,
      prepared_center: point,
      material_point: attachment[:material_point],
      material_datum: attachment[:material_datum],
      authored_occurrence: attachment[:authored_occurrence],
      author_toe_pair: nil,
      recipient_toe_pair: nil,
      mounted_guide: nil,
      first_missing:
        case attachment.material_contract[:original_missing] do
          nil -> ["material_point", "material_datum"]
          [] -> [attachment.material_contract.first_missing]
          missing -> missing
        end,
      out_reading: placement_read(scope, chart, corners, attachment)
    }
  end

  defp authored_placement(_, _, _), do: nil

  defp operand(name, nil), do: AtRestStationRegistration.unknown_operand(name, :held)

  defp operand(_name, _),
    do: AtRestStationRegistration.known(:authorized_original_election, :held)

  defp placement_read(scope, chart, corners, attachment) do
    if attachment[:material_point] && attachment[:material_datum] do
      AtRestStationRegistration.out_read(
        scope,
        chart,
        :authored_placement_through_five,
        corners,
        corners
      )
    else
      AtRestStationRegistration.held_read(
        scope,
        chart,
        :authored_placement_through_five,
        corners,
        "Recover the same authorized original author's material point and signed placement datum."
      )
    end
  end

  defp bunting_reference(stage, attachment) do
    with %{u13: u13, five_reference: %{stations: stations} = prepared} <-
           get_in(stage, [:station_registration, :ribbon_registration, :bunting]),
         %{index: 2, sample: sample} <- Enum.find(stations, &(&1.index == 2)),
         true <- u13.prepared_next.dense_sample == sample do
      %{
        selected_five: attachment.receipt,
        prepared_five_reference: Map.take(prepared, [:source, :common_caging_point]),
        u13: u13,
        actual_original_attachment: nil,
        material_effect: :none
      }
    else
      _ -> nil
    end
  end

  defp seventh_bridge(
         %{
           chart: chart,
           seventh_bridge:
             %{
               chart: chart,
               gauge: gauge,
               source: %{
                 registration: registration,
                 screen: screen,
                 term: term,
                 road: road,
                 extent: extent
               }
             } = bridge
         } = stage,
         %{chart: chart, seat: %{signed: seat, occasion: occasion}},
         registration,
         screen,
         term,
         road,
         extent
       )
       when is_binary(gauge) do
    if gauge_stationing(stage, registration, screen, term, road, extent) == gauge do
      Map.put(bridge, :receiving_seat, %{point: seat, occasion: occasion})
    end
  end

  defp seventh_bridge(_, _, _, _, _, _, _), do: nil

  defp gauge_stationing(
         %{
           chart: chart,
           oag_station: %{
             stationing: %{
               chart: chart,
               reference: reference,
               current: %{
                 registration: registration,
                 screen: screen,
                 term: term,
                 road: road,
                 extent: extent
               }
             }
           }
         },
         registration,
         screen,
         term,
         road,
         extent
       ),
       do: reference

  defp gauge_stationing(_, _, _, _, _, _), do: nil

  @doc "Join the optical read to its exact recipient attachment without admitting material evidence."
  def optical(
        %{
          receipt: receipt,
          chart: chart,
          screen: screen,
          receiving_turn: turn,
          source: %{reference: grant, extent: extent},
          retained_four: %{point: center, corners: corners},
          purchase_section: %{
            observationing_five: %{
              receipt: receipt,
              chart: chart,
              receiver: screen,
              registration: registration,
              surface: %{center: center, corners: corners} = surface,
              pointing_origin: origin,
              targets: targets
            },
            zero_i: %{
              purchasing_surface: %{
                five_mounting:
                  %{
                    receipt: receipt,
                    grant: grant,
                    extent: extent,
                    chart: chart,
                    recipient: %{
                      holding: holding,
                      screen: screen,
                      registration: registration,
                      turn: turn
                    }
                  } = attachment
              }
            }
          }
        },
        holding
      )
      when is_binary(holding) and is_binary(receipt) and chart in ~w(A B) do
    %{chart: chart, surface: surface, targets: targets, origin: origin, attachment: attachment}
  end

  def optical(_, _), do: nil

  defp seat(cards, holding, center, chart) do
    with %{
           "seatOccasion" => occasion,
           "confirmation" => confirmation,
           "seat" => [_, _, _] = native
         } <- FirstXtLineage.issuing_origin(cards, holding) do
      signed = CardRelationings.point(native, chart)

      %{
        source: "FirstXtLineage.issuing_origin/2",
        occasion: occasion,
        confirmation: confirmation,
        native: native,
        signed: signed,
        to_observationing_center: sub(center, signed)
      }
    else
      _ -> nil
    end
  end
end
