defmodule BillXXVCR289Supplement do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNativeIII,
    AtRestNettingSweep,
    CardMotor,
    CardRelationings,
    ClaspedSections,
    Computatorium,
    InauguralComingAboard,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, sub: 2]

  @door "ROOMING/01"
  @epsilon 1.0e-9
  @entering "11121fd44cf8a1e9ef7e929b11cb108fb1b89812"
  @changed "e8001ebc3f457bc4f0a5a172154413ba1530285d"
  @moduletag :tmp_dir

  @renderer ~S"""
  const fs = require("node:fs")
  const {execFileSync} = require("node:child_process")
  const assert = require("node:assert/strict")
  const [file, entering, changed] = process.argv.slice(1)
  const fixture = JSON.parse(fs.readFileSync(file, "utf8"))

  function load(cut) {
    const js = execFileSync("git", ["show", cut + ":assets/js/at-rest-aperture.js"], {encoding:"utf8"})
    const start = js.indexOf("  renderBar(bar, available) {")
    assert.ok(start > 0)
    const tail = js.slice(start)
    const stop = tail.search(/\n  \w+\(/)
    assert.ok(stop > 0)
    const method = new Function("marker", "discard", "return ({" + tail.slice(0, stop) + "}).renderBar")
    const nodes = new Map()
    const markers = new Set()
    const view = {
      native: {bar_cross: fixture.original_cross},
      element(id) {
        if (!nodes.has(id)) nodes.set(id, {})
        return nodes.get(id)
      },
      scene: {add(marker) {markers.add(marker)}},
      renderWobblingSquare() {},
      invalidate() {}
    }
    const bar = method(point => ({point, removeFromParent() {markers.delete(this)}}), () => {})
    return {view, markers, run: record => bar.call(view, record, true)}
  }

  for (const cut of [entering, changed]) {
    const {view, markers, run} = load(cut)
    run(fixture.before)
    assert.equal(markers.size, 1)
    run(fixture.returned)
    assert.equal(markers.size, 0)
    if (cut === changed) view.native.bar_cross = fixture.changed_cross
    run(fixture.preview)
    assert.equal(markers.size, 1)
    const visible = view.element("bar-reading").textContent
    assert.match(visible, /Chart A/)
    if (cut === entering) {
      assert.match(visible, /Cross LOCK references \(7\.13719, 2\.99888, -1\.21\)\./)
    } else {
      assert.match(visible, /Cross LOCK references \(4\.13719, 1\.61, -2\.02112\) in Chart A/)
      assert.doesNotMatch(visible, /Chart B/)
    }
    process.stdout.write("CR-289 renderer " + cut + " " + visible + "\n")
  }
  """

  test "B-first and A-first preserve election, preview, exact Return and release on the same held occurrence" do
    for chart <- ~w(B A),
        {address, extent} <- [
          {[0, 0], 0},
          {[0.125, -0.1], 0.0425},
          {[0.25, -0.125], 0.079056941504}
        ] do
      cards = standing()

      %{
        before: original,
        crossed: crossed,
        returned: returned,
        regarded: regarded,
        changed: changed
      } =
        journey(cards, chart, address)

      assert is_nil(TheatreStanding.current_turn(cards))
      assert original.address == address
      assert_in_delta norm(sub(original.point, original.origin)), extent, @epsilon
      assert original.wobbling.halves.extent == 1
      assert Enum.map(original.wobbling.halves.offices, & &1.extent) == [0.5, 0.5]
      assert original.wobbling.halves.physical_finger == nil
      assert crossed.token == returned.token and returned.token == regarded.token
      assert regarded.token == changed.token

      assert crossed.first_touch == returned.first_touch and
               returned.first_touch == changed.first_touch

      assert crossed.bar_cross.point == original.point
      assert returned.bar.wobbling.exact_return.point == original.point
      assert returned.bar.wobbling.exact_return.center == original.origin
      assert returned.bar.wobbling.exact_return.four == original.datum.four
      assert regarded.bar.point == original.point
      assert regarded.bar.ticket != original.ticket
      assert changed.bar_cross.chart == changed.bar.chart
      assert_close(changed.bar_cross.point, changed.bar.point)
      assert changed.bar.datum.reference == original.datum.reference
      assert changed.bar_cross.datum == original.datum.reference

      Enum.zip_with(original.datum.four, changed.bar.datum.four, fn first, second ->
        assert_close(
          CardRelationings.native_point(first, chart),
          CardRelationings.native_point(second, changed.bar.chart)
        )
      end)

      first_inverse = sub(original.origin, original.point)
      second_inverse = sub(changed.bar.origin, changed.bar.point)
      first_chart_zero = CardRelationings.point([0, 0, 0], chart)
      second_chart_zero = CardRelationings.point([0, 0, 0], changed.bar.chart)

      assert_close(
        CardRelationings.native_point([0, 0, 0], "A"),
        CardRelationings.native_point(second_chart_zero, changed.bar.chart)
      )

      assert_close(
        CardRelationings.native_point(add(first_chart_zero, first_inverse), chart),
        CardRelationings.native_point(add(second_chart_zero, second_inverse), changed.bar.chart)
      )

      assert_close(
        CardRelationings.native_point(changed.bar.point, changed.bar.chart),
        original.native_point
      )

      if extent > 0 do
        assert norm(sub(changed.bar.origin, changed.bar.point)) > @epsilon
        refute near?(changed.bar_cross.point, original.point)
      end
    end
  end

  test "a new A preview can move while the same B Cross holds, with a distinct independent renderer adverse",
       %{tmp_dir: directory} do
    %{before: before, crossed: crossed, returned: returned, local: local} =
      journey(cards = standing(), "B", [0.125, -0.1])

    assert {:ok, preview} =
             act(cards, local, "bar-preview", %{
               "door" => @door,
               "chart" => "A",
               "address" => [0.25, -0.125]
             })

    next = read(cards, preview)
    assert crossed.token == next.token
    assert next.bar_cross.chart == "A"
    assert get_in(preview, [:lock, :bar_appointment, :chart]) == "B"
    assert get_in(preview, [:lock, :bar_appointment, :point]) == before.point
    assert get_in(preview, [:lock, :bar_appointment, :datum]) == next.bar_cross.datum
    refute near?(next.bar.point, next.bar_cross.point)
    assert_close(next.bar_cross.point, [4.137189532, 1.61, -2.021119916])
    assert_in_delta norm(sub(next.bar.point, next.bar.origin)), 0.079056941504, @epsilon
    assert {:error, _} = act(cards, preview, "bar-cross", %{"ticket" => next.bar.ticket})
    assert {:error, _} = act(cards, preview, "bar-lock", %{"ticket" => before.ticket})

    fixture = Path.join(directory, "renderer.json")

    File.write!(
      fixture,
      Jason.encode!(%{
        before: crossed.bar,
        returned: returned.bar,
        original_cross: crossed.bar_cross,
        preview: next.bar,
        changed_cross: next.bar_cross
      })
    )

    {output, code} =
      System.cmd("node", ["-e", @renderer, fixture, @entering, @changed], stderr_to_stdout: true)

    assert code == 0, output
    IO.write(output)

    assert {:ok, open} = act(cards, preview, "unlock", %{})
    assert %{bar_cross: nil, token: nil, receipt: nil, first_touch: first} = read(cards, open)
    assert first == crossed.first_touch

    assert %{bar_cross: nil, bar: nil, first_touch: ^first} =
             read(cards, AtRestNativeIII.initial())
  end

  test "both directions preserve the folded source, ordered face controls and the distinct Table boundaries" do
    cards = standing()
    table = ClaspedSections.table("A")
    [[left, _, zmin], [_, _, zmax]] = Computatorium.native_world()["stock"]["cb:table"]["bounds"]

    for chart <- ~w(B A) do
      {:ok, initial} =
        act(cards, AtRestNativeIII.initial(), "bar-preview", %{
          "door" => @door,
          "chart" => chart,
          "address" => [0.125, -0.1]
        })

      %{bar: prior} = read(cards, initial)

      assert {:ok, folded} =
               act(cards, initial, "bar-fold", %{"ticket" => prior.ticket, "sense" => 1})

      %{bar: %{} = trial, token: nil} = read(cards, folded)
      first = prior.wobbling
      after_fold = trial.wobbling
      assert after_fold.five.point == first.five.point
      assert after_fold.netting.stationary_aim == first.netting.stationary_aim
      assert after_fold.square.diagonal_a_reverse == Enum.reverse(first.square.diagonal_a)
      assert after_fold.square.diagonal_b == first.square.diagonal_b
      assert_close(after_fold.square.inverse, first.square.particular)
      assert_in_delta after_fold.square.pinch.span.extent, 0.02, @epsilon
      [a, b] = after_fold.square.pinch.angles_degrees
      assert_in_delta a, -b, @epsilon
      assert_in_delta b, 0.438527, 1.0e-6
      tips = after_fold.square.structural_tips
      assert_in_delta norm(sub(tips.rotated, tips.from)), 0.010, @epsilon
      assert_in_delta norm(sub(tips.unrotated, tips.from)), 0.010, @epsilon
      assert_in_delta norm(sub(tips.rotated, tips.unrotated)), 0.005411961, @epsilon

      assert after_fold.square.mounted == nil
      assert after_fold.body.mounted_m == nil
      assert after_fold.cup.order.support == nil

      net = after_fold.netting
      assert net.eye_courses.forward.opaque_stop == :monitor_near
      assert net.eye_courses.reverse.opaque_stop == :monitor_far
      assert :near in net.level_eye.misses
      assert net.offset_from_one.segment_hits == []
      near = Enum.find(net.offset_from_one.extension.hits, &(&1.face == :near))
      assert_in_delta near.cut.parameter, 1.966, @epsilon
      assert near.cut.inside and near.cut.parameter > 1

      helix = after_fold.seventh.helix
      assert length(helix.stations) == 17 and helix.interval_count == 16
      assert helix.reverse == Enum.reverse(helix.stations)

      results =
        for {foot, {wall, rim}} <-
              Enum.zip(
                after_fold.seventh.groundward_feet,
                [
                  {2.775020865, 2.839687817},
                  {2.701043392, 2.730990833},
                  {2.580910496, 2.590352108}
                ]
              ) do
          [x, y, z] = CardRelationings.native_point(foot.from, chart)
          assert x < left and zmin < z and z < zmax
          assert_in_delta y, table.top, @epsilon
          assert_in_delta left - x, wall, @epsilon
          assert_in_delta -foot.rim_margin, rim, @epsilon
          assert abs(left - x + foot.rim_margin) > 0.001
          assert_in_delta norm(sub(foot.up, foot.from)), 0.58, @epsilon
          assert foot.reverse == [foot.up, foot.from]
          assert foot.table_detent == nil and foot.support == nil
          %{station: foot.station, point: foot.from, edge: left - x, rim: -foot.rim_margin}
        end

      IO.puts("CR-289 B-first Table #{chart} " <> Jason.encode!(results))

      frame = %{finite: true, travel: 8.4, scores: [-0.4, -4.4], last_contact: 4.4}
      assert %{meeting: false} = AtRestNettingSweep.sample(frame, 0, 4.4)
      assert %{meeting: false} = AtRestNettingSweep.sample(frame, 8.4, 4.4)
      assert %{meeting: true} = AtRestNettingSweep.sample(frame, 4.4, 8.4)
      assert AtRestNettingSweep.sample(%{frame | finite: false}, 4.4, 8.4) == nil
      assert after_fold.seventh.native_receipt_slots == [nil, nil]
      assert after_fold.seventh.unsupported_transfer == [27, 28]
    end
  end

  defp standing do
    {:ok, cards, _, _} = InauguralComingAboard.seat(CardMotor.initial(), %{"holding" => "own"})
    {:ok, cards, _, _} = InauguralComingAboard.within(cards, 1)
    {:ok, cards, _, _} = InauguralComingAboard.elect_rooming(cards, %{"door" => @door})
    cards
  end

  defp journey(cards, chart, address) do
    {:ok, initial} =
      act(cards, AtRestNativeIII.initial(), "bar-preview", %{
        "door" => @door,
        "chart" => chart,
        "address" => address
      })

    before = read(cards, initial).bar
    assert read(cards, initial).token == nil
    fields = %{"ticket" => before.ticket}
    assert {:error, _} = act(cards, initial, "bar-cross", fields)

    assert {:error, _} =
             AtRestNativeIII.operate(
               "other owner",
               cards,
               initial,
               Map.put(fields, "action", "bar-lock"),
               @door
             )

    {:ok, locked} = act(cards, initial, "bar-lock", fields)
    assert read(cards, locked).token == nil
    {:ok, cross} = act(cards, locked, "bar-cross", fields)
    {:ok, back} = act(cards, cross, "bar-return", fields)
    {:ok, again} = act(cards, back, "bar-regard", fields)
    other = if chart == "B", do: "A", else: "B"
    regarded = read(cards, again)

    {:ok, changed} =
      act(cards, again, "bar-chart", %{"ticket" => regarded.bar.ticket, "chart" => other})

    %{
      before: before,
      crossed: read(cards, cross),
      returned: read(cards, back),
      regarded: regarded,
      changed: read(cards, changed),
      local: back
    }
  end

  defp act(cards, local, action, fields),
    do: AtRestNativeIII.operate("owner", cards, local, Map.put(fields, "action", action), @door)

  defp read(cards, local), do: AtRestNativeIII.read(cards, local, "owner", @door)
  defp near?(a, b), do: norm(sub(a, b)) < @epsilon
  defp assert_close(a, b), do: assert(near?(a, b), "#{inspect(a)} vs #{inspect(b)}")
end

defmodule BillXXVCR289Connected do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  import Phoenix.LiveViewTest
  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Architecture.{AtRestScene, CardMotor}
  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile
  alias PublicSituationMachineTurnZeroWeb.AtRestLive

  @door "ROOMING/01"

  @moduletag :tmp_dir
  @app :public_situation_machine_turn_zero

  setup %{tmp_dir: cabinet} do
    File.chmod!(cabinet, 0o700)
    database = Repo.config()[:database]
    assert database == "psm_thirtieth_restep_xxv_cr289"
    env = %{"PSM_GROUNDWARD_CABINET_ROOT" => cabinet, "PSM_COMPOSITION_FIXTURE_DB" => database}
    previous = Map.new(env, fn {key, _} -> {key, System.get_env(key)} end)
    launch = Application.fetch_env(@app, :private_machine)
    routes = Application.fetch_env(@app, :dev_routes)
    System.put_env(env)
    Application.put_env(@app, :dev_routes, true)

    Application.put_env(@app, :private_machine,
      database: database,
      constitutional_succession: true,
      synthetic_restep: false
    )

    on_exit(fn ->
      for {key, value} <- previous do
        if value, do: System.put_env(key, value), else: System.delete_env(key)
      end

      restore_env(:private_machine, launch)
      restore_env(:dev_routes, routes)
    end)

    :ok
  end

  defp restore_env(key, {:ok, value}), do: Application.put_env(@app, key, value)
  defp restore_env(key, :error), do: Application.delete_env(@app, key)

  test "authenticated Door ONE replies retain the held B Cross beside a moved A preview", %{
    conn: conn
  } do
    assert Repo.config()[:database] == "psm_thirtieth_restep_xxv_cr289"
    owner = Ecto.UUID.generate()
    name = "xxv-289-" <> String.slice(owner, 0, 12)
    password = "disposable-xxv-only-profile"
    assert {:ok, _} = Grounding.open_personal(owner, :ft)

    for {event, params} <- [
          {"inaugural_seat", %{}},
          {"inaugural_within", %{"direction" => 1}},
          {"inaugural_rooming", %{"door" => @door}}
        ] do
      assert {:ok, _} = Grounding.card_event(owner, :ft, event, params, CardMotor.initial())
    end

    assert {:ok, token} =
             CoStewardingProfile.claim(owner, name, password, preserve_standing: true)

    view = mount_view(conn, token, name)
    context = restore(view)

    b = step(view, context, "bar-preview", %{door: @door, chart: "B", address: [0.125, -0.1]})
    assert b.native_iii.bar.chart == "B"
    ticket = b.native_iii.bar.ticket
    locked = step(view, b, "bar-lock", %{ticket: ticket})
    assert locked.native_iii.token == nil
    elected = step(view, locked, "bar-cross", %{ticket: ticket})
    assert is_binary(elected.native_iii.token)
    back = step(view, elected, "bar-return", %{ticket: ticket})
    assert back.native_iii.bar.phase == :returned
    assert back.native_iii.bar.wobbling.exact_return.point == elected.native_iii.bar_cross.point

    a = step(view, back, "bar-preview", %{door: @door, chart: "A", address: [0.25, -0.125]})
    assert a.native_iii.bar.chart == "A"
    assert a.native_iii.bar_cross.chart == "A"
    assert a.native_iii.bar_cross.point != a.native_iii.bar.point
    assert a.native_iii.bar_cross.address == [0.125, -0.1]
    assert a.native_iii.bar_cross.occasion == elected.native_iii.bar_cross.occasion
    assert a.native_iii.token == elected.native_iii.token
    assert a.standing.turn == 0
    refuse(view, a, %{action: "bar-lock", ticket: ticket})
    opened = step(view, a, "unlock", %{})
    assert opened.native_iii.token == nil and opened.native_iii.bar_cross == nil
    assert opened.native_iii.first_touch == elected.native_iii.first_touch

    assert {:ok, new_token} =
             CoStewardingProfile.authenticate(name, password, preserve_standing: true)

    restored_view = mount_view(conn, new_token, name)
    reload = restore(restored_view)
    assert reload.native_iii.first_touch == elected.native_iii.first_touch
    assert reload.native_iii.bar == nil and reload.native_iii.token == nil
    assert reload.standing.turn == 0
    refuse(restored_view, reload, %{action: "bar-lock", ticket: ticket})
  end

  defp mount_view(conn, token, name) do
    assert {:ok, view, _} =
             live_isolated(conn, AtRestLive,
               session: %{
                 "appliance_presentation" => "thirtieth-at-rest",
                 "appliance_build" => "cr289-xxv-disposable",
                 "tenth_machine_owner" => token,
                 "steward_profile_name" => name
               }
             )

    view
  end

  defp restore(view) do
    source = Enum.find(AtRestScene.read().things, &(&1.id == @door)).source
    render_hook(view, "at-rest-context", %{restore: @door, source: source})
    assert_reply(view, %{context: %{selected: %{source: ^source}} = found})
    found
  end

  defp step(view, context, action, fields) do
    event(view, context, Map.put(fields, :action, action))
    assert_reply(view, %{context: next})
    next
  end

  defp refuse(view, context, fields) do
    event(view, context, fields)
    assert_reply(view, %{refusal: reason})
    assert is_binary(reason)
  end

  defp event(view, context, fields) do
    packet =
      context
      |> Map.take([:scope, :geometry_revision, :receiver_revision])
      |> Map.put(:source, context.selected.source)

    render_hook(view, "at-rest-native-iii", Map.merge(packet, fields))
  end
end
