# Fixture helpers from SituationPathwayTest at d41d4ba0. Run in test/ as earline_room_quarry_test.exs.
defmodule PublicSituationMachineTurnZero.Grounding.EarlineRoomQuarryTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    InauguralComingAboard,
    ResponsiveApproach
  }

  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

  setup do
    app = :public_situation_machine_turn_zero
    routes = Application.fetch_env(app, :dev_routes)
    database = System.get_env("PSM_COMPOSITION_FIXTURE_DB")
    Application.put_env(app, :dev_routes, true)
    System.put_env("PSM_COMPOSITION_FIXTURE_DB", Repo.config()[:database])

    on_exit(fn ->
      case routes do
        {:ok, value} -> Application.put_env(app, :dev_routes, value)
        :error -> Application.delete_env(app, :dev_routes)
      end

      if database,
        do: System.put_env("PSM_COMPOSITION_FIXTURE_DB", database),
        else: System.delete_env("PSM_COMPOSITION_FIXTURE_DB")
    end)
  end

  defp standing(profile) do
    Repo.get!(Grounding.Standing, profile.owner)
  end

  defp profile(role) do
    owner = Ecto.UUID.generate()
    name = role <> "-" <> String.slice(owner, 0, 8)
    assert {:ok, _} = Grounding.open_personal(owner, :ft)
    door = InauguralComingAboard.prepared()
    [pocket | _] = InauguralComingAboard.pockets(door)

    assert {:ok, prospect} =
             InauguralComingAboard.prospect(
               door,
               pocket["key"],
               [0, 0],
               ResponsiveApproach.initial()
             )

    assert {:ok, _} = card_event(owner, "inaugural_seat", %{})
    assert {:ok, _} = card_event(owner, "inaugural_within", %{"direction" => 1})
    assert {:ok, _} = card_event(owner, "inaugural_rooming", %{"door" => door})
    assert {:ok, _} = card_event(owner, "inaugural_confirm", %{"lock" => prospect})

    assert {:ok, token} =
             CoStewardingProfile.claim(owner, name, "synthetic-private-passphrase",
               preserve_standing: true
             )

    %{name: name, token: token, owner: owner}
  end

  defp save_source(token, text) do
    assert {:ok, _, file} =
             Grounding.ordinary_resources(token, "personal", ["garden"], "garden-notes", 0)

    assert {:ok, _} =
             card_event(token, "ordinary_text", %{
               "turn" => "0",
               "text" => text,
               "draft_source" => %{"path" => ["garden"], "descriptor" => file}
             })

    for locality <- ["one", "two"] do
      assert {:ok, current} = Grounding.rooming_fashion(token, "personal", "read", nil)

      assert {:ok, _} =
               Grounding.rooming_operation(token, :ft, "personal", nil, %{
                 "action" => "save",
                 "frame" => current["frame"]["identity"],
                 "expected" => current["revision"],
                 "locality" => locality,
                 "digest" => current["stringRevision"]
               })
    end
  end

  defp cards(token) do
    assert {:ok, %{"cardMotor" => cards}} = Grounding.read(token)
    cards
  end

  defp guard(token) do
    assert {:ok, standing} = Grounding.read(token)
    [standing["scope"], standing["revision"], get_in(standing, ["cardMotor", "sequence"])]
  end

  defp preview(token, pupil) do
    assert {:ok, %{prepared: prepared}} =
             Grounding.situation_pathway(token, "personal", guard(token), "preview", %{
               "pupil" => pupil,
               "purpose" => "situation-pathway"
             })

    prepared
  end

  defp confirm(token, pupil, prepared) do
    Grounding.situation_pathway(token, "personal", guard(token), "offer", %{
      "pupil" => pupil,
      "purpose" => "situation-pathway",
      "prepared" => prepared
    })
  end

  defp offer(token, pupil) do
    assert {:ok, %{invitation: invitation}} = confirm(token, pupil, preview(token, pupil))
    invitation
  end

  defp operate(token, action, invitation),
    do:
      Grounding.situation_pathway(token, "personal", guard(token), action, %{
        "invitation" => invitation
      })

  defp card_event(token, action, data),
    do: Grounding.card_event(token, :ft, action, data, CardMotor.initial())

  defp read(p) do
    assert {:ok, %{receipts: rs}} =
             Grounding.situation_pathway(p.token, "personal", guard(p.token), "read", %{})

    rs
  end

  test "two HEREs elect independently across a correction and a second author" do
    [a, b, x, y] = people = Enum.map(~w(origin peer east west), &profile/1)
    cards_before = Enum.map([x, y], &cards(&1.token))
    save_source(a.token, "first")
    east = offer(a.token, x.name)
    west = offer(a.token, y.name)
    assert read(x) == [] and read(y) == []
    assert {:error, :unauthorized_pathway} = operate(y.token, "receive", east)
    assert {:ok, %{received: old}} = operate(x.token, "receive", east)
    assert read(y) == []
    save_source(a.token, "corrected")
    assert {:error, :unauthorized_pathway} = operate(y.token, "receive", west)
    assert [^old] = read(x)
    assert old["text"] == "first"
    assert {:ok, %{received: later}} = operate(y.token, "receive", offer(a.token, y.name))
    assert later["toward"] != old["toward"]
    assert {:ok, %{received: new}} = operate(x.token, "receive", offer(a.token, x.name))
    assert old["file"]["id"] == new["file"]["id"]
    assert old["digest"] != new["digest"]
    save_source(b.token, "corrected")
    assert {:ok, %{received: peer}} = operate(x.token, "receive", offer(b.token, x.name))
    assert peer["file"]["id"] == new["file"]["id"]
    assert peer["from"] != new["from"]
    assert peer["text"] == new["text"]
    assert [^later] = read(y)
    assert cards_before == Enum.map([x, y], &cards(&1.token))
    snapshot = Enum.map(people, &standing/1)
    rows = read(x)
    assert Enum.sort(rows) == Enum.sort([old, new, peer])
    coarse = Map.new(people, &{&1.name, length(read(&1))})
    fine = Enum.map(rows, &Map.take(&1, ~w(id digest file from toward text)))
    changed = Enum.map(fine, &Map.put(&1, "text", "display edit"))
    refute changed == fine
    refute Map.put(coarse, x.name, 0) == coarse
    assert read(x) == rows
    assert snapshot == Enum.map(people, &standing/1)
  end

  # Inspection oracle only. No inferred events, clock, subscription or writer.
  defp surface(rows, key, reader) do
    rows
    |> Enum.filter(&(&1.key == key and reader in &1.audience))
    |> Enum.map(&Map.take(&1, [:kind, :source, :event_time, :publication_time, :effect]))
  end

  test "late evidence stays with its occasion, even when a newer correction is already visible" do
    old = {:east, "garden-notes", 1, :west, 1}
    new = put_elem(old, 2, 2)

    row = fn key, kind, source, t, published, effect ->
      %{
        key: key,
        kind: kind,
        source: source,
        event_time: t,
        publication_time: published,
        effect: effect,
        audience: [:origin]
      }
    end

    # Integers are synthetic ordered ticks only.
    first = row.(old, :receipt, :local_record, nil, 2, :received)
    fixed = row.(new, :publication, :print, nil, 3, :available)
    click = row.(new, :click, :visible_control, 4, nil, :unknown)
    hint = row.(new, :indication, :running_label, nil, 5, :unknown)
    denied = row.(new, :refusal, :access_reply, 6, nil, :denied)
    late = row.(old, :return, :directed_reply, 1, 7, :failed)
    history = [first, fixed, click, hint, denied]
    assert surface(history, old, :origin) |> Enum.map(& &1.kind) == [:receipt]
    assert surface(history, new, :other) == []
    current = surface(history, new, :origin)
    assert Enum.map(current, & &1.kind) == [:publication, :click, :indication, :refusal]
    assert Enum.map(current, & &1.effect) == [:available, :unknown, :unknown, :denied]
    assert Enum.map(current, & &1.event_time) == [nil, 4, nil, 6]
    assert Enum.at(current, 2).source == :running_label
    updated = history ++ [late]
    assert surface(updated, new, :origin) == current
    assert [a, b] = surface(updated, old, :origin)
    assert a.event_time == nil and a.publication_time == 2
    assert b.event_time == 1 and b.publication_time == 7 and b.effect == :failed
    assert surface(updated, put_elem(old, 0, :other), :origin) == []
    assert surface(updated, put_elem(old, 4, 2), :origin) == []
  end

  test "elected Pathway adapter has no interval or timeout driving the read" do
    js = File.read!("assets/js/at-rest-en-furnishing.js")
    assert js =~ ~s|case "pathway-read": return this.readPathwayChoice()|
    assert length(Regex.scan(~r/this\.pathway\("read"/, js)) == 1
    refute js =~ ~r/\b(setInterval|setTimeout|requestAnimationFrame|EventSource)\b/
  end
end
