defmodule PublicSituationMachineTurnZero.Architecture.AtRestWaterTable do
  @moduledoc "Ordinary Water Table section operands and detached bearing controls."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestCornering,
    CardRelationings,
    CivicInstrument,
    ClaspedSections,
    Computatorium,
    FurnishingSurface,
    InauguralComingAboard,
    InscriptionResolution,
    ProjectioningLaw,
    ProjectioningManifold,
    ResponsiveApproach,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @first_limit "Signed Water Table Line, orientation of the finite Wall floor about that Line, and the fitted Nozzling tip and Hand receiver."

  def read(cards, chart, door \\ nil, next \\ nil) when chart in ~w(A B) do
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    doors = ResponsiveApproach.doors(ResponsiveApproach.initial())
    here = ResponsiveApproach.origin(pose)
    target = Enum.find(doors, &(&1["id"] == next))
    sign = &CardRelationings.point(&1, chart)
    vector = &ClaspedSections.vector(&1, chart)
    displacement = if target, do: sub(target["threshold"], here)
    body = CivicInstrument.source()["registration"]["cob"]
    base = ResponsiveApproach.cob_base(pose, false)
    tip = ResponsiveApproach.cob_base(pose, true)
    shape_low = body["paths"] |> Enum.flat_map(& &1) |> Enum.map(&Enum.at(&1, 1)) |> Enum.min()
    model_low = Enum.at(base, 1) + shape_low - Enum.at(body["point"], 1)
    world = Computatorium.native_world()
    ground = hd(world["groundward"]["references"])
    [[_, ground_y, _] | _] = ground["points"]
    optics = Computatorium.optics()
    table = AtRestCornering.water_table(chart)
    law = ProjectioningLaw.u13(InscriptionResolution.letters())
    standing = cards["inaugural_coming_aboard"] || %{}
    elected = InauguralComingAboard.elected_rooming(cards)

    local_first =
      if standing["phase"] == "confirmed" and
           standing["evidence"]["door"] == (door || elected["id"]),
         do: standing["evidence"]

    %{
      chart: chart,
      first_limit: @first_limit,
      mounting: %{
        source: "Human appointment · Water Table Line → floor of the RE-STEPPING Wall",
        line: nil,
        corners: nil,
        normal: nil,
        origin: nil,
        mounted_member: nil,
        nozzle_base: nil,
        axis: nil,
        penetration: nil,
        tip: nil,
        hand: nil,
        purchase: nil,
        tip_signed_distances: nil,
        structural_table: sign.(optics.structural_table),
        finished_table: sign.(optics.finished_table),
        table_source: optics.source,
        filed_table: Map.take(table, [:upper, :lower, :normal, :source, :thickness]),
        bore_control: %{
          axis: table.normal,
          from: mean_bore(table.lower.bore),
          toward: mean_bore(table.upper.bore),
          developed: table.thickness
        },
        ground: Enum.map(ground["points"], sign),
        ground_source: "Computatorium.native_world/0 · groundward.references[0]"
      },
      landing: %{
        native_locality: pose.locality,
        gallery_door: door,
        here: sign.(here),
        cob_base: sign.(base),
        modeled_tip: sign.(tip),
        next:
          target &&
            %{id: next, threshold: sign.(target["threshold"]), first: sign.(target["first"])},
        offset: displacement && vector.(displacement),
        inverse: displacement && vector.(scale(displacement, -1)),
        inverse_origin: displacement && sign.(sub(target["threshold"], displacement)),
        modeled_here_clearance: model_low - ground_y,
        finite_sweep_clearance: nil,
        transported_cartridge: nil,
        receiving_address: nil,
        source:
          "ResponsiveApproach.origin/1, cob_base/2 and responsive-registration.json#/doors · surveyed comparison"
      },
      courses: incoming(world["stock"], optics, chart),
      original: %{
        first: if(local_first, do: local_first["address"]),
        touch_offset: nil,
        touch_presentation: get_in(standing, ["firstTouch", "presentation", "local"]),
        head: standing["firstHead"],
        occasion: FurnishingSurface.ordinary_occasion(cards),
        wheel_at_issuing: nil,
        issuing_file: nil,
        u13: Enum.map(law.zeroeth.line, sign),
        u13_source: law.authority,
        completion: nil
      }
    }
  end

  defp mean_bore(points) do
    points = Enum.uniq(points)
    scale(Enum.reduce(points, &add/2), 1 / length(points))
  end

  defp incoming(stock, optics, chart) do
    origin = optics.structural_table
    [five_from, five_to] = TheatreStanding.five_reference()
    target = scale(add(five_from, five_to), 0.5)
    [dx, _, dz] = sub(target, origin)
    [x, _, z] = unit([dx, 0, dz])
    ray = scale([x, 1, z], 1 / :math.sqrt(2))
    projection = dot(sub(target, origin), ray)
    signed = &CardRelationings.point(&1, chart)
    [[a, b, near], [c, d, rear]] = stock["cb:glass"]["bounds"]

    hits =
      for {face, depth} <- [{"NEAR Glass", near}, {"REAR Glass", rear}] do
        corners = [[a, b, depth], [c, b, depth], [c, d, depth], [a, d, depth]]
        ClaspedSections.incidence(corners, origin, ray, chart) |> Map.put("face", face)
      end

    monitor_limit = 2 * norm(sub(target, origin))

    monitor =
      ProjectioningManifold.monitor_between(origin, add(origin, scale(ray, monitor_limit)))

    finite =
      hits
      |> Enum.filter(& &1["forwardInsideSection"])
      |> Enum.map(&%{face: &1["face"], point: &1["intersection"], depth: &1["parameter"]})

    finite =
      if monitor,
        do: [%{face: "Monitor", point: signed.(monitor.point), depth: monitor.distance} | finite],
        else: finite

    %{
      proposed_common_point: "Groundward Pointing-able Rod at Glass THROUGH the Nozzling tip",
      prepared: %{
        source:
          "Computatorium.optics/0 structural Table origin · TheatreStanding.five_reference/0 midpoint sets azimuth",
        origin: signed.(origin),
        toward: signed.(target),
        elevation: 45,
        azimuth: :math.atan2(x, z) * 180 / :math.pi(),
        direction: ClaspedSections.vector(ray, chart),
        glass: hits,
        first_glass_or_monitor: Enum.min_by(finite, & &1.depth, fn -> nil end),
        five_forward_miss: norm(sub(target, add(origin, scale(ray, max(projection, 0)))))
      },
      pointing_rod: nil,
      physical_gaze: nil,
      scene_camera: signed.(optics.invariant_camera),
      owner_wheel: nil,
      signed_separation: nil
    }
  end
end
