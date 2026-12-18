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

    assert_reply view,
                 %{
                   context:
                     %{selected: %{groundward: found}, standing: standing, scope: _} = context
                 }

    assert found.folder == Map.take(folder, ~w(id label))
    assert found.file == Map.take(file, ~w(reference material turn digest))
    assert standing.turn == 1
    assert found.file_status == :verified
    refute Map.has_key?(found.file, "text")
    assert has_element?(view, "#at-rest-groundward-open")

    packet =
      context
      |> Map.take([:scope, :geometry_revision, :receiver_revision])
      |> Map.put(:holding, folder["id"])

    render_hook(view, "at-rest-groundward", Map.merge(packet, %{action: "open", holding: "work"}))
    assert_reply view, %{refusal: "This Reading requires its exact signed Groundward Holding."}

    render_hook(view, "at-rest-groundward", Map.put(packet, :action, "open"))
    assert_reply view, %{reading: %{step: root, folder: %{"id" => "personal"}, file: nil}}

    render_hook(
      view,
      "at-rest-groundward",
      Map.merge(packet, %{action: "folder", id: "garden", step: root})
    )

    assert_reply view, %{reading: %{step: garden, folder: %{"children" => children}, file: nil}}
    %{"revision" => revision} = Enum.find(children, &(&1["id"] == "garden-notes"))

    election =
      Map.merge(packet, %{action: "file", id: "garden-notes", revision: revision, step: garden})

    render_hook(view, "at-rest-groundward", %{election | step: root})
    assert_reply view, %{refusal: "The Groundward Folder or File election has changed."}

    render_hook(view, "at-rest-groundward", %{election | revision: "stale"})

    assert_reply view, %{
      refusal: "Elect a readable File in this Folder at its exact source revision."
    }

    render_hook(view, "at-rest-groundward", %{election | id: "work-instructions"})

    assert_reply view, %{
      refusal: "Elect a readable File in this Folder at its exact source revision."
    }

    render_hook(view, "at-rest-groundward", election)

    assert_reply view,
                 %{
                   reading: %{
                     step: issued,
                     local_file: %{
                       id: "garden-notes",
                       name: "garden-notes.txt",
                       folder: "garden",
                       revision: ^revision
                     },
                     opening: %{offices: ["T THERE", "H HERE", "E ENGAGINGMENTING"], mounted: nil},
                     file: %{
                       "scope" => "personal",
                       "source" => "priv/grounding/garden-notes.txt",
                       "revision" => ^revision,
                       "preview" => preview
                     }
                   }
                 }

    assert preview == File.read!("priv/grounding/garden-notes.txt")

    assert {:ok, other, _html} =
             live_isolated(conn, AtRestLive,
               session: %{session | "tenth_machine_owner" => Ecto.UUID.generate()}
             )

    render_hook(other, "at-rest-regard", %{"address" => "ninth-perch"})
    assert_reply other, %{context: %{selected: %{groundward: %{folder: nil, file: nil}}}}
    render_hook(other, "at-rest-groundward", election)
    assert_reply other, %{refusal: "The signed NINTH Reading has changed."}

    render_hook(
      view,
      "at-rest-groundward",
      Map.merge(packet, %{action: "folder", id: "personal", step: issued})
    )

    assert_reply view, %{reading: %{step: parent, folder: %{"id" => "personal"}, file: nil}}
    render_hook(view, "at-rest-groundward", Map.merge(packet, %{action: "return", step: parent}))
    assert_reply view, %{reading: nil}
    render_hook(view, "at-rest-regard", %{"address" => "here"})
    render_hook(view, "at-rest-groundward", election)
    assert_reply view, %{refusal: "The signed NINTH Reading has changed."}

    System.delete_env("PSM_GROUNDWARD_CABINET_ROOT")
    render_hook(view, "at-rest-regard", %{"address" => "ninth-perch"})

    assert_reply view, %{
      context: %{
        standing: %{turn: 1},
        selected: %{groundward: %{file: nil, file_status: :unavailable}}
      }
    }

    assert {:ok, ^stored} = Grounding.read(owner)
  end
end
