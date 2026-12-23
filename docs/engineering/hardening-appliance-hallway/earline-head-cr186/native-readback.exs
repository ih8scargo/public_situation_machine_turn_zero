defmodule EarlineCR186Readback do
  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    EmbodiedRegarding,
    ProjectioningLaw,
    SameMaterialSource,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  def workshop do
    law = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})
    {:error, held} = ProjectioningLaw.require_integrated(law)

    charts =
      for chart <- ~w(A B) do
        {:ok, read} = ProjectioningLaw.workshop_projection(law, chart)
        true = abs(read.forward.parameter - 0.6) < 1.0e-9
        true = abs(read.reverse.parameter - 0.4) < 1.0e-9

        %{
          chart: chart,
          center: read.center,
          forward: read.forward.parameter,
          reverse: read.reverse.parameter
        }
      end

    [a, b] = charts
    true = same?(a.center, CardRelationings.native_point(b.center, "B"))
    %{charts: charts, whole_law_held: held}
  end

  def source(cards) do
    %{binding: binding, turn: turn} = SameMaterialSource.read(cards)

    %{
      material: binding.material,
      path: binding.road["registration"],
      bearing: turn["bearing"],
      file: binding.file,
      folder: binding.folder,
      term: binding.term,
      pin: turn["succession"]["pin"]
    }
  end

  def staging(cards, pending, turn) do
    prior = TheatreStanding.current_turn(cards)
    pin = prior && get_in(prior, ["succession", "pin"])
    frame = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
    %{"headComputation" => %{} = head, "preparedReceiver" => receiver} = pending
    true = is_map(head) and not is_nil(receiver)

    %{
      turn: turn,
      acquired_pin_present: not is_nil(pin),
      camera: frame["camera"],
      workshop: workshop(),
      receiver_prepared: true
    }
  end

  def hailing(entry) do
    %{"A" => a, "B" => b} = entry.projected_hailing.charts
    true = CardRelationings.point(a.own_two, "B") == b.own_two
    true = Enum.map(a.receiving_screen, &CardRelationings.point(&1, "B")) == b.receiving_screen
    true = entry.preparation.receiver.origin == b.own_two
    true = entry.finite_following.common_forward_point == nil
    [a_screen, b_screen] = [a.receiving_screen, b.receiving_screen]

    six =
      for {chart, receiver} <- [{"A", a_screen}, {"B", b_screen}] do
        [rail | _] = CardMotor.face(6, "A")["paths"]
        directed_rail = Enum.map(rail, &CardRelationings.point(&1, chart))
        {:ok, reading} = ProjectioningLaw.six_local_projection(directed_rail, receiver, chart)

        %{
          chart: chart,
          point: reading.hit.point,
          parameter: reading.hit.parameter,
          signed: reading.hit.signed,
          clearance: reading.radial_clearance
        }
      end

    [here, across] = six
    true = abs(here.parameter + across.parameter - 1) < 1.0e-9
    true = abs(here.signed + across.signed) < 1.0e-9
    true = same?(here.point, CardRelationings.native_point(across.point, "B"))

    %{
      issuing_turn: entry.issuing,
      receiving_turn: entry.receiving,
      here_reference: entry.preparation.here.point,
      own_two: a.own_two,
      ward: entry.selectioning.selected_wedging.disposition,
      exact_chart_inverse: true,
      common_forward_point: nil,
      actual_hailing_tail_pin: entry.seam[:actual_tail_pinning],
      opening_prepared: map_size(entry.reseating) > 0,
      six_comparison: six
    }
  end

  defp same?(a, b), do: norm(sub(a, b)) < 1.0e-8
end
