defmodule File30Test do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false
  alias PublicSituationMachineTurnZero.{Repo, Grounding}

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    InauguralComingAboard,
    ResponsiveApproach,
    TheatreStanding
  }

  test "retain FIRST through reciprocal signed comparisons" do
    prev_db = System.get_env("PSM_COMPOSITION_FIXTURE_DB")
    prior = Application.fetch_env(:public_situation_machine_turn_zero, :dev_routes)
    Application.put_env(:public_situation_machine_turn_zero, :dev_routes, true)
    System.put_env("PSM_COMPOSITION_FIXTURE_DB", Repo.config()[:database])

    on_exit(fn ->
      case prior do
        {:ok, value} ->
          Application.put_env(:public_situation_machine_turn_zero, :dev_routes, value)

        :error ->
          Application.delete_env(:public_situation_machine_turn_zero, :dev_routes)
      end

      if prev_db,
        do: System.put_env("PSM_COMPOSITION_FIXTURE_DB", prev_db),
        else: System.delete_env("PSM_COMPOSITION_FIXTURE_DB")
    end)

    for {label, _door_id} <- [{"A", "ROOMING/01"}, {"B", "ROOMING/05"}] do
      owner = Ecto.UUID.generate()
      {:ok, _} = Grounding.open_personal(owner, :ft)
      door = InauguralComingAboard.prepared()
      [one, _] = InauguralComingAboard.pockets(door)

      {:ok, p} =
        InauguralComingAboard.prospect(door, one["key"], [0, 0], ResponsiveApproach.initial())

      op = fn action, data ->
        {:ok, _} = Grounding.card_event(owner, :ft, action, data, CardMotor.initial())
      end

      alias PublicSituationMachineTurnZero.Architecture.{
        AtRestGalleryFraming,
        AtRestGalleryCourse,
        CardThreshold
      }

      op.("inaugural_seat", %{})

      touch =
        get_in(Grounding.diorama_standing(owner).cards, ~w(inaugural_coming_aboard firstTouch))

      op.("inaugural_within", %{"direction" => 1})
      op.("inaugural_rooming", %{"door" => door})
      before = Grounding.diorama_standing(owner).cards

      for altered <- [
            Map.put(p, "door", "ROOMING/02"),
            Map.put(p, "address", [1, 1]),
            Map.put(p, "pocket", "other")
          ] do
        assert {:error, _} = InauguralComingAboard.confirm(before, altered)
      end

      op.("inaugural_confirm", %{"lock" => p})
      op.("ordinary_aboard", %{})

      {:ok, folder, exact} =
        Grounding.ordinary_resources(owner, "personal", ["garden"], "garden-notes", 0)

      op.("ordinary_text", %{
        "turn" => "0",
        "text" => "I",
        "draft_source" => %{"path" => ["garden"], "descriptor" => exact}
      })

      cards = Grounding.diorama_standing(owner).cards
      assert touch == get_in(cards, ~w(inaugural_coming_aboard firstTouch))
      head = get_in(cards, ~w(inaugural_coming_aboard firstHead))
      assert head["character"] == "I"
      assert is_nil(TheatreStanding.current_turn(cards))

      assert {:ok, ^folder, ^exact} =
               Grounding.ordinary_resources(owner, "personal", ["garden"], "garden-notes", 0,
                 revision: exact["revision"]
               )

      assert {:error, :resource} =
               Grounding.ordinary_resources(owner, "personal", ["garden"], "garden-notes", 0,
                 revision: "other"
               )

      assert {:error, :resource} =
               Grounding.ordinary_resources(owner, "personal", [], "garden-notes", 0)

      alias PublicSituationMachineTurnZero.Grounding.Pocketing
      lane = %{"cardMotor" => cards, "folder" => %{"id" => "personal"}}

      attempt = fn path, descriptor ->
        Pocketing.prepare("synthetic", "personal", lane, path, folder, descriptor)
      end

      assert {:error, _} = attempt.(["garden"], Map.put(exact, "revision", "changed"))
      assert {:error, _} = attempt.([], exact)
      correct = attempt.(["garden"], exact)
      assert {:error, _} = correct
      alias PublicSituationMachineTurnZero.Architecture.{FirstXtLineage, FurnishingSurface}
      origin = FirstXtLineage.issuing_origin(cards, "personal")
      assert origin["seatOccasion"] == touch["occasion"]
      assert is_nil(FirstXtLineage.issuing_origin(cards, "other"))
      assert Map.keys(head) |> Enum.sort() == ~w(character revision)
      assert FurnishingSurface.read(cards)["draftSource"]["descriptor"] == exact
      g = CardThreshold.gallery_rotation(door)

      params = %{
        "chart" => label,
        "view" => "current",
        "holding" => "personal",
        "occasion" => touch["occasion"]
      }

      read = fn fields ->
        AtRestGalleryFraming.read(cards, "personal", g, Map.merge(params, fields))
      end

      {:ok, base} = read.(%{})
      assert {:ok, ^base} = read.(%{"file" => exact, "parent" => folder["id"]})

      assert {:ok, ^base} =
               read.(%{
                 "file" => Map.put(exact, "revision", "stale"),
                 "parent" => "foreign",
                 "pin" => "changed"
               })

      assert {:error, _} = read.(%{"occasion" => touch["occasion"] + 1})
      assert {:error, _} = read.(%{"holding" => "foreign"})

      draft =
        base.draft
        |> put_in(["first", "across"], 0.02)
        |> put_in(["first", "up"], 0.03)
        |> put_in(["first", "depth"], 0.04)

      {:ok, placed} = read.(%{"draft" => draft})

      for x <- [0.01, 0.07, 0.9], mode <- ["within", "alongside"] do
        change =
          draft
          |> put_in(["second", "across"], x)
          |> put_in(["second", "depth"], 0.03)
          |> Map.put("arrangement", mode)

        {:ok, other} = read.(%{"draft" => change})
        assert other.first == placed.first
        assert other.second.original == base.second.original
        refute other.relation.enclosed
        assert is_nil(other.material) and is_nil(other.first.footprint.actual)
      end

      {:ok, outside} = read.(%{"draft" => put_in(draft, ["first", "across"], 1)})
      assert {:error, _} = read.(%{"draft" => put_in(draft, ["first", "across"], 1.01)})
      assert cards == Grounding.diorama_standing(owner).cards

      assert {:ok, ^folder, ^exact} =
               Grounding.ordinary_resources(owner, "personal", ["garden"], "garden-notes", 0,
                 revision: exact["revision"]
               )

      five = AtRestGalleryCourse.read(cards).charts[label].five

      evidence = %{
        chart: label,
        revision: exact["revision"],
        draftRevision: head["revision"],
        confirmation: origin["confirmation"],
        headFields: Map.keys(head),
        table: Map.take(five.camera, [:origin, :axes, :target]),
        prepare: elem(correct, 0),
        first: placed.first,
        axes: placed.axes,
        receiver: placed.native_receiver,
        outside: outside.first.center,
        five:
          Map.take(five, [
            :purchase,
            :quarter_degrees,
            :signed_left,
            :endpoint,
            :midpoint,
            :recentered,
            :inverse
          ])
      }

      IO.puts("DATA " <> Jason.encode!(evidence))
    end
  end
end
