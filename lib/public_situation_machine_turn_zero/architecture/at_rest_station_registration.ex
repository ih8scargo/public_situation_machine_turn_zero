defmodule PublicSituationMachineTurnZero.Architecture.AtRestStationRegistration do
  @moduledoc "Signed source addresses and event reads of the existing authorized AT REST course."

  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    AtRestCenterThrough,
    CardRelationings,
    ClaspedSections,
    CollarRegistration,
    ConstitutionalAlignment,
    DirectedHarbor,
    FirstXtLineage,
    FurnishingSurface,
    ProjectioningManifold,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Floatationing.Diorama
  alias PublicSituationMachineTurnZero.Workshop.CoBuilding

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

  @pipe CoBuilding.selected(CoBuilding.model(CoBuilding.new()), "cb:yt-pipe")
  @pipe_revision @pipe.source_hash
  @stations Enum.slice(@pipe.points, 20..32)
  @facets Diorama.outer_facets(@pipe, 20..31)
  @namespace "cb:yt-pipe"
  @epsilon 1.0e-9

  def read(
        %{
          chart: chart,
          registration: registration,
          center: %{screen: screen, corners: corners, point: center},
          receiving_here: %{holding: holding},
          turn: turn,
          path: %{
            term: term,
            file: file,
            road: road,
            selected_section: %{authored_extent: extent}
          },
          oag_station: %{stationing: gauge}
        } = stage,
        %{
          chart: chart,
          there: %{receiver: screen, point: center, ordered_receiver: corners},
          receiving: %{holding: holding, turn: turn, occurrence: occurrence} = receiving
        },
        %{regarding: regarding, stages: stages, retained_tail: offering_tail} = advance,
        cards
      )
      when chart in ~w(A B) do
    with {:seat,
          %{
            "seat" => native,
            "sacral" => sacral,
            "seatOccasion" => occasion,
            "confirmation" => pin
          } = origin} <- {:seat, FirstXtLineage.issuing_origin(cards, holding)},
         {:locative, %{sequence: ^pin}} <- {:locative, receiving.locative},
         {:face, %{} = face} <- {:face, finite_face(screen, center, corners, chart)} do
      frame = chart_frame(chart)

      scope = %{
        registration: registration,
        screen: screen,
        file: file,
        term: term,
        road: road,
        extent: extent,
        turn: turn,
        receiving_occurrence: occurrence,
        receiving_holding: holding,
        local_term: advance.current.term,
        predecessor: receiving.predecessor,
        seat_occasion: occasion,
        locative_occasion: pin,
        office: :tf
      }

      scope = Map.put(scope, :reference, DirectedHarbor.seal({scope, origin["pocketSource"]}))
      seat = CardRelationings.point(native, chart)
      signed_sacral = CardRelationings.point(sacral, chart)
      locative = Map.take(origin, ~w(pocket address pocketSource))

      %{
        scope: scope,
        chart: chart,
        affine: frame,
        station_24: %{
          address: [@namespace, 24],
          regime: :prepared,
          own_locative: locative,
          seat: seat,
          sacral: signed_sacral,
          seat_to_sacral: offset(chart, seat, signed_sacral),
          from_seat_to_ring: offset(chart, seat, station(24, chart)),
          mounted_stanchion: nil,
          first_required: "Signed owner-local Seat/Stanchion-to-Stationing 24 attachment."
        },
        ring: ring(chart),
        local_four:
          Map.put(
            face,
            :points,
            AtRestCenterThrough.five_targets(%{center: center, corners: corners})
          ),
        w_m: reciprocal_frames(regarding, chart),
        bodies: body_references(stage[:seventh_bridge], gauge, seat, chart),
        collar_sail: collar_sail(cards, advance.current.term, chart),
        head_tail: %{
          ft_disclosed_tail: offering_tail,
          tf_prepared: prepared_strings(stage, chart),
          tf_acquired_tail: own_tail(cards, holding, chart),
          common_supported_pin: nil
        },
        out_readings: %{
          staged_advances: advance_reads(stages, scope, chart),
          filed_seventh: seventh_read(stage[:seventh_bridge], scope, chart),
          landinging: %{
            scope: scope,
            station: [@namespace, 27, 28],
            operation: :landinging,
            status: :refused,
            reason: "Missing finite receiving face, same-occurrence support and eligible LOCK.",
            before: face.corners,
            after: nil,
            return: face.corners,
            effect: :none
          }
        },
        material_point: nil,
        first_missing: "material_point"
      }
    else
      {:seat, _} -> %{status: :held, first_missing: "authenticated_seat"}
      {:locative, _} -> %{status: :held, first_missing: "same_seat_locative_receipt"}
      {:face, _} -> %{status: :held, first_missing: "ordered_current_screen_face"}
    end
  end

  def read(_, _, _, _), do: nil

  @doc "Return common source rows for the three existing ring regions through signed charts."
  def ring(chart) when chart in ~w(A B) do
    points = Enum.map(20..32, &station(&1, chart))

    %{
      namespace: @namespace,
      revision: @pipe_revision,
      interval_degrees: 360 / 32,
      regions:
        Enum.map([{"SIX", 20}, {"SEVEN", 24}, {"EIGHT", 28}], fn {office, first} ->
          %{
            office: office,
            source: "cb:EIGHT-region-#{div(first, 4) + 1}",
            stations: [first, first + 4]
          }
        end),
      stations:
        Enum.zip_with(20..32, points, fn index, point ->
          %{
            id: "#{@namespace}/station/#{index}",
            address: [@namespace, index],
            point: point,
            azimuth: index * 360 / 32
          }
        end),
      edges:
        Enum.zip_with(20..31, Enum.chunk_every(points, 2, 1, :discard), fn index, [a, b] ->
          %{address: [@namespace, index, index + 1], offset: offset(chart, a, b)}
        end),
      faces: Enum.map(@facets, &pipe_face(&1, chart)),
      physical_join: nil
    }
  end

  @doc "Resolve only a namespaced Stationing or face already registered on this accepted read."
  def datum(%{ring: ring, chart: chart, scope: %{reference: reference}}, id) do
    found = Enum.find(ring.stations, &(&1.id == id)) || Enum.find(ring.faces, &(&1.address == id))

    case found do
      %{point: point} ->
        {CardRelationings.native_point(point, chart), id,
         %{reference: reference, revision: ring.revision}}

      %{center: center, basis: basis} ->
        {CardRelationings.native_point(center, chart), id,
         %{reference: reference, revision: ring.revision, face_basis: basis, face: id}}

      _ ->
        nil
    end
  end

  def datum(_, _), do: nil

  defp station(index, chart), do: CardRelationings.point(Enum.at(@stations, index - 20), chart)

  defp pipe_face(facet, chart) do
    signed = &CardRelationings.point(&1, chart)
    vectors = &ClaspedSections.vector(&1, chart)
    corners = Enum.map(facet.face, signed)
    %{origin: origin, u: u, v: v, normal: normal} = facet.frame
    original = facet.original

    %{
      address: facet.id,
      stations: facet.stations,
      sectors: facet.sectors,
      corners: corners,
      center: signed.(origin),
      basis: Enum.map([u, v, normal], vectors),
      source_order: Enum.map(original.face, signed),
      source_basis:
        Enum.map([original.frame.u, original.frame.v, original.frame.normal], vectors),
      enclosure: :prepared_pipe_facet,
      inverse_residual: residual(facet.face, corners, chart)
    }
  end

  @doc "Register only a finite ordered sheet with a center in its source plane."
  def finite_face(address, [x, y, z] = center, corners, chart)
      when is_number(x) and is_number(y) and is_number(z) and chart in ~w(A B) do
    with %{u: u, v: v, normal: normal} <- ProjectioningManifold.finite_basis(corners),
         %{inside: true} <-
           ProjectioningManifold.finite_incidence(corners, sub(center, normal), normal) do
      if abs(dot(sub(center, hd(corners)), normal)) < @epsilon do
        %{
          address: address,
          center: center,
          corners: corners,
          basis: [u, v, normal],
          edges:
            corners
            |> Enum.zip(tl(corners) ++ [hd(corners)])
            |> Enum.map(fn {a, b} -> sub(b, a) end),
          inverse_residual: Enum.max(Enum.map(corners, &offset(chart, &1, &1).inverse_residual))
        }
      end
    else
      _ -> nil
    end
  end

  def finite_face(_, _, _, _), do: nil

  defp reciprocal_frames(%{furnishing: furnishing, approaching: approaching}, chart) do
    with %{} = ft <- directed_face(furnishing, chart),
         %{} = tf <- directed_face(approaching, chart) do
      %{
        ft: ft,
        tf: tf,
        from_ft_to_tf: offset(chart, ft.center, tf.center),
        mounted_strokes: nil,
        first_required: "Ordered same-source W/M stroke endpoints and supported common receiver."
      }
    else
      _ -> %{status: :held, first_required: "Ordered finite signed W and M source faces."}
    end
  end

  defp directed_face(%{corners: corners, source: source, normal: normal} = office, chart) do
    center = corners |> Enum.reduce([0, 0, 0], &add/2) |> scale(0.25)

    with %{basis: [_, _, signed]} = face <- finite_face(source, center, corners, chart),
         true <- dot(signed, normal) > 1 - @epsilon do
      Map.merge(face, Map.take(office, [:office, :role, :turn, :phase]))
    end
  end

  defp directed_face(_, _), do: nil

  defp body_references(
         %{hip: hip, helix: helix, cushioning: cushioning, caging: caging},
         gauge,
         seat,
         chart
       ) do
    %{
      hip: Map.put(hip, :from_own_seat, Enum.map(hip.points, &offset(chart, seat, &1))),
      cushioning_table: cushioning,
      helix: helix,
      caging: caging,
      gauge: gauge.reference,
      wall: gauge.axial.wall,
      mixing: gauge.mixing,
      operating_ribbon: gauge.stationings,
      bellows: gauge.bellows
    }
  end

  defp body_references(_, _, _, _), do: nil

  defp collar_sail(cards, term, chart) when is_binary(term) do
    with %{"draftDigest" => ^term} = proposal <- FurnishingSurface.ordinary_proposal(cards),
         %{"cupToCollar" => %{"transported" => transported} = transport} <-
           CollarRegistration.prospective(
             proposal,
             ConstitutionalAlignment.read(cards, chart),
             chart
           ) do
      native_collar =
        %{
          "cupToCollar" => %{
            "transported" => Enum.map(transported, &CardRelationings.native_point(&1, chart))
          }
        }

      %{
        source:
          "CollarRegistration.prospective/3 · current receiving draft and four Sail Cloth purchases",
        term: term,
        transport: transport,
        valve_face: CollarRegistration.ordered_comparison(native_collar, chart),
        mounted_support: nil
      }
    else
      _ -> nil
    end
  end

  defp collar_sail(_, _, _), do: nil

  defp prepared_strings(stage, chart) do
    case get_in(stage, [:hairpin, :traversaling, :interim_strings]) do
      %{interim_head: %{point: head}, interim_interim_tail: %{point: tail}} = strings ->
        strings
        |> Map.take([:term, :road, :originating_turn, :interim_head, :interim_interim_tail])
        |> Map.put(:head_to_tail, offset(chart, head, tail))

      %{} = strings ->
        Map.take(strings, [:term, :road, :originating_turn, :interim_head, :interim_interim_tail])

      _ ->
        nil
    end
  end

  defp own_tail(cards, holding, chart) do
    with %{"ship" => ^holding} = turn <- TheatreStanding.current_turn(cards),
         %{pin: pin, current: %{tail: tail}} <- AcquiredTail.course(cards, turn, chart) do
      %{pin: pin, tail: tail, turn: turn["index"], source: "AcquiredTail.course/3"}
    else
      _ -> nil
    end
  end

  defp advance_reads(stages, scope, chart) do
    for [
          %{comparative_station: first, corners: before},
          %{comparative_station: last, corners: after_read}
        ] <-
          Enum.chunk_every(stages, 2, 1, :discard) do
      out_read(
        Map.merge(scope, %{
          station: [@namespace, first, last],
          geometry_source: "AtRestBodilySection.pinning/0 · prepared signed advance"
        }),
        chart,
        :prepared_interpolation,
        before,
        after_read
      )
    end
  end

  defp seventh_read(%{seventh: seventh}, scope, chart) do
    provenance =
      Map.take(seventh, [:source, :preceding, :turn, :fraction, :variance, :inverse_residual])

    out_read(
      Map.put(scope, :filed_seventh, provenance),
      chart,
      :filed_deformation,
      seventh.original_four,
      seventh.ordered_four
    )
  end

  defp seventh_read(_, _, _), do: nil

  @doc "Derive the signed delta and exact Return from admitted before/after points."
  def out_read(scope, chart, operation, before, after_read) do
    %{
      scope: scope,
      chart: chart,
      operation: operation,
      status: :read_only,
      before: before,
      after: after_read,
      return: before,
      offsets: Enum.zip_with(before, after_read, &offset(chart, &1, &2)),
      effect: :none
    }
  end

  def offset(chart, from, toward) do
    native = &CardRelationings.native_point(&1, chart)
    inverse = fn p -> norm(sub(p, CardRelationings.point(native.(p), chart))) end

    %{
      from: from,
      toward: toward,
      vector: sub(toward, from),
      reciprocal: sub(from, toward),
      extent: norm(sub(toward, from)),
      units: "EX-TENT",
      inverse_residual: max(inverse.(from), inverse.(toward))
    }
  end

  def chart_frame(chart) do
    axes = [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
    columns = Enum.map(axes, &ClaspedSections.vector(&1, chart))

    %{
      source_chart: "A",
      chart: chart,
      linear_columns: columns,
      translation: CardRelationings.point([0, 0, 0], chart),
      inverse_linear_columns: Enum.map(axes, fn axis -> Enum.map(columns, &dot(axis, &1)) end),
      inverse_translation: CardRelationings.native_point([0, 0, 0], chart)
    }
  end

  defp residual(native, signed, chart) do
    native
    |> Enum.zip_with(signed, &norm(sub(&1, CardRelationings.native_point(&2, chart))))
    |> Enum.max()
  end
end
