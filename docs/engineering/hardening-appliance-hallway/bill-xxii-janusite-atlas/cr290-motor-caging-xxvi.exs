defmodule PublicSituationMachineTurnZero.Architecture.BillXXVICR290MotorCagingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestBendingableOne,
    AtRestCenterRegarding,
    AtRestFiveStations,
    AtRestNativeIII,
    AtRestReadiness,
    AtRestScene,
    AtRestStationRegistration,
    CageCensus,
    CardMotor,
    CardRelationings,
    CardThreshold,
    ClaspedSections,
    ContinuityProduction,
    EncompassingCards,
    HelicalNext,
    InauguralComingAboard,
    InscriptionResolution,
    ProjectioningLaw,
    RetainedFifth,
    SeventhReference
  }

  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

  @epsilon 1.0e-9
  @door "ROOMING/01"

  test "each Card's registered line and native reciprocal return are local to each scoped reader" do
    things = Map.new(AtRestScene.read().things, &{&1.id, &1})
    cards = CardMotor.initial()

    for owner <- ["fixture-one", "fixture-two"], ordinal <- 0..9, chart <- ~w(A B) do
      other = if chart == "A", do: "B", else: "A"
      card = CardMotor.face(ordinal, chart)
      mate = CardMotor.face(ordinal, other)

      current = %{
        revision: "executable",
        geometry_revision: 1,
        scope: "fixture-receiver",
        owner_scope: owner,
        turn: 0,
        draft_digest: "same-text",
        draft_order: 4,
        receiver_revision: [1, 2],
        generation: 2
      }

      request =
        Map.new(current, fn {key, value} -> {to_string(key), value} end)
        |> Map.merge(%{
          "ordinal" => ordinal,
          "source" => card["id"],
          "elected" => true,
          "mode" => "pretending",
          "chart" => chart,
          "line" => %{"from" => card["id"], "return" => mate["id"]}
        })

      read = &EncompassingCards.read(&1, current, things)
      assert {:ok, first} = read.(request)
      assert first.card == card["id"] and first.native_return_to == mate["id"]
      assert card["returnTo"] == mate["id"] and mate["returnTo"] == card["id"]

      assert ContinuityProduction.navigation(cards, ordinal, chart).toward["register"] ==
               "rail-line/#{ordinal}"

      seat = first.shared_seat
      close(CardRelationings.native_point(seat.seat, chart), CardRelationings.source()["seat"])
      assert seat.turn == 0 and seat.material_delta == 0 and seat.supported_join == nil
      assert expected_neighbor(seat.previous, ordinal - 1, chart)
      assert expected_neighbor(seat.next, ordinal + 1, chart)

      assert {:ok, across} =
               read.(%{
                 request
                 | "chart" => other,
                   "source" => mate["id"],
                   "line" => %{"from" => mate["id"], "return" => card["id"]}
               })

      assert across.native_return_to == first.card

      close(
        CardRelationings.native_point(across.shared_seat.from, other),
        CardRelationings.native_point(seat.from, chart)
      )

      assert {:ok, ^first} = read.(request)

      assert {:error, :wrong_line_source} = read.(%{request | "chart" => other})
      assert {:error, :foreign_owner} = read.(%{request | "owner_scope" => owner <> "/foreign"})
      assert {:error, :stale_turn} = read.(%{request | "turn" => 1})
      assert {:error, :stale_draft} = read.(%{request | "draft_digest" => "different"})
      assert {:error, :stale_receiver} = read.(%{request | "receiver_revision" => [1, 1]})
      assert {:error, :stale_receiver} = read.(%{request | "draft_order" => 2})
      assert {:error, _} = read.(%{request | "geometry_revision" => 0})
    end
  end

  test "named interior faces reverse with ordered corners and the exterior has no outside mate" do
    assert %{
             "addresses" => 512,
             "localFaces" => 3072,
             "interiorInterfaces" => 1344,
             "boundaryFaces" => 384
           } = CageCensus.summary()

    face = face("EIGHT/3/3/3", "Y/1")
    mate = face("EIGHT/3/4/3", "Y/-1")
    assert face["opposite"] == mate["id"] and mate["opposite"] == face["id"]
    assert face["interface"] == mate["interface"]
    close(face["origin"], [4, 4, -3])
    close(face["originB"], [7, 2.02, -3.6])

    for {origin, basis} <- [{"origin", "basis"}, {"originB", "basisB"}] do
      [u, v, n] = face[basis]
      [u_across, v_across, n_across] = mate[basis]
      close(u, u_across)
      close(v, V.scale(v_across, -1))
      close(n, V.scale(n_across, -1))

      for [a, b, c] = input <- [[0.125, -0.25, 0.1], [-0.5, -0.5, 0], [0.5, 0.5, 0]] do
        point = CardThreshold.resolve(input, face[origin], face[basis])
        signed = CardThreshold.chart(point, mate[origin], mate[basis])
        close(signed, [a, -b, -c])
        close(CardThreshold.resolve(signed, mate[origin], mate[basis]), point)
        close(CardThreshold.chart(point, face[origin], face[basis]), input)
      end
    end

    assert [a, b, c, d] = face["corners"]
    assert [^d, ^c, ^b, ^a] = mate["corners"]

    outer = face("EIGHT/0/0/0", "X/-1")
    assert Enum.all?(~w(opposite neighbor forward inverse), &is_nil(outer[&1]))

    for side <- [face, mate, outer], corner <- side["corners"] do
      close(corner, corner |> CardRelationings.point("B") |> CardRelationings.native_point("B"))
      assert Enum.all?(~w(office seam stitch), &is_nil(side[&1]))
    end

    for chart <- ~w(A B) do
      assert %{emitted_boundary_occurrences: 200, native_cells: 96} =
               AtRestStationRegistration.ring(chart).cell_face_census
    end
  end

  test "the distinct Bar leaves the held point intact while the prepared Station trial varies" do
    {:ok, cards, _, _} =
      InauguralComingAboard.seat(CardMotor.initial(), %{"holding" => "fixture"})

    {:ok, cards, _, _} = InauguralComingAboard.within(cards, 1)
    {:ok, cards, _, _} = InauguralComingAboard.elect_rooming(cards, %{"door" => @door})
    act = &AtRestNativeIII.operate("fixture-owner", cards, &1, Map.put(&3, "action", &2), @door)
    read = &AtRestNativeIII.read(cards, &1, "fixture-owner", @door)

    b = %{"door" => @door, "chart" => "B", "address" => [0.125, -0.10]}
    assert {:ok, preview} = act.(AtRestNativeIII.initial(), "bar-preview", b)
    ticket = %{"ticket" => read.(preview).bar.ticket}
    assert {:ok, locked} = act.(preview, "bar-lock", ticket)
    assert {:ok, crossed} = act.(locked, "bar-cross", ticket)
    held = read.(crossed)
    assert {:ok, back} = act.(crossed, "bar-return", ticket)

    assert {:ok, try_a} =
             act.(back, "bar-preview", %{b | "chart" => "A", "address" => [0.25, -0.125]})

    trial = read.(try_a)
    assert trial.bar_cross.held == held.bar_cross.held
    assert trial.bar_cross.datum == held.bar_cross.datum
    assert trial.first_touch == held.first_touch
    close(trial.bar_cross.locality.five.inverse, [4.137189531670334, 1.61, -2.021119915893981])
    assert trial.bar_cross.locality.five.residual < @epsilon
    assert_in_delta V.norm(V.sub(trial.bar.point, trial.bar_cross.point)), 0.037831865, @epsilon
    assert trial.bar.turn == 0
    assert {:error, _} = act.(try_a, "bar-find-cross", %{"ticket" => "stale"})
    assert {:ok, ^try_a} = act.(try_a, "bar-find-cross", %{"ticket" => held.token})
    assert is_nil(RetainedFifth.read(cards, nil, "A"))

    for chart <- ~w(A B) do
      scope = %{reference: "prepared-trial", turn: 0}
      four = trial.bar_cross.datum

      stations =
        AtRestFiveStations.read(chart, AtRestBendingableOne.references(chart).hips, scope, four)

      assert stations.scope == scope and stations.four == four
      assert stations.maximum == 26 and stations.return_order == Enum.to_list(28..24//-1)
      assert stations.hip_mount == nil and stations.mounted_strokes == nil
      assert stations.first_missing =~ "27 to 28"

      for {row, rise} <- Enum.zip(stations.rows, [0, 0.0375, 0.05, 0.0375, 0]) do
        delta = ClaspedSections.vector([0, rise, 0], chart)
        close(row.delta, delta)
        close(V.sub(row.trial, delta), row.reference)
        close(CardRelationings.native_point(row.reference, chart), row.native)
      end
    end
  end

  test "winding carries level through wrap and a Letter address brings back only its own source" do
    reference = HelicalNext.reference()
    assert_in_delta reference.radius, 1.5, @epsilon
    assert reference.mounted_wheel == nil and reference.gauge_station_binding == nil

    letters = InscriptionResolution.letters()
    assert length(letters) == 25

    assert Enum.map(Enum.filter(letters, &(&1["letter"] == "I")), & &1["id"]) ==
             ~w(inscription-letter-8 inscription-letter-11 inscription-letter-16 inscription-letter-23)

    assert Enum.at(letters, 16)["letter"] == "O"
    refute Enum.any?(letters, &(&1["letter"] in ~w(0 1)))

    for chart <- ~w(A B) do
      winding = HelicalNext.regarding(reference, chart)
      assert length(winding.stations) == 17
      close(winding.next_pitch, ClaspedSections.vector([0, 1, 0], chart))
      close(winding.station_step.up, ClaspedSections.vector([0, 0.125, 0], chart))

      for station <- Enum.reverse(winding.stations) do
        assert station.degrees == 45 * station.index
        assert station.sample == 96 - 12 * rem(station.index, 8)
        native = Enum.at(reference.stations, station.index)
        close(station.point.inverse, native.point)
      end

      assert Enum.map(Enum.slice(winding.stations, 7, 2), & &1.sample) == [12, 96]
      [zero, one, two] = Enum.take_every(winding.stations, 8)
      close(V.sub(one.point.regarded, zero.point.regarded), winding.next_pitch)
      close(V.sub(two.point.regarded, winding.next_pitch), one.point.regarded)

      cage = AtRestCenterRegarding.caging_return(reference, chart)
      assert cage.u13.id == "inscription-letter-13" and cage.u13.purchase == 0.50
      assert cage.u13.prepared_next.dense_sample == 72 and cage.u13.mounted == nil
      close(cage.u13.native_return, [3, -0.75, -4.5])
      assert cage.u13.centerline_residual < @epsilon
      assert_in_delta cage.n18.trailing.purchase, 0.72, @epsilon
      close(cage.n18.trailing.point, cage.n18.m19.point)
      assert cage.n18.actual_finite_opening == nil
    end

    assert [
             %{"letters" => 25, "wordCounts" => [4, 3, 7, 3, 5, 3]},
             %{"letters" => 26, "wordCounts" => [4, 3, 7, 4, 5, 3]}
           ] =
             SeventhReference.inscription_references()

    for chart <- ~w(A B) do
      frame = AtRestReadiness.framing(chart)
      cage = AtRestCenterRegarding.caging_return(reference, chart)
      gauge = AtRestFiveStations.gauge(chart, frame, reference, cage)
      assert Enum.map(gauge.comparisons, &{&1.station, &1.address}) == [{25, 3}, {26, 6}, {27, 9}]

      for row <- gauge.comparisons do
        assert_in_delta row.radial_gap, 0.2, @epsilon
        close(row.inverse, row.aligned_reference)
      end

      assert gauge.sample_42.bearing_residual < @epsilon
      assert gauge.u13.dense_sample == 72

      assert_in_delta V.norm(V.sub(gauge.sample_42.point, gauge.u13.point)),
                      2.513907655,
                      @epsilon
    end

    reading = ProjectioningLaw.read(%{opened_yt_toward_yt: nil})

    assert {:error, [bar, sweep, assent, gallery, u13]} =
             ProjectioningLaw.require_integrated(reading)

    assert bar =~ "26-to-25" and sweep =~ "forward" and assent =~ "ASSENT"
    assert gallery =~ "Cage-to-Gallery" and u13 =~ "Mounted U13"
  end

  defp face(cell, suffix) do
    Enum.find(CageCensus.resolve(cell)["faces"], &(&1["id"] == "#{cell}/face/#{suffix}"))
  end

  defp expected_neighbor(nil, ordinal, _) when ordinal not in 0..9, do: true

  defp expected_neighbor(%{id: id}, ordinal, chart),
    do: id == CardMotor.face(ordinal, chart)["id"]

  defp close(a, b), do: assert(V.norm(V.sub(a, b)) < @epsilon)
end

defmodule PublicSituationMachineTurnZeroWeb.BillXXVICR290MotorCardsLiveTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  import Phoenix.LiveViewTest

  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile
  alias PublicSituationMachineTurnZero.Architecture.CardMotor
  alias PublicSituationMachineTurnZeroWeb.AtRestLive

  @executable "e24e9e4e8ba41ed4a9897542c857d92a9d9353f9"

  test "both recognized owners open and return all twenty facings through the ordinary consumer",
       %{conn: conn} do
    app = :public_situation_machine_turn_zero
    previous = Application.fetch_env(app, :private_machine)

    launch =
      Keyword.put(Application.get_env(app, :private_machine, []), :encompassing_cards, true)

    Application.put_env(app, :private_machine, launch)
    previous_routes = Application.fetch_env(app, :dev_routes)
    Application.put_env(app, :dev_routes, true)
    fixture_database = System.get_env("PSM_COMPOSITION_FIXTURE_DB")
    System.put_env("PSM_COMPOSITION_FIXTURE_DB", Repo.config()[:database])

    on_exit(fn ->
      if fixture_database do
        System.put_env("PSM_COMPOSITION_FIXTURE_DB", fixture_database)
      else
        System.delete_env("PSM_COMPOSITION_FIXTURE_DB")
      end

      for {key, setting} <- [private_machine: previous, dev_routes: previous_routes] do
        case setting do
          {:ok, value} -> Application.put_env(app, key, value)
          :error -> Application.delete_env(app, key)
        end
      end
    end)

    views =
      for _ <- 1..2 do
        owner = Ecto.UUID.generate()
        name = "card-" <> String.slice(owner, 0, 16)
        assert {:ok, _} = Grounding.open_personal(owner, :ft)

        assert {:ok, token} =
                 CoStewardingProfile.claim(owner, name, "synthetic-card-test-passphrase",
                   preserve_standing: true
                 )

        assert {:ok, ^owner} = CoStewardingProfile.owner(token)

        session = %{
          "appliance_presentation" => "thirtieth-at-rest",
          "appliance_build" => @executable,
          "tenth_machine_owner" => token,
          "steward_profile_name" => name
        }

        assert {:ok, view, html} = live_isolated(conn, AtRestLive, session: session)

        assert [encoded] =
                 html
                 |> LazyHTML.from_fragment()
                 |> LazyHTML.query("main[data-encompassing-context]")
                 |> LazyHTML.attribute("data-encompassing-context")

        {view, Jason.decode!(encoded)}
      end

    for {{view, context}, {_, foreign}} <- Enum.zip(views, Enum.reverse(views)) do
      assert context["owner_scope"] != foreign["owner_scope"] and context["turn"] == 0

      for ordinal <- 0..9, chart <- ~w(A B) do
        card = CardMotor.face(ordinal, chart)
        source = card["id"]
        reciprocal = card["returnTo"]

        request =
          Map.merge(context, %{
            "ordinal" => ordinal,
            "chart" => chart,
            "mode" => "thing",
            "source" => source,
            "elected" => true,
            "line" => %{"from" => source, "return" => reciprocal}
          })

        render_hook(view, "at-rest-encompassing-read", request)

        assert_reply view,
                     %{
                       reading: %{
                         card: ^source,
                         native_return_to: ^reciprocal,
                         shared_seat: %{turn: 0, material_delta: 0}
                       }
                     },
                     5000

        render_hook(view, "at-rest-encompassing-read", %{
          request
          | "owner_scope" => foreign["owner_scope"]
        })

        assert_reply view, %{refusal: :foreign_owner}, 5000
      end
    end
  end
end
