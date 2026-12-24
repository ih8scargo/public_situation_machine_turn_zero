alias PublicSituationMachineTurnZero.{Grounding, Repo}
alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

alias PublicSituationMachineTurnZero.Architecture.{
  AcquiredTail,
  AtRestConjoint,
  AtRestRestep,
  AtRestScene,
  AtRestSeatBack,
  AtRestTableGauge,
  BoundedStageOne,
  CardMotor,
  ConditionalCorrespondencing,
  CardRelationings,
  ClaspedSections,
  ContinuityProduction,
  FurnishingSurface,
  HelicalNext,
  OperativeStringing,
  RoundaboutRegarding,
  SameMaterialSource,
  TheatreStanding
}

import Ecto.Query
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

candidate = "adfc2c09916b520b063cf6e73173a5662fa71918"
{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^candidate = String.trim(revision)
app = :public_situation_machine_turn_zero
database = "psm_thirtieth_restep_earline_cr210_native"
^database = System.fetch_env!("PSM_TEST_DATABASE")
Application.put_env(app, :dev_routes, true)

Application.put_env(
  app,
  Repo,
  Keyword.put(Application.fetch_env!(app, Repo), :pool, DBConnection.ConnectionPool)
)

Application.put_env(app, :private_machine,
  database: database,
  presentation: "thirtieth-at-rest",
  constitutional_shell: true,
  constitutional_succession: true,
  two_zero_localities: true,
  encompassing_cards: true,
  synthetic_restep: true,
  fixture_extents: 2
)

Logger.configure(level: :warning)
{:ok, _} = Application.ensure_all_started(app)
^database = Repo.config()[:database]

tolerance = 1.0e-9
fit = fn left, right -> norm(sub(left, right)) < tolerance end
b_inverse = &CardRelationings.native_point(&1, "B")
b_up = ClaspedSections.vector([0, 1, 0], "B")
true = fit.(b_up, [0, 0, -1])

{:error, {:probe, result}} =
  Repo.transaction(
    fn ->
      names = Repo.all(from p in CoStewardingProfile, select: p.name)
      2 = length(names)
      true = Enum.all?(names, &String.starts_with?(&1, "cr058-harbor-"))
      credentials = System.fetch_env!("PSM_TAIL_B_FIXTURE_PASSPHRASE")

      profiles =
        for name <- names do
          {:ok, token} = CoStewardingProfile.authenticate(name, credentials)
          {:ok, row} = Grounding.read(token)
          %{token: token, row: row}
        end

      {[%{token: owner, row: before}], [%{token: peer, row: peer_before}]} =
        Enum.split_with(
          profiles,
          &match?(%{"index" => 1}, TheatreStanding.current_turn(&1.row["cardMotor"]))
        )

      cards = before["cardMotor"]
      holding = before["folder"]["id"]
      guard = [before["scope"], before["revision"], cards["sequence"]]
      %{turn: turn, binding: binding} = SameMaterialSource.read(cards)
      1 = turn["index"]
      nil = ContinuityProduction.source_line(cards, holding, "B", peer, guard)
      nil = ContinuityProduction.source_line(cards, holding, "wrong", owner, guard)

      {:ok, %{acquired: %{turn: 1}, prepared_refusal: _prepared_refusal}} =
        AtRestRestep.interpolation_read(cards, holding, nil)

      own = Grounding.groundward_registration(owner, holding, guard)

      peer_guard = [
        peer_before["scope"],
        peer_before["revision"],
        peer_before["cardMotor"]["sequence"]
      ]

      other = Grounding.groundward_registration(peer, holding, peer_guard)
      %{phase: "acquired", turn: 1} = own
      true = own.owner_scope != other.owner_scope and own.folder != other.folder
      true = own.files.acquired.status == "registered"
      nil = Grounding.groundward_registration(owner, holding, [before["scope"], -1, -1])
      scene = AtRestScene.read()
      sources = Map.new(scene.things, &{&1.id, &1})
      reference = HelicalNext.reference()

      packet =
        BoundedStageOne.context(
          candidate,
          scene.geometry_revision,
          "tail-b-cr216",
          %{turn: 1},
          cards
        )

      charts =
        for chart <- ~w(B A) do
          grounded = %{folder: nil, file: nil, acquired_file: nil, registration: own}

          plane =
            AtRestConjoint.read(cards, sources, chart, grounded, reference, packet)
            |> get_in([:tupleship, :planes, :grounding_registration])

          true = plane.owner_scope == own.owner_scope
          true = plane.occurrence == own.occurrence
          nil = plane.there
          line = ContinuityProduction.source_line(cards, holding, chart, owner, guard)

          %{
            pin: pin,
            current: %{tail: tail},
            roundabout: %{filed_return: return, supported_return: nil}
          } =
            AcquiredTail.read(cards, chart)

          %{
            chart: chart,
            exact_return: line.exact_return,
            prefix: line.course.interval,
            full_road: line.course.filed.developed,
            pin: pin,
            tail: tail,
            filed_return: return,
            ground: Map.take(plane.grounded_here, [:center, :corners, :inverse_corners]),
            retained_occurrence: plane.occurrence == own.occurrence,
            raised: plane.raised_reference.center,
            inclined: plane.inclined_reference.center
          }
        end

      [b, a] = charts
      true = b.exact_return == a.exact_return

      for key <- [:pin, :tail, :filed_return] do
        true = fit.(b_inverse.(Map.fetch!(b, key)), Map.fetch!(a, key))
      end

      true = b.ground.inverse_corners == a.ground.corners

      history = cards["traversaling_purchase"]

      faces =
        for {chart, role} <- [{"B", :tf}, {"A", :ft}], ordinal <- 0..9 do
          nav = ContinuityProduction.navigation(cards, ordinal, chart)
          face_source = CardMotor.face(ordinal, chart)

          paths =
            for path <- face_source["paths"] do
              signed = Enum.map(path, &CardRelationings.point(&1, chart))
              recovered = Enum.map(signed, &CardRelationings.native_point(&1, chart))

              true =
                Enum.zip(path, recovered)
                |> Enum.all?(fn {source, inverse} -> fit.(source, inverse) end)

              %{points: length(signed), from: List.first(signed), to: List.last(signed)}
            end

          true = nav.toward["returnTo"] == nav.reciprocal["id"]
          true = nav.reciprocal["returnTo"] == nav.toward["id"]

          true =
            ContinuityProduction.valid?(
              %{"from" => nav.toward["id"], "return" => nav.reciprocal["id"]},
              ordinal,
              chart
            )

          false =
            ContinuityProduction.valid?(
              %{"from" => nav.toward["id"], "return" => nav.toward["id"]},
              ordinal,
              chart
            )

          {:ok, selected} = CardMotor.command(cards, role, "card", %{"ordinal" => ordinal})
          true = history == selected["traversaling_purchase"]

          {:ok, returned} =
            CardMotor.command(selected, role, "card", %{"ordinal" => cards["ordinal"]})

          true =
            returned["ordinal"] == cards["ordinal"] and
              returned["traversaling_purchase"] == history

          if ordinal == 9 do
            nil = nav.next
            {:error, _} = CardMotor.command(selected, role, "next", %{})
          end

          %{
            chart: chart,
            ordinal: ordinal,
            source: nav.toward["source"],
            face: nav.toward["id"],
            counterpart: nav.reciprocal["id"],
            exact_direction: "own-local card comparison",
            source_boundary: face_source["boundary"],
            office: face_source["office"],
            signed_ordered_path_extents: paths,
            local_law:
              if(ordinal == 6,
                do: "inherited SIX local read-only Law",
                else: "own applicable receiver and Law required for Projectioning"
              ),
            mounted_acquisition: nil
          }
        end

      20 = length(Enum.uniq_by(faces, & &1.face))
      {:ok, entering_nonzero} = CardMotor.command(cards, :tf, "card", %{"ordinal" => 7})
      {:ok, ninth_view} = CardMotor.command(entering_nonzero, :tf, "card", %{"ordinal" => 9})

      {:ok, ninth_return} =
        CardMotor.command(ninth_view, :tf, "card", %{"ordinal" => entering_nonzero["ordinal"]})

      7 = ninth_return["ordinal"]
      true = ninth_return["traversaling_purchase"] == history
      true = ninth_return["piece"] == cards["piece"]

      %{refusal: directed_refusal} =
        ConditionalCorrespondencing.motor_view(cards, %{}, holding, %{
          "ordinal" => 9,
          "chart" => "B"
        })

      seat = AtRestSeatBack.read(cards, sources)
      %{} = finite = Enum.find(seat.receivers, &(&1.key == seat.pocket))
      {:ok, selected} = AtRestSeatBack.elect(cards, sources, holding, seat.pocket)

      {:error, invalid_annex_receiver} =
        AtRestSeatBack.elect(cards, sources, holding, "off-path-annex")

      true = is_nil(seat.reference)
      true = selected.mounted == false
      true = fit.(finite.target_return, finite.target)

      helix = HelicalNext.regarding(reference, "B")
      17 = length(helix.stations)
      nil = helix.mounted_wheel
      {:error, onward_refusal} = HelicalNext.onward(cards)
      rail = RoundaboutRegarding.archived_remainder("B")
      [_start, prefix_end] = b.prefix
      forward = AtRestTableGauge.treadmill_course(cards, holding, "forward")
      reverse = AtRestTableGauge.treadmill_course(cards, holding, "reverse")
      nil = AtRestTableGauge.treadmill_course(cards, "foreign", "forward")
      nil = AtRestTableGauge.treadmill_course(cards, holding, "stop")
      true = reverse.drive.distance > prefix_end
      dt = forward.tick_seconds
      rate = forward.settings.working
      travel = rate * dt * dt / 2
      packet_forward = %{"distance" => travel, "velocity" => rate * dt, "reverse" => false}

      packet_reverse = %{
        "distance" => reverse.drive.distance - travel,
        "velocity" => -rate * dt,
        "reverse" => true
      }

      forward_tick = AtRestTableGauge.treadmill_tick(forward, packet_forward)
      reverse_tick = AtRestTableGauge.treadmill_tick(reverse, packet_reverse)

      nil =
        AtRestTableGauge.treadmill_tick(forward, %{
          "distance" => 0,
          "velocity" => 0,
          "reverse" => false
        })

      nil = AtRestTableGauge.treadmill_tick(forward, packet_reverse)
      nil = forward_tick.station_arrival
      nil = reverse_tick.station_arrival
      true = reverse_tick.realized.current > prefix_end
      receipts = turn["reciprocalSuccession"]

      budget =
        OperativeStringing.budget(
          receipts["stringingCustody"],
          FurnishingSurface.acquired_road(turn),
          :filed
        )

      {:ok, ^before} = Grounding.read(owner)
      {:ok, ^peer_before} = Grounding.read(peer)
      1 = TheatreStanding.current_turn(cards)["index"]

      Repo.rollback(
        {:probe,
         %{
           exact_candidate: candidate,
           holding: holding,
           actual_authored_file: Map.take(binding.file, ~w(id revision)),
           term: binding.term,
           source_road: binding.road["registration"],
           charts: Enum.map(charts, &Map.delete(&1, :exact_return)),
           other_owner_distinct: true,
           other_owner_unchanged: true,
           both_rows_unchanged: true,
           face_reads: faces,
           no_paired_motor_direction_without_current_receipt: directed_refusal,
           annex: %{
             own_seat_back_selection: selected.pocket,
             actual_reference_return: finite.target_return,
             archived_rail_address: rail.interval,
             archived_rail_source: rail.source,
             independent_off_path_receiver_refusal: invalid_annex_receiver,
             mounted: false,
             local_card_return_retains_original_ordinal: cards["ordinal"],
             nonzero_b_local_card_return: [
               entering_nonzero["ordinal"],
               ninth_view["ordinal"],
               ninth_return["ordinal"]
             ]
           },
           treadmill: %{
             forward: forward_tick.realized,
             reverse_comparison: reverse_tick.realized,
             reverse_starts_outside_acquired_prefix: true,
             prefix_end: prefix_end,
             forward_signed_road_point: forward_tick.road_point,
             native_station_binding: forward_tick.seat_back_comparison.station_binding,
             station_arrival: nil,
             stop_wrong_direction_and_foreign_control_refused: true
           },
           helical: %{
             stations: length(helix.stations),
             mounted_wheel: nil,
             onward_refusal: onward_refusal
           },
           budget_physical_fields: %{
             stringing: Map.drop(budget.stringing, [:appointment, :road]),
             chaining: Map.drop(budget.chaining, [:source, :reservation])
           }
         }}
      )
    end,
    timeout: 120_000
  )

IO.puts(Jason.encode!(result, pretty: true))
