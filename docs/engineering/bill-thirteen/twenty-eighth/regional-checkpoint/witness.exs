# Run against exact a3065f7 with MIX_ENV=test mix run --no-start.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  FurnishingSurface,
  TheatreStanding
}

hold = "bill-regional-inspection"

command = fn state, name, args ->
  CardMotor.command(state, :ft, name, Map.put(args, "holding", hold))
end

regard = fn state, args ->
  command.(
    state,
    "ordinary_regarding",
    Map.put(args, "occasion", FurnishingSurface.ordinary_occasion(state))
  )
end

text = fn state, body -> command.(state, "ordinary_text", %{"text" => body, "turn" => "0"}) end

read = fn state ->
  proposal = FurnishingSurface.ordinary_proposal(state)
  FurnishingSurface.ordinary_resolution(proposal, FurnishingSurface.road_registration(proposal))
end

point = %{"action" => "point", "along" => 0, "pivot" => 25, "address" => [0, 0]}

{:ok, seated} = command.(CardMotor.initial(), "ordinary_aboard", %{})
{:ok, one} = regard.(seated, point)
{:ok, authored} = text.(one, "G")
{:ok, bent} = regard.(authored, %{"action" => "interpolate", "index" => 2})
{:ok, returned} = regard.(bent, %{"action" => "interpolate", "index" => 4})
{:ok, two} = regard.(bent, %{point | "along" => 1, "pivot" => 35, "address" => [0.15, 0]})
assert read.(bent)["differentiatedAxle"]
assert read.(returned)["variance"]["coincident"]
refute read.(returned)["differentiatedAxle"]
assert FurnishingSurface.read(returned)["text"] == "G"
refute read.(two)["authoringFrame"]
assert read.(two)["variance"]["coincident"]
assert {:error, _} = regard.(two, %{"action" => "interpolate", "index" => 2})
assert is_nil(TheatreStanding.current_turn(two))

open = fn state ->
  {:ok, four} = command.(state, "ordinary_square", %{"index" => 3})
  proposal = FurnishingSurface.ordinary_proposal(four)
  token = FurnishingSurface.token(four, proposal)
  result = command.(four, "surface_open", %{"token" => token})

  observed =
    case result do
      {:ok, cards} ->
        turn = TheatreStanding.current_turn(cards)
        receipt = turn["reciprocalSuccession"]

        %{
          status: "acquired",
          turn: turn["index"],
          aperture: turn["aperture"],
          material: receipt["material"],
          revision: receipt["revision"],
          text: cards["piece"]["text"]
        }

      {:error, reason} ->
        %{status: "refused", reason: reason}
    end

  %{
    authoring_frame_present: is_map(proposal["authoringFrame"]),
    native_ready: FurnishingSurface.ordinary_ready?(four, proposal),
    pocket: proposal["pocket"],
    acquired: observed
  }
end

{:ok, fresh_two} = text.(two, "GS")
{:ok, resent} = text.(two, "G")
{:ok, whitespace_only} = text.(two, "G ")
old_open = open.(two)
fresh_open = open.(fresh_two)
resent_open = open.(resent)
whitespace_open = open.(whitespace_only)

assert %{authoring_frame_present: false, acquired: %{status: "acquired", text: "G"}} =
         old_open

assert %{authoring_frame_present: true, acquired: %{status: "acquired", text: "GS"}} =
         fresh_open

assert resent_open == old_open

assert %{authoring_frame_present: false, acquired: %{status: "acquired", text: "G "}} =
         whitespace_open

IO.puts(
  Jason.encode!(
    %{
      one_differentiated: true,
      one_reciprocal: Map.take(read.(returned)["variance"], ~w(coincident deltaA)),
      two_prepared: Map.take(read.(two)["variance"], ~w(coincident deltaA)),
      old_text_in_new_region: old_open,
      resent_text_in_new_region: resent_open,
      whitespace_edit_in_new_region: whitespace_open,
      fresh_text_in_new_region: fresh_open
    },
    pretty: true
  )
)
