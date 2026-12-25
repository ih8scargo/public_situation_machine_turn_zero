defmodule PublicSituationMachineTurnZero.Architecture.AtRestPurchasingReferences do
  @moduledoc "Prepared native Folding, Machine Wrist and support readbacks for the existing Purchasing surfaces."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCenterThrough,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    NeedleMixingRegarding,
    ProjectioningManifold,
    ResponsiveApproach,
    ResoundingReadiness,
    TraversalingPurchase,
    VolumetricStanding,
    WorkshopNeedleCollar
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @epsilon 1.0e-9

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

  def staged(cards, %{paired_cob: %{ft: ft, tf: tf}, chart: chart, registration: registration}) do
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

    angular = prepared_angular(ft.opening, tf.opening, chart)

    Map.merge(native, %{
      facing: %{
        ft: face(ft),
        tf: face(tf),
        signed_normal_dot: angular.prepared.normal_dot,
        angular_relation: Map.put(angular, :registration, registration),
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

  @doc "Read the two ordered PRETEND faces in one signed chart without electing or moving either."
  def prepared_angular(ft, tf, chart) do
    from = center(ft)
    toward = center(tf)
    displacement = sub(toward, from)
    axis = ClaspedSections.vector(ProjectioningManifold.bearing_axis(), chart) |> unit()
    u = normal(ft)
    v = normal(tf)
    prepared_dot = dot(u, v)

    %{
      phase: "prepared FOR TF Electioning TOWARD FT",
      chart: chart,
      prepared: %{
        ft_center: from,
        tf_center: toward,
        separation: norm(displacement),
        center_line:
          if(norm(displacement) > @epsilon,
            do: ProjectioningManifold.incidence(tf, from, displacement)
          ),
        ft_normal_incidence: ProjectioningManifold.incidence(tf, from, u),
        normal_dot: prepared_dot,
        unsigned_degrees: unsigned_degrees(prepared_dot)
      },
      furnishing_comparison: %{
        phase: "conditional · FT normal only, TF retained",
        axis_source: "ProjectioningManifold.bearing_axis/0",
        axis: axis,
        ft_axis_component: dot(u, axis),
        tf_axis_component: dot(v, axis),
        signed_cross_component: dot(v, cross(axis, u)),
        samples:
          for degrees <- [0, 90, -90, 180] do
            rotated = RoomRibbon.rotate(u, axis, degrees * :math.pi() / 180)
            sample_dot = dot(rotated, v)

            %{
              degrees: degrees,
              ft_normal: rotated,
              normal_dot: sample_dot,
              shortfall_from_opposition: 180 - unsigned_degrees(sample_dot)
            }
          end
      },
      elected: nil,
      locked: nil,
      resolved: nil,
      first_missing:
        "TF's same-occurrence elected Door and ordered receiving YT on its mounted Seat axis"
    }
  end

  defp center(points), do: points |> Enum.reduce(&add/2) |> scale(0.25)

  defp unsigned_degrees(dot) do
    :math.acos(min(1.0, max(-1.0, dot))) * 180 / :math.pi()
  end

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
