defmodule PublicSituationMachineTurnZero.Architecture.CR214PreparedArrivalTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNativeIII,
    CardMotor,
    InauguralComingAboard,
    ResponsiveApproach,
    StandingLandinging,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, scale: 2]

  setup do
    app = :public_situation_machine_turn_zero
    previous_routes = Application.fetch_env(app, :dev_routes)
    Application.put_env(app, :dev_routes, true)
    previous = System.get_env("PSM_COMPOSITION_FIXTURE_DB")
    System.put_env("PSM_COMPOSITION_FIXTURE_DB", Repo.config()[:database])

    on_exit(fn ->
      case previous_routes do
        {:ok, value} -> Application.put_env(app, :dev_routes, value)
        :error -> Application.delete_env(app, :dev_routes)
      end

      if previous,
        do: System.put_env("PSM_COMPOSITION_FIXTURE_DB", previous),
        else: System.delete_env("PSM_COMPOSITION_FIXTURE_DB")
    end)

    %{owner: Ecto.UUID.generate()}
  end

  test "upward finite Door elects the prepared Table before any lock or receipt", %{owner: owner} do
    {within, local} = within(owner)
    door = InauguralComingAboard.prepared()
    request = door_sweep(door)

    for adverse <- [
          %{"door" => "ROOMING/02"},
          %{"receiver" => "foreign"},
          %{"contact" => [0, 0, 0]},
          %{"toward" => [300, 410]}
        ] do
      assert {:error, reason} =
               AtRestNativeIII.operate(owner, within, local, Map.merge(request, adverse), door)

      assert reason =~ "finite Door"
      assert cards(owner) == within
    end

    assert {:ok, ^local} = AtRestNativeIII.operate(owner, within, local, request, door)
    arrival = cards(owner)

    assert %{
             phase: "rooming",
             door: %{"id" => ^door, "tableSource" => source},
             table: %{"tableSource" => source, "tablePath" => [_, _, _ | _]},
             prospect: nil,
             token: nil,
             receipt: nil
           } = AtRestNativeIII.read(arrival, local)

    assert TheatreStanding.current_turn(arrival) == nil
  end

  test "repeat POOFING retains the signed locative lock and stale retry refuses", %{owner: owner} do
    {within, local} = within(owner)
    door = InauguralComingAboard.prepared()
    assert {:ok, ^local} = AtRestNativeIII.operate(owner, within, local, door_sweep(door), door)
    arrival = cards(owner)
    assert {:ok, locked} = operate(owner, arrival, local, "default-lock", door)
    assert %{"door" => ^door, "address" => address} = locked.prospect
    assert address == [0, 0]
    assert %{lock: %{token: token}} = locked
    assert is_binary(token)

    assert {:ok, ^locked} = operate(owner, arrival, locked, "default-lock", door)
    assert {:ok, ^locked} = operate(owner, arrival, locked, "lock", door)

    assert {:ok, ^locked} =
             AtRestNativeIII.operate(owner, arrival, locked, door_sweep(door), door)

    assert {:error, _} = operate(owner, arrival, locked, "door", "ROOMING/02")

    assert {:error, _} =
             AtRestNativeIII.operate(
               owner,
               arrival,
               locked,
               %{"action" => "pocket", "address" => [0.01, 0]},
               door
             )

    assert cards(owner) == arrival
    assert %{token: ^token, receipt: nil} = AtRestNativeIII.read(arrival, locked)
    assert nil == TheatreStanding.current_turn(arrival)

    stale = Map.update!(arrival, "sequence", &(&1 + 1))
    assert {:error, reason} = operate(owner, stale, locked, "default-lock", door)
    assert reason =~ "earlier"
    assert %{token: nil} = AtRestNativeIII.read(stale, locked)
    assert {:error, _} = operate(owner, arrival, locked, "default-lock", "ROOMING/02")

    assert {:ok, unlocked} = operate(owner, arrival, locked, "unlock", door)
    assert {:ok, relocked} = operate(owner, arrival, unlocked, "lock", door)
    assert relocked.prospect == locked.prospect
    refute relocked.lock.token == token
  end

  defp within(owner) do
    local = AtRestNativeIII.initial()
    assert {:ok, ^local} = operate(owner, CardMotor.initial(), local, "touch", nil)
    seated = cards(owner)
    [x, y] = StandingLandinging.aperture_origin()

    samples =
      for i <- 0..24 do
        angle = i * 1.75 * :math.pi() / 24
        [x + 60 * :math.cos(angle), y + 60 * :math.sin(angle)]
      end

    assert {:ok, ^local} =
             AtRestNativeIII.operate(
               owner,
               seated,
               local,
               %{"action" => "swirl", "samples" => samples},
               nil
             )

    {cards(owner), local}
  end

  defp door_sweep(id) do
    [receiver | _] = InauguralComingAboard.pockets(id)
    door = Enum.find(ResponsiveApproach.source()["doors"], &(&1["id"] == id))
    [a, b, c, d] = door["points"]

    %{
      "action" => "door-sweep",
      "door" => id,
      "receiver" => receiver["key"],
      "contact" => scale(add(add(a, b), add(c, d)), 0.25),
      "from" => [300, 350],
      "toward" => [300, 280]
    }
  end

  defp operate(owner, cards, local, action, selected),
    do: AtRestNativeIII.operate(owner, cards, local, %{"action" => action}, selected)

  defp cards(owner) do
    assert {:ok, %{"cardMotor" => cards}} = Grounding.read(owner)
    cards
  end
end
