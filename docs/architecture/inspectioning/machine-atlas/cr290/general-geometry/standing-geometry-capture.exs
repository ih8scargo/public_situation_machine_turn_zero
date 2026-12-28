alias PublicSituationMachineTurnZero.Architecture.{
  AtRestBodilySection,
  AtRestCenteredCourse,
  AtRestConjoint,
  AtRestGlass,
  AtRestNativeIII,
  AtRestQuadrangling,
  AtRestRegarding,
  AtRestRoomingSurvey,
  AtRestScene,
  AtRestStanchion,
  AtRestTableGauge,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  ClaspedSections,
  CollarRegistration,
  Computatorium,
  EmbodiedRegarding,
  HelicalNext,
  InauguralComingAboard,
  ProjectioningManifold,
  ResponsiveApproach,
  TraversalingPurchase
}

alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

[expected] = System.argv()
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
true = String.trim(head) == expected
cards = CardMotor.initial()
scene = AtRestScene.read()
things = Map.new(scene.things, &{&1.id, &1})
world = Computatorium.native_world()
medium = TraversalingPurchase.medium()
optics = Computatorium.optics()
body_path = "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json"
archive = body_path |> File.read!() |> Jason.decode!()
motor_path = "docs/architecture/inspectioning/one-working-machine/motor-witness.json"
motor = motor_path |> File.read!() |> Jason.decode!()
table_centre = optics.finished_table
eye = CivicInstrument.source()["registration"]["eye"]
projection = CivicInstrument.source()["cross"]["point"]
[_, [_, _, glass_z]] = world["stock"]["cb:glass"]["bounds"]
[[gx, gy, _], [hx, hy, _]] = world["stock"]["cb:glass"]["bounds"]
far_glass = [[gx, gy, glass_z], [hx, gy, glass_z], [hx, hy, glass_z], [gx, hy, glass_z]]
off_face = [hx + 0.2, Enum.at(projection, 1), Enum.at(projection, 2)]
short = V.add(eye, V.scale(V.sub(projection, eye), 0.5))

defmodule StandingGeometryCapture do
  def normalize(value) when is_tuple(value), do: value |> Tuple.to_list() |> normalize()
  def normalize(value) when is_struct(value), do: value |> Map.from_struct() |> normalize()

  def normalize(value) when is_map(value),
    do: Map.new(value, fn {key, v} -> {key, normalize(v)} end)

  def normalize(value) when is_list(value), do: Enum.map(value, &normalize/1)
  def normalize(value), do: value
end

charts =
  Map.new(~w(A B), fn chart ->
    context =
      BoundedStageOne.context(
        "station-25-read",
        scene.geometry_revision,
        "station-25-detached",
        %{turn: 0},
        cards
      )

    result =
      AtRestConjoint.read(
        cards,
        things,
        chart,
        %{folder: nil, file: nil},
        HelicalNext.reference(),
        context
      )

    tuple = result.tupleship
    sign = &CardRelationings.point(&1, chart)

    cut = fn start, stop ->
      start = sign.(start)
      stop = sign.(stop)
      face = Enum.map(far_glass, sign)
      hit = ProjectioningManifold.finite_incidence(face, start, V.sub(stop, start))

      case hit do
        %{inside: false} -> %{hit: hit, class: :off_face}
        %{parameter: t} when t > 0 and t < 1 -> %{hit: hit, class: :finite_segment}
        %{parameter: t} when t > 1 -> %{hit: hit, class: :beyond_endpoint}
        %{parameter: t} when t < 0 -> %{hit: hit, class: :behind}
        %{} -> %{hit: hit, class: :endpoint}
        nil -> %{hit: nil, class: :parallel}
      end
    end

    rear_registration = things["seat-back"].registration
    rear = Enum.map(rear_registration.corners, sign)
    raw_basis = ProjectioningManifold.finite_basis(rear)
    body = tuple.gallery_handle.bodies
    hip = [body.a.landmarks["Lhip"], body.a.landmarks["sacral"], body.a.landmarks["Rhip"]]
    originating = CardMotor.originating_bar(cards, chart, nil)
    glass = AtRestGlass.screen_incidence(chart)

    true = map_size(body.a.landmarks) == 31
    true = map_size(body.b.landmarks) == 31
    true = body.a.landmarks == body.b.landmarks

    {chart,
     %{
       frame: tuple.frame,
       stanchion:
         AtRestStanchion.regard(
           %{chart: chart, card: 9},
           nil,
           cards,
           %{},
           nil,
           "inscription-letter-13"
         )
         |> Map.take([
           :line,
           :frame,
           :source,
           :table,
           :numerical,
           :projectioning_center,
           :material_effect
         ]),
       body: Map.take(body, [:a, :b, :roles, :appointed_opposition, :supported_world_join]),
       fixed_body:
         EmbodiedRegarding.read(0, "monitorPlane", nil, chart)
         |> Map.take(~w(seat sacral hips eye eyeBar light axis hipRegistration acquiredPin)),
       pitched:
         Enum.map(
           [-45, 0, 45],
           &AtRestCenteredCourse.hip_trial(
             %{points: hip},
             &1,
             %{scope: "Station 25 native test"},
             chart
           )
         ),
       stage_points: %{
         authority: tuple.four_points.authority,
         candidates: tuple.four_points.candidates,
         lower:
           Map.take(tuple.four_points.lower, [
             :source,
             :seat,
             :pivot,
             :signed_pivot_axis,
             :supported_axial_transform
           ]),
         upper:
           Map.take(tuple.four_points.upper, [:source, :measured_bilateral, :two_eye_span_pretend]),
         reciprocal_election: tuple.four_points.reciprocal_election
       },
       pan: Enum.map(things["seat-underside"].registration.corners, sign),
       rear_seat_back: %{
         source: things["seat-back"].source,
         corners: rear,
         basis_from_filed_order: raw_basis,
         outward: ClaspedSections.vector(rear_registration.normal, chart),
         center: sign.(things["seat-back"].origin),
         fitted_tenth_mate: nil
       },
       front_seat_back: tuple.curved_leaves.references.seat_back_front,
       seat_back_toward_glass: Map.take(tuple.curved_leaves.references, [:screen, :slate, :road]),
       cross_four:
         Map.take(AtRestQuadrangling.comparison(chart), [
           :circuit,
           :flat,
           :legs,
           :center,
           :material_half_endpoints
         ]),
       glass: glass,
       native_crossing: hd(AtRestRegarding.standings(chart)),
       archived_body_table_glass: AtRestBodilySection.resurfacing(chart),
       cloth: CollarRegistration.sail_cloth(chart),
       voiced_references: Enum.map(hd(CardThreshold.source()["paths"]["c-voice"]), sign),
       glass_registry: AtRestGlass.engagingmenting(cards, chart).current,
       incidence: %{
         eye_to_cross: cut.(eye, projection),
         cross_to_eye: cut.(projection, eye),
         cross_to_finished_table: cut.(projection, table_centre),
         table_to_cross: cut.(table_centre, projection),
         off_face_trial: cut.(eye, off_face),
         beyond_endpoint_trial: cut.(eye, short)
       },
       five: originating.five,
       two: originating.two,
       tenth: originating.tenth,
       table: ClaspedSections.table(chart),
       prepared_three:
         AtRestTableGauge.pretend_three(
           %{native: Enum.at(CardThreshold.source()["pockets"], 1)["center"]},
           chart
         ),
       rails: Enum.map(0..9, &CardMotor.nav_regard(&1, chart)),
       handoff: %{
         appointed_tenth_corners: nil,
         fitted_tenth_receipt: nil,
         original_p_transfer: nil,
         supported_glass_to_table: nil,
         owner_independent_b: nil
       }
     }}
  end)

execute = fn cards, operation, parameters, holding ->
  CardMotor.command(cards, :ft, operation, Map.put(parameters, "holding", holding))
end

[one, two] = InauguralComingAboard.pockets("ROOMING/01")

{:ok, first} =
  InauguralComingAboard.prospect("ROOMING/01", one["key"], [0, 0], ResponsiveApproach.initial())

{:ok, second} =
  InauguralComingAboard.prospect("ROOMING/01", two["key"], [0, 0], ResponsiveApproach.initial())

detached =
  for index <- [1, 2] do
    holding = "station25-disposable-owner-" <> to_string(index)
    {:ok, seated} = execute.(cards, "inaugural_seat", %{}, holding)
    {:ok, within} = execute.(seated, "inaugural_within", %{"direction" => 1}, holding)
    {:ok, room} = execute.(within, "inaugural_rooming", %{"door" => "ROOMING/01"}, holding)
    {:ok, first_card} = execute.(room, "inaugural_confirm", %{"lock" => first}, holding)
    alternate = execute.(room, "inaugural_confirm", %{"lock" => second}, holding)
    {:ok, admitted_wrong_order} = alternate

    binding = InauguralComingAboard.successor_candidate(first_card)

    {:ok, second_lock} =
      InauguralComingAboard.successor_prospect(
        first_card,
        Map.merge(binding, %{"address" => [0, 0], "placement" => "from-within"})
      )

    return_data = %{
      "lock" => second_lock,
      "face" => "A",
      "expected_sequence" => first_card["sequence"],
      "expected_holding" => holding
    }

    {:ok, rightful} = execute.(first_card, "inaugural_successor", return_data, holding)

    same_coordinates_other_commitment =
      Map.put(second_lock, "authoredRevision", "different-commitment")

    {:error, _} =
      execute.(
        first_card,
        "inaugural_successor",
        %{return_data | "lock" => same_coordinates_other_commitment},
        holding
      )

    {:error, _} =
      execute.(
        first_card,
        "inaugural_successor",
        %{return_data | "expected_sequence" => first_card["sequence"] - 1},
        holding
      )

    {:error, _} =
      execute.(first_card, "inaugural_successor", return_data, "unrelated-disposable-holding")

    {:error, _} =
      AtRestNativeIII.operate(
        nil,
        room,
        AtRestNativeIII.initial(),
        %{
          "action" => "poof-opening",
          "door" => "ROOMING/01",
          "receiver" => two["key"],
          "address" => [0, 0]
        },
        "ROOMING/01"
      )

    true = InauguralComingAboard.successor_candidate(admitted_wrong_order) == nil

    %{
      fixture: index,
      chosen_door: "ROOMING/01",
      valid_first: get_in(first_card, ~w(inaugural_coming_aboard evidence pocket)),
      valid_second: get_in(rightful, ~w(inaugural_coming_aboard successor source)),
      retained_first: get_in(rightful, ~w(inaugural_coming_aboard evidence pocket)),
      second_as_first_accepted_by_detached_confirmation:
        get_in(admitted_wrong_order, ~w(inaugural_coming_aboard evidence pocket)),
      second_as_first_refused_by_native_poof: true,
      stale_sequence_refused: true,
      same_coordinates_other_commitment_refused: true,
      foreign_holding_successor_refused: true,
      material_receipt: nil
    }
  end

piece = CardRelationings.source()["piece"]
segments = piece["lower"] ++ piece["upper"]
endpoints = Enum.flat_map(segments, fn [a, b] -> [a, b] end)

surveys =
  Enum.map(ResponsiveApproach.source()["doors"], fn door ->
    rotation = CardThreshold.gallery_rotation(door["id"])
    read = AtRestRoomingSurvey.read(rotation)
    first = hd(rotation.pockets)

    read
    |> Map.take([
      :door,
      :source,
      :opening,
      :native_receivers,
      :survey,
      :pair,
      :charts,
      :repinning
    ])
    |> Map.put(
      :first_optics,
      Map.new(first.optics, fn {chart, optical} ->
        {chart,
         %{
           eye: optical["eye"]["receiving"],
           light: optical["projection"]["receiving"],
           directed_receiver: optical["directedReceiving"]
         }}
      end)
    )
  end)

record = %{
  executable: expected,
  geometry_revision: scene.geometry_revision,
  archive_path: body_path,
  archive:
    Map.take(archive, ~w(source sourceSHA256 scope landmarks reciprocalLandmarks segments)),
  scoped_inventory: %{
    lawful_segments: length(segments),
    lawful_endpoints: length(endpoints),
    unique_lawful_coordinates: length(Enum.uniq(endpoints)),
    motor_witness_points: length(get_in(motor, ~w(composition points)))
  },
  native_sources: Map.take(medium, ~w(groundward seat sacral hips eye soundCup)),
  stock: Map.take(world["stock"], ~w(cb:seat cb:seat-back cb:glass cb:table)),
  optics: optics,
  native_tenth_reference: medium["zero"],
  survey: surveys,
  charts: charts,
  detached_first_confirmation: detached
}

IO.puts(Jason.encode!(StandingGeometryCapture.normalize(record)))
