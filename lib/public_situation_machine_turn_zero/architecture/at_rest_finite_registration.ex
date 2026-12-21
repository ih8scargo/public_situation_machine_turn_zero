defmodule PublicSituationMachineTurnZero.Architecture.AtRestFiniteRegistration do
  @moduledoc "The owner-local sacral and reciprocal accounting read of an existing saved Pocketing."

  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    FurnishingSurface,
    HeadTailRegistration,
    OperativeStringing,
    TheatreMotor
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  def sacral(opening, %{conjoint_zero: zero, workshop_fitment: workshop, route: route}) do
    lower = zero.lower
    [mouth, sacrum, ground] = lower.through_sacral
    %{left_hip: left, right_hip: right} = lower.bodily
    native = &CardRelationings.native_point(&1, opening.chart)
    support = get_in(workshop, [:active_fitment, :conjoint_investigation, :support])

    %{
      office: lower.office,
      source: lower.source,
      frame: opening.frame,
      file: opening.file,
      folder_path: opening.folder_path,
      saved_revision: opening.saved_revision,
      chart: opening.chart,
      phase: opening.seventh.phase,
      left_hip: signed(left, native),
      right_hip: signed(right, native),
      sacral: signed(sacrum, native),
      groundward: signed(ground, native),
      groundward_extent: norm(sub(ground, sacrum)),
      voicing_mouth: signed(mouth, native),
      regarding_eye: signed(zero.upper.native_eye, native),
      prepared_bearing: zero.upper.pretend.degrees,
      support: support && Map.take(support, [:source, :support_minimum, :support_edge_margins]),
      originating_pinning: lower.originating_pinning,
      prepared_tunneling: prepared_tunneling(route.tunnel, opening),
      common_tunneling: nil,
      acquired_landing: nil
    }
  end

  defp prepared_tunneling(%{entry: %{source: from}, exit: %{source: toward}} = tunnel, opening) do
    if from == opening.here.source and toward == opening.two.source do
      Map.take(tunnel, [
        :source,
        :chart,
        :comparisons_chart,
        :room,
        :entry,
        :exit,
        :through,
        :occupied
      ])
    end
  end

  defp prepared_tunneling(_, _), do: nil

  @doc "Read the developed length reserved by the signed Road interval and its normalized fraction."
  def road_extent(
        %{
          "registration" => registration,
          "developed" => developed,
          "interval" => [a, b] = interval
        } = road
      )
      when is_binary(registration) and is_number(developed) and developed > 0 and
             is_number(a) and is_number(b) and 0 <= a and a <= b and b <= developed do
    reserved = b - a

    %{
      registration: registration,
      interval: interval,
      returning: [b, a],
      developed: developed,
      reserved: reserved,
      remaining: developed - reserved,
      fraction: reserved / developed,
      source_fraction: road["fraction"]
    }
  end

  def road_extent(_), do: nil

  def ledger(cards, opening, [first, second] = order) when first != second do
    references = %{"one" => opening.here, "two" => opening.two}

    with {:ok, from} <- Map.fetch(references, first),
         {:ok, toward} <- Map.fetch(references, second),
         proposal = FurnishingSurface.ordinary_proposal(cards),
         %{"registration" => registration} = road <-
           FurnishingSurface.road_registration(proposal),
         %{} = extent <- road_extent(road),
         true <- opening.road.registration == registration do
      head_tail = HeadTailRegistration.read(proposal, road, nil)
      draft = FurnishingSurface.read(cards)["draftSource"]
      accounts = OperativeStringing.read(proposal, road, head_tail, draft)
      counterpart = if opening.chart == "A", do: "B", else: "A"
      direction = if first == "one", do: "forward", else: "reverse"
      interval = if direction == "forward", do: extent.interval, else: extent.returning
      condition = TheatreMotor.stationary_rule(cards)

      %{
        holding: opening.holding,
        file: opening.file,
        folder_path: opening.folder_path,
        frame: opening.frame,
        saved_revision: opening.saved_revision,
        authored_revision: proposal["draftDigest"],
        predecessor: accounts["preceding"],
        turn: opening.turn,
        receiver: opening.reference,
        order: order,
        balances: %{
          opening.chart => balance(opening.chart, opening.chart, from, toward, interval),
          counterpart => balance(opening.chart, counterpart, from, toward, interval)
        },
        semantic: %{file: opening.file, authored_revision: proposal["draftDigest"]},
        human_importance: nil,
        condition:
          condition &&
            Map.take(
              condition,
              ~w(station source count if branch then status result revision antecedent)
            ),
        stringing: accounts["stringing"],
        chaining: %{
          source: accounts["chaining"]["source"],
          registration: registration,
          developed_available: extent.developed,
          developed_reserved: extent.reserved,
          developed_remaining: extent.remaining,
          fraction: extent.fraction,
          unit: "u"
        },
        direction: direction,
        authority: "Read current saved ONE and TWO through the native Filing and authored Line",
        new_occupancy: opening.new_occupancy,
        receipt: opening.material_receipt
      }
    else
      _ -> nil
    end
  end

  def ledger(_, _, _), do: nil

  defp signed(point, native), do: %{signed: point, native: native.(point)}

  defp balance(source, chart, from, toward, interval) do
    read = fn ref ->
      native = CardRelationings.native_point(ref.point, source)
      Map.put(ref, :point, CardRelationings.point(native, chart))
    end

    %{from: read.(from), toward: read.(toward), signed_developed_interval: interval}
  end
end
