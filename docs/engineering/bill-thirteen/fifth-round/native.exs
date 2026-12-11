# In-memory controls at the Fourth checkpoint. Signed historical fixture values
# exercise inheritance; they do not establish a live gesture for those values.
import ExUnit.Assertions

alias PublicSituationMachineTurnZero.Architecture.{
  CardMotor,
  Computatorium,
  FurnishingSurface,
  InauguralComingAboard,
  ResponsiveApproach,
  SituatedCamera,
  TheatreStanding
}

holding = "fifth-inspection-synthetic"

command = fn cards, operation, data ->
  CardMotor.command(cards, :ft, operation, Map.put(data, "holding", holding))
end

{:ok, seated} = command.(CardMotor.initial(), "inaugural_seat", %{})
{:ok, within} = command.(seated, "inaugural_within", %{})
approach = ResponsiveApproach.initial()

{:ok, lock} =
  InauguralComingAboard.prospect(
    "ROOMING/01",
    "rooming:pretend/01/pocketing/01",
    [0, 0],
    approach
  )

{:ok, confirmed} = command.(within, "inaugural_confirm", %{"lock" => lock})

results =
  for {bearing, explicit?} <- [{0, false}, {-35, false}, {lock["bearing"], false}, {-35, true}] do
    fixture = put_in(confirmed, ["inaugural_coming_aboard", "evidence", "bearing"], bearing)

    {:ok, drafted} =
      command.(fixture, "ordinary_text", %{"text" => "Synthetic signed Bearing", "turn" => "0"})

    draft =
      if explicit? do
        point = %{
          "action" => "point",
          "along" => 0,
          "pivot" => 9,
          "address" => [0.2, 0.1],
          "occasion" => FurnishingSurface.ordinary_occasion(drafted)
        }

        {:ok, elected} = command.(drafted, "ordinary_regarding", point)
        elected
      else
        drafted
      end

    {:ok, ready} = command.(draft, "ordinary_square", %{"index" => 3})
    proposal = FurnishingSurface.ordinary_proposal(ready)
    token = FurnishingSurface.token(ready, proposal)
    {:ok, material} = command.(ready, "surface_open", %{"token" => token})
    record = TheatreStanding.current_turn(material)["reciprocalSuccession"]
    assert record["bearing"] == proposal["bearing"]
    assert record["bearingSource"] == proposal["bearingSource"]

    if explicit? do
      assert record["bearingSource"] == "directed optical election"
      assert record["bearing"] == proposal["opticalPurchase"]["bearing"]
      assert record["bearing"] != bearing
    else
      assert record["bearing"] == bearing
      assert record["bearingSource"] == "signed inaugural Pocketing Confirmationing"
    end

    %{
      fixtureBearing: bearing,
      explicitOpticalElection: explicit?,
      result: Map.take(record, ~w(bearing bearingSource turn))
    }
  end

camera =
  for station <- [0, 5, 0] do
    SituatedCamera.read(Computatorium.reference(), %{approach | bar_scan: station}, "A")
    |> Map.take([:available, :aperture_parameter, :tamping_parameter, :material, :camera])
  end

assert Enum.map(camera, & &1.available) == [false, true, false]
assert length(Enum.uniq_by(camera, & &1.material)) == 1
IO.puts(Jason.encode!(%{bearings: results, situatedCamera: camera}, pretty: true))
