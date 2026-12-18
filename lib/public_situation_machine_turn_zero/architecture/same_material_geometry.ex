defmodule PublicSituationMachineTurnZero.Architecture.SameMaterialGeometry do
  @moduledoc "Read the seated references and both directed Collar lines without installing a contact."
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestWedgingNeedle,
    CardRelationings,
    ClaspedSections,
    CollarRegistration,
    Computatorium,
    FirstXtLineage,
    NeedleMixingRegarding,
    NinthPerch,
    ProjectioningManifold,
    TheatreStanding,
    TraversalingPurchase,
    WorkshopNeedleCollar
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  def mount(cards, chart) when chart in ~w(A B) do
    n = NeedleMixingRegarding.read(cards, "A")
    workshop = WorkshopNeedleCollar.read(cards, "A", n)
    fit = workshop.active_fitment
    purchasing = workshop.purchasing
    trial = fit.conjoint_investigation.support
    faces = List.last(fit.support_sections).faces
    cushion = Enum.find(faces, &(&1.name == :cushion)).native
    [[_, pan_height, _], _] = fit.retained_cushion
    # The opposing boundary is the lower face of the same prepared stock.
    pan = cushion |> Enum.reverse() |> Enum.map(fn [x, _, z] -> [x, pan_height, z] end)
    optics = NinthPerch.read().optics
    wedge = AtRestWedgingNeedle.wedge()
    sacral = List.last(trial.grounding_line)
    current = TheatreStanding.current_turn(cards)
    point = &CardRelationings.point(&1, chart)

    %{
      chart: chart,
      turn: n.origin.turn,
      zero_one: Enum.map(Computatorium.native_world()["fixed"]["zero_one"], point),
      wedge: wedge,
      counts: purchasing.plan.counts,
      quarter_controls:
        Map.take(purchasing.course, [
          :minimum_signed_advance,
          :corner_minimum,
          :reservation_control
        ]),
      table: purchasing.reservations,
      seat:
        Map.take(workshop.cushion, [
          :seat_taken,
          :occupied_travel,
          :transmission_ratio,
          :actual_transmission
        ]),
      xt: %{first: workshop.xt.first, second: Map.take(workshop.xt.second, [:source, :mounted])},
      hinge_delta: CardRelationings.continuing()["wedging"]["hingeDelta"],
      bar: Map.take(n.bar, [:source, :seated, :signed_axis, :held, :free, :mounted_joint]),
      tongue_miss: n.cushion.plan_separation,
      phases: fit.support_phases,
      cushion_phases: FirstXtLineage.cushion_phases(cards),
      central_needle: %{
        center_appointment: "THE NEEDLE STANDS THROUGH THE CENTER",
        trial_spans:
          Enum.map(fit.candidates ++ [fit.conjoint_investigation.trial], fn trial ->
            %{axis: axis, ends: ends, length: whole} = trial.stock
            half = whole / 2
            signed_axis = ClaspedSections.vector(axis, chart)

            %{
              name: trial.name,
              whole: whole,
              half: half,
              endpoints: Enum.map(ends, point),
              signed_axis: signed_axis,
              signed_half_offsets: [scale(signed_axis, -half), scale(signed_axis, half)]
            }
          end),
        fitted_center: nil
      },
      trial: trial,
      faces: faces,
      sacral: point.(sacral),
      ray: ray(optics.eye, sacral, wedge.monitor, chart),
      light: ray(optics.aimed_light, sacral, wedge.monitor, chart),
      collar:
        current &&
          collar(TraversalingPurchase.course(cards)["turns"], current, {cushion, pan}, chart),
      mounted: n.cushion.fitted_support
    }
  end

  defp ray(%{from: from, toward: toward, through: through}, sacral, monitor, chart) do
    direction = unit(sub(toward, from))
    offset = sub(sacral, from)
    along = dot(offset, direction)

    %{
      origin: CardRelationings.point(from, chart),
      direction: ClaspedSections.vector(direction, chart),
      native: [from, toward],
      aperture: through,
      monitor: ProjectioningManifold.incidence(monitor, from, direction),
      sacral_along: along,
      sacral_line_distance: norm(sub(offset, scale(direction, along)))
    }
  end

  defp collar(turns, turn, {cushion, pan}, chart) do
    with %{"openedAt" => opening, "xtTowardYt" => first, "ytTowardYt" => last} = lines <-
           CollarRegistration.acquired(turns, turn, chart),
         %{"plane" => %{"basis" => [xt, yt, normal]}} <-
           Enum.find(turns, &(&1["index"] == opening)) do
      axis = ClaspedSections.vector(yt, chart)
      # This is the original local trial only. A chart change is not a second Cushion.
      point = &CardRelationings.point(&1, chart)
      upper = Enum.map(cushion, point)
      lower = Enum.map(pan, point)

      %{
        opening: opening,
        current: turn["index"],
        pocket: turn["aperture"],
        address: turn["address"],
        polygon: Enum.map(turn["plane"]["corners"], &CardRelationings.point(&1, chart)),
        xt: lines["xtToXt"],
        axis: axis,
        normal: ClaspedSections.vector(normal, chart),
        across: ClaspedSections.vector(xt, chart),
        separation: norm(sub(hd(last), hd(first))),
        here: directed(first, axis, upper, lower, chart),
        there: directed(last, axis, upper, lower, chart)
      }
    end
  end

  defp directed([from, toward] = line, axis, upper, lower, chart) do
    delta = sub(toward, from)
    cushion = trial(upper, from, toward, delta)
    pan = trial(lower, from, toward, delta)

    interval =
      if cushion.segment_hit and pan.segment_hit do
        Enum.sort([cushion.forward.parameter, pan.forward.parameter])
      end

    %{
      line: line,
      native: Enum.map(line, &CardRelationings.native_point(&1, chart)),
      axis_error: norm(sub(unit(delta), axis)),
      forward_trial: cushion.forward,
      reverse_trial: cushion.reverse,
      trial_segment_hit: cushion.segment_hit,
      inverse_error: cushion.inverse_error,
      prepared_stock: %{
        source: "SeatEqualization.read/1#/airCourse/cushionTrial",
        cushion: cushion,
        pan_interface: pan,
        interval: interval
      },
      contact: nil
    }
  end

  defp trial(face, from, toward, delta) do
    forward = ProjectioningManifold.incidence(face, from, delta)
    reverse = ProjectioningManifold.incidence(face, toward, scale(delta, -1))

    %{
      forward: forward,
      reverse: reverse,
      segment_hit:
        forward != nil and forward.inside and forward.parameter >= 0 and forward.parameter <= 1,
      inverse_error: if(forward && reverse, do: norm(sub(forward.point, reverse.point)))
    }
  end
end
