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

    alias PublicSituationMachineTurnZero.Architecture.AtRestBendingableOne, as: Fold
    held = Fold.fold("A", 90)
    assert held.mounted_hinge == nil and held.acquired_face == nil
    assert Fold.fold("A", 90.001) == nil

    {:ok, results} =
      Repo.transaction(fn ->
        results =
          for bearing <- [-5.71059313749964, 26.56505117707799, nil] do
            Ecto.Adapters.SQL.query!(Repo, "SAVEPOINT folded_trial", [])
            assert Grounding.diorama_standing(owner).cards == base

            assert Fold.fold("A", 90) == held

            attempt =
              if bearing,
                do: Map.put(params, "bearing", bearing),
                else: Map.delete(params, "bearing")

            assert {:error, _} =
                     AtRestStringing.save(owner, base, Map.put(attempt, "occasion", "stale"))

            assert {:ok, _} = AtRestStringing.save(owner, base, attempt)
            saved = Grounding.diorama_standing(owner).cards
            assert get.(saved, "firstHead") == get.(x, "firstHead")
            assert get.(saved, "evidence") == first
            assert get.(saved, "firstTouch") == touch
            assert {:error, _} = AtRestStringing.save(owner, saved, attempt)
            assert Grounding.diorama_standing(owner).cards == saved
            Ecto.Adapters.SQL.query!(Repo, "ROLLBACK TO SAVEPOINT folded_trial", [])
            Ecto.Adapters.SQL.query!(Repo, "RELEASE SAVEPOINT folded_trial", [])
            assert Grounding.diorama_standing(owner).cards == base

            %{
              bearing: bearing,
              head: get.(saved, "firstHead"),
              sequence: saved["sequence"],
              restored: true
            }
          end

        results
      end)

    IO.puts("SAVES " <> Jason.encode!(results))

    alias PublicSituationMachineTurnZero.Architecture.{
      AtRestScene,
      ProjectioningManifold,
      AtRestCubicalRegarding,
      AtRestQuadrangling,
      AtRestConjointDiorama
    }

    cross = AtRestScene.projectioning_crossing()

    for chart <- ~w(A B) do
      rail =
        for i <- 0..9 do
          r = CardMotor.nav_regard(i, chart)
          assert r.cob_course == nil
          r
        end

      m = ProjectioningManifold.crossing_regard(cross, chart)
      q = AtRestCubicalRegarding.quadrangling(m)

      j =
        AtRestConjointDiorama.read(
          chart,
          cross,
          m.native_squares,
          AtRestQuadrangling.comparison(chart),
          []
        )

      assert is_nil(j.crossing.receiver) and is_nil(j.purchasing_correspondence)

      IO.puts(
        chart <>
          " " <>
          Jason.encode!(%{
            rail: rail,
            detent:
              PublicSituationMachineTurnZero.Architecture.AtRestGoldRing.pre_reference(chart),
            folds:
              Enum.map([0, 30, 45, 60, 90, -90, 0], fn deg ->
                f = Fold.fold(chart, deg)

                Map.take(f, [
                  :angle,
                  :after,
                  :upper_right,
                  :basis,
                  :mounted_hinge,
                  :acquired_face,
                  :inverse_residual,
                  :material_effect
                ])
                |> Map.put(:squares, Enum.map(f.cells, &Map.take(&1, [:id, :center, :side])))
              end),
            circuit: q.positions,
            mounted: q.mounted_crossing,
            center: m.center,
            squares: m.native_squares,
            owners: j.owners,
            face: j.crossing,
            transverse: j.transverse
          })
      )
    end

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
