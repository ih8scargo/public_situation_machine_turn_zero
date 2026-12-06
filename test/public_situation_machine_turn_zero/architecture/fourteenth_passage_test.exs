defmodule PublicSituationMachineTurnZero.FourteenthPassageTest do
  use ExUnit.Case, async: false

  alias Ecto.Adapters.SQL.Sandbox
  alias PublicSituationMachineTurnZero.Repo
  alias PublicSituationMachineTurnZero.Architecture.{Record, TenthMaterial}
  alias TenthMaterial.{Directional, Passage}

  @source "docs/architecture/inspectioning/one-working-machine/composition.json"
  @elected %{phase: :pocketing, room: "ROOMING/01"}
  @fields %{
    "field" => "seat",
    "name" => "The retained Seat",
    "where" => "From the signed HERE",
    "words" => "An ordinary authored TERM",
    "region" => "center",
    "wedging" => "center"
  }

  test "the signed SEAM refuses reverse, displaced and substituted near apertures" do
    seam = %{
      "id" => "AI:seam",
      "nearAperture" => "near-aperture:monitor-center",
      "from" => [1, 2.4, -1],
      "toward" => [5, 2.4, -1],
      "center" => [3, 2.4, -1],
      "normal" => [0, 0, 1],
      "comparisonFrom" => [3, 2.4, -2.5],
      "comparisonToward" => [3, 2.4, 0.5]
    }

    assert Passage.signed_crossing(seam) == {:ok, [3.0, 2.4, -1.0]}

    reversed = %{seam | "comparisonFrom" => [3, 2.4, 0.5], "comparisonToward" => [3, 2.4, -2.5]}
    assert Passage.signed_crossing(reversed) == {:error, :seam}

    displaced = %{seam | "comparisonFrom" => [4, 2.4, -2.5], "comparisonToward" => [4, 2.4, 0.5]}
    assert Passage.signed_crossing(displaced) == {:error, :seam}
    assert Passage.signed_crossing(%{seam | "id" => "seam"}) == {:error, :seam}
  end

  @tag database: true
  test "the current A qualifies once, NEW WEDGING changes its Back Plane, and prior B remains exact" do
    own_fixture()
    owner = Ecto.UUID.generate()

    prepare = %{"action" => "prepare", "expected" => 0, "material" => @fields}
    assert {:error, :pocketing} = TenthMaterial.command_fourteenth(owner, :ft, prepare, nil)
    assert {:ok, initial} = TenthMaterial.command_fourteenth(owner, :ft, prepare, @elected)
    assert Directional.readback(initial)["b"]["standing"] == nil

    furnish = material_command(initial, "furnish")

    assert {:error, :unauthorized} =
             TenthMaterial.command_fourteenth(owner, :tf, furnish, @elected)

    assert {:error, :seam} =
             TenthMaterial.command_fourteenth(
               owner,
               :ft,
               %{furnish | "action" => "restep"},
               @elected
             )

    assert {:error, :unrelated} =
             TenthMaterial.command_fourteenth(
               owner,
               :ft,
               %{furnish | "term" => "foreign"},
               @elected
             )

    assert {:ok, backed} = TenthMaterial.command_fourteenth(owner, :ft, furnish, @elected)
    held = backed["standing"]
    assert held["text"] == @fields["words"]
    assert held["receipt"] == nil
    assert held["physicalPassage"]["margin"] == -0.15
    assert held["passage"]["backPlane"]["origin"] == [6.75, 3.02, -2.0]
    assert held["passage"]["course"] == [[3, 2.4, -2.5], [3.0, 2.4, -1.0], [3, 2.4, 0.5]]
    assert Directional.readback(backed)["b"]["standing"]["passage"] == held["passage"]
    assert {:error, :stale} = TenthMaterial.command_fourteenth(owner, :ft, furnish, @elected)

    pending =
      prepare
      |> Map.put("expected", backed["revision"])
      |> put_in(["material", "words"], "The next prospective TERM")

    assert {:ok, next} = TenthMaterial.command_fourteenth(owner, :ft, pending, @elected)
    rehearse = Map.put(material_command(next, "rehearse"), "changes", %{"wedging" => "above"})
    assert {:ok, modified} = TenthMaterial.command_fourteenth(owner, :ft, rehearse, @elected)
    assert modified["standing"] == held
    assert {:ok, prospective} = Passage.back_plane(modified["draft"])
    assert prospective["origin"] == [6.75, 3.02, -2.125]
    assert Directional.readback(modified)["b"]["standing"]["passage"] == held["passage"]

    assert {:ok, advanced} =
             TenthMaterial.command_fourteenth(
               owner,
               :ft,
               material_command(modified, "furnish"),
               @elected
             )

    assert advanced["earlier"] == [held]
    assert advanced["standing"]["passage"]["backPlane"] == prospective
    assert advanced["standing"]["receipt"] == nil
  end

  defp material_command(state, action) do
    draft = state["draft"]

    %{
      "action" => action,
      "expected" => state["revision"],
      "term" => draft["term"],
      "material" => draft["material"]
    }
  end

  defp own_fixture do
    otp = :public_situation_machine_turn_zero
    previous_routes = Application.fetch_env(otp, :dev_routes)
    previous_fixture = System.get_env("PSM_COMPOSITION_FIXTURE_DB")
    Application.put_env(otp, :dev_routes, true)
    System.put_env("PSM_COMPOSITION_FIXTURE_DB", Repo.config()[:database])

    owner = Sandbox.start_owner!(Repo)

    on_exit(fn ->
      Sandbox.stop_owner(owner)

      case previous_routes do
        {:ok, flag} -> Application.put_env(otp, :dev_routes, flag)
        :error -> Application.delete_env(otp, :dev_routes)
      end

      if previous_fixture,
        do: System.put_env("PSM_COMPOSITION_FIXTURE_DB", previous_fixture),
        else: System.delete_env("PSM_COMPOSITION_FIXTURE_DB")
    end)

    fixture = @source |> File.read!() |> Jason.decode!()
    <<uuid::binary-size(16), _::binary>> = Base.decode16!(fixture["revision"], case: :lower)
    Repo.insert!(%Record{id: Ecto.UUID.load!(uuid), standing: fixture})
  end
end
