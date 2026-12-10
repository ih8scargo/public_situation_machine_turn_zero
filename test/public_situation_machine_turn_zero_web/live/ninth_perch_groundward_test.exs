defmodule PublicSituationMachineTurnZeroWeb.NinthPerchGroundwardTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Architecture.{CardMotor, FurnishingSurface}
  alias PublicSituationMachineTurnZeroWeb.AtRestLive

  import Phoenix.LiveViewTest

  setup do
    cabinet = Path.join(System.tmp_dir!(), Ecto.UUID.generate())
    File.mkdir!(cabinet)
    File.chmod!(cabinet, 0o700)

    variables = %{
      "PSM_COMPOSITION_FIXTURE_DB" => Repo.config()[:database],
      "PSM_GROUNDWARD_CABINET_ROOT" => cabinet
    }

    previous = Map.new(variables, fn {name, _value} -> {name, System.get_env(name)} end)
    route = Application.fetch_env(:public_situation_machine_turn_zero, :dev_routes)
    System.put_env(variables)
    Application.put_env(:public_situation_machine_turn_zero, :dev_routes, true)

    on_exit(fn ->
      for {name, value} <- previous do
        if value, do: System.put_env(name, value), else: System.delete_env(name)
      end

      case route do
        {:ok, value} ->
          Application.put_env(:public_situation_machine_turn_zero, :dev_routes, value)

        :error ->
          Application.delete_env(:public_situation_machine_turn_zero, :dev_routes)
      end

      File.rm_rf!(cabinet)
    end)

    %{owner: Ecto.UUID.generate()}
  end

  test "NINTH elects the existing Groundward Folder and only the verified current File", %{
    conn: conn,
    owner: owner
  } do
    assert {:ok, folder} = Grounding.open_personal(owner, :ft)

    session = %{
      "appliance_presentation" => "thirtieth-at-rest",
      "appliance_build" => "ninth-perch-fixture",
      "tenth_machine_owner" => owner
    }

    assert {:ok, cards} =
             Grounding.card_event(owner, :ft, "ordinary_aboard", %{}, CardMotor.initial())

    point = %{
      "action" => "point",
      "along" => 0,
      "pivot" => 25,
      "address" => [0, 0],
      "occasion" => FurnishingSurface.ordinary_occasion(cards)
    }

    assert {:ok, regarded} = Grounding.card_event(owner, :ft, "ordinary_regarding", point, cards)

    assert {:ok, written} =
             Grounding.card_event(
               owner,
               :ft,
               "ordinary_text",
               %{"text" => "Synthetic Perch fixture", "turn" => "0"},
               regarded
             )

    assert {:ok, elected} =
             Grounding.card_event(owner, :ft, "ordinary_square", %{"index" => 3}, written)

    proposal = FurnishingSurface.ordinary_proposal(elected)
    token = FurnishingSurface.token(elected, proposal)

    assert {:ok, acquired} =
             Grounding.card_event(owner, :ft, "surface_open", %{"token" => token}, elected)

    assert {:ok, %{files: [%{status: :verified, entry: file}]}} = Grounding.cabinet(owner, :ft)
    assert file["material"] == acquired["piece"]["id"]
    assert {:ok, stored} = Grounding.read(owner)

    assert {:ok, view, _html} = live_isolated(conn, AtRestLive, session: session)
    render_hook(view, "at-rest-regard", %{"address" => "ninth-perch"})
    assert_reply view, %{context: %{selected: %{groundward: found}, standing: standing}}

    assert found.folder == Map.take(folder, ~w(id label))
    assert found.file == Map.take(file, ~w(reference material turn digest))
    assert standing.turn == 1
    refute Map.has_key?(found.file, "text")
    assert {:ok, ^stored} = Grounding.read(owner)
  end
end
