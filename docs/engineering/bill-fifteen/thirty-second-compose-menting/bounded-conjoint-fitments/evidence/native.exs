alias PublicSituationMachineTurnZero.Architecture.{
  AnchoredProjectioning,
  AtRestAxleSection,
  AtRestBoundedFurnishing,
  AtRestGlass,
  AtRestOnOn,
  AtRestScene,
  AtRestSuccessor,
  AtRestTableGauge,
  CardMotor,
  CardRelationings,
  Computatorium,
  ConstitutionalAlignment,
  EmbodiedRegarding,
  FifteenthContraption,
  FurnishingSurface,
  InauguralComingAboard,
  NinthPerch,
  OrdinaryFraming,
  ProjectioningManifold,
  ResponsiveApproach,
  TheatreStanding,
  VolumetricStanding
}

holding = "detached-conjoint-fitments"

command = fn state, name, params ->
  CardMotor.command(state, :ft, name, Map.put(params, "holding", holding))
end

initial = CardMotor.initial()
door = InauguralComingAboard.prepared()
[pocket | _] = InauguralComingAboard.pockets(door)
{:ok, seated} = command.(initial, "inaugural_seat", %{})
{:ok, within} = command.(seated, "inaugural_within", %{"direction" => 1})
{:ok, roomed} = command.(within, "inaugural_rooming", %{"door" => door})

{:ok, lock} =
  InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

{:ok, confirmed} = command.(roomed, "inaugural_confirm", %{"lock" => lock})
{:ok, draft} = command.(confirmed, "ordinary_text", %{"text" => "T", "turn" => "0"})

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
revision = ["detached-conjoint-fitments", draft["sequence"]]
{:ok, origin} = AtRestOnOn.begin(draft, sources, holding, revision)

move = fn station, side ->
  AtRestOnOn.operate(origin, revision, %{
    "token" => origin.token,
    "operation" => "move",
    "station" => station,
    "source" => origin.instrument.bar.source,
    "point" => origin.instrument.bar.center,
    "side" => side
  })
end

stations =
  for side <- ["A", "B"], station <- [-5, -1, 1, 5] do
    {:ok, moved, read} = move.(station, side)

    {:ok, restored, %{returned: true}} =
      AtRestOnOn.operate(moved, revision, %{"token" => moved.token, "operation" => "return"})

    true = restored.approach == origin.approach

    %{
      side: side,
      station: station,
      folded: moved.approach.bar_scan,
      exact_return: true,
      selection_kind: read.selectioning.kind
    }
  end

{:error, refused_station} = move.(6, "A")
{:ok, moved, _} = move.(1, "A")

{:ok, closed, _} =
  AtRestOnOn.closure(moved, revision, draft, holding, %{
    "action" => "begin",
    "token" => moved.token
  })

closure_command = fn action, state ->
  AtRestOnOn.closure(state, revision, draft, holding, Map.put(action, "token", state.token))
end

{:ok, centered, center_reply} = closure_command.(%{"action" => "fit", "value" => "first"}, closed)
{:ok, half, half_reply} = closure_command.(%{"action" => "half"}, centered)
{:ok, full, full_reply} = closure_command.(%{"action" => "half"}, half)
{:error, occupied} = closure_command.(%{"action" => "fit", "value" => "coincident"}, full)
{:error, entry} = closure_command.(%{"action" => "entry"}, full)
{:error, ceiling} = OrdinaryFraming.inspect(draft, holding)
{:error, qualified_entry} = OrdinaryFraming.admit(draft, "whole")
nil = TheatreStanding.current_turn(draft)
nil = draft["piece"]

{:ok, restored, %{returned: true}} =
  AtRestOnOn.operate(full, revision, %{"operation" => "return", "token" => full.token})

true = restored.approach == origin.approach
nil = restored.closure

xt_toward_yt = Enum.find(Computatorium.registration().inscriptions, &(&1.id == "xt-toward-yt"))
[_, terminus] = xt_toward_yt.points

{:error, terminus_purchase} =
  AtRestOnOn.operate(restored, revision, %{
    "token" => restored.token,
    "operation" => "move",
    "station" => 1,
    "source" => restored.instrument.bar.source,
    "point" => terminus,
    "side" => "A"
  })

glass = AtRestGlass.read(draft)
perch = NinthPerch.read()
world = Computatorium.native_world()
reliable = ProjectioningManifold.reliable()
body = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")
proposal = FurnishingSurface.ordinary_proposal(draft)
road = FurnishingSurface.road_registration(proposal)

prior_comparison = %{
  "index" => 0,
  "origin" => origin.instrument.from_here,
  "plane" => reliable["here"]
}

prospective_purchase = ConstitutionalAlignment.purchase(prior_comparison, reliable["staging"])

gauge_source =
  File.read!("docs/architecture/inspectioning/one-working-machine/fountain-geometry-sources.json")
  |> Jason.decode!()

shoe_authority =
  File.read!(
    "docs/architecture/inspectioning/one-working-machine/fifteenth-contraption-authority.json"
  )
  |> Jason.decode!()

{:ok, pedal} = FifteenthContraption.terminal_contact(shoe_authority)

{:error, :pedal_contact} =
  FifteenthContraption.terminal_contact(put_in(shoe_authority, ["pedal", "bearing"], [0, 1, -1]))

{:ok, rehearsal} =
  Enum.reduce(~w(start pivot step lower regard return), {:ok, FifteenthContraption.inactive()}, fn
    action, {:ok, state} -> FifteenthContraption.advance(state, action, nil)
  end)

true = rehearsal == FifteenthContraption.inactive()
{executable, 0} = System.cmd("git", ["rev-parse", "HEAD"])
b_point = &CardRelationings.point(&1, "B")

bounded =
  if Code.ensure_loaded?(AtRestBoundedFurnishing) do
    modes =
      for mode <- ~w(toy tables pedal), into: %{} do
        {mode, apply(AtRestBoundedFurnishing, :read, [mode, draft, sources, moved])}
      end

    scans =
      for state <- [moved, full] do
        {:ok, unchanged, result} =
          apply(AtRestOnOn, :scan, [state, revision, %{"token" => state.token}])

        true = unchanged == state
        nil = result.scan.receipt
        result.scan
      end

    %{modes: modes, scans: scans}
  end

IO.puts(
  Jason.encode!(%{
    executable: String.trim(executable),
    bounded_furnishing: bounded,
    chart: %{
      origin: b_point.([0, 0, 0]),
      unit_points: Enum.map([[1, 0, 0], [0, 1, 0], [0, 0, 1]], b_point)
    },
    glass: Map.take(glass, [:glass, :one, :two, :receiver, :eye, :light, :addresses]),
    instrument: origin.instrument,
    stock:
      Map.merge(
        Map.new(world["stock"], fn {id, item} -> {id, item["bounds"]} end),
        Map.new(perch.supports ++ [perch.plate], fn item -> {"ninth:" <> item.id, item.bounds} end)
      ),
    registered: %{
      body: Map.take(body, ~w(seat cross eye sacral hips)),
      table: AtRestTableGauge.table(),
      gauge: AtRestTableGauge.gauge(),
      half: AtRestTableGauge.signed_half(),
      flats: AtRestTableGauge.flats(),
      perch:
        Map.take(perch, [
          :source,
          :readable,
          :aperture,
          :origin,
          :groundward,
          :optics,
          :eighth_reference
        ]),
      cylinder: Computatorium.reference().cylinder,
      volume: VolumetricStanding.registration(),
      post: world["fixed"]["post"],
      historical_gauge: gauge_source["gauge"],
      road: Computatorium.ordinary_road_measures(road),
      variance:
        Enum.map(
          [nil, 0, 0.25, 0.5, 0.75, 1],
          &AnchoredProjectioning.variance(road["developed"], road["chord"], &1)
        )
    },
    on_on: %{stations: stations, refused_station: refused_station},
    walking: %{
      native_pedal: pedal,
      axle_coupon: AtRestAxleSection.read(),
      body_landmarks:
        Map.take(
          gauge_source["body"]["landmarks"],
          ~w(Lhip Rhip Lknee Rknee Lankle Rankle Ltoe Rtoe)
        ),
      road_under:
        Map.take(
          gauge_source["route"],
          ~w(id under lowCrossing departure profile projection receiver nativeRefusal)
        ),
      draft_road: Map.take(road, ~w(source developed chord path)),
      foot_comparison: shoe_authority["pedal"],
      pan: shoe_authority["pan"],
      retained_refusal: shoe_authority["nativeRefusal"],
      opposite_bearing: "pedal_contact",
      exact_pretend_return: rehearsal == FifteenthContraption.inactive()
    },
    recursive: %{
      alignment: prospective_purchase,
      xt_toward_yt: xt_toward_yt,
      refused_terminus_purchase: terminus_purchase,
      source:
        AtRestSuccessor.read(draft, holding)
        |> Map.take([:frame, :local_out, :local_up, :ceiling, :opening, :acquired]),
      fit: center_reply.closure.fit,
      light: Enum.map([center_reply, half_reply, full_reply], & &1.closure.light),
      refused_coincidence: occupied,
      refused_mount: entry,
      refused_ceiling: ceiling,
      refused_admission: qualified_entry,
      exact_return: origin.approach == restored.approach,
      existing_turn: TheatreStanding.current_turn(draft),
      acquired_piece: draft["piece"]
    }
  })
)
