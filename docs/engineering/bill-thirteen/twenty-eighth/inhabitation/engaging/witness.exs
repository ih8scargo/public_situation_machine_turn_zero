# From exact d4c0654 run MIX_ENV=test mix run --no-start /absolute/path/to/witness.exs.
alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  CardRelationings,
  CardThreshold,
  CivicInstrument,
  FurnishingSurface,
  OriginatingStanding,
  ProjectioningManifold,
  ResponsiveApproach,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.GeometryExploration
import ExUnit.Assertions
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [dot: 2, norm: 1, sub: 2]

[opening | _] = CivicInstrument.source()["cross"]["paths"]
[a, b, c, d] = Enum.take(opening, 4)
cage = hd(CardThreshold.source()["paths"]["c-cage"]) |> Enum.take(4)
pointing = OriginatingStanding.read()["pointing"]
[origin, forward] = pointing["outComparison"]
[_, backward] = pointing["reciprocalComparison"]
forward_contact = ProjectioningManifold.incidence(cage, origin, sub(forward, origin))
backward_contact = ProjectioningManifold.incidence(cage, origin, sub(backward, origin))

for hit <- [forward_contact, backward_contact] do
  refute hit && hit.inside && hit.parameter >= 0 && hit.parameter <= 1
end

diag = GeometryExploration.current_turn_measure()
assert_in_delta diag.actual_length, 6 * :math.sqrt(2), 1.0e-9

b_roundtrip =
  [a, b, c, d]
  |> Enum.map(fn point ->
    CardRelationings.native_point(CardRelationings.point(point, "B"), "B")
    |> sub(point)
    |> norm()
  end)
  |> Enum.max()

assert b_roundtrip < 1.0e-9

tamping =
  for yaw <- [0, 30, 90] do
    t = ResponsiveApproach.tamping(%{ResponsiveApproach.initial() | yaw: yaw})
    assert_in_delta dot(t.reading, t.transverse), 0, 1.0e-9
    %{yaw: yaw, reading: t.reading, transverse: t.transverse}
  end

initial = GeometryExploration.fixture_new()
refute GeometryExploration.eligible?(initial)
assert GeometryExploration.fixture(initial, :button_encounter) == {:error, :button_not_eligible}

order = [
  :encounter,
  :local_receipt,
  :appoint_presence,
  :presence,
  :exit,
  :restomp,
  :state_ready,
  :rezip
]

held =
  Enum.reduce(order, initial, fn op, value ->
    {:ok, next} = GeometryExploration.fixture(value, op)
    next
  end)

refute GeometryExploration.eligible?(held)
{:ok, ready} = GeometryExploration.fixture(held, :next_furnished)
assert GeometryExploration.eligible?(ready)
{:ok, encountered} = GeometryExploration.fixture(ready, :button_encounter)
assert encountered.index == 0 && encountered.from == "ZERO"

command = fn cards, op, data ->
  CardMotor.command(cards, :ft, op, Map.put(data, "holding", "synthetic"))
end

{:ok, cards} = command.(CardMotor.initial(), "ordinary_aboard", %{})
{:ok, drafted} = command.(cards, "ordinary_text", %{"text" => "C", "turn" => "0"})
revision = FurnishingSurface.digest("C")
placeholder_digest = FurnishingSurface.digest("synthetic fixture; no photo")

assert {:error, _} =
         command.(drafted, "ordinary_image", %{
           "revision" => "stale",
           "image_digest" => placeholder_digest
         })

{:ok, appointed} =
  command.(drafted, "ordinary_image", %{
    "revision" => revision,
    "image_digest" => placeholder_digest
  })

assert TheatreStanding.current_turn(appointed) == nil
{:ok, elected} = command.(appointed, "ordinary_square", %{"index" => 3})
p = FurnishingSurface.ordinary_proposal(elected)
token = FurnishingSurface.token(elected, p)
{:ok, acquired} = command.(elected, "surface_open", %{"token" => token})
turn = TheatreStanding.current_turn(acquired)
assert turn["index"] == 1
assert {:error, _} = command.(acquired, "surface_open", %{"token" => token})

IO.puts(
  Jason.encode!(
    %{
      diagonal: Map.take(diag, [:points, :center, :actual_length, :frame, :scope]),
      crossing: %{corners: [a, b, c, d], inverse_residual: b_roundtrip},
      handle: %{
        origin: origin,
        toward: forward,
        reciprocal: backward,
        forward_cage: forward_contact,
        backward_cage: backward_contact
      },
      tamping: tamping,
      button_fixture: %{
        ready_and_encountered: true,
        index: encountered.index,
        from: encountered.from
      },
      ordinary_material_control: %{
        turn: turn["index"],
        image_metadata: p["image"]["office"],
        scope:
          "Synthetic ordinary guard in default Rooming. No Chair photograph read or transferred."
      }
    },
    pretty: true
  )
)
