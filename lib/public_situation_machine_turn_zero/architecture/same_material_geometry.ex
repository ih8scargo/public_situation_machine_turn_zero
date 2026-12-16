defmodule PublicSituationMachineTurnZero.Architecture.SameMaterialGeometry do
  @moduledoc "Read the seated references and both directed Collar lines without installing a contact."
  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestWedgingNeedle,
    CardRelationings,
    ClaspedSections,
    CollarRegistration,
    Computatorium,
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
      trial: trial,
      faces: faces,
      sacral: point.(sacral),
      ray: ray(optics.eye, sacral, wedge.monitor, chart),
      light: ray(optics.aimed_light, sacral, wedge.monitor, chart),
      collar:
        current && collar(TraversalingPurchase.course(cards)["turns"], current, cushion, chart),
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

  defp collar(turns, turn, cushion, chart) do
    with %{"openedAt" => opening, "xtTowardYt" => first, "ytTowardYt" => last} = lines <-
           CollarRegistration.acquired(turns, turn, chart),
         %{"plane" => %{"basis" => [xt, yt, normal]}} <-
           Enum.find(turns, &(&1["index"] == opening)) do
      axis = ClaspedSections.vector(yt, chart)
      # This is the original local trial only. A chart change is not a second Cushion.
      face = Enum.map(cushion, &CardRelationings.point(&1, chart))

      %{
        opening: opening,
        current: turn["index"],
        polygon: Enum.map(turn["plane"]["corners"], &CardRelationings.point(&1, chart)),
        xt: lines["xtToXt"],
        axis: axis,
        normal: ClaspedSections.vector(normal, chart),
        across: ClaspedSections.vector(xt, chart),
        separation: norm(sub(hd(last), hd(first))),
        here: directed(first, axis, face, chart),
        there: directed(last, axis, face, chart)
      }
    end
  end

  defp directed([from, toward] = line, axis, face, chart) do
    delta = sub(toward, from)
    forward = ProjectioningManifold.incidence(face, from, delta)
    reverse = ProjectioningManifold.incidence(face, toward, scale(delta, -1))

    %{
      line: line,
      native: Enum.map(line, &CardRelationings.native_point(&1, chart)),
      axis_error: norm(sub(unit(delta), axis)),
      forward_trial: forward,
      reverse_trial: reverse,
      trial_segment_hit:
        forward != nil and forward.inside and forward.parameter >= 0 and forward.parameter <= 1,
      inverse_error: if(forward && reverse, do: norm(sub(forward.point, reverse.point))),
      contact: nil
    }
  end
end
