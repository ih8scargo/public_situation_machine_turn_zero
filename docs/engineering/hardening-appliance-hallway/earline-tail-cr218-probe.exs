alias PublicSituationMachineTurnZero.{Grounding, Repo}
alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

alias PublicSituationMachineTurnZero.Architecture.{
  AcquiredTail,
  AtRestConjoint,
  AtRestObservationaryNetting,
  ProjectioningManifold,
  ResponsiveApproach,
  AtRestRestep,
  AtRestScene,
  BoundedStageOne,
  CardRelationings,
  ClaspedSections,
  ContinuityProduction,
  HelicalNext,
  SameMaterialSource,
  TheatreStanding
}

import Ecto.Query

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, norm: 1, scale: 2, sub: 2]

candidate = "ae712e495f9386699eaad16dc6e3aa34288e6155"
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
      %{turn: turn, binding: _binding} = SameMaterialSource.read(cards)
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
          "tail-b-cr218",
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

      crossing = Map.fetch!(sources, "projectioning-crossing")
      restep = AtRestRestep.read(cards, holding, nil)
      nil = AtRestObservationaryNetting.reference(crossing, "unfiled-threshold")

      netting =
        for target <- ~w(crossing field-side) do
          held = AtRestObservationaryNetting.reference(crossing, target)

          for chart <- ~w(B A) do
            first = AtRestObservationaryNetting.preview(cards, restep, held, chart, "center", 0)
            ^first = AtRestObservationaryNetting.preview(cards, restep, held, chart, "center", 0)
            nil = AtRestObservationaryNetting.preview(cards, restep, held, "foreign", "center", 0)
            nil = AtRestObservationaryNetting.preview(cards, restep, held, chart, "down", -10)
            :pretend = first.election

            Enum.into(
              ~w(center left right up down),
              %{
                chart: chart,
                target: first.target,
                reference: first.reference,
                source: first.crossing.source,
                ordered_corners: first.crossing.corners
              },
              fn move ->
                regard = AtRestObservationaryNetting.preview(cards, restep, held, chart, move, 0)
                {move, Map.get(regard.crossing, :cut)}
              end
            )
          end
        end

      [[cross_b, cross_a], [field_b, field_a]] = netting

      for move <- ~w(center left right up down) do
        b_cut = cross_b[move]
        a_cut = cross_a[move]
        true = b_cut.inside and a_cut.inside
        false = b_cut.finite or a_cut.finite
        true = b_cut.parameter > 1 and a_cut.parameter > 1
        true = abs(b_cut.parameter - 1) < tolerance
        true = fit.(b_inverse.(b_cut.point), a_cut.point)
      end

      true =
        Enum.zip(cross_b.ordered_corners, cross_a.ordered_corners)
        |> Enum.all?(fn {signed, native} -> fit.(b_inverse.(signed), native) end)

      true = fit.(b_inverse.(cross_b["center"].point), cross_a["center"].point)
      false = field_b["center"].finite
      false = field_a["center"].finite
      true = field_b["center"].parameter < 0 and field_a["center"].parameter < 0
      true = fit.(b_inverse.(field_b["center"].point), field_a["center"].point)

      registered = CardRelationings.source()["squares"]
      filed = Enum.find(registered, &(&1["id"] == "grounded-HERE"))
      edge_a = Enum.take(filed["boundary"], 2)
      edge_b = Enum.map(edge_a, &CardRelationings.point(&1, "B"))
      ^edge_a = Enum.take(a.ground.corners, 2)
      ^edge_b = Enum.take(b.ground.corners, 2)

      true =
        Enum.zip(edge_b, edge_a)
        |> Enum.all?(fn {signed, native} -> fit.(b_inverse.(signed), native) end)

      4.0 = norm(sub(List.last(edge_a), List.first(edge_a)))

      down_b =
        sub(CardRelationings.point([0, -1, 0], "B"), CardRelationings.point([0, 0, 0], "B"))

      true = fit.(down_b, [0, 0, 1])

      historical =
        File.read!("docs/architecture/inspectioning/machine-atlas/third/measurements.json")
        |> Jason.decode!()
        |> get_in(["reinspection", "roomings"])

      native_doors =
        File.read!("priv/grounding/eighteenth/responsive-registration.json")
        |> Jason.decode!()
        |> Map.fetch!("doors")

      eye = [3, 1.63, -3]
      eye_b = CardRelationings.point(eye, "B")
      [3, 0, -3] = a.ground.center

      thresholds =
        for {{history, door}, index} <- Enum.with_index(Enum.zip(historical, native_doors)) do
          identity = history["id"]
          ^identity = door["id"]
          room = ResponsiveApproach.rooming(identity)
          exact_a = history["seam"]
          ^exact_a = room["threshold"]
          first = history["first"]
          ^first = room["first"]
          bearing = history["u"]
          true = bearing == room["bearing"]
          source = "responsive-registration.json#/doors/#{index}/threshold"
          ^source = room["thresholdSource"]
          nil = room["installed"]
          exact_b = CardRelationings.point(exact_a, "B")
          first_b = CardRelationings.point(first, "B")
          true = fit.(b_inverse.(exact_b), exact_a)
          true = fit.(b_inverse.(first_b), first)
          true = fit.(add(eye, scale(bearing, 3)), exact_a)
          true = fit.(add(eye, scale(bearing, 1.5)), first)
          direction = sub(exact_a, eye)
          stock = ProjectioningManifold.incidence(door["points"], eye, direction)
          true = stock.inside
          true = abs(norm(sub(stock.point, eye)) - 4.6) < tolerance

          %{
            id: identity,
            source: source,
            measured_record: index,
            threshold_b: exact_b,
            inverse_a: b_inverse.(exact_b),
            filed_a: exact_a,
            outward_b: [eye_b, first_b, exact_b],
            reciprocal_b: [exact_b, first_b, eye_b],
            bearing_a: bearing,
            first_extent: norm(sub(first, eye)),
            threshold_extent: norm(direction),
            stock_extent: norm(sub(stock.point, eye)),
            stock_ray_parameter: stock.parameter,
            stock_point_b: CardRelationings.point(stock.point, "B"),
            installed: nil
          }
        end

      8 = length(thresholds)

      [cross_report_b, cross_report_a] =
        for chart <- ~w(B A) do
          held = AtRestObservationaryNetting.reference(crossing, "crossing")
          read = AtRestObservationaryNetting.preview(cards, restep, held, chart, "center", 0)
          true = fit.(read.target.point, CardRelationings.point(held.crossing.center, chart))
          true = fit.(read.crossing.cut.point, read.target.point)
          registered = AtRestObservationaryNetting.registration(read, own, restep)
          ^registered = AtRestObservationaryNetting.registration(read, own, restep)
          nil = registered.elected_cross

          %{threshold: nil, shared_e_receiver: nil, locative_detent: nil, appointed_netting: nil} =
            registered.disposition

          true = registered.grounding.occurrence == own.occurrence
          registered
        end

      true = cross_report_b.grounding.occurrence == cross_report_a.grounding.occurrence
      {:ok, ^before} = Grounding.read(owner)
      {:ok, ^peer_before} = Grounding.read(peer)

      Repo.rollback(
        {:probe,
         %{
           candidate: candidate,
           exact_return: b.exact_return,
           reported_charts: Enum.map(charts, &Map.delete(&1, :exact_return)),
           authenticated_owner_distinct: true,
           both_rows_unchanged: true,
           filed_edge: %{
             source: "lawful-relationings.json · grounded-HERE ordered corners 0 and 1",
             b: edge_b,
             inverse_a: Enum.map(edge_b, b_inverse),
             native_a: edge_a,
             compared_plane: "z = -1 native A, y = 4.02 reciprocal B",
             down_under_from_a: [0, -1, 0],
             down_under_in_b: down_b,
             extent: 4
           },
           thresholds_b_first: thresholds,
           netting: netting,
           endpoint_residual_b: abs(cross_b["center"].parameter - 1),
           field_side_parameter_b: field_b["center"].parameter,
           owner_local_acquired_read:
             Enum.map([cross_report_b, cross_report_a], fn report ->
               Map.take(report, [:elected_cross, :disposition])
             end)
         }}
      )
    end,
    timeout: 120_000
  )

IO.puts(Jason.encode!(result, pretty: true))
