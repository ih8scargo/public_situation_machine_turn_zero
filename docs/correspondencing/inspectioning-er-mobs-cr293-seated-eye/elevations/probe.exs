defmodule Pin30Test do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false
  alias PublicSituationMachineTurnZero.{Repo, Grounding}

  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    FurnishingSurface,
    InauguralComingAboard,
    ResponsiveApproach,
    ProjectioningLaw,
    InscriptionResolution,
    TheatreStanding
  }

  test "firstHead versus Wheel and grapheme" do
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

    owner = Ecto.UUID.generate()
    {:ok, _} = Grounding.open_personal(owner, :ft)
    door = InauguralComingAboard.prepared()
    [one, _] = InauguralComingAboard.pockets(door)

    {:ok, p} =
      InauguralComingAboard.prospect(door, one["key"], [0, 0], ResponsiveApproach.initial())

    op = fn action, data ->
      {:ok, _} = Grounding.card_event(owner, :ft, action, data, CardMotor.initial())
    end

    op.("inaugural_seat", %{})
    op.("inaugural_within", %{"direction" => 1})
    op.("inaugural_rooming", %{"door" => door})
    op.("inaugural_confirm", %{"lock" => p})
    op.("ordinary_aboard", %{})

    {:ok, _, exact} =
      Grounding.ordinary_resources(owner, "personal", ["garden"], "garden-notes", 0)

    base = Grounding.diorama_standing(owner).cards
    get = fn cards, k -> get_in(cards, ["inaugural_coming_aboard", k]) end
    first = get.(base, "evidence")
    touch = get.(base, "firstTouch")
    assert first && touch
    assert get.(base, "firstHead") == nil
    alias PublicSituationMachineTurnZero.Architecture.AtRestStringing
    refute AtRestStringing.authorized?(base, "foreign")
    assert AtRestStringing.authorized?(base, "personal")

    IO.puts(
      "TOUCH " <> Jason.encode!(Map.take(touch, ~w(mode offset physicalOffset measured point)))
    )

    draft = fn c, t, extra ->
      CardMotor.command(
        c,
        :ft,
        "ordinary_text",
        Map.merge(
          %{
            "holding" => "personal",
            "text" => t,
            "turn" => "0",
            "draft_source" => %{"path" => ["garden"], "descriptor" => exact}
          },
          extra
        )
      )
    end

    assert {:error, _} = draft.(base, "I", %{"expected_occasion" => "stale"})
    {:ok, space} = draft.(base, " ", %{})
    assert get.(space, "firstHead") == nil
    {:ok, lead} = draft.(base, " I", %{})
    {:ok, x} = draft.(base, "I", %{"bearing" => 26.56505117707799})
    {:ok, y} = draft.(base, "I", %{"bearing" => -5.71059313749964})
    assert get.(x, "firstHead") == get.(y, "firstHead")
    assert get.(lead, "firstHead")["character"] == " "
    IO.puts("LEAD " <> Jason.encode!(get.(lead, "firstHead")))
    {:ok, up} = draft.(base, "I", %{"pitch" => 45.0, "bearing" => 45.0})
    assert get.(up, "firstHead") == get.(x, "firstHead")
    IO.puts("PREPARED " <> Jason.encode!(get.(up, "firstHead")))
    {:ok, dup} = draft.(x, "I", %{})
    {:ok, accent} = draft.(x, "Í", %{})
    {:ok, back} = draft.(accent, "", %{})
    {:ok, again} = draft.(back, "J", %{})

    for {stage, c} <-
          Enum.zip(~w(before blank lead beta alpha duplicate combining erase next), [
            base,
            space,
            lead,
            x,
            y,
            dup,
            accent,
            back,
            again
          ]) do
      assert first == get.(c, "evidence") and touch == get.(c, "firstTouch")
      assert TheatreStanding.current_turn(c) == nil
      s = FurnishingSurface.read(c)

      IO.puts(
        "ROW " <>
          Jason.encode!(%{
            stage: stage,
            head: get.(c, "firstHead"),
            text: s["text"],
            marks: get_in(s, ["authoredMarks", "count"]),
            sequence: c["sequence"],
            firstEqual: true,
            touchEqual: true,
            turn: 0
          })
      )
    end

    for c <- [dup, accent, back, again], do: assert(get.(c, "firstHead") == get.(x, "firstHead"))

    params = %{
      "occasion" => FurnishingSurface.ordinary_occasion(base),
      "text" => "I",
      "bearing" => 26.56505117707799,
      "draft_source" => %{"path" => ["garden"], "descriptor" => exact}
    }

    alias PublicSituationMachineTurnZero.Architecture.{
      HelicalNext,
      AtRestGalleryCourse,
      EmergingLine
    }

    assert {:ok, _} = AtRestStringing.save(owner, base, params)
    saved = Grounding.diorama_standing(owner).cards
    assert get.(saved, "firstHead") == get.(x, "firstHead")
    gallery = AtRestGalleryCourse.read(saved)
    assert gallery.directed_head == nil

    snapshots =
      for {door, dy, reverse} <- [
            {1, 0, false},
            {5, 0, false},
            {5, 0.12, false},
            {5, 0.12, true},
            {5, 0, false},
            {1, 0, false}
          ] do
        id = "ROOMING/0" <> Integer.to_string(door)
        row = gallery.charts["A"].tuple[id]
        [a, b] = row.pockets
        {o, t} = if reverse, do: {b.point, row.eye}, else: {row.eye, b.point}
        shift = fn [x, y, z] -> [x, y + dy, z] end
        read = Grounding.diorama_standing(owner).cards
        assert read == saved
        assert get.(read, "evidence") == first and get.(read, "firstTouch") == touch

        %{
          id: id,
          from: shift.(o),
          through: shift.(a.point),
          toward: shift.(t),
          head: get.(read, "firstHead"),
          unchanged: true
        }
      end

    assert hd(snapshots) == List.last(snapshots)
    assert {:error, _} = AtRestStringing.save(owner, saved, params)
    coil = HelicalNext.reference()
    path = Enum.map(coil.roundabout.spatial, & &1.a)
    line = EmergingLine.reference()

    civic =
      for points <- [path, Enum.reverse(path)] do
        for r <- InscriptionResolution.transport(points, line.developed, 8),
            r["index"] in [8, 11, 13, 16, 23],
            do: Map.take(r, ~w(index id letter interval samples))
      end

    tuples =
      Map.new(gallery.charts, fn {k, v} ->
        {k,
         Map.new(v.tuple, fn {id, r} ->
           {id, Map.take(r, [:eye, :bearing, :horse, :target, :groundward])}
         end)}
      end)

    IO.puts(
      "DATA " <>
        Jason.encode!(%{
          snapshots: snapshots,
          charts: tuples,
          stations: coil.stations,
          pitch: coil.next_pitch,
          source: coil.source,
          path: path,
          developed: line.developed,
          civic: civic,
          missing: line.charts["A"].first_missing
        })
    )

    u = ProjectioningLaw.read(%{opened_yt_toward_yt: nil}, InscriptionResolution.letters()).u13

    IO.puts(
      "U13 " <>
        Jason.encode!(%{
          center: u.center,
          lead: u.civic_cage.leading_toe,
          trail: u.civic_cage.trailing_toe,
          receipt: u.civic_cage.material_receipt,
          stitch: u.stitching.performed
        })
    )
  end
end
