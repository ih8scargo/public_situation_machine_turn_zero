defmodule PublicSituationMachineTurnZero.Architecture.AtRestFiveSeven do
  @moduledoc "Read-only territory and authored-address comparisons in the ordinary TupleShip."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBendingableOne,
    AtRestCenteredCourse,
    AtRestReadiness,
    AtRestRegarding,
    AtRestStorybooking,
    AtRestTableGauge,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    EmbodiedRegarding,
    FurnishingSurface,
    SameMaterialSource
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @authority "92de1c5fecdccedb211f8785d73479e91eeb56f0"
  @framing_authority "30b48560173fe5d985ff79b326ec81511291a046 · FIVE Relationings § THREE"
  @tolerance 1.0e-9

  def read(reading, tuple, cards) do
    chart = tuple.chart
    {:ok, table} = AtRestTableGauge.table_reference(cards, "table-left", "table-right")

    %{evidence: %{basis: basis, origin: origin}} =
      Enum.find(reading.oag_regarding.studies, &(&1.id == "B"))

    axes = [basis.east, basis.north, basis.up]
    monitor = Enum.find(AtRestRegarding.standings(chart), &(&1.id == "monitor"))
    two = Enum.find(AtRestRegarding.standings(chart), &(&1.id == "two"))
    current = table.charts[chart]
    center = table.marks |> Enum.find(&(&1.id == "table-center")) |> Map.fetch!(:point)
    direction = unit(current.displacement)
    [toward_two, three] = reading.collar["crossing"]["twoTowardThree"]
    four = midpoint(Enum.at(monitor.signed, 0), Enum.at(monitor.signed, 2))
    fifth = AtRestStorybooking.following(cards, chart)
    allocations = tuple.ninth_crossing.allocations

    %{
      authority: @authority,
      chart: chart,
      sacral_comparison: sacral_comparison(chart),
      five_relationings: five_relationings(reading.collar, tuple.state, chart),
      diameter: %{
        source: "AtRestTableGauge.table_reference/3 · table-left → table-right",
        center: CardRelationings.point(center, chart),
        from: current.from,
        toward: current.toward,
        length: norm(current.displacement),
        oag_offsets: table.offset,
        reverse_offsets: table.versus_return,
        inverse_residual: table.inverse_residual,
        both_views:
          Map.new(table.charts, fn {side, data} ->
            screen = Enum.find(AtRestRegarding.standings(side), &(&1.id == "monitor"))
            along = unit(data.displacement)

            {side,
             %{
               endpoints: [data.from, data.toward],
               return: [data.toward, data.from],
               vanishing_toward: vanishing(along, screen.basis),
               vanishing_from: vanishing(scale(along, -1), screen.basis),
               mounted_vanishing: nil
             }}
          end),
        current_direction: direction
      },
      territories: %{
        five: %{
          source:
            "AtRestStorybooking.following/2 · prepared FIFTH; CollarRegistration · TWO→THREE",
          from_table: fifth.pivot,
          through_two: toward_two,
          through_three: three,
          civic_two_corners: two.signed,
          prospective_five: fifth.fifth,
          subsequent_four: four,
          mounted: nil
        },
        seven: %{
          source: "CollarRegistration · THREE compared to native projected FOUR",
          three_toward_four: directed(three, four, axes),
          four_toward_three: directed(four, three, axes),
          carried_comparison: filed_territory(cards, chart),
          loaded_pushing_joint: nil
        }
      },
      oag: %{
        source: "AtRestOagRegarding · seated Eye · East, North, UP",
        origin: origin,
        axes: axes,
        azimuth: "atan2(East, North) · radians and degrees",
        units: "EX-TENT",
        here: allocation(allocations.here, origin, axes),
        over_across: allocation(allocations.over_across, origin, axes),
        crossing_source: allocations.source,
        ordinary_table_allocations: fifth.extents,
        displaced_control: displacement(allocations.here, origin, axes)
      },
      authored: authored(tuple, cards)
    }
  end

  defp five_relationings(collar, state, chart) do
    %{hips: hips, sections: sections} = AtRestBendingableOne.references(chart)
    [xt, yt] = hips.points
    three = %{points: [xt, hips.sacral, yt]}
    scope = Map.take(state, [:geometry_revision, :turn, :card])
    landing = ClaspedSections.landing_section(chart)
    apertures = sections.pretend

    %{
      hip: %{
        source: "civic-registration.json#/registration · AtRestCenteredCourse.hip_trial/4",
        seat: hips.seat,
        trials: Enum.map([0, 45, -45], &AtRestCenteredCourse.hip_trial(three, &1, scope, chart)),
        mounted_strokes: hips.mounted_strokes
      },
      framing: framing(chart),
      recupping: %{
        intervals: landing.intervals,
        native_station_24: landing.boundary["nativeStation24"],
        transfer: collar["cupToCollar"],
        matched_attachment: collar["valve"]["matchedAttachment"],
        mounted_opening: landing.mounted_opening
      },
      faces: %{
        names: ~w(NEAR REAR REAR NEAR),
        face_origin: Enum.take_every(apertures.after, 2),
        centered: Enum.take_every(apertures.before, 2),
        exact_return: Enum.take_every(apertures.exact_return, 2),
        normal: ClaspedSections.vector([0, 0, 1], chart),
        glass: sections.glass,
        monitor: sections.monitor,
        mounted_joint: apertures.mounted_joint,
        first_missing: :owner_local_elected_face_assignment
      }
    }
  end

  defp framing(chart) do
    %{source: native_source, points: native_points} = AtRestReadiness.framing(chart)
    native_by_station = Map.new(native_points, &{&1.address, &1.point})
    ordinate = if chart == "A", do: 1, else: 2

    rows =
      Enum.with_index([1.205, 1.305, 1.405, 1.505, 1.605], 24)
      |> Enum.map(fn {height, station} ->
        signed = CardRelationings.point([0, height, 0], chart)

        %{
          station: station,
          ordinate: Enum.at(signed, ordinate),
          native: native_by_station[station]
        }
      end)

    %{
      source: @framing_authority,
      native_source: native_source,
      axis: if(chart == "A", do: "Y", else: "Z"),
      rows: rows,
      qualification: :prospective_framing,
      committed_extent: nil,
      first_missing: :directed_supported_receiver_and_eligible_lock
    }
  end

  defp filed_territory(cards, chart) do
    case AtRestStorybooking.cob(cards, chart) do
      %{} = filed -> Map.take(filed, [:turn, :two, :three, :four, :seventh, :inverse])
      _ -> nil
    end
  end

  defp vanishing(direction, basis) do
    [x, y, w] = Enum.map(basis, &dot(direction, &1))

    %{
      direction: direction,
      homogeneous: [x, y, w],
      finite: if(abs(w) > @tolerance, do: [x / w, y / w])
    }
  end

  defp midpoint(a, b), do: scale(add(a, b), 0.5)

  defp directed(from, toward, [east, north, up]) do
    delta = sub(toward, from)

    %{
      from: from,
      toward: toward,
      bearing: unit(delta),
      extent: norm(delta),
      east: dot(delta, east),
      north: dot(delta, north),
      up: dot(delta, up)
    }
  end

  defp allocation(line, origin, axes) do
    axis = unit(sub(line.toward, line.from))

    trials =
      for offset <- [0.25, 0.0, -0.25] do
        zero = add(line.from, scale(axis, offset))
        apparent = dot(sub(line.toward, zero), axis)
        mapped = polar(zero, line.toward, axes)

        %{
          zero_shift: offset,
          from: zero,
          apparent: apparent,
          reading: mapped,
          inverse_residual: norm(sub(from_polar(zero, mapped, axes), line.toward))
        }
      end

    %{
      from: line.from,
      toward: line.toward,
      invariant: line.length,
      east_north_up: polar(origin, line.toward, axes),
      reciprocal: directed(line.toward, line.from, axes),
      trials: trials
    }
  end

  defp displacement(line, origin, [east | _] = axes) do
    displaced = add(origin, scale(east, 0.25))
    reading = polar(displaced, line.toward, axes)

    %{
      source: "Deliberate .25 EX-TENT East shift of the reading reference",
      fixed: origin,
      displaced: displaced,
      reading: reading,
      wrong_fixed_origin_residual: norm(sub(from_polar(origin, reading, axes), line.toward)),
      matching_origin_residual: norm(sub(from_polar(displaced, reading, axes), line.toward))
    }
  end

  defp polar(origin, target, axes) do
    [e, n, h] = CardThreshold.chart(target, origin, axes)
    angle = :math.atan2(e, n)
    %{range: norm([e, n]), radians: angle, degrees: angle * 180 / :math.pi(), up: h}
  end

  defp from_polar(origin, %{range: r, radians: theta, up: h}, axes),
    do: CardThreshold.resolve([r * :math.sin(theta), r * :math.cos(theta), h], origin, axes)

  defp sacral_comparison(chart) do
    read = fn degrees ->
      degrees
      |> EmbodiedRegarding.read("nearPlane", nil, chart)
      |> Map.take(~w(degrees axis seat sacral eye eyeBar light camera))
    end

    neutral = read.(0)
    turned = read.(12)

    %{
      neutral: neutral,
      turned: turned,
      eye_travel: norm(sub(turned["eye"]["origin"], neutral["eye"]["origin"])),
      source: "EmbodiedRegarding.read/4 · nearPlane · detached Sacral PRETENDING"
    }
  end

  defp authored(tuple, cards) do
    draft = FurnishingSurface.read(cards)
    preview = tuple.reseating_purchase.prepared

    %{
      turn: tuple.state.turn,
      current_draft: draft_addresses(draft["authoredMarks"], preview),
      retained: retained_addresses(cards, tuple),
      phase_reference:
        "Authored order is a grapheme ledger. A survey or Road station needs its own signed binding."
    }
  end

  defp draft_addresses(%{"marks" => marks, "source" => %{} = source} = ledger, preview) do
    %{
      phase: "authored owner-local draft",
      pocket: get_in(ledger, ["region", "pocket"]),
      adjacency_count: max(0, length(marks) - 1),
      file: file(source["descriptor"]),
      term: ledger["revision"],
      addresses: addresses(marks, nil, nil),
      head_view:
        Map.take(preview, [:origin, :direction, :eye_target, :bearing, :body_to_head_viewpoint]),
      budget: preview.budget,
      filed_purchase: nil
    }
  end

  defp draft_addresses(_, _), do: nil

  defp retained_addresses(cards, tuple) do
    with %{binding: binding, marks: marks, turn: turn} <- SameMaterialSource.read(cards),
         %{} = filed <- tuple.reseating_purchase.acquired do
      receipt = turn["reciprocalSuccession"]
      head = receipt["authoredHead"]
      borders = tuple.cage_ray.road

      %{
        phase: "retained owner-local occurrence",
        adjacency_count: max(0, length(marks) - 1),
        turn: binding.turn,
        predecessor: binding.predecessor,
        pocket: binding.pocket,
        where: binding.address,
        file: file(binding.file),
        term: binding.term,
        addresses: addresses(marks, head, filed.section.head),
        road: Map.take(borders, [:shape, :geometry, :material_debit, :oag_arrival]),
        head: filed.section.head,
        tail: filed.section.tail,
        receiving: filed.section.receiver,
        writing: filed.writing,
        signed_angle: filed.section.signed_degrees,
        angle_source: filed.section.source,
        return_angle: filed.section.reversed_degrees,
        locked_bearing: filed.locked_bearing,
        stringing: filed.budget.stringing,
        chaining: filed.budget.chaining,
        reciprocal_debit: filed.debit_on_reciprocal_read
      }
    else
      _ -> nil
    end
  end

  defp addresses(marks, head, geometry) do
    count = length(marks)

    for %{"address" => address, "identity" => identity} = mark <- marks do
      bound = head && head["identity"] == identity && head["address"] == address

      %{
        address: address,
        predecessor: if(address > 1, do: address - 1),
        successor: if(address < count, do: address + 1),
        glyph: mark["mark"],
        identity: identity,
        authored_head: bound == true,
        position: if(bound, do: geometry.point),
        position_source: if(bound, do: geometry.source),
        transverse_letter_orientation: nil
      }
    end
  end

  defp file(nil), do: nil
  defp file(file), do: Map.take(file, ~w(id revision label))
end
