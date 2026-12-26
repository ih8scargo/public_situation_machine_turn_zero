defmodule PublicSituationMachineTurnZero.Architecture.AtRestStagedAdvance do
  @moduledoc "Three native Pinning comparisons with their reciprocal Return in the current prepared reader."

  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    AtRestBodilySection,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    HelicalNext,
    ProjectioningLaw,
    SeventhReference,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  def local(cards, prepared, chart) do
    read(chart)
    |> Map.put(
      :current,
      Map.take(prepared, [:scope, :file, :term, :turn, :phase, :pocket, :address])
    )
    |> Map.put(:retained_tail, retained_tail(cards, prepared.retained, chart))
  end

  def harbor(
        %{chart: chart, registration: registration, path: path, turn: turn, paired_cob: pair},
        %{receiving: receiving},
        receipt,
        local_term
      )
      when chart in ~w(A B) do
    ft = pair && regarding(pair.ft, "W FROM HERE")
    tf = pair && regarding(pair.tf, "M FROM approaching Standing")

    read(chart)
    |> Map.put(:current, %{
      registration: registration,
      term: if(receiving.files.prepared, do: local_term),
      source_term: path.term,
      source_file: path.file,
      source_turn: pair && pair.ft.turn,
      turn: turn,
      phase: "accepted CENTER · prepared",
      scope: Map.take(receiving, [:owner_scope, :folder, :holding, :occurrence]),
      own_groundward: receiving.grounded_here.center,
      file: receiving.files.prepared
    })
    |> Map.put(:regarding, %{furnishing: ft, approaching: tf, finite_receiver: nil})
    |> Map.put(:retained_tail, offered_tail(receipt, pair, path, chart))
  end

  def harbor(_, _, _, _), do: nil

  defp read(chart) do
    native = AtRestBodilySection.pinning()
    point = &CardRelationings.point(&1, chart)
    up = Computatorium.axes().up
    axis = ClaspedSections.vector(up, chart)
    [_, table_height, _] = Computatorium.registration().optics.finished_table
    base_height = Enum.max(Enum.map(native.face, &dot(&1, up)))
    held_tail = Enum.map(native.there, point)

    stages =
      for {offset, index} <- Enum.with_index(native.stations) do
        displacement = scale(up, offset)
        corners = Enum.map(native.face, &point.(add(&1, displacement)))
        reverse = ClaspedSections.vector(scale(displacement, -1), chart)
        inverse = Enum.zip_with(corners, native.face, &norm(sub(add(&1, reverse), point.(&2))))

        %{
          index: index,
          comparative_station: index + 24,
          extent: offset,
          reference_height: Float.round(base_height + offset, 10),
          corners: corners,
          inverse_displacement: reverse,
          inverse_residual: Enum.max(inverse),
          tail: held_tail
        }
      end

    %{
      source: "AtRestBodilySection.pinning/0 · unmounted face and finished Table comparison",
      office: "Three straight PRETEND advances · Tail held",
      chart: chart,
      axis: axis,
      signed_face_normal: ClaspedSections.vector(native.normal, chart),
      finished_height: table_height,
      advance: Enum.at(native.stations, 1),
      total: List.last(native.stations),
      stages: stages,
      return_order: Enum.map(Enum.reverse(stages), & &1.index),
      reference_tail: %{endpoints: held_tail, office: "filed Pinning comparison"},
      working_chord: %{
        from: point.(List.last(native.translated)),
        toward: hd(held_tail),
        extent: native.chord,
        source: "AtRestBodilySection.pinning/0 · working W to prepared CENTER"
      },
      verse: boundaries(chart),
      helix: helix(chart),
      supported_receiver: nil,
      eligible_restep: nil
    }
  end

  defp boundaries(chart) do
    law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})
    u13 = law.u13
    [_for, four] = SeventhReference.inscription_references()
    count = four["letters"]
    middle = div(count, 2)

    %{
      source: four["source"],
      here: %{office: "FOR HERE · own Groundward", boundaries: Enum.to_list(0..middle)},
      across: %{office: "OVER ACROSS TOWARD NEXT", boundaries: Enum.to_list(middle..count)},
      shared_boundary: middle,
      extent_correspondence: law.extent_correspondence,
      u13: %{
        id: u13.id,
        normalized_center: u13.normalized_center,
        workshop_center: u13.charts[chart].center,
        zeroeth: u13.charts[chart].zeroeth,
        tines: u13.charts[chart].tines,
        mounted_return: u13.actual_return,
        maximum_projectioning_height: u13.maximum_projectioning_height
      },
      pretend_opening: Map.take(law.opening, [:address, :registered_boundary]),
      selected_next: nil
    }
  end

  defp helix(chart) do
    native = HelicalNext.reference()
    signed = HelicalNext.regarding(native, chart)

    %{
      source: signed.source,
      seat: signed.fixed_seat,
      eye: signed.fixed_eye,
      pitch: signed.next_pitch,
      radius: signed.radius,
      step: signed.station_step,
      stations: Enum.map(signed.stations, &Map.take(&1, [:index, :point, :degrees, :basis])),
      inverse_residual:
        Enum.zip_with(native.stations, signed.stations, fn from, toward ->
          norm(sub(from.point, toward.point.inverse))
        end)
        |> Enum.max(),
      terminal_binding: nil
    }
  end

  defp retained_tail(cards, %{turn: index, term: term, file: file}, chart) do
    with %{"index" => ^index, "reciprocalSuccession" => %{"revision" => ^term}} = turn <-
           TheatreStanding.current_turn(cards),
         %{current: %{tail: tail}, pin: pin} <- AcquiredTail.course(cards, turn, chart) do
      %{
        source: "AcquiredTail.course/3",
        file: file,
        term: term,
        turn: index,
        pin: pin,
        point: tail
      }
    else
      _ -> nil
    end
  end

  defp retained_tail(_, _, _), do: nil

  defp offered_tail(%{issuing_tail_in_b: [_ | _] = tip}, %{ft: %{turn: turn}}, path, chart) do
    %{
      source: "ReceivedHailing · disclosed issuing Tail",
      file: path.file,
      term: path.term,
      turn: turn,
      point: tip |> CardRelationings.native_point("B") |> CardRelationings.point(chart)
    }
  end

  defp offered_tail(_, _, _, _), do: nil

  defp regarding(%{opening: [a, b, _, d] = corners} = face, office) do
    %{
      office: office,
      source: face.provenance,
      role: face.role,
      turn: face.turn,
      phase: face.phase,
      corners: corners,
      normal: unit(cross(sub(b, a), sub(d, a)))
    }
  end
end
