defmodule CR180Reciprocal do
  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    AtRestStorybooking,
    AtRestTableGauge,
    BoundedStageOne,
    CageCensus,
    CardMotor,
    CardRelationings,
    CardThreshold,
    EncompassingCards,
    ProjectioningLaw,
    ProjectioningManifold,
    SameMaterialSource,
    SeamContacts,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @epsilon 1.0e-9
  @gauge "624d084dc915f1406f7dc08236e0f80019674e59:docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr179-gauge-receiver/evidence.json"
  @monitor "4ef256679df0728046ec2f4054cfaf2433e67c87:docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/cr176-xxv/evidence.json"
  @crosswalk "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr177/crosswalk.json"

  def run do
    {revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
    scene = AtRestScene.read()
    things = Map.new(scene.things, &{&1.id, &1})
    law = ProjectioningLaw.read(BoundedStageOne.phase_registration(things))
    {:error, requirements} = ProjectioningLaw.require_integrated(law)
    {:ok, u13_a} = ProjectioningLaw.workshop_projection(law, "A")
    {:ok, u13_b} = ProjectioningLaw.workshop_projection(law, "B")

    near!(u13_a.forward.parameter, 0.6, :u13_forward)
    near!(u13_a.reverse.parameter, 0.4, :u13_reverse)
    close!(CardRelationings.native_point(u13_b.center, "B"), u13_a.center, :u13_inverse)

    %{
      executable: String.trim(revision),
      geometry_revision: scene.geometry_revision,
      card_crosswalk: cards(),
      separate_prepared_theatre: theatre(),
      finite_receivers: receiver(),
      monitor: monitor(),
      actual_peer_return: peer_return(System.get_env("CR180_AUTHENTICATED_FIXTURE")),
      native_law: %{
        ordered_signed_measure: law.extent_correspondence.ordered_signed_measure,
        missing: requirements,
        workshop_u13: %{
          a: Map.take(u13_a, [:center, :forward, :reverse]),
          b: Map.take(u13_b, [:center, :forward, :reverse])
        }
      }
    }
  end

  defp peer_return(nil), do: nil

  defp peer_return(fixture_path) do
    "psm_thirtieth_restep_gobbs_bars_yt_cr180_" <> _ = System.fetch_env!("PSM_DEV_DATABASE")
    fixture = File.read!(fixture_path) |> Jason.decode!()

    accounts =
      for key <- ~w(a b) do
        name = Map.fetch!(fixture, key)

        {:ok, token} =
          CoStewardingProfile.authenticate(name, "synthetic-private-passphrase",
            preserve_standing: true
          )

        %CoStewardingProfile{owner_id: owner} = CoStewardingProfile.active(token)
        %{name: name, token: token, owner: owner}
      end

    [a, b] = accounts
    ensure!(a.owner != b.owner, :two_distinct_owners)

    {:ok, result} =
      Repo.transaction(fn ->
        Repo.query!("SET TRANSACTION ISOLATION LEVEL REPEATABLE READ READ ONLY")
        before = Enum.map(accounts, &Repo.get!(Standing, &1.owner, log: false))

        read = fn from, toward ->
          {:ok, row} = Grounding.read(from.token)
          guard = [row["scope"], row["revision"], row["cardMotor"]["sequence"]]

          {:ok, %{tuple_ships: pair}} =
            Grounding.situation_pathway(from.token, "personal", guard, "region", %{
              "pupil" => toward.name,
              "purpose" => "paired-eighth"
            })

          {:error, :unauthorized_pathway} =
            Grounding.situation_pathway(from.token, "personal", ["personal", -1, -1], "region", %{
              "pupil" => toward.name,
              "purpose" => "paired-eighth"
            })

          {:error, :unauthorized_pathway} =
            Grounding.situation_pathway(from.token, "personal", guard, "visit", %{
              "id" => pair.outward.receipt
            })

          {:ok, %{receipts: [receipt]}} =
            Grounding.situation_pathway(from.token, "personal", guard, "read", %{})

          {:ok, visit} =
            Grounding.situation_pathway(from.token, "personal", guard, "visit", %{
              "id" => receipt["id"]
            })

          ensure!(
            receipt["id"] == pair.inward.receipt and receipt["from"] == visit.from and
              receipt["toward"] == visit.toward and receipt["file"] == pair.inward.file,
            :exact_incoming
          )

          ensure!(
            visit.term == pair.inward.term and visit.road == pair.inward.chaining.road and
              visit.receiver.corners == pair.inward.receiving_geometry.corners,
            :same_native_line
          )

          cards = Map.fetch!(row, "cardMotor")
          source = SameMaterialSource.read(cards)
          course = for chart <- ~w(A B A), do: AtRestStorybooking.local(cards, chart, nil, source)
          [here, across, returned] = course

          ensure!(
            here == returned and here.term == pair.outward.term and
              here.road == pair.outward.chaining.road,
            :own_aba_return
          )

          for {point, signed} <- Enum.zip(here.receiver.corners, across.receiver.corners) do
            close!(CardRelationings.native_point(signed, "B"), point, :own_corner_roundtrip)
          end

          for {point, opposite} <-
                Enum.zip(here.receiver.corners, pair.outward.receiving_geometry.corners) do
            close!(CardRelationings.native_point(opposite, "B"), point, :peer_corner_roundtrip)
          end

          geometry = pair.outward.receiving_geometry
          [first, second, _, fourth] = geometry.corners
          normal = unit(cross(sub(second, first), sub(fourth, first)))
          flipped = unit(cross(sub(fourth, first), sub(second, first)))
          close!(normal, geometry.axes.receipt_normal, :oriented_peer_face)
          close!(flipped, scale(geometry.axes.receipt_normal, -1), :reflected_face)

          corner_error =
            Enum.zip_with(here.receiver.corners, geometry.corners, fn source, peer ->
              norm(sub(source, CardRelationings.native_point(peer, "B")))
            end)
            |> Enum.max()

          turn = TheatreStanding.current_turn(cards)
          saved = turn["reciprocalSuccession"]
          ensure!(turn["index"] == 1, :held_turn)

          %{"opening" => 2, "issued" => 1, "remaining" => 1} =
            account = Map.take(saved["isolatedExtent"], ~w(opening issued remaining))

          near!(pair.outward.stringing["extent"], 1.5, :originating_stringing)

          %{
            linked: pair,
            own_frame_corners: here.receiver.corners,
            received_file: receipt["file"],
            received_term: visit.term,
            own_account: account,
            maximum_peer_corner_error: corner_error,
            own_turn: turn["index"],
            own_pinning: saved["pinning"]
          }
        end

        a_to_b = read.(a, b)
        b_to_a = read.(b, a)
        pair = a_to_b.linked
        inverse = b_to_a.linked

        ensure!(
          pair.id == inverse.id and pair.id == fixture["tuple_ships"]["id"],
          :same_peer_relation
        )

        ensure!(
          pair.outward == inverse.inward and pair.inward == inverse.outward,
          :exact_exchange_return
        )

        ensure!(
          pair.outward.from != pair.inward.from and pair.outward.term != pair.inward.term,
          :different_origins
        )

        ensure!(
          pair.outward.from == pair.inward.toward and pair.inward.from == pair.outward.toward,
          :addressed_receiver
        )

        ensure!(pair.outward.receipt != pair.inward.receipt, :separate_receipts)

        ensure!(
          pair.outward.station == pair.inward.station,
          :equal_local_address_distinct_receipts
        )

        after_read = Enum.map(accounts, &Repo.get!(Standing, &1.owner, log: false))
        ensure!(before == after_read, :exact_authoritative_rows)

        %{
          relation_id: pair.id,
          first_to_second: a_to_b,
          second_to_first: b_to_a,
          unchanged_authoritative_rows: true,
          own_chart_courses: ["A–B–A", "A–B–A"],
          adverse: ["foreign outgoing receipt in the receiver's inbox", "stale receiver revision"]
        }
      end)

    result
  end

  defp cards do
    rows = File.read!(@crosswalk) |> Jason.decode!() |> Map.fetch!("cards")
    exact = Map.new(rows, &{{&1["chart"], &1["ordinal"]}, &1})
    ensure!(map_size(exact) == 20, :twenty_cards)

    reads =
      for {chart, reciprocal, role} <- [{"A", "B", :ft}, {"B", "A", :tf}] do
        {views, _} =
          Enum.map_reduce(
            Enum.to_list(0..9) ++ Enum.to_list(8..0//-1),
            CardMotor.initial(),
            fn index, initial ->
              {:ok, next} = CardMotor.command(initial, role, "card", %{"ordinal" => index})
              native = CardMotor.view(next, chart)
              appointment = exact[{chart, index}]
              peer = exact[{reciprocal, index}]
              seat = EncompassingCards.shared_seat(index, chart, 0)
              ensure!(native.card["id"] == appointment["id"], :motor_face)
              ensure!(native.counterpart["id"] == peer["id"], :motor_counterpart)
              ensure!(appointment["reciprocalReturn"] == peer["id"], :operative_crosswalk)
              ensure!(peer["reciprocalReturn"] == appointment["id"], :back)
              ensure!(is_nil(TheatreStanding.current_turn(next)), :no_card_turn)
              ensure!(seat.material_delta == 0, :no_material_debit)

              {%{
                 ordinal: index,
                 card: native.card["id"],
                 counterpart: peer["id"],
                 from: seat.from,
                 toward: seat.toward,
                 joined_seat: seat.supported_join
               }, next}
            end
          )

        ensure!(hd(views) == List.last(views), :exact_card_return)
        %{chart: chart, readings: views}
      end

    for index <- 0..9 do
      here = EncompassingCards.shared_seat(index, "A", 0)
      there = EncompassingCards.shared_seat(index, "B", 0)
      close!(CardRelationings.native_point(there.from, "B"), here.from, :card_from)
      close!(CardRelationings.native_point(there.toward, "B"), here.toward, :card_toward)
    end

    %{
      face_reads_verified: map_size(exact),
      registered_reciprocal_pointers: Enum.count(rows, &is_binary(&1["reciprocalReturn"])),
      populated_local_law: Enum.count(rows, &(not is_nil(get_in(&1, ["law", "localBinding"])))),
      installed_finite_receiver:
        Enum.count(rows, &(not is_nil(get_in(&1, ["consumers", "finiteReceiver"])))),
      seat_return_paths: reads
    }
  end

  defp theatre do
    pairs =
      for x <- 0..7, y <- 0..7 do
        from = CageCensus.resolve([x, y, 3])
        toward = CageCensus.resolve([x, y, 4])
        a = Enum.find(from["faces"], &String.ends_with?(&1["id"], "/Z/1"))
        b = Enum.find(toward["faces"], &(&1["id"] == a["opposite"]))
        ensure!(b["opposite"] == a["id"] and a["origin"] == b["origin"], :common_face)
        near!(Enum.at(a["origin"], 2), -2.5, :prepared_dividing_plane)

        for chart <- ~w(A B), {left, right} <- [{a, b}, {b, a}] do
          sign = &CardRelationings.point(&1, chart)
          n = List.last(left["basis"])
          start = sub(left["origin"], scale(n, 0.5))
          stop = add(left["origin"], scale(n, 0.5))
          crossed = cut(right["corners"], [start, stop], chart)
          ensure!(crossed.inside, :receiver)
          near!(crossed.parameter, 0.5, :common_face_stop)
          near!(crossed.signed, -1, :oncoming)

          local = CardThreshold.chart(left["origin"], right["origin"], right["basis"])
          offset = [0.125, -0.25, 0.375]
          transported = Enum.map(left["forward"], &dot(&1, offset))
          recovered = Enum.map(right["inverse"], &dot(&1, transported))
          close!(local, [0, 0, 0], :center)
          close!(recovered, offset, :ordered_inverse)

          close!(
            CardRelationings.native_point(crossed.point, chart),
            left["origin"],
            :chart_inverse
          )

          ensure!(cut(right["corners"], [start, start], chart) == nil, :common_center_stationary)

          ensure!(
            cut(right["corners"], [start, stop], chart, &Enum.reverse/1).signed > 0,
            :wrong_hand
          )

          close!(sign.(left["origin"]), crossed.point, :unchanged_stop)
        end

        %{outgoing: a["id"], incoming: b["id"], interface: a["interface"], center: a["origin"]}
      end

    %{finite_interfaces: length(pairs), plane_z: -2.5, example: hd(pairs)}
  end

  defp receiver do
    evidence = archived(@gauge)
    faces = evidence["faces_a"]
    gauge = AtRestTableGauge.gauge().section
    road = evidence["effective_interval"]

    checks =
      for chart <- ~w(A B), direction <- ~w(forward reverse) do
        orient = if direction == "forward", do: &Function.identity/1, else: &Enum.reverse/1
        inspection = Enum.map(faces, &cut(&1["corners"], orient.(gauge), chart))
        misses = Enum.map(faces, &cut(&1["corners"], orient.(road), chart))

        ensure!(
          Enum.all?(inspection, &(&1.inside && &1.parameter > 0 && &1.parameter < 1)),
          :gauge_inspection
        )

        ensure!(
          Enum.all?(misses, &(not &1.inside || &1.parameter < 0 || &1.parameter > 1)),
          :road_miss
        )

        [a, b] = Enum.map(inspection, & &1.parameter)
        ensure!(a < b == (direction == "forward"), :opposite_face_order)
        compared = SeamContacts.finite_course(orient.(gauge), orient.(road), chart)
        near!(compared["nearest"].residual, 0.756992307, :separate_gauge_miss)

        %{
          chart: chart,
          direction: direction,
          face_parameters: [a, b],
          acquired_tick_contacts: compared["distinctContacts"],
          gauge_gap: compared["nearest"].residual
        }
      end

    %{effective_interval: road, checks: checks}
  end

  defp monitor do
    record = archived(@monitor)["bellows"] |> Enum.find(&(&1["angle"] == 36))
    eye = [3, 1.63, -3]
    target = record["centerA"]
    corners = fn z -> [[1.8, 1.5, z], [4.2, 1.5, z], [4.2, 3.3, z], [1.8, 3.3, z]] end

    for chart <- ~w(A B), into: %{} do
      first = cut(corners.(-1.01), [eye, target], chart)
      back = cut(corners.(-0.99), [eye, target], chart)
      restored = cut(corners.(-1.01), [target, eye], chart)
      ensure!(first.inside and back.inside and first.parameter < back.parameter, :monitor_first)
      near!(first.parameter, 0.797912844, :retained_obstruction)
      near!(restored.parameter + first.parameter, 1, :monitor_inverse)
      close!(restored.point, first.point, :same_physical_stop)
      {chart, %{first: first, rear: back, reciprocal_first: restored, target_parameter: 1}}
    end
  end

  defp cut(corners, [from, toward], chart, order \\ &Function.identity/1) do
    sign = &CardRelationings.point(&1, chart)

    ProjectioningManifold.incidence(
      Enum.map(order.(corners), sign),
      sign.(from),
      sub(sign.(toward), sign.(from))
    )
  end

  defp archived(source) do
    {json, 0} = System.cmd("git", ["show", source])
    Jason.decode!(json)
  end

  defp close!(point, restored, label), do: near!(norm(sub(point, restored)), 0, label)

  defp near!(actual, expected, label),
    do: ensure!(abs(actual - expected) <= @epsilon, {label, actual, expected})

  defp ensure!(ok, label),
    do: if(not ok, do: raise("CR-180 reciprocal mismatch: #{inspect(label)}"))
end

path = System.fetch_env!("CR180_NATIVE_EVIDENCE")
File.write!(path, Jason.encode!(CR180Reciprocal.run(), pretty: true) <> "\n")
IO.puts("CR-180 finite receivers, reciprocal stops and native Card/Law crosswalk checked.")
