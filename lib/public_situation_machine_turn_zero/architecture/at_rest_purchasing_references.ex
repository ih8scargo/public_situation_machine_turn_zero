defmodule PublicSituationMachineTurnZero.Architecture.AtRestPurchasingReferences do
  @moduledoc "Prepared native Folding, Machine Wrist and support readbacks for the existing Purchasing surfaces."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCenterThrough,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    NeedleMixingRegarding,
    ResponsiveApproach,
    ResoundingReadiness,
    TraversalingPurchase,
    VolumetricStanding,
    WorkshopNeedleCollar
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [cross: 2, dot: 2, sub: 2, unit: 1]

  def local(cards, chart) do
    needle = NeedleMixingRegarding.read(cards, chart)
    %{active_fitment: workshop} = WorkshopNeedleCollar.read(cards, chart, needle)
    [_, upper] = workshop.cloth_elevation_trials
    support = workshop.conjoint_investigation.support

    %{
      structural_five: AtRestCenterThrough.fifth_endpoint_comparison(chart),
      up_one: %{
        source: "Computatorium.measures/0 and Computatorium.axes/0",
        extent: Computatorium.measures().cob_up,
        direction: ClaspedSections.vector(Computatorium.axes().up, chart),
        elected_five: nil
      },
      machine_wrist: machine_wrist(chart),
      cushion: %{
        point: support.point,
        projected_support: support.projected_support,
        margin: support.support_minimum,
        inside_projected_support: support.inside_projected_support,
        pivot: workshop.support_phases,
        loaded_contact: nil
      },
      upper_rail: upper
    }
  end

  def staged(cards, %{paired_cob: %{ft: ft, tf: tf}, chart: chart}) do
    native = local(cards, chart)
    fixed = TraversalingPurchase.medium()
    state = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    origin = fixed["groundward"]
    point = &CardRelationings.point(&1, chart)
    plan = ResponsiveApproach.fixed_gallery_plan(state, origin)
    [x, y, z] = origin

    doors =
      for %{presented: [dx, dz]} = door <- plan.doors do
        Map.put(door, :plot, point.([x + dx, y, z + dz]))
      end

    Map.merge(native, %{
      facing: %{
        ft: face(ft),
        tf: face(tf),
        signed_normal_dot: dot(normal(ft.opening), normal(tf.opening)),
        selected_fold: nil,
        occupied_incidence: nil
      },
      recupping: ResoundingReadiness.twist(cards),
      gallery:
        Map.merge(plan, %{
          origin: point.(origin),
          stanchion: Enum.map([origin, fixed["seat"]], point),
          doors: doors
        })
    })
  end

  def staged(_, _), do: nil

  defp face(owner) do
    %{
      role: owner.role,
      phase: owner.phase,
      turn: owner.turn,
      opening: owner.opening,
      normal: normal(owner.opening),
      elected_up_one_origin: nil
    }
  end

  defp normal([a, b, _, d]), do: unit(cross(sub(b, a), sub(d, a)))

  defp machine_wrist(chart) do
    axial = VolumetricStanding.registration()["axial"]
    point = &CardRelationings.point(&1, chart)

    %{
      office: "Machine Cylinder standing OUT FROM LAWFUL QUADRANGLING MENTING CUBICAL",
      reference_source: axial["source"],
      square_axle: Enum.map(axial["stock"], point),
      table_normal: ClaspedSections.vector(axial["tableNormal"], chart),
      lower_cylinder_door: ResponsiveApproach.source()["cylinder"]["source"],
      supported_cylinder_axis: nil,
      root_span: nil,
      finite_receiving_frame: nil
    }
  end
end
