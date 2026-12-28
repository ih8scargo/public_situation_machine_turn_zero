defmodule Center30Test do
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
      AtRestQuadrangling,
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
        CardThreshold.gallery_rotation(door),
        Map.merge(params, fields)
      )
    end

    assert {:error, _} = read.(%{"holding" => "other"})
    assert {:error, _} = read.(%{"occasion" => touch["occasion"] + 1})
    {:ok, original} = read.(%{})

    charts =
      Map.new(~w(A B), fn k ->
        line = AtRestStanchion.reference_line(k)

        rows =
          for station <- [27, 28, 27], side <- ~w(across here) do
            {:ok, row} =
              read.(%{
                "chart" => k,
                "station" => station,
                "passage" => true,
                "passage_side" => side
              })

            assert is_nil(row.passage.road_receipt) and is_nil(row.passage.actual_purchase)
            assert row.passage.parent_occurred_at == touch["occasion"]
            assert row.passage.succeeding.positive.allowed
            refute row.passage.succeeding.wrong_side.allowed
            refute row.passage.succeeding.fixed_origin.allowed

            Map.take(row, [
              :reference,
              :actual,
              :station,
              :camera,
              :passage,
              :authored_i,
              :seat,
              :bar,
              :material_step,
              :receiving_face
            ])
          end

        assert Enum.take(rows, 2) == Enum.take(rows, -2)
        assert line == AtRestStanchion.reference_line(k)

        {k,
         %{
           horse: line,
           square:
             Map.take(AtRestQuadrangling.comparison(k), [
               :center,
               :flat,
               :legs,
               :material_half_endpoints
             ]),
           across: hd(rows),
           here: Enum.at(rows, 1).passage.succeeding,
           station28: Enum.at(rows, 2).station
         }}
      end)

    for op <- ~w(withhold re-clasp back),
        do: assert({:ok, ^original} = read.(%{"operation" => op}))

    assert cards == Grounding.diorama_standing(owner).cards

    IO.puts(
      "DATA " <>
        Jason.encode!(%{
          charts: charts,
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
