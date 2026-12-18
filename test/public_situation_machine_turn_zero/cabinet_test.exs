defmodule PublicSituationMachineTurnZero.Grounding.CabinetTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  import Phoenix.LiveViewTest, only: [render_component: 2]

  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZeroWeb.ShellhouseView

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    CardThreshold,
    ConstitutionalAlignment,
    FurnishingSurface,
    HarborMouthing,
    RibbonSection,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.Standing

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, scale: 2, sub: 2, unit: 1]

  @moduletag :tmp_dir

  setup %{tmp_dir: root} do
    File.chmod!(root, 0o700)

    keys = ["PSM_GROUNDWARD_CABINET_ROOT", "PSM_COMPOSITION_FIXTURE_DB"]
    original = Map.new(keys, &{&1, System.get_env(&1)})
    routes = Application.fetch_env(:public_situation_machine_turn_zero, :dev_routes)

    on_exit(fn ->
      for {key, value} <- original do
        if value, do: System.put_env(key, value), else: System.delete_env(key)
      end

      case routes do
        {:ok, setting} ->
          Application.put_env(:public_situation_machine_turn_zero, :dev_routes, setting)

        :error ->
          Application.delete_env(:public_situation_machine_turn_zero, :dev_routes)
      end
    end)

    System.put_env("PSM_GROUNDWARD_CABINET_ROOT", root)
    System.put_env("PSM_COMPOSITION_FIXTURE_DB", Repo.config()[:database])
    Application.put_env(:public_situation_machine_turn_zero, :dev_routes, true)

    :ok
  end

  test "owned physical file, consented reciprocal G, access and integrity refusal", %{
    tmp_dir: root
  } do
    owner = Ecto.UUID.generate()
    assert {:ok, _} = ground(owner, "personal", 0)
    [pocket | _] = CardThreshold.source()["pockets"]

    for {operation, params} <- [
          {"originate_rooming", %{"name" => "Bounded"}},
          {"elect_pocket", %{"id" => pocket["key"]}},
          {"open_pocket", %{"id" => pocket["key"], "preceding" => 0}},
          {"fashion", %{"text" => "G", "door" => "ROOMING/01"}}
        ] do
      assert {:ok, _} = Grounding.card_event(owner, :ft, operation, params, CardMotor.initial())
    end

    assert {:ok, %{files: []}} = Grounding.cabinet(owner, :ft)

    assert {:error, :unauthorized} =
             Grounding.cabinet(owner, :tf, "preserve", "card-pretend/1", "personal")

    assert {:error, :cabinet_unavailable} = Grounding.cabinet(Ecto.UUID.generate(), :ft)

    assert {:ok, %{"cardMotor" => card}} = Grounding.read(owner)
    material = CardMotor.rooming_piece(card)

    assert {:ok, %{files: [%{status: :verified, entry: entry, material: %{"text" => "G"}}]}} =
             Grounding.cabinet(owner, :ft, "preserve", material["id"], "personal")

    assert {:ok, %{files: [%{entry: ^entry}]}} =
             Grounding.cabinet(owner, :ft, "preserve", material["id"], "personal")

    reference = entry["reference"]
    assert {:error, _} = Grounding.cabinet(owner, :ft, "horn", reference, "personal")
    assert {:ok, _} = ground(owner, "work", 1)
    assert {:ok, _} = Grounding.cabinet(owner, :ft, "consent", nil, "work")
    assert {:ok, _} = ground(owner, "personal", 2)
    assert {:ok, _} = Grounding.cabinet(owner, :ft, "horn", reference, "personal")
    assert {:ok, _} = ground(owner, "work", 3)

    assert {:ok, %{files: [%{entry: delivered, status: :verified, material: %{"text" => "G"}}]}} =
             Grounding.cabinet(owner, :tf)

    assert delivered["receivedAt"] == "work"
    assert delivered["digest"] == entry["digest"]
    assert delivered["reference"] == reference
    assert delivered["orientation"]["face"] == "B"

    [physical] = Path.wildcard(Path.join([root, "*", "*.json"]))

    assert {:ok, %{"text" => "G", "via" => "constitutional:HERE"}} =
             physical |> File.read!() |> Jason.decode()

    File.write!(physical, "altered outside the Machine")

    assert {:ok, %{files: [%{status: :unavailable, material: nil}]}} =
             Grounding.cabinet(owner, :tf)
  end

  test "OUTING AMONG WITH reads a received scope without creating a receipt or changing custody" do
    owner = Ecto.UUID.generate()
    assert {:ok, _} = ground(owner, "personal", 0)

    for {operation, params} <- [
          {"ordinary_aboard", %{}},
          {"ordinary_text", %{"text" => "Synthetic Ribbon section", "turn" => "0"}},
          {"ordinary_square", %{"index" => 3}}
        ] do
      assert {:ok, _} = Grounding.card_event(owner, :ft, operation, params, CardMotor.initial())
    end

    cards = Grounding.diorama_standing(owner).cards
    proposal = FurnishingSurface.ordinary_proposal(cards)
    token = FurnishingSurface.token(cards, proposal)

    assert {:ok, acquired} =
             Grounding.card_event(owner, :ft, "surface_open", %{"token" => token}, cards)

    material = acquired["piece"]["id"]

    assert {:ok, _} =
             Grounding.card_event(
               owner,
               :ft,
               "appoint_harbor_mouthing",
               %{"material" => material},
               acquired
             )

    assert {:ok, %{files: [%{entry: file}]}} = Grounding.cabinet(owner, :ft)

    reference = file["reference"]
    assert {:error, _} = Grounding.outing_projection(owner, "personal", reference, "A", 0)
    assert {:ok, _} = ground(owner, "work", 1)
    assert {:error, _} = Grounding.outing_projection(owner, "work", reference, "A", 0)
    assert {:ok, _} = Grounding.cabinet(owner, :ft, "consent", nil, "work")
    assert {:error, message} = Grounding.outing_projection(owner, "work", reference, "A", 0)
    assert message =~ "lack a registered common receiver"

    receipt = TheatreStanding.current_turn(acquired)["reciprocalSuccession"]
    section = RibbonSection.section(receipt["road"])["native"]
    cap = section["faces"] |> hd() |> Enum.map(&CardRelationings.point(&1, "B"))
    [a, b, c | _] = cap
    front = unit(cross(sub(b, a), sub(c, b)))
    side = unit(sub(b, a))
    forward = scale(front, -1)
    up = unit(cross(forward, side))
    center = cap |> Enum.reduce([0, 0, 0], &add/2) |> scale(0.25)
    eye = add(center, scale(front, 2))

    # Supply an expressly synthetic comparison to the receiving Standing. The
    # ordinary read path has no operation for issuing or transferring this grant.
    standing = Repo.get!(Standing, owner)

    comparison = %{
      "source" => "fixture/common/1",
      "eye" => eye,
      "basis" => [side, up, forward],
      "occluders" => []
    }

    scoped =
      put_in(standing.standing, ["lanes", "work", "outing_frames"], %{
        "personal" => %{"comparison" => comparison}
      })

    Repo.update!(Ecto.Changeset.change(standing, standing: scoped))
    start = Repo.get!(Standing, owner)

    assert {:ok, first} = Grounding.outing_projection(owner, "work", reference, "A", 0)
    assert {:ok, second} = Grounding.outing_projection(owner, "work", reference, "A", 24)
    first_read = Enum.map(first["points"], & &1["projection"])
    second_read = Enum.map(second["points"], & &1["projection"])
    assert Enum.any?(first_read, &is_list/1)
    assert Enum.any?(second_read, &is_list/1)
    assert first_read != second_read
    assert first["revision"] == receipt["revision"]
    assert first["receipt"] == nil && second["receipt"] == nil
    assert Enum.all?(first["points"] ++ second["points"], &(&1["inverseResidual"] < 1.0e-9))
    assert {:error, _} = Grounding.outing_projection(owner, "work", "stale", "A", 0)

    assert {:error, _} =
             Grounding.outing_projection(Ecto.UUID.generate(), "work", reference, "A", 0)

    assert Repo.get!(Standing, owner) == start
    assert {:ok, %{files: []}} = Grounding.cabinet(owner, :tf)
  end

  test "the live Harbor Tail reads the filed event in both charts without advancing its TURN" do
    owner = Ecto.UUID.generate()
    assert {:ok, _} = ground(owner, "personal", 0)

    for {operation, params} <- [
          {"ordinary_aboard", %{}},
          {"ordinary_text", %{"text" => "Synthetic Harbor Tail", "turn" => "0"}},
          {"ordinary_square", %{"index" => 3}}
        ] do
      assert {:ok, _} = Grounding.card_event(owner, :ft, operation, params, CardMotor.initial())
    end

    cards = Grounding.diorama_standing(owner).cards
    proposal = FurnishingSurface.ordinary_proposal(cards)
    token = FurnishingSurface.token(cards, proposal)

    assert {:ok, acquired} =
             Grounding.card_event(owner, :ft, "surface_open", %{"token" => token}, cards)

    material = acquired["piece"]["id"]

    assert {:ok, appointed} =
             Grounding.card_event(
               owner,
               :ft,
               "appoint_harbor_mouthing",
               %{"material" => material},
               acquired
             )

    for face <- ~w(A B), do: assert(HarborMouthing.read(appointed, face)["tailPinning"] == nil)

    assert {:ok, %{files: [%{entry: file}]}} = Grounding.cabinet(owner, :ft)
    operation = "reappoint_harbor_tail"
    candidate = HarborMouthing.candidate(appointed, operation)
    data = Map.take(candidate, ~w(holding material))

    assert {:error, _} =
             CardMotor.command(appointed, :tf, operation, Map.put(data, "degrees", "9"))

    signed_tails =
      for degrees <- ["9", "-9"], into: %{} do
        assert {:ok, pinned} =
                 Grounding.card_event(
                   owner,
                   :ft,
                   operation,
                   Map.put(data, "degrees", degrees),
                   appointed
                 )

        turn = TheatreStanding.current_turn(pinned)
        assert turn["index"] == file["turn"]
        assert pinned["piece"]["id"] == material
        file_event = HarborMouthing.filed_event(pinned, file)
        tail_event = Enum.find(pinned["events"], &(&1["operation"] == operation))
        before = Repo.get!(Standing, owner)

        for face <- ~w(A B) do
          live = HarborMouthing.read(pinned, face)
          assert {:ok, filed} = HarborMouthing.observation(pinned, file, file_event, face)
          tail = live["tailPinning"]
          assert tail == filed["tailPinning"]
          assert tail["occasion"] == tail_event["occasion"]
          assert tail["degrees"] == String.to_integer(degrees)
          assert tail["regardedTail"] == Enum.map(tail["tail"], &CardRelationings.point(&1, face))

          assert tail["regardedDirection"] ==
                   sub(
                     CardRelationings.point(tail["appointedDirection"], face),
                     CardRelationings.point([0, 0, 0], face)
                   )

          assert live["appointment"]["receipt"] == nil
          assert filed["secondYT"]["contact"] == nil
          assert filed["outerCourse"]["bellReceipt"] == nil

          html =
            render_component(&ShellhouseView.ordinary_waist/1,
              state: pinned,
              proposal: proposal,
              working: true,
              primary: face == "A",
              regarding: false,
              alignment: ConstitutionalAlignment.read(pinned, face)
            )

          assert html =~ ~s(id="harbor-tail-pinning")
          assert html =~ ~s(id="harbor-tail-form") == (face == "A")
        end

        assert Repo.get!(Standing, owner) == before
        {degrees, HarborMouthing.read(pinned, "A")["tailPinning"]}
      end

    assert signed_tails["9"]["regardedTail"] == signed_tails["-9"]["regardedTail"]
    refute signed_tails["9"]["regardedDirection"] == signed_tails["-9"]["regardedDirection"]
  end

  defp ground(owner, scope, revision),
    do:
      Grounding.command(owner, :ft, %{
        "action" => "ground",
        "expected" => revision,
        "scope" => scope
      })
end
