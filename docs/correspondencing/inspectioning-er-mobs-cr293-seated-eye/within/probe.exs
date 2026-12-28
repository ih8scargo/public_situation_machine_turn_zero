defmodule Within30Test do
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

    for {label, door_id} <- [{"A", "ROOMING/01"}, {"B", "ROOMING/05"}] do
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
        AtRestDrawbridge,
        AtRestStanchion,
        AtRestBendingableOne,
        AtRestCenteredCourse,
        CardThreshold
      }

      op.("inaugural_seat", %{})

      touch =
        get_in(Grounding.diorama_standing(owner).cards, ~w(inaugural_coming_aboard firstTouch))

      op.("inaugural_within", %{"direction" => 1})
      op.("inaugural_rooming", %{"door" => door})
      op.("inaugural_confirm", %{"lock" => p})
      op.("ordinary_aboard", %{})

      {:ok, _, exact} =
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

      params = %{
        "holding" => "personal",
        "occasion" => touch["occasion"],
        "chart" => "A",
        "station" => 27,
        "operation" => "read"
      }

      read = fn fields ->
        AtRestDrawbridge.read(
          cards,
          owner,
          "personal",
          CardThreshold.gallery_rotation(door_id),
          Map.merge(params, fields)
        )
      end

      assert {:error, _} = read.(%{"holding" => "other"})
      assert {:error, _} = read.(%{"occasion" => touch["occasion"] + 1})
      {:ok, original} = read.(%{})

      charts =
        Map.new(~w(A B), fn k ->
          line = AtRestStanchion.reference_line(k)

          %{points: [l, r], sacral: s} = AtRestBendingableOne.references(k).hips

          hips =
            for a <- [-45, 0, 45],
                do: AtRestCenteredCourse.hip_trial(%{points: [l, s, r]}, a, %{}, k)

          rows =
            for {h, office} <- [{1.275, "under"}, {1.17, "up"}, {1.32, "under"}, {1.275, "up"}] do
              {:ok, row} =
                read.(%{
                  "chart" => k,
                  "operation" => "preview",
                  "direction" => "across",
                  "elevation" => h,
                  "passage" => true,
                  "passage_side" => "across",
                  "line_office" => office
                })

              c = row.passage.centered

              assert c.before.line == c.after.line and c.stanchion.before == line and
                       c.stanchion.after == line

              assert is_nil(c.material_marks) and is_nil(c.supported_receipt) and
                       is_nil(row.actual)

              assert row.passage.parent_occurred_at == touch["occasion"]

              Map.put(
                Map.take(row, [
                  :actual,
                  :reference,
                  :preview,
                  :choice,
                  :seat,
                  :camera,
                  :authored_i
                ]),
                :cut,
                Map.delete(c, :render)
              )
            end

          {k, %{hips: hips, rows: rows}}
        end)

      for op <- ~w(withhold re-clasp back),
          do: assert({:ok, ^original} = read.(%{"operation" => op}))

      assert cards == Grounding.diorama_standing(owner).cards

      IO.puts(
        "DATA " <>
          Jason.encode!(%{
            charts: charts,
            label: label,
            survey:
              Enum.find(ResponsiveApproach.source()["doors"], &(&1["id"] == door_id))["bearing"],
            first: touch["occasion"],
            head: head,
            door: door,
            file: "garden/garden-notes",
            eventOrder: Enum.map(cards["events"], &Map.take(&1, ~w(occasion operation))),
            turn: 0
          })
      )
    end
  end
end
