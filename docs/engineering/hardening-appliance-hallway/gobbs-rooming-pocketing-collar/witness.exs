alias PublicSituationMachineTurnZero.Architecture.{
  AtRestFootings,
  AtRestScene,
  BoundedStageOne,
  CageCensus,
  CagingPassage,
  CardMotor,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  ConstitutionalAlignment,
  Computatorium,
  FurnishingSurface,
  HeadTailRegistration,
  InauguralComingAboard,
  NinthPerch,
  ProjectioningLaw,
  ProjectioningManifold,
  ResponsiveApproach,
  RoomingFashion,
  SameMaterialCourse,
  SameMaterialSource,
  TerminalBearinging,
  TheatreStanding,
  TransverseCircuit,
  TransverseRegarding,
  TwoArrows
}

alias PublicSituationMachineTurnZero.Workshop.{GeometryExploration, HereWedging, RoomFromHere}
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [dot: 2, norm: 1, sub: 2]

near = fn a, b -> true = norm(sub(a, b)) < 1.0e-9 end

vector = fn d, side ->
  sub(CardRelationings.point(d, side), CardRelationings.point([0, 0, 0], side))
end

room_id = InauguralComingAboard.prepared()
[one, two] = pockets = InauguralComingAboard.pockets(room_id)
room = ResponsiveApproach.rooming(room_id)
other = ResponsiveApproach.rooming("ROOMING/02")
[] = InauguralComingAboard.pockets(other["id"])

{:error, _} =
  InauguralComingAboard.prospect(other["id"], one["key"], [0, 0], ResponsiveApproach.initial())

station_offsets =
  for key <- ~w(threshold table), into: %{} do
    delta = sub(other[key], room[key])
    {key, %{a: delta, b: vector.(delta, "B"), distance: norm(delta)}}
  end

station_geometry =
  for station <- [room, other], into: %{} do
    {station["id"],
     Map.take(station, ~w(threshold thresholdSource bearing table tableSource floorSource))}
  end

start = fn holding, pocket, address ->
  command = fn cards, operation, attrs ->
    CardMotor.command(cards, :ft, operation, Map.put(attrs, "holding", holding))
  end

  act = fn cards, operation, attrs ->
    {:ok, next} = command.(cards, operation, attrs)
    next
  end

  {:ok, lock} =
    InauguralComingAboard.prospect(room_id, pocket["key"], address, ResponsiveApproach.initial())

  cards =
    CardMotor.initial()
    |> act.("inaugural_seat", %{})
    |> act.("inaugural_within", %{"direction" => 1})
    |> act.("inaugural_rooming", %{"door" => room_id})
    |> act.("inaugural_confirm", %{"lock" => lock})

  draft = fn current, index ->
    current
    |> act.("ordinary_text", %{
      "turn" => to_string(index),
      "text" => "Collar course #{holding} · #{index}",
      "draft_source" => %{
        "path" => ["garden"],
        "descriptor" => %{"id" => holding, "revision" => "synthetic"}
      }
    })
    |> act.("ordinary_square", %{"index" => 3})
  end

  point = fn current, along, target ->
    act.(current, "ordinary_regarding", %{
      "occasion" => FurnishingSurface.ordinary_occasion(current),
      "action" => "point",
      "along" => along,
      "address" => target,
      "pivot" => 0
    })
  end

  open = fn current, bearing ->
    plan = FurnishingSurface.ordinary_proposal(current, bearing)
    request = %{"token" => FurnishingSurface.token(current, plan), "bearing" => bearing}
    {act.(current, "surface_open", request), plan, request}
  end

  {cards, command, act, draft, point, open}
end

same_index = [0, 0]
diagonal = [0.25, -0.25]

room_frames =
  for address <- [same_index, diagonal] do
    {seated, _, _, _, _, _} = start.("room-frame", one, address)
    {:ok, frame} = RoomingFashion.frame(seated, "room-frame", "scope-A")
    {:ok, alternative_scope} = RoomingFashion.frame(seated, "room-frame", "scope-B")
    true = frame["identity"] != alternative_scope["identity"]
    {:error, _} = RoomingFashion.frame(seated, "foreign", "scope-A")
    near.(frame["offsetB"], vector.(frame["offsetA"], "B"))

    for key <- ["one", "two"] do
      record = frame[key]
      near.(CardRelationings.native_point(record["pointB"], "B"), record["pointA"])
    end

    Map.take(frame, ~w(room one two offsetA offsetB))
  end

[center, offset] = room_frames
near.(center["offsetA"], offset["offsetA"])
near.(center["offsetA"], [1.3374253673305265, 0, 1.0942571187249763])
reference = CardThreshold.pocket_reference(two, diagonal, "A")
near.(reference["nativeOrdinates"], [0.075, -0.05, 0])
address_shift = sub(reference["point"], two["center"])
near.(address_shift, [-0.047492834269, -0.05, 0.058046797440])

scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
phase = BoundedStageOne.phase_registration(sources)
law = ProjectioningLaw.read(phase)
{:error, main_obligations} = ProjectioningLaw.require_integrated(law)
nil = law.gallery.signed_cage_mount
nil = law.opening.clear_forward_line
civic_letters = CivicInstrument.source()["registration"]["inscription"]["letters"]
civic_ids = Enum.map(civic_letters, & &1["id"])
true = length(civic_ids) == length(Enum.uniq(civic_ids))
true = Enum.map(law.catalogue.letters, & &1.id) == civic_ids
[letter_1, _ | remaining] = civic_letters
%{refusal: _} = ProjectioningLaw.catalogue([letter_1, letter_1 | remaining])

preview_footings = AtRestFootings.read(CardMotor.initial())
[12, 24] = Enum.map(preview_footings.footings, & &1.station)
:occupied_common_aperture_contact = preview_footings.interference.reason
frame = GeometryExploration.frame()
[] = frame.actual_footings
2 = frame.minimum_capacity
stair = RoomFromHere.staircase()
0 = stair.footing_count
0 = stair.acquired_turns
nil = stair.toybox_transform
snail = HereWedging.model().snail
false = snail.fits_six_height
snail_height = for face <- snail.faces, [_, y, _] <- face, do: y
true = Enum.max(snail_height) > 6
lattice_control = HeadTailRegistration.selected_cell(CageCensus.resolve([0, 0, 0]))
nil = lattice_control["latticeToCarrier"]
rigid_reference = Computatorium.reference()
scan_limit = TransverseRegarding.limit()

courses =
  for {name, pocket, delta} <- [{"collar-A", one, 1}, {"collar-B", two, -1}],
      {mode, address} <- [{:same, same_index}, {:paired, same_index}, {:particular, diagonal}] do
    {seated, command, act, draft, point, open} = start.(name, pocket, same_index)
    first_draft = seated |> act.("ordinary_aboard", %{}) |> draft.(0) |> point.(0, same_index)
    {first, first_plan, _} = open.(first_draft, nil)
    prior = TheatreStanding.current_turn(first)
    1 = prior["index"]
    nil = TerminalBearinging.read(first)
    prior_road = FurnishingSurface.acquired_road(prior)
    held = TwoArrows.held(prior)
    nil = TwoArrows.closing_read(first_plan, TwoArrows.held(nil))["end"]

    initial_scans =
      for side <- ~w(A B), lock <- ~w(from toward), step <- [-scan_limit, 0, scan_limit] do
        state = %{ResponsiveApproach.initial() | bar_scan: step, curvature_lock: lock}
        reading = TransverseRegarding.locked_curve(rigid_reference, state, first_plan, side)

        source_point =
          if lock == "from", do: hd(prior_road["path"]), else: List.last(prior_road["path"])

        near.(CardRelationings.point(source_point, side), reading.held)
        true = reading.returning == Enum.reverse(reading.approaching)

        %{
          side: side,
          lock: lock,
          step: step,
          source_length: reading.road.source_length,
          projected_developed: reading.road.unscrolled
        }
      end

    along = if mode == :same, do: 0, else: delta
    aimed = point.(first, along, address)
    preview = FurnishingSurface.ordinary_proposal(aimed)
    false = FurnishingSurface.ordinary_ready?(aimed, preview)
    true = TheatreStanding.current_turn(aimed) == prior

    {:error, _} =
      command.(aimed, "surface_open", %{"token" => FurnishingSurface.token(aimed, preview)})

    {:error, _} =
      command.(aimed, "ordinary_regarding", %{
        "occasion" => FurnishingSurface.ordinary_occasion(first),
        "action" => "point",
        "along" => along,
        "address" => address,
        "pivot" => 0
      })

    cancelled =
      act.(aimed, "ordinary_regarding", %{
        "action" => "return",
        "occasion" => FurnishingSurface.ordinary_occasion(aimed)
      })

    true =
      FurnishingSurface.ordinary_proposal(cancelled) == FurnishingSurface.ordinary_proposal(first)

    staged = draft.(if(mode == :same, do: first, else: aimed), 1)
    {advanced, plan, request} = open.(staged, prior["bearing"] - 1.25)
    {:error, _} = command.(advanced, "surface_open", request)

    {:error, _} =
      CardMotor.command(staged, :ft, "surface_open", Map.put(request, "holding", "foreign"))

    next = TheatreStanding.current_turn(advanced)
    2 = next["index"]
    ^name = next["ship"]
    true = next["plane"] == plan["plane"]
    [destination] = Enum.filter(pockets, &(&1["key"] == next["aperture"]))
    address_reference = CardThreshold.pocket_reference(destination, address, "A")
    near.(address_reference["point"], next["plane"]["center"])

    receiving =
      ProjectioningManifold.receiving(destination, address, next["bearing"], prior["plane"])

    near.(receiving["center"], next["plane"]["center"])
    4 = length(receiving["corners"])

    near.(
      sub(hd(receiving["corners"]), Enum.at(receiving["corners"], 1)) |> then(&[norm(&1), 0, 0]),
      [4, 0, 0]
    )

    joined = TerminalBearinging.read(advanced)
    nil = joined.mounted_terminal
    nil = joined.landing_receipt
    a = joined.charts["A"]
    b = joined.charts["B"]
    near.(vector.(a.translation, "B"), b.translation)
    true = max(a.return_residual, b.return_residual) < 1.0e-9
    if mode == :same, do: near.(a.translation, [0, 0, 0])
    marker = fn turn -> ProjectioningManifold.projected_footing(turn["plane"])["receiving"] end
    marker_displacement = sub(marker.(next), marker.(prior))
    road = FurnishingSurface.acquired_road(next)
    true = joined.road.registration == road["registration"]
    fixed_yt = Enum.at(prior["plane"]["basis"], 1)
    true = AtRestFootings.read(first).footings == AtRestFootings.read(advanced).footings

    case SameMaterialSource.read(advanced) do
      %{binding: bound} ->
        true = bound.road["registration"] == road["registration"]
        nil = SameMaterialCourse.read(advanced, "A", bound.token, bound.reservation.extent + 1)
        nil = SameMaterialCourse.read(first, "B", bound.token, 1)

      nil ->
        true = next["aperture"] == one["key"]
    end

    signed =
      for side <- ~w(A B), into: %{} do
        current = ConstitutionalAlignment.read(advanced, side)
        collar = current["collar"]
        from_there = collar["pinning"]["fromThere"]
        through = collar["pinning"]["through"]
        near.(sub(List.last(through), hd(through)), [0, 6, 0])
        near.(sub(List.last(from_there), hd(from_there)), [0, 6, 0])
        true = current["airplane"]["cages"] == civic_ids
        passage = CagingPassage.read(advanced, side)
        authored = passage.authored

        if authored do
          true = authored.road == road["registration"]
          nil = authored.mounted_stitches
          true = Enum.all?(authored.toe_order, &(&1.offices == ["leading", "trailing"]))
        end

        {side,
         %{
           opened_at: collar["openedAt"],
           source_pocket: collar["pocket"],
           through: through,
           from_there: from_there,
           basis: collar["cupToCollar"]["collarBasis"],
           cage_reference: current["airplane"]["cageSource"],
           authored_mark_count: if(authored, do: authored.count),
           same_material_file_read: !!SameMaterialSource.read(advanced)
         }}
      end

    %{
      holding: name,
      mode: mode,
      prior: Map.take(prior, ~w(index aperture address bearing)),
      next: Map.take(next, ~w(index aperture address bearing)),
      source: joined.terminal,
      received: joined.head,
      road: joined.road,
      road_before: prior_road["registration"],
      turn_one_transverse_comparisons: initial_scans,
      receiving_center: receiving["center"],
      receiving_corners: receiving["corners"],
      native_address: address_reference["nativeOrdinates"],
      translation_a: a.translation,
      translation_b: b.translation,
      angle: a.signed_degrees,
      reverse_residual: max(a.return_residual, b.return_residual),
      fixed_yt: dot(a.translation, fixed_yt),
      held_arrow: dot(a.translation, held["direction"]),
      road_third_yt: dot(sub(Enum.at(road["path"], 3), hd(road["path"])), fixed_yt),
      projected_marker_yt: dot(marker_displacement, held["direction"]),
      signed: signed
    }
  end

transverse =
  for side <- ~w(A B), into: %{} do
    forward = TransverseCircuit.ordinary(side, "forward").legs
    backward = TransverseCircuit.ordinary(side, "reverse").legs

    for {a, b} <- Enum.zip(forward, Enum.reverse(backward)) do
      true = a.id == b.id and a.source == b.source
      near.(a.from, b.toward)
      near.(a.toward, b.from)
    end

    {side,
     %{
       legs: length(forward),
       breaks:
         for([a, b] <- Enum.chunk_every(forward, 2, 1, :discard), do: norm(sub(a.toward, b.from)))
     }}
  end

perch = NinthPerch.read()
true = perch.optics.eye.through
false = perch.optics.five_control.through

perch_checks =
  for side <- ~w(A B), into: %{} do
    point = &CardRelationings.point(&1, side)
    eye = point.(perch.optics.eye.from)

    targets =
      for {name, target} <- [
            {"EIGHTH", perch.eighth_reference},
            {"far EIGHT corner", [8.5, 8, 1.5]}
          ],
          into: %{} do
        hits =
          for face <- perch.aperture do
            hit =
              ProjectioningManifold.incidence(
                Enum.map(face, point),
                eye,
                sub(point.(target), eye)
              )

            Map.take(hit, [:parameter, :inside, :uv])
          end

        true = Enum.all?(hits, & &1.inside) == (name == "EIGHTH")
        {name, hits}
      end

    {side, targets}
  end

IO.puts(
  Jason.encode!(
    %{
      room_stations: station_geometry,
      distinct_station_comparators: station_offsets,
      room_frames: room_frames,
      particular_address_shift_a: address_shift,
      particular_address_shift_b: vector.(address_shift, "B"),
      courses: courses,
      civic_cage_ids: civic_ids,
      prepared_lattice_control: lattice_control,
      law_holds: main_obligations,
      footing: %{
        stations: [12, 24],
        acquired: [],
        interference: preview_footings.interference,
        native_samples: length(preview_footings.native),
        finite_snail_y_range: [Enum.min(snail_height), Enum.max(snail_height)],
        contraption_bounds: scene.theatre.contraption,
        transverse: transverse,
        scene_bounds: scene.theatre.bounds,
        aperture_comparisons: perch_checks,
        prepared_eighth_through: perch.optics.eye.through,
        five_adverse_through: perch.optics.five_control.through
      }
    },
    pretty: true
  )
)
