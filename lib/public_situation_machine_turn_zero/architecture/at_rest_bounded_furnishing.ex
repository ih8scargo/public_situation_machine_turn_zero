defmodule PublicSituationMachineTurnZero.Architecture.AtRestBoundedFurnishing do
  @moduledoc "The optional Rail station, full Table Regards and bounded Pedal comparison."

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBodilySection,
    AtRestOnOn,
    AtRestTableGauge,
    CardRelationings,
    CardThreshold,
    Computatorium,
    FifteenthContraption,
    FurnishingSurface,
    HeadTailRegistration,
    NinthPerch,
    ProjectioningManifold,
    ResponsiveApproach,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @return "622d5552b2c275154147ef6c7e8211deddb8505a4979bbad"
  @charts [{"xt", "here", "Reliable FOUR"}, {"yt", "staging", "Stage · OUT 45°"}]

  def read(mode, cards, sources, on_on) when mode in ~w(toy tables pedal gauge) do
    instrument = AtRestOnOn.instrument(sources)
    from = FurnishingSurface.ordinary_proposal(cards)
    frame = from["authoringFrame"]

    held = %{
      turn: from["from"],
      material_present: is_map(cards["piece"]),
      draft_revision: frame && from["draftDigest"],
      pocket: from["pocket"],
      on_on_station: on_on && on_on.contact && on_on.approach.bar_scan
    }

    context = %{
      mode: mode,
      held: held,
      from_here: instrument.from_here,
      perch: NinthPerch.read().origin
    }

    case mode do
      "gauge" ->
        Map.put(context, :gauge, AtRestTableGauge.toy_read(from))

      "tables" ->
        fill(
          mode,
          Map.put(context, :course, table_course(cards, from, sources)),
          instrument,
          sources
        )

      _ ->
        fill(mode, context, instrument, sources)
    end
  end

  defp fill("toy", context, _instrument, sources) do
    station = Enum.at(Computatorium.vertical_rail().stations, 3)
    table = sources["table"]

    Map.put(context, :rail, %{
      station: station,
      direction: Computatorium.vertical_rail().direction,
      sight: [context.perch, station.point, table.registration.structural_table],
      table: %{source: table.source, point: table.registration.structural_table},
      seat: %{
        inscription: "Traversaling Seat",
        source: NinthPerch.read().source,
        anchor: context.perch,
        half: AtRestBodilySection.pinning().half
      },
      authority: @return,
      mounted_rail_transfer: nil
    })
  end

  defp fill("tables", context, instrument, _sources) do
    reliable = ProjectioningManifold.reliable()
    [_, y, z] = Enum.at(reliable["staging"]["basis"], 1)

    Map.merge(context, %{
      seam: reliable["seam"],
      angle: :math.atan2(y, z) * 180 / :math.pi(),
      tables:
        Map.new(@charts, fn {id, key, label} ->
          {id, table_read(reliable[key], key, label, instrument)}
        end),
      light: instrument.light,
      monitor: Computatorium.native_world()["stock"]["cb:monitor"]["bounds"],
      physical_tenth_mount: nil,
      authority: @return
    })
  end

  defp fill("pedal", context, _instrument, _sources) do
    authority = FifteenthContraption.authority()
    {:ok, trial} = FifteenthContraption.terminal_contact(authority)
    axle = Computatorium.native_world()["stock"]["cb:square-axle"]["bounds"]
    pan = [authority["pan"]["low"], authority["pan"]["high"]]

    Map.put(context, :pedal, %{
      source: "fifteenth-contraption-authority.json#/pedal",
      contact: trial["appointedContact"],
      opposite_support: %{
        label: "THIS ONE FOOT-RESTINGING THING",
        stock: "cb:square-axle",
        bounds: axle,
        mounted_contact: nil,
        side: nil
      },
      pan: pan,
      native_refusal: authority["nativeRefusal"],
      receipt: nil
    })
  end

  defp table_course(cards, proposal, sources) do
    optics = Computatorium.registration().optics
    table = FifteenthContraption.authority()["table"]
    [xt, _, up] = table["basis"]
    pivot = optics.structural_table
    radius = norm(sub(optics.invariant_camera, pivot))
    angle = :math.pi() / 4
    baseline = scale(RoomRibbon.rotate(xt, scale(up, -1), angle), radius)
    axis = unit(cross(baseline, up))
    raised = RoomRibbon.rotate(baseline, axis, angle)
    crossing = sources["projectioning-crossing"]
    four = crossing.registration
    door = ResponsiveApproach.rooming(proposal["workingTable"]["door"])
    door = door || ResponsiveApproach.rooming("ROOMING/01")
    road = FurnishingSurface.road_registration(proposal)
    material = HeadTailRegistration.read(proposal, road, TheatreStanding.current_turn(cards))

    %{
      door:
        Map.take(
          door,
          ~w(id points threshold thresholdSource floor floorSource table tablePath tableSource)
        ),
      four: four["corners"],
      xt: [
        CardThreshold.resolve([-3, -3, 0], crossing.origin, four["basis"]),
        hd(four["corners"])
      ],
      pocket: Map.take(proposal["plane"], ~w(center corners pocket)),
      table: ProjectioningManifold.square(table["surface"], table["basis"], 2),
      seat: NinthPerch.read().groundward.seat,
      head: material["head"]["projected"],
      tail: Map.take(material["tail"], ~w(from point direction)),
      supports: Computatorium.table_support_marks(),
      mounted_support: nil,
      camera: %{
        pivot: pivot,
        invariant: optics.invariant_camera,
        start: add(pivot, baseline),
        up_right: add(pivot, raised),
        returned: add(pivot, RoomRibbon.rotate(raised, axis, -angle)),
        axis: axis
      }
    }
  end

  defp table_read(plane, key, label, instrument) do
    [xt, yt, normal] = plane["basis"]
    center = plane["center"]
    eye = instrument.eye
    compare = &ProjectioningManifold.incidence(plane["corners"], &1.origin, &1.direction)

    %{
      label: label,
      source: "ProjectioningManifold.reliable/0 · #{key}",
      center: center,
      corners: plane["corners"],
      corners_b: Enum.map(plane["corners"], &CardRelationings.point(&1, "B")),
      basis: [xt, yt, normal],
      basis_b:
        Enum.map(
          [xt, yt, normal],
          &sub(CardRelationings.point(&1, "B"), CardRelationings.point([0, 0, 0], "B"))
        ),
      eye: compare.(eye),
      light: compare.(instrument.light),
      pivots:
        for(
          station <- [-1, 0, 1],
          into: %{},
          do: {station, pivot(plane, eye.origin, station, xt, yt)}
        )
    }
  end

  defp pivot(plane, eye, station, xt, yt) do
    target = add(plane["center"], scale(xt, station * plane["extent"] / 4))
    direction = unit(sub(target, eye))
    reciprocal = CardRelationings.point(target, "B")
    back = CardRelationings.native_point(reciprocal, "B")

    %{
      eye: eye,
      target: target,
      reciprocal: reciprocal,
      reciprocal_eye: CardRelationings.point(eye, "B"),
      inverse_residual: norm(sub(target, back)),
      yaw: :math.atan2(dot(direction, xt), dot(direction, yt)) * 180 / :math.pi(),
      hit: ProjectioningManifold.incidence(plane["corners"], eye, direction)
    }
  end
end
