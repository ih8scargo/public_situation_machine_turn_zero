ExUnit.start()

defmodule ReciprocalOfficesRehearsal do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Workshop.{
    GeometryExploration,
    MaterialRibbon,
    OpeningSliceProjection,
    RoomFromHere,
    SnailBody,
    StringRibbon
  }

  @moduletag :detached_inspectioning
  @human "disposable-human-scope"

  test "FT provides and TF inherits the same rehearsal material without working acquisition" do
    initial = StringRibbon.new()
    assert {:error, :unavailable} = StringRibbon.operate(initial, initial.revision, :take)

    registered = ribbon_step(initial, :register)
    furnished = ribbon_step(registered, {:provide, "R"})
    viewed = ribbon_step(furnished, {:inspect, "tunneling", "ribbon", 0.5, 0.0})
    taken = ribbon_step(viewed, :take)

    assert taken.taken?
    assert taken.material == furnished.material
    refute taken.material.acquired?
    assert {:error, :unavailable} = StringRibbon.operate(taken, taken.revision, :take)
  end

  test "two readers share one held specimen and derive two reversible readings" do
    exploration = GeometryExploration.new()
    at_rest = GeometryExploration.model(exploration)
    references = Map.new(at_rest.references, &{&1.id, &1})
    here = center(references["HERE"].points)
    toward = center(references["NEXT"].points)
    seat = center(references["seat"].points)
    crossing = at_rest.turn_measure.center

    assert here == [3.0, 0.0, -3.0]
    assert seat == [3.0, 1.0, -3.0]
    assert toward == [3.0, 0.0, 3.0]
    assert crossing == [3.0, 3.0, 0.0]
    assert MaterialRibbon.sub(toward, here) == [0.0, 0.0, 6.0]

    room = RoomFromHere.model(RoomFromHere.new())
    context = OpeningSliceProjection.context(room)

    {:ok, reserved} =
      OpeningSliceProjection.change(OpeningSliceProjection.new(), :appoint, context)

    {:ok, open} = OpeningSliceProjection.change(reserved, :open, context)
    {:ok, through} = OpeningSliceProjection.change(open, {:progress, 1.0}, context)
    {:ok, resolved} = OpeningSliceProjection.change(through, :resolve, context)

    identity = Map.delete(reserved.reservation, :resolved)
    assert Map.delete(resolved.reservation, :resolved) == identity
    assert identity.source_identity == "doorway:letter-R"
    assert identity.id == "ROOM/wedge-1"
    assert identity.allocation.measure == [1, 1, 1]
    assert identity.source_hash == context.letter_hashes["R"]

    # The Agent serializes a detached specimen. Its scope label and Pocketing are
    # fixtures. Needle and balance transitions below are the standing SnailBody.
    authority =
      start_supervised!(
        {Agent,
         fn ->
           %{
             locality: %{here: here, toward: toward, seat: seat, crossing: crossing},
             material: identity,
             rest: at_rest.frame,
             active: nil,
             account: SnailBody.new(),
             receipt: nil
           }
         end}
      )

    tasks = start_supervised!(Task.Supervisor)

    pending =
      for pocket <- ["specimen-A", "specimen-B"],
          do: start(tasks, fn -> take(authority, @human, pocket) end)

    assert Enum.sort(Enum.map(pending, &Task.await/1)) == [:held, :occupied]
    assert take(authority, "other-human", "specimen-C") == :outside_fixture_scope

    # Record a historical SnailBody withdrawal before the two readbacks. It uses
    # integer thousandths of its own experimental unit.
    Agent.update(authority, fn snapshot ->
      {:ok, account} = SnailBody.operate(snapshot.account, {:withdraw, 1200})
      %{snapshot | account: account}
    end)

    initial = Agent.get(authority, & &1)
    from_a = start(tasks, fn -> Agent.get(authority, & &1) end)

    from_b =
      start(tasks, fn ->
        snapshot = Agent.get(authority, & &1)
        parameter = [0.25, -0.2, 0.15]
        ordinal = snapshot.material.ordinal
        curved = OpeningSliceProjection.resolve_point(ordinal, parameter)
        {:ok, recovered} = OpeningSliceProjection.inverse_point(ordinal, curved)
        {snapshot, curved, MaterialRibbon.distance(parameter, recovered)}
      end)

    a = Task.await(from_a)
    {b, curved, inverse_error} = Task.await(from_b)
    assert a == b and b == initial
    assert b.active in ["specimen-A", "specimen-B"]
    assert curved != [0.25, -0.2, 0.15]
    assert inverse_error < 1.0e-8
    assert a.account["withdrawn"] == a.account["gathered"] + a.account["outstanding"]
    assert b.account["outstanding"] == 1200
    assert b.receipt == nil
    assert at_rest == GeometryExploration.model(exploration)
    assert at_rest.actual_working_cob == nil
    assert at_rest.acquired_localities == []

    assert {:ok, refused} = GeometryExploration.operate(exploration, 0, :traverse)

    assert %{kind: :blocked, index_delta: 0, result: %{missing: [:unacquired_extent]}} =
             List.last(refused.events)

    IO.puts(
      "HERE #{inspect(here)} → TOWARD #{inspect(toward)} · trial Crossing #{inspect(crossing)}"
    )

    [low, middle, high] =
      for u <- [-0.5, 0.0, 0.5],
          do: OpeningSliceProjection.resolve_point(identity.ordinal, [u, 0, 0])

    chord_midpoint = low |> MaterialRibbon.add(high) |> MaterialRibbon.scale(0.5)
    assert MaterialRibbon.distance(middle, chord_midpoint) > 0.1

    [dx, _dy, dz] = MaterialRibbon.sub(high, low)
    projected_chord = :math.sqrt(dx * dx + dz * dz)
    assert projected_chord > 0 and projected_chord < 1

    IO.puts("v15 inverse error #{inverse_error} · XZ projected endpoint chord #{projected_chord}")
    IO.puts("Shared experimental outstanding 1200 · nil receipt")
  end

  defp ribbon_step(state, command) do
    {:ok, next} = StringRibbon.operate(state, state.revision, command)
    next
  end

  defp start(supervisor, work), do: Task.Supervisor.async_nolink(supervisor, work)

  defp center(points),
    do:
      Enum.reduce(points, [0, 0, 0], &MaterialRibbon.add/2)
      |> MaterialRibbon.scale(1 / length(points))

  defp take(authority, @human, pocketing) do
    Agent.get_and_update(authority, fn
      %{active: nil} = snapshot ->
        {:ok, account} = SnailBody.operate(snapshot.account, :take)
        {:held, %{snapshot | active: pocketing, account: account}}

      snapshot ->
        {:occupied, snapshot}
    end)
  end

  defp take(_authority, _human, _pocketing), do: :outside_fixture_scope
end
