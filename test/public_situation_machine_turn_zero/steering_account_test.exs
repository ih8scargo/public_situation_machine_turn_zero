defmodule PublicSituationMachineTurnZero.SteeringAccountTest do
  use ExUnit.Case, async: false

  alias PublicSituationMachineTurnZero.Grounding.SteeringAccount
  alias PublicSituationMachineTurnZeroWeb.Endpoint

  @tag :tmp_dir
  test "exact signed three-file Return, missing and altered resources, and wrong audience", %{
    tmp_dir: root
  } do
    original = System.get_env("PSM_STEERING_ALTERNATE_ROOT")
    System.put_env("PSM_STEERING_ALTERNATE_ROOT", root)

    on_exit(fn ->
      if original do
        System.put_env("PSM_STEERING_ALTERNATE_ROOT", original)
      else
        System.delete_env("PSM_STEERING_ALTERNATE_ROOT")
      end
    end)

    for [file | _] <- paths() do
      target = Path.join(root, file)
      File.mkdir_p!(Path.dirname(target))
      File.cp!(file, target)
    end

    identity = %{
      "audience" => "appointed",
      "holding" => "personal",
      "door" => "ROOMING/01",
      "turn" => 0
    }

    assert {:ok, docs} = SteeringAccount.snapshot(Endpoint, identity, nil, "primary")

    assert {:ok, %{"identity" => ^identity}} =
             SteeringAccount.restore(Endpoint, identity, docs, "alternate")

    assert {:error, reason} =
             SteeringAccount.restore(
               Endpoint,
               %{identity | "audience" => "other"},
               docs,
               "alternate"
             )

    assert reason =~ "audience"

    assert {:error, reason} =
             SteeringAccount.restore(
               Endpoint,
               identity,
               %{docs | "relationings" => docs["relationings"] <> "\n"},
               "alternate"
             )

    assert reason =~ "relationings.csv"

    [file | _] = hd(paths())
    target = Path.join(root, file)
    File.rm!(target)
    assert {:error, missing} = SteeringAccount.restore(Endpoint, identity, docs, "alternate")
    assert missing =~ file
    assert missing =~ "unavailable"
    File.write!(target, "other bytes")
    assert {:error, changed} = SteeringAccount.restore(Endpoint, identity, docs, "alternate")
    assert changed =~ "Changed or incompatible bytes"
    File.cp!(file, target)
    assert {:ok, _} = SteeringAccount.restore(Endpoint, identity, docs, "alternate")
  end

  test "the signed Sounding Return verifies the current exact browser consumer revision" do
    identity = %{
      "audience" => "appointed",
      "holding" => "personal",
      "door" => "ROOMING/01",
      "turn" => 0
    }

    reading = %{"sensory" => %{"table" => %{}, "jacket" => %{"acquired" => []}}}

    assert {:ok, docs} = SteeringAccount.snapshot(Endpoint, identity, reading, "primary")

    assert {:ok, %{"operation" => operation, "unavailableSensoryResources" => []}} =
             SteeringAccount.restore(Endpoint, identity, docs, "primary")

    consumer = operation["sensoryConsumers"]
    assert consumer == "b0506d092e62b946159d22449be087922e24e9ec"
    assert docs["furnishments"] =~ consumer
    assert docs["furnishments"] =~ "seventh-sounding.js"
    assert docs["furnishments"] =~ "exact optional resource"
  end

  defp paths do
    "priv/grounding/twenty-sixth/steering-resources.csv"
    |> File.read!()
    |> String.split(~r/\r?\n/, trim: true)
    |> tl()
    |> Enum.map(&String.split(&1, ","))
  end
end
