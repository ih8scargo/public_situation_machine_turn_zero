defmodule PublicSituationMachineTurnZero.Architecture.AtRestBoundedFurnishing do
  @moduledoc "The optional Rail station, full Table Regards and appointed Gauge."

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
    TheatreStanding,
    TransverseRegarding
  }

  alias PublicSituationMachineTurnZero.Floatationing.{Commissioning90544, Diorama, Storybooking}
  alias PublicSituationMachineTurnZero.Workshop.RoomRibbon

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @return "622d5552b2c275154147ef6c7e8211deddb8505a4979bbad"
  @charts [{"xt", "here", "Reliable FOUR"}, {"yt", "staging", "Stage · OUT 45°"}]

  def read(mode, cards, sources, on_on) when mode in ~w(toy tables gauge) do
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
        context
        |> Map.put(:gauge, AtRestTableGauge.toy_read(from, instrument, cards))
        |> Map.put(:roof, roof_offsets())
        |> Map.put(:resolution, resolution(from, sources, on_on, cards))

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

  # The roof addresses, vertical Rail stations and R62 FIVE path are
  # distinct. Carry the signed Bar station without acquiring its election.
  defp resolution(proposal, sources, on_on, cards) do
    rail = Computatorium.vertical_rail().stations
    five = sources["reciprocal-five"].registration
    active = on_on && on_on.contact && on_on.approach
    pose = active || ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    held = ResponsiveApproach.command(pose, "curvature-lock", %{"reference" => "from"})
    reference = Computatorium.reference()
    [tail, far] = AtRestBodilySection.pinning().there
    station = held.bar_scan
    course = TransverseRegarding.locked_curve(reference, held, proposal, "A")
    from = hd(course.approaching)
    toward = List.last(course.approaching)
    # Carry the whole prepared YT direction around the same held axis.
    [_xt, yt_axis, _normal] = proposal["plane"]["basis"]

    yt =
      RoomRibbon.rotate(
        scale(yt_axis, norm(sub(far, tail))),
        course.axis,
        course.degrees * :math.pi() / 180
      )

    returning = [add(toward, yt), toward]

    charts =
      for chart <- ["A", "B"], into: %{} do
        sign = &CardRelationings.point(&1, chart)

        {chart,
         %{
           rail: for(index <- [8, 6, 4], do: Map.update!(Enum.at(rail, index), :point, sign)),
           five: Enum.map(five.reciprocal_five, sign),
           seven: Enum.map(course.approaching, sign),
           toward_here: Enum.map(returning, sign),
           held: sign.(from)
         }}
      end

    %{
      charts: charts,
      station: station,
      degrees: course.degrees,
      source: course.source,
      bar_contact: if(active, do: on_on.contact),
      five_source: sources["reciprocal-five"].source,
      direct: five.direct_miss.through,
      origin: course.antecedent,
      revision: course.revision,
      plane: Map.take(proposal["plane"], ~w(center basis corners))
    }
  end

  # Bill Sixteenth, roundabout-relief/geometry. The inclined historical FOUR
  # is the pinned Wall, distinct from the present horizontal reliable HERE.
  def roof_offsets do
    [[left, _, back], [right, y, front]] = Computatorium.native_world()["six"]
    span = Computatorium.measures().contiguous_square
    historical = CardThreshold.source()["here"]

    wall =
      ProjectioningManifold.square(historical["center"], historical["basis"], span)["corners"]

    perch = NinthPerch.read()
    eye = perch.optics.eye.from
    dx = (right - left - span) / 2
    dz = (front - back - span) / 2

    for {label, x, z, i, k} <- [
          {"upper-right", right, back, 5, 2},
          {"upper-left", left, back, 2, 2},
          {"lower-left", left, front, 2, 5},
          {"lower-right", right, front, 5, 5}
        ] do
      six = [x, y, z]
      delta = [if(x == right, do: -dx, else: dx), 0, if(z == back, do: dz, else: -dz)]
      four = add(six, delta)

      signed =
        for chart <- ["A", "B"], into: %{} do
          point = &CardRelationings.point(&1, chart)
          a = point.(six)
          b = point.(four)
          ray = sub(b, point.(eye))
          plane = Enum.map(wall, point)

          {chart,
           %{
             six: a,
             four: b,
             delta: sub(b, a),
             reverse: sub(a, b),
             recovered: Enum.map([a, b], &CardRelationings.native_point(&1, chart)),
             forward: ProjectioningManifold.incidence(plane, a, sub(b, a)),
             backward: ProjectioningManifold.incidence(plane, b, sub(a, b)),
             ninth:
               Enum.map(perch.aperture, fn opening ->
                 ProjectioningManifold.incidence(Enum.map(opening, point), point.(eye), ray)
               end)
           }}
        end

      %{
        label: label,
        face: "EIGHT/#{i}/5/#{k}/face/Y/1",
        opposite: "EIGHT/#{i}/6/#{k}/face/Y/-1",
        interface: "EIGHT/face/Y/6/#{i}/#{k}",
        length: norm(delta),
        signed: signed
      }
    end
  end

  def toy_practice do
    Diorama.build()
    |> Storybooking.registration(Commissioning90544.witness())
    |> Storybooking.new(%{"revision" => 0})
  end

  def toy_purchase(practice, revision, action, point) when action in ["near", "crossing"] do
    {office, face} =
      case action do
        "near" -> {:near, practice.registration.near}
        "crossing" -> {:crossing, practice.registration.crossing}
      end

    Storybooking.operate(
      practice,
      revision,
      {office, face["id"], point || face["origin"], practice.registration.standing.revision}
    )
  end

  def toy_purchase(practice, revision, "return", _point),
    do: Storybooking.operate(practice, revision, :cancel)

  def toy_purchase(practice, revision, "slate", _point) do
    case practice do
      %{purchase: %{second: _}} ->
        slate = practice.registration.slate

        with {:ok, released} <- Storybooking.operate(practice, revision, :cancel),
             {:ok, held} <-
               Storybooking.operate(
                 released,
                 released.revision,
                 {:hold_slate, slate.id, slate.revision}
               ) do
          {:ok, held}
        end

      _ ->
        {:error, %{practice | notice: "Take the near Square and the separate Crossing first."}}
    end
  end

  def toy_purchase(practice, _revision, _action, _point),
    do: {:error, %{practice | notice: "Elect a registered Toy Box purchase."}}

  def toy_read(practice, chart) do
    signed = &CardRelationings.point(&1, chart)
    registration = practice.registration

    source_face = fn face ->
      %{id: face["id"], native: face["origin"], point: signed.(face["origin"])}
    end

    Map.merge(Storybooking.read(practice), %{
      chart: chart,
      near: source_face.(registration.near),
      crossing: source_face.(registration.crossing),
      slate: Map.put(registration.slate, :signed, signed.(registration.slate.point)),
      qualification: registration.qualification,
      receipt: nil
    })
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
