alias PublicSituationMachineTurnZero.Architecture.{
  AtRestCornering,
  AtRestNativeIII,
  AtRestSuccessor,
  CardMotor,
  CardThreshold,
  CivicInstrument,
  Computatorium,
  FurnishingSurface,
  GalleryInspection,
  InauguralComingAboard,
  ResponsiveApproach,
  SeatEqualization,
  TwoZeroLocalities,
  VolumetricStanding
}

{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(head)
[expected] = System.argv()
true = build == expected

holding = "station-25-cr293-synthetic"
door = InauguralComingAboard.prepared()
[first | _] = InauguralComingAboard.pockets(door)

{:ok, lock} =
  InauguralComingAboard.prospect(door, first["key"], [0, 0], ResponsiveApproach.initial())

initial =
  Enum.reduce(
    [
      {"inaugural_seat", %{"firstTouchInput" => %{"mode" => "keyboard-or-assistive"}}},
      {"inaugural_within", %{"direction" => 1}},
      {"inaugural_rooming", %{"door" => door}},
      {"inaugural_confirm", %{"lock" => lock}}
    ],
    CardMotor.initial(),
    fn {operation, fields}, cards ->
      {:ok, next} = CardMotor.command(cards, :ft, operation, Map.put(fields, "holding", holding))
      next
    end
  )

%{first: %{holding: ^holding}} = AtRestNativeIII.locative_receipts(initial)
standing = initial["inaugural_coming_aboard"]
nil = standing["firstHead"]
turn = to_string(SeatEqualization.read(initial)["turn"])
gallery = CardThreshold.gallery_rotation(door)
input = %{"pitch" => 0, "offset" => [0, 0, 0], "target" => 0}

heading = fn yaw ->
  %{render: %{origin: origin, aim: aim}, first_limit: limit} =
    GalleryInspection.pretend(gallery, Map.put(input, "yaw", yaw))

  radians = yaw * :math.pi() / 180

  %{
    degrees: yaw,
    direction_A: [:math.sin(radians), 0, :math.cos(radians)],
    original: origin,
    unrounded_aim: aim,
    gallery_limit: limit
  }
end

submit = fn cards, text, control ->
  CardMotor.command(cards, :ft, "ordinary_text", %{
    "text" => text,
    "turn" => turn,
    "expected_occasion" => FurnishingSurface.ordinary_occasion(cards),
    "bearing" => control.degrees,
    "direction" => control.direction_A
  })
end

alpha = heading.(-5.710593137499642)
beta = heading.(26.56505117707799)
true = alpha.direction_A != beta.direction_A
{:ok, a} = submit.(initial, "I", alpha)
{:ok, b} = submit.(initial, "I", beta)
{:ok, blank} = submit.(initial, " ", alpha)
{:ok, leading} = submit.(initial, " I", alpha)
{:ok, duplicate} = submit.(a, "I", beta)
{:ok, edit} = submit.(a, "I\u0301", beta)
{:ok, erase} = submit.(a, "", beta)

{:error, stale} =
  CardMotor.command(initial, :ft, "ordinary_text", %{
    "text" => "I",
    "turn" => turn,
    "expected_occasion" => "stale"
  })

first_head = &get_in(&1, ["inaugural_coming_aboard", "firstHead"])

heads = %{
  alpha: first_head.(a),
  beta: first_head.(b),
  blank: first_head.(blank),
  leading: first_head.(leading),
  duplicate: first_head.(duplicate),
  edit: first_head.(edit),
  erase: first_head.(erase)
}

true =
  heads.alpha == heads.beta and heads.alpha == heads.duplicate and
    heads.alpha == heads.edit and heads.alpha == heads.erase

nil = heads.blank
" " = heads.leading["character"]
"I" = heads.alpha["character"]
["character", "revision"] = Enum.sort(Map.keys(heads.alpha))

original_first = AtRestNativeIII.locative_receipts(initial).first
true = not is_nil(original_first)
original_touch = standing["firstTouch"]

true =
  Enum.all?([a, b, duplicate, edit, erase], fn cards ->
    captured = cards["inaugural_coming_aboard"]

    AtRestNativeIII.locative_receipts(cards).first == original_first and
      captured["firstTouch"] == original_touch and
      to_string(SeatEqualization.read(cards)["turn"]) == turn
  end)

world = Computatorium.native_world()
successor = AtRestSuccessor.read(CardMotor.initial(), nil)

IO.puts(
  Jason.encode!(%{
    build: build,
    branch_fixture: "identical synthetic confirmed FIRST",
    turn: turn,
    heading_alpha: alpha,
    heading_beta: beta,
    heads: heads,
    stale: stale,
    first_retained: true,
    first_touch_retained: true,
    first_touch: Map.drop(original_touch, ["holding"]),
    table: Map.new(~w(A B), &{&1, AtRestCornering.water_table(&1)}),
    nozzle: Map.new(~w(A B), &{&1, TwoZeroLocalities.read("origins", &1, initial).machine}),
    framing: Map.take(successor, [:frame, :offices, :recorded_landing, :local_up]),
    native_groundward: world["fixed"]["zero_one"],
    fixed_wall: world["fixed"]["wall"],
    axial: VolumetricStanding.registration()["axial"],
    civic_cob: CivicInstrument.source()["registration"]["cob"],
    civic_floor: CivicInstrument.source()["floor"]
  })
)
