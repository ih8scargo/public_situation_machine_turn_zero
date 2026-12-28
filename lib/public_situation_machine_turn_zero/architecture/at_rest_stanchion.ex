defmodule PublicSituationMachineTurnZero.Architecture.AtRestStanchion do
  @moduledoc "Read the same ordinary Horse Stanchion and XT TOWARD YT law from either owner's HERE."

  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    AtRestCenterThrough,
    AtRestFiveStations,
    AtRestTableGauge,
    AtRestWobblingSquare,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    CollarRegistration,
    ConstitutionalAlignment,
    DirectedHarbor,
    FirstXtLineage,
    FurnishingSurface,
    InscriptionResolution,
    ProjectioningLaw,
    ProjectioningLawU13,
    SameNeedleAssembly,
    TheatreStanding,
    ThereHereRegard,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  def read(nil, _cards, _restep, _chart), do: nil

  def read(ground, cards, restep, chart) do
    sign = &CardRelationings.point(&1, chart)
    seated = FirstXtLineage.issuing_origin(cards, ground.holding)

    %{
      apparatus: "Horse Stanchion and Aperture · common ordinary law",
      occurrence: ground.occurrence,
      reference: reference_line(chart),
      own_seat: if(seated, do: sign.(seated["seat"])),
      elected_door: get_in(ground, [:locative, :door]),
      acquired: acquired(ground, cards, chart),
      prepared: prepared(ground, cards, restep, chart),
      mounted_axis: nil,
      shared_aperture: nil,
      physical_pinnings: nil
    }
  end

  @doc "The fixed source line for the ordinary Horse Stanchion comparison."
  def reference_line(chart) do
    medium = TraversalingPurchase.medium()
    Enum.map([medium["groundward"], medium["seat"]], &CardRelationings.point(&1, chart))
  end

  @doc "Read the current Card's Horse Stanchion comparisons without electing any material receiver."
  def regard(%{chart: chart, card: card}, ground, cards, restep, detent, letter) do
    [foot, seat] = line = reference_line(chart)
    across = ClaspedSections.vector([1, 0, 0], chart)
    up = unit(sub(seat, foot))
    frame = %{origin: seat, basis: [across, up, cross(across, up)]}
    filed = ThereHereRegard.detent_reference(chart)
    native = AtRestWobblingSquare.particularizing_detent(chart)
    forward = Enum.map(filed.forward, &compare_point(&1, frame))
    letters = InscriptionResolution.letters()
    catalogue = ProjectioningLaw.catalogue(letters)

    %{
      chart: chart,
      card: card,
      source: "AtRestStanchion.reference_line/1 · TraversalingPurchase.medium/0",
      line: line,
      frame: frame,
      groundward: foot,
      owner_local: read(ground, cards, restep, chart),
      detent: %{
        source: filed.source,
        mark: filed.mark,
        addresses: filed.addresses,
        forward: forward,
        return: Enum.reverse(forward),
        tangents: filed.forward_tangents,
        inverse_tangents: filed.inverse_tangents,
        local_trial: native,
        locative: detent,
        mounted_receiver: nil
      },
      numerical: numerical_comparison(native, up, chart),
      cage: cage(letter, chart, frame),
      letters: Enum.map(letters, &Map.take(&1, ~w(id word letter index))),
      projectioning_center: projectioning_center(catalogue, letters, chart),
      table: table(chart, frame),
      material_effect: :none,
      refusal:
        "An actual transfer needs the same signed occurrence, finite receiver and mounted support."
    }
  end

  defp projectioning_center(catalogue, letters, chart) do
    extent = ProjectioningLaw.extent_correspondence(catalogue)

    with %{comparison: %{} = comparison} <- extent,
         %{charts: charts} = u13 <- ProjectioningLawU13.read(catalogue, letters) do
      signed = Map.fetch!(charts, chart)
      framing = AtRestFiveStations.prospective_framing(chart)

      stations =
        Enum.map(framing.rows, fn row ->
          Map.put(row, :letter_trial, 0.50 + (row.native_ordinate - 1.405) / 10)
        end)

      %{
        comparison: comparison,
        ordered_signed_measure: extent.ordered_signed_measure,
        required: extent.required,
        center: signed.center,
        cage_center: CardRelationings.point(u13.cage_center, chart),
        bearing: signed.zeroeth,
        tines: signed.tines,
        inverse_residual: signed.inverse_residual,
        actual_return: signed.mounting.actual_return,
        framing: %{source: framing.source, axis: framing.axis, rows: stations},
        regardings: Enum.map(Enum.filter(letters, &(&1["letter"] == "I")), & &1["id"])
      }
    else
      _ ->
        %{refusal: "The registered original U13 and 25 ordered Letter occurrences are required."}
    end
  end

  defp compare_point(point, frame) do
    coordinates = CardThreshold.chart(point, frame.origin, frame.basis)
    return = CardThreshold.resolve(coordinates, frame.origin, frame.basis)
    displacement = sub(point, frame.origin)

    %{
      point: point,
      coordinates: coordinates,
      bearing: if(norm(displacement) > 0, do: unit(displacement)),
      return: return,
      residual: norm(sub(return, point))
    }
  end

  defp numerical_comparison(detent, up, chart) do
    maximum = AtRestCenterThrough.maximum_offset(chart, up)
    neutral = CollarRegistration.neutral(TraversalingPurchase.medium()["seat"])
    collar = CollarRegistration.ordered_comparison(neutral, chart)
    remainder = maximum.conditional.extent
    signed_gap = collar["planeSeparation"]
    gap = abs(signed_gap)
    comparison = :math.sqrt(gap * gap + remainder * remainder)
    required = :math.sqrt(detent.toward_e * detent.toward_e - remainder * remainder)
    half_remainder = 0.50 - gap

    %{
      k: maximum.unit_remainder,
      scale: maximum.conditional.scale_reference,
      projected: maximum.conditional.components_at_45,
      remainder: remainder,
      ratio: remainder / detent.toward_e,
      signed_gap: signed_gap,
      finite_gap: collar["finiteParallel"]["segmentDistance"],
      up_normal_dot: dot(up, collar["collarNormal"]),
      conditional_result: comparison,
      difference: comparison - detent.toward_e,
      half_remainder: half_remainder,
      particularizing_reserve: 0.01,
      difference_from_reserve: 0.01 - half_remainder,
      fifth_endpoint_reference: AtRestCenterThrough.fifth_endpoint_comparison(chart),
      diagnostic_horizontal: required,
      diagnostic_difference: gap - required,
      shared_occurrence: nil
    }
  end

  defp cage(letter, chart, frame) do
    selected =
      case letter do
        nil -> InscriptionResolution.leading_cage()
        id when is_binary(id) -> InscriptionResolution.curved_cage(id)
        _ -> nil
      end

    case selected do
      %{"native" => native} ->
        point = &CardRelationings.point(&1, chart)
        vector = &ClaspedSections.vector(&1, chart)

        [from, toward] =
          Enum.map(["from", "toward"], fn end_name ->
            endpoint = native[end_name]

            %{
              address: endpoint["address"],
              origin: compare_point(point.(endpoint["origin"]), frame),
              basis: Enum.map(endpoint["basis"], vector)
            }
          end)

        [from_tangent | _] = from.basis
        [toward_tangent, _, toward_normal] = toward.basis
        alignment = min(1, max(-1, dot(from_tangent, toward_tangent)))

        %{
          office: Map.take(selected, ~w(source id word letter index)),
          endpoints: [from, toward],
          return: [toward.origin.point, from.origin.point],
          inverse_tangents: [scale(toward_tangent, -1), scale(from_tangent, -1)],
          opposite_normal: scale(toward_normal, -1),
          tangent_change_degrees: :math.acos(alignment) * 180 / :math.pi(),
          toes: Enum.map(~w(leadingToe trailingToe), &point.(native[&1])),
          recipient: nil
        }

      nil ->
        %{refusal: "Choose a filed Leaf of the ordered Letter Cage."}
    end
  end

  defp table(chart, frame) do
    table = AtRestFiveStations.table_frame(chart)
    gauge = AtRestTableGauge.gauge()

    rows =
      Enum.map(gauge.section, fn native ->
        point = CardRelationings.point(native, chart)
        [x, y, depth] = CardThreshold.chart(point, table.center, table.basis)
        radial = :math.sqrt(x * x + y * y)

        %{
          regard: compare_point(point, frame),
          table_local: [x, y, depth],
          radial: radial,
          rim_gap: radial - table.radius,
          azimuth: :math.atan2(y, x) * 180 / :math.pi(),
          table_return: CardThreshold.resolve([x, y, depth], table.center, table.basis)
        }
      end)

    %{
      frame: table,
      gauge_source: gauge.source,
      rows: rows,
      return: Enum.map(Enum.reverse(rows), & &1.regard.point),
      receiver: nil
    }
  end

  def prepared_source(
        %{turn: turn, folder: folder, files: %{prepared: %{status: "registered", file: file}}},
        %{
          prepared:
            %{
              preceding: turn,
              documented_source: %{"path" => path, "descriptor" => descriptor}
            } = prepared
        }
      ) do
    if file == DirectedHarbor.seal({:file_file, folder, path, descriptor}), do: prepared
  end

  def prepared_source(_, _), do: nil

  defp acquired(ground, cards, chart) do
    with %{
           turn: index,
           term: term,
           holding: holding,
           files: %{acquired: %{status: "registered"}}
         } <- ground,
         %{
           "index" => ^index,
           "ship" => ^holding,
           "reciprocalSuccession" => %{"revision" => ^term}
         } =
           current <- TheatreStanding.current_turn(cards),
         true <- AcquiredTail.valid?(cards, current),
         turns = TraversalingPurchase.course(cards)["turns"],
         %{"openedAt" => opening} = collar <- CollarRegistration.acquired(turns, current, chart),
         %{"plane" => %{"corners" => corners}} <- Enum.find(turns, &(&1["index"] == opening)) do
      signed = Enum.map(corners, &CardRelationings.point(&1, chart))
      phase = if opening == index, do: "acquired opening", else: "retained opening"

      with %{} = read <- line(collar, signed, index, term, phase, ground),
           do: Map.put(read, :opening_turn, opening)
    else
      _ -> nil
    end
  end

  defp prepared(ground, cards, restep, chart) do
    with %{draft_revision: term, preceding: turn, signed_corners: %{^chart => corners}} <-
           prepared_source(ground, restep),
         %{"draftDigest" => ^term, "from" => ^turn, "apertureOffice" => "new"} = proposal <-
           FurnishingSurface.ordinary_proposal(cards),
         %{} = collar <-
           CollarRegistration.prospective(
             proposal,
             ConstitutionalAlignment.read(cards, chart),
             chart
           ) do
      line(collar, corners, turn, term, "authored PRETEND", ground)
    else
      _ -> nil
    end
  end

  defp line(
         %{"xtTowardYt" => [xt, yt] = forward, "ytToXt" => [yt, xt] = back},
         corners,
         turn,
         term,
         phase,
         ground
       ) do
    %{
      occurrence: ground.occurrence,
      turn: turn,
      term: term,
      phase: phase,
      forward: forward,
      inverse: back,
      direction: sub(yt, xt),
      reverse_direction: sub(xt, yt),
      aperture: corners,
      local_incidence: SameNeedleAssembly.opening_incidence(forward, corners),
      inverse_incidence: SameNeedleAssembly.opening_incidence(back, corners)
    }
  end

  defp line(_, _, _, _, _, _), do: nil
end
