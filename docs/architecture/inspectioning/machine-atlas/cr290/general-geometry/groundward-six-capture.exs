alias PublicSituationMachineTurnZero.Architecture.{
  AtRestNativeIII,
  AtRestRoomingSurvey,
  AtRestScene,
  AtRestStandingGeometry,
  AtRestStanchion,
  CardMotor,
  CardRelationings,
  CardThreshold,
  Computatorium,
  EncompassingCards,
  GalleryPlan,
  InauguralComingAboard,
  OriginatingStanding,
  ResponsiveApproach,
  TraversalingPurchase
}

[expected] = System.argv()
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
true = String.trim(head) == expected

world = Computatorium.native_world()
origin = TraversalingPurchase.medium()
stock = world["stock"]
things = Map.new(AtRestScene.read().things, &{&1.id, &1})
references = EncompassingCards.reference(things)
sources = ResponsiveApproach.source()
optics = Computatorium.optics()
body_path = "docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json"
body = body_path |> File.read!() |> Jason.decode!()
ribbon_path = "docs/architecture/inspectioning/one-working-machine/operating-witness.json"
ribbon = ribbon_path |> File.read!() |> Jason.decode!() |> get_in(~w(assembly ribbon))
pan_path = "docs/architecture/inspectioning/one-working-machine/fountain-geometry-sources.json"
pan = pan_path |> File.read!() |> Jason.decode!() |> Map.fetch!("route")

survey =
  Enum.map(sources["doors"], fn door ->
    gallery = CardThreshold.gallery_rotation(door["id"])
    read = AtRestRoomingSurvey.read(gallery)
    row = gallery.selected_plan
    first = hd(gallery.pockets)

    %{
      id: door["id"],
      corners: door["points"],
      survey: read.survey,
      source: door["source"],
      source_bearing: door["bearing"],
      boundary: row.cut,
      opposite: row.opposite,
      opening: read.opening,
      optional_receiver: read.pair.next_receiver,
      second_margin: Enum.at(read.pair.shell_margins, 1),
      second_plane:
        List.last(gallery.pockets) |> Map.take([:center, :footprint, :basis, :eight_plan]),
      opening_rays: Map.take(row.opening, [:own, :camera_door, :camera_shell]),
      first_optics:
        Map.new(first.optics, fn {chart, optical} ->
          {chart,
           %{
             eye: optical["eye"]["receiving"],
             light: optical["projection"]["receiving"],
             directed: optical["directedReceiving"]
           }}
        end),
      mounted: nil,
      repinning: Map.take(read.repinning, [:originating_pin, :receiving_face, :support, :trigger])
    }
  end)

one = hd(survey)
five = Enum.at(survey, 4)
eye_at = origin["eye"]

turn_h = [
  Enum.at(optics.invariant_camera, 0),
  Enum.at(eye_at, 1),
  Enum.at(optics.invariant_camera, 2)
]

[dx, _, dz] = five.source_bearing
reverse_five = [-dx, 0, -dz]

read_ray = fn from, direction ->
  GalleryPlan.read_opening(one.corners, from, direction)
  |> Map.take([:origin, :direction, :azimuth, :incidence, :jamb_margin, :charts])
end

room_rays = %{
  from_original_eye: read_ray.(eye_at, reverse_five),
  from_turned_plan_eye: read_ray.(turn_h, reverse_five),
  original_eye_forward_aim: read_ray.(eye_at, one.source_bearing),
  original_eye_opposite_sense: read_ray.(eye_at, five.source_bearing)
}

[opening, following] = InauguralComingAboard.pockets("ROOMING/01")

{:ok, first} =
  InauguralComingAboard.prospect(
    "ROOMING/01",
    opening["key"],
    [0, 0],
    ResponsiveApproach.initial()
  )

{:ok, second} =
  InauguralComingAboard.prospect(
    "ROOMING/01",
    following["key"],
    [0, 0],
    ResponsiveApproach.initial()
  )

checks =
  for ordinal <- [1, 2] do
    holding = "groundward-disposable"
    owner_scope = "station25-owner-" <> to_string(ordinal)

    execute = fn cards, name, params ->
      fields = Map.merge(params, %{"holding" => holding, "locative_owner_scope" => owner_scope})
      CardMotor.command(cards, :ft, name, fields)
    end

    {:ok, seated} = execute.(CardMotor.initial(), "inaugural_seat", %{})
    {:ok, within} = execute.(seated, "inaugural_within", %{"direction" => 1})
    {:ok, roomed} = execute.(within, "inaugural_rooming", %{"door" => "ROOMING/01"})
    {:error, refusal} = execute.(roomed, "inaugural_confirm", %{"lock" => second})
    {:ok, confirmed} = execute.(roomed, "inaugural_confirm", %{"lock" => first})
    binding = InauguralComingAboard.successor_candidate(confirmed)
    true = binding["ownerScope"] == owner_scope

    {:ok, successor} =
      InauguralComingAboard.successor_prospect(
        confirmed,
        Map.merge(binding, %{
          "address" => [0.12, -0.08],
          "placement" => "from-within"
        }),
        owner_scope
      )

    {:error, _} =
      InauguralComingAboard.successor_prospect(confirmed, successor, "different-owner")

    params = %{
      "face" => "A",
      "lock" => successor,
      "expected_sequence" => confirmed["sequence"],
      "expected_holding" => holding
    }

    {:error, _} =
      execute.(confirmed, "inaugural_successor", %{
        params
        | "expected_sequence" => confirmed["sequence"] - 1
      })

    {:error, _} =
      execute.(confirmed, "inaugural_successor", %{
        params
        | "lock" => Map.put(successor, "ownerScope", "different-owner")
      })

    {:ok, retained} = execute.(confirmed, "inaugural_successor", params)

    {:error, _} =
      AtRestNativeIII.operate(
        nil,
        roomed,
        AtRestNativeIII.initial(),
        %{
          "action" => "poof-opening",
          "door" => "ROOMING/05",
          "receiver" => first["pocket"],
          "address" => [0, 0]
        },
        "ROOMING/05"
      )

    %{
      fixture: ordinal,
      raw_confirmation_refusal: refusal,
      opening: get_in(retained, ~w(inaugural_coming_aboard evidence pocket)),
      original:
        get_in(confirmed, ~w(inaugural_coming_aboard evidence)) ==
          get_in(retained, ~w(inaugural_coming_aboard evidence)),
      successor: get_in(retained, ~w(inaugural_coming_aboard successor source)),
      successor_address: get_in(retained, ~w(inaugural_coming_aboard successor address)),
      stale_refused: true,
      foreign_scope_refused: true,
      borrowed_five_refused: true,
      material_receipt: nil
    }
  end

record = %{
  executable: expected,
  world: Map.take(world, ~w(groundward fixed six eight)),
  stock: Map.take(stock, ~w(cb:seat cb:seat-back cb:glass cb:table)),
  body_path: body_path,
  archived_body: Map.take(body, ~w(scope source sourceSHA256 landmarks reciprocalLandmarks)),
  body_frame: Map.take(origin, ~w(groundward seat sacral hips eye soundCup)),
  table_and_camera: optics,
  ribbon_source: ribbon_path <> "#/assembly/ribbon",
  ribbon: Enum.slice(ribbon, 23, 9),
  pan_source: pan_path <> "#/route/nativeRefusal",
  pan_24: Map.take(pan, ~w(nativeRefusal nativeStation carrierSize)),
  rooming: survey,
  room_rays: room_rays,
  card_geometry:
    Map.new(~w(A B), fn chart ->
      tenth = references.charts[chart].tenth

      {chart,
       %{
         standing: AtRestStandingGeometry.read(chart, tenth),
         squares: CardRelationings.square_office_binding(chart).squares,
         tenth: tenth,
         stanchion: AtRestStanchion.reference_line(chart),
         bar: references.charts[chart].furnishing.bar,
         table_camera: CardRelationings.point(optics.invariant_camera, chart)
       }}
    end),
  pointing:
    Map.take(
      OriginatingStanding.read()["pointing"],
      ~w(source origin extent outComparison reciprocalComparison outAngleFromSeatedEyeDegrees tenthSeamMount)
    ),
  replayed_guards: checks
}

defmodule GroundwardCapture do
  def normalize(value) when is_tuple(value), do: value |> Tuple.to_list() |> normalize()
  def normalize(value) when is_struct(value), do: value |> Map.from_struct() |> normalize()

  def normalize(value) when is_map(value),
    do: Map.new(value, fn {key, v} -> {key, normalize(v)} end)

  def normalize(value) when is_list(value), do: Enum.map(value, &normalize/1)
  def normalize(value), do: value
end

IO.puts(Jason.encode!(GroundwardCapture.normalize(record)))
