defmodule PublicSituationMachineTurnZero.Architecture.AtRestSeamAccounts do
  @moduledoc "Two signed seam readbacks of an authorized furnishing and its independent receiver."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestAxleSection,
    AtRestRegarding,
    AtRestTableGauge,
    CardRelationings,
    Computatorium,
    DirectedHarbor,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  def read(registration, optics, stopping \\ nil)

  def read(
        %{reseating: %{issuing: author, receiving: %{facing: wall}}} = registration,
        optics,
        stopping
      ) do
    %{id: receipt, issuing: a, receiving: b} = registration

    with %{projection: %{}} <- a,
         %{projection: %{}} <- b,
         %{kind: _, boundary: _} <- registration.purchase,
         true <- a.frame != b.frame and wall.frame == b.frame do
      approved = author.accounts.selected_j06
      occurrence = DirectedHarbor.seal({author.source, author.revision, a.turn, a.phase})

      %{
        occurrence: occurrence,
        hailing_reference: receipt,
        disposition: "Hailing received · prepared seam comparison",
        stopping: stopping,
        reconciliation: nil,
        originating_appointments: author.appointments,
        authored_what_for: nil,
        nil_reasons: %{
          acceptance:
            "Finite entry, actual PINNING support and the accepted signed interval are required before accounting a transfer.",
          authored_what_for:
            "A source-bound Human appointment is required in this receiving occurrence.",
          bobbining:
            "Historical BOBBINING requires a signed association to this originating Line and receiving TERM.",
          human_importance: "Human election supplies importance and tone when furnished."
        },
        condition: author.condition,
        accounting: %{
          authored_range: author.extent,
          selected_j06: %{interval: approved.bounds, unit: "u of J06 reservation"},
          stringing: author.accounts.stringing,
          developed_chaining: author.accounts.chaining,
          bobbining: nil,
          human_importance: nil,
          purchase: nil,
          material_debit: nil
        },
        seams: [
          %{
            office: "Near Monitor S-E-A-M",
            source: "ProjectioningManifold.reliable/0",
            issuing: monitor(a, author.file, occurrence),
            receiving: monitor(b, wall.file, occurrence),
            accepted_interval: nil
          },
          %{
            office: "OVER ACROSS Table S-E-A-M through FIVE",
            source: "ReciprocalOptics.local/2 · each independent ROOMING Table",
            issuing: table(a, author.file, occurrence),
            receiving: table(b, wall.file, occurrence),
            finite_receiving: wall.through.aperture.through_along,
            common_forward_light: optics && optics.same_forward_address,
            accepted_interval: nil
          }
        ],
        new_occupancy: 0,
        material_receipt: nil,
        actual_tail_pinning: nil,
        tone: nil
      }
    else
      _ -> nil
    end
  end

  def read(_, _, _), do: nil

  @doc "Read current local operands without promoting a prepared reference or an archived receipt."
  def local_roots(chart, turn, restep, receiver) when chart in ["A", "B"] do
    {phase, local} = local_occurrence(chart, turn, restep)
    aperture = matched_receiver(receiver, local, chart, phase, turn)
    axle = AtRestAxleSection.read()

    %{
      mounting: %{
        disposition: "GENUINELY YELLOW",
        required:
          "Signed B-owned upright joint, supported center path and named finite Groundward faces.",
        axle_origin: CardRelationings.point(axle.origin, chart),
        axle_width: axle.width,
        bore_width: axle.bore
      },
      center_and_up: center_and_up(chart, axle),
      optics: %{
        disposition: "GENUINELY YELLOW",
        local_plane: aperture,
        common_forward_light: nil,
        required:
          "Same-occurrence Glass-centered Regard and independent following Light through finite stock."
      },
      road_and_gauge: %{
        disposition: "GENUINELY YELLOW",
        local_road_registered: registered_road?(local),
        gauge: AtRestTableGauge.gauge().source,
        realized_arrival: nil,
        required: "Signed Road-to-A04 transform, elected station and finite Scissoring support."
      },
      receiving: %{
        disposition: "GENUINELY YELLOW",
        local_occurrence: phase,
        accepted_interval: nil,
        material_action: "LAWFULLY NIL in this read",
        required: "Supported WIDTH, finite common receiving and elected local material PINNING."
      }
    }
  end

  defp local_occurrence(_, turn, %{acquired: %{turn: turn} = receipt}),
    do: {"retained receipt", receipt}

  defp local_occurrence("A", turn, %{prepared: %{preceding: turn} = prepared}),
    do: {"prepared", prepared}

  defp local_occurrence(_, _, _), do: {"unelected", nil}

  defp registered_road?(%{reservation: %{"registration" => digest}})
       when is_binary(digest) and byte_size(digest) == 64,
       do: match?({:ok, _}, Base.decode16(digest, case: :lower))

  defp registered_road?(_), do: false

  defp matched_receiver(
         %{chart: chart, identity: identity, phase: receiver_phase},
         %{pocket: pocket, address: address, draft_revision: revision} = local,
         chart,
         phase,
         turn
       ) do
    with %{pocket: ^pocket, address: ^address, draft_revision: ^revision} <- identity do
      case {phase, receiver_phase, identity} do
        {"prepared", "prepared", %{preceding: ^turn}} ->
          "current prepared plane"

        {"retained receipt", "acquired", %{turn: ^turn, material: material}}
        when is_binary(material) ->
          if local[:material] == material, do: "retained local receipt plane"

        _ ->
          nil
      end
    else
      _ -> nil
    end
  end

  defp matched_receiver(_, _, _, _, _), do: nil

  defp center_and_up(chart, axle) do
    table = AtRestTableGauge.table()
    sign = &CardRelationings.point(&1, chart)
    structural = sign.(table.structural_table)
    finished = sign.(table.finished_table)
    native_up = Computatorium.axes().up
    up = sub(sign.(native_up), sign.([0, 0, 0]))
    cob = add(structural, scale(up, Computatorium.measures().cob_up))

    crossings =
      for %{id: id, signed: corners} <- AtRestRegarding.standings(chart), into: %{} do
        forward_inside =
          case ProjectioningManifold.incidence(corners, finished, up) do
            %{inside: true, parameter: parameter} when parameter > 0 -> true
            _ -> false
          end

        {id, forward_inside}
      end

    [left, _, front] = hd(axle.axle)
    [right, _, back] = List.last(axle.axle)
    [_, level, _] = axle.origin

    lower_axle_order =
      Enum.map(
        [
          [left, level, front],
          [right, level, front],
          [right, level, back],
          [left, level, back]
        ],
        sign
      )

    %{
      disposition: "REGISTERED comparison · operative bridge GENUINELY YELLOW",
      structural_center: structural,
      finished_center: finished,
      signed_up: up,
      cob_up_one: cob,
      cob_above_finished: norm(sub(cob, finished)),
      lower_axle_order: lower_axle_order,
      up_axle_order: Enum.reverse(lower_axle_order),
      pure_up_forward_inside: crossings,
      required: "Oriented opening and signed embodied-to-axial transform."
    }
  end

  defp monitor(side, file, occurrence) do
    native = ProjectioningManifold.reliable()
    [from, toward] = native["seam"]
    sign = &CardRelationings.point(&1, side.chart)

    side
    |> account(file, occurrence)
    |> Map.merge(%{
      interval: [sign.(from), sign.(toward)],
      direction: unit(sub(sign.(toward), sign.(from)))
    })
  end

  defp table(side, file, occurrence) do
    table = side.projection
    sign = &CardRelationings.point(&1, side.chart)

    side
    |> account(file, occurrence)
    |> Map.merge(%{
      pivot: sign.(table.pivot),
      degrees: table.degrees,
      boundary: Enum.map(table.path, sign),
      direction: unit(sub(sign.(side.plane["center"]), sign.(side.here)))
    })
  end

  defp account(side, file, occurrence) do
    %{
      reference: DirectedHarbor.seal({occurrence, side.source, side.frame, side.phase}),
      local_file: Map.take(file, ~w(id revision)),
      turn: side.turn,
      phase: side.phase,
      chart: side.chart,
      address: side.address
    }
  end
end
