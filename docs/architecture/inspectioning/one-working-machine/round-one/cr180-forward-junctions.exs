defmodule CR180ForwardJunctions do
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestConjoint,
    AtRestScene,
    BoundedStageOne,
    CageCensus,
    CardMotor,
    CardRelationings,
    Computatorium,
    HelicalNext,
    InauguralComingAboard,
    ProjectioningLaw,
    ProjectioningManifold,
    ResponsiveApproach,
    SeamContacts,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
  alias PublicSituationMachineTurnZero.Workshop.{GeometryExploration, LayeringZero}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, sub: 2]

  def run(revision, atlas, filed) do
    scene = AtRestScene.read()
    sources = Map.new(scene.things, &{&1.id, &1})
    initial = CardMotor.initial()
    phase = BoundedStageOne.phase_registration(sources)
    law = ProjectioningLaw.read(phase)
    {:error, requirements} = ProjectioningLaw.require_integrated(law)

    workshop =
      for chart <- ["A", "B"], into: %{} do
        {:ok, pass} = ProjectioningLaw.workshop_projection(law, chart)
        close!(pass.forward.parameter, 0.6)
        close!(pass.reverse.parameter, 0.4)
        {chart, pass}
      end

    leaves =
      for chart <- ["A", "B"], into: %{} do
        context =
          BoundedStageOne.context(
            revision,
            scene.geometry_revision,
            "disposable CR-180 geometry",
            %{turn: 0},
            initial
          )

        read =
          AtRestConjoint.read(
            initial,
            sources,
            chart,
            %{folder: nil, file: nil},
            HelicalNext.reference(),
            context
          )

        {chart, read.tupleship.curved_leaves}
      end

    %{
      executable: revision,
      leaves: leaves(leaves),
      monitor: monitor(atlas["plate"]["optical"]),
      footing: footing(),
      card_course: card_course(filed["cards"], initial),
      peers: peers(),
      law: %{workshop: workshop, installed_requirements: requirements}
    }
  end

  defp leaves(%{"A" => a, "B" => b}) do
    for hand <- [:directed, :reflected], office <- [:issuing, :returning] do
      left = a.hands[hand][office]
      right = b.hands[hand][office]
      true = length(left.stations) == 25 and length(right.stations) == 25

      for {source, reciprocal} <- Enum.zip(left.stations, right.stations) do
        close!(source.center, CardRelationings.native_point(reciprocal.center, "B"))

        for {p, q} <- Enum.zip(source.section, reciprocal.section) do
          close!(p, CardRelationings.native_point(q, "B"))
        end
      end
    end

    junction =
      for hand <- [:directed, :reflected], into: %{} do
        outgoing = Enum.map(a.hands[hand].issuing.stations, & &1.center)
        returning = Enum.map(a.hands[hand].returning.stations, & &1.center)

        hits =
          for segment <- Enum.chunk_every(outgoing, 2, 1, :discard) do
            {SeamContacts.finite_course(segment, returning, "A"),
             SeamContacts.finite_course(segment, returning, "B")}
          end

        {first, other} = Enum.min_by(hits, fn {here, _} -> here["nearest"].residual end)
        close!(first["nearest"].residual, other["nearest"].residual)
        contacts = Enum.sum_by(hits, fn {here, _} -> here["distinctContacts"] end)
        true = contacts == 0

        {hand,
         %{
           a: first["nearest"],
           b: other["nearest"],
           compared_pairs: (length(outgoing) - 1) * (length(returning) - 1),
           contacts: contacts,
           scope: "native finite comparison of the sampled Leaf centerlines"
         }}
      end

    %{
      a: a,
      b: b,
      middle: junction,
      authorized_transfer: nil,
      heart_key_mount: nil,
      proposed_shape: "paired native directed Leaf specimens"
    }
  end

  defp monitor(optical) do
    [low, high] = Computatorium.native_world()["stock"]["cb:monitor"]["bounds"]
    [x0, y0, front] = low
    [x1, y1, rear] = high
    ray = optical["ray"]

    for chart <- ["A", "B"], into: %{} do
      point = &CardRelationings.point(&1, chart)
      [eye, target] = Enum.map(ray, point)

      measured =
        for {name, z} <- [{"front", front}, {"rear", rear}], into: %{} do
          face = Enum.map([[x0, y0, z], [x1, y0, z], [x1, y1, z], [x0, y1, z]], point)
          direct = ProjectioningManifold.incidence(face, eye, sub(target, eye))
          inverse = ProjectioningManifold.incidence(face, target, sub(eye, target))
          true = direct.inside and inverse.inside
          close!(direct.parameter, optical[name]["t"])
          close!(direct.parameter + inverse.parameter, 1)
          close!(direct.point, inverse.point)
          {name, %{face: face, forward: direct, inverse: inverse}}
        end

      true = measured["front"].forward.parameter < measured["rear"].forward.parameter
      true = measured["rear"].inverse.parameter < measured["front"].inverse.parameter
      {chart, %{eye: eye, target: target, surfaces: measured, installed_transfer: nil}}
    end
  end

  defp footing do
    initial = GeometryExploration.new()
    {:ok, framed} = GeometryExploration.operate(initial, initial.revision, :furnish_frame)
    {:ok, first} = GeometryExploration.operate(framed, framed.revision, :propose_coil)
    {:ok, second} = GeometryExploration.operate(first, first.revision, :propose_coil)
    true = second.coils == first.coils
    true = List.last(second.events).kind == :geometry_rejected
    true = second.index == 0
    a = GeometryExploration.coil(1)
    b = GeometryExploration.coil(2)
    close!(a.entrance, b.entrance)
    close!(a.radius, b.radius)
    ceiling = LayeringZero.model().ceiling

    %{
      source: "GeometryExploration · R12 · LayeringZero native ceiling reference",
      frame: GeometryExploration.frame(),
      first: Map.take(a, [:id, :entrance, :radius, :minimum_center_height, :width, :thickness]),
      second: Map.take(b, [:id, :entrance, :radius, :minimum_center_height, :width, :thickness]),
      second_interference: second.proposal.interference,
      ceiling: ceiling,
      next_up_by_one_comparison: add(ceiling, [0, 1, 0]),
      acquired_footings: [],
      consequential_ceiling: nil
    }
  end

  defp card_course(filed, initial) do
    indexed = Map.new(filed, &{{&1["chart"], &1["ordinal"]}, &1})

    series =
      for {chart, role} <- [{"A", :ft}, {"B", :tf}], into: %{} do
        rows =
          for ordinal <- 0..9 do
            entry = Map.fetch!(indexed, {chart, ordinal})
            {:ok, selected} = CardMotor.command(initial, role, "card", %{"ordinal" => ordinal})
            chart_read = CardMotor.view(selected, chart)
            true = chart_read.card["id"] == entry["id"]
            true = chart_read.counterpart["id"] == entry["reciprocalReturn"]

            if ordinal < 9 do
              {:ok, next} = CardMotor.command(selected, role, "next", %{})
              true = CardMotor.view(next, chart).card["id"] == entry["next"]
            end

            nil = TheatreStanding.current_turn(selected)
            path = (entry["geometry"] || %{})["rail"] || []

            extent =
              path
              |> Enum.chunk_every(2, 1, :discard)
              |> Enum.sum_by(fn [a, b] -> norm(sub(a, b)) end)

            %{
              id: entry["id"],
              ordinal: ordinal,
              previous: entry["previous"],
              next: entry["next"],
              counterpart: entry["reciprocalReturn"],
              station: entry["indexedInterval"],
              subject: entry["subjectSource"],
              charted_route: path,
              route_extent: if(path != [], do: extent),
              local_law: entry["law"]["localBinding"],
              receiver: entry["law"]["installedReceiver"]
            }
          end

        reverse =
          for row <- Enum.reverse(rows) do
            {:ok, state} = CardMotor.command(initial, role, "card", %{"ordinal" => row.ordinal})
            true = CardMotor.view(state, chart).card["id"] == row.id
            row.id
          end

        {progress, total} =
          Enum.map_reduce(rows, 0.0, fn row, start ->
            finish = start + row.route_extent

            {%{
               id: row.id,
               ordinal: row.ordinal,
               from: start,
               toward: finish,
               signed_forward: row.route_extent,
               signed_return: -row.route_extent
             }, finish}
          end)

        for [left, right] <- Enum.chunk_every(rows, 2, 1, :discard) do
          close!(List.last(left.charted_route), hd(right.charted_route))
        end

        close!(total, 6)
        {chart, %{forward: rows, reverse: reverse, progression: progress, total_extent: total}}
      end

    all = series["A"].forward ++ series["B"].forward

    for {a, b} <- Enum.zip(series["A"].forward, series["B"].forward) do
      true = a.counterpart == b.id and b.counterpart == a.id
      true = length(a.charted_route) == length(b.charted_route)

      for {p, q} <- Enum.zip(a.charted_route, b.charted_route) do
        close!(p, CardRelationings.native_point(q, "B"))
      end
    end

    stops = card_cage_stops(series["A"].forward)

    %{
      charts: series,
      registered_faces: length(all),
      native_forward_joins: 18,
      prepared_finite_card_cage_stops: stops,
      installed_law: Enum.count(all, & &1.local_law),
      finite_receivers: Enum.count(all, & &1.receiver),
      joined_peer_card_law_station: 0,
      derived_sound: nil,
      clock: nil
    }
  end

  defp card_cage_stops(rows) do
    faces =
      CageCensus.inventory()
      |> Enum.flat_map(& &1["faces"])
      |> Enum.filter(& &1["opposite"])
      |> Enum.uniq_by(& &1["interface"])

    for row <- rows,
        {[from, toward], segment} <-
          row.charted_route |> Enum.chunk_every(2, 1, :discard) |> Enum.with_index(),
        face <- faces,
        a = ProjectioningManifold.incidence(face["corners"], from, sub(toward, from)),
        a != nil and a.inside and a.parameter >= 0 and a.parameter <= 1 do
      sign = &CardRelationings.point(&1, "B")
      first = sign.(from)
      last = sign.(toward)

      b =
        ProjectioningManifold.incidence(Enum.map(face["corners"], sign), first, sub(last, first))

      reverse = ProjectioningManifold.incidence(face["corners"], toward, sub(from, toward))
      true = b.inside and reverse.inside
      close!(a.parameter, b.parameter)
      close!(a.parameter + reverse.parameter, 1)
      close!(a.point, CardRelationings.native_point(b.point, "B"))
      close!(a.point, reverse.point)
      near_normal = List.last(face["basis"])

      incoming =
        if Enum.sum(Enum.zip_with(near_normal, sub(toward, from), &Kernel.*/2)) > 0,
          do: [face["id"], face["opposite"]],
          else: [face["opposite"], face["id"]]

      %{
        card: row.id,
        segment: segment,
        local_interval: [from, toward],
        interface: face["interface"],
        oncoming_and_reciprocal: incoming,
        a: a,
        b: b,
        reverse_a: reverse,
        installed_binding: nil
      }
    end
    |> Enum.sort_by(&{&1.card, &1.segment, &1.a.parameter, &1.interface})
  end

  defp peers do
    a = profile("ft")
    b = profile("tf")
    stranger = profile("unrelated")
    untouched = row(stranger)
    save(a, "Synthetic instruction")
    save(b, "Synthetic worked response")
    initial_b = cards(b)

    revoked = offer(a, b)
    {:ok, %{revoked: true}} = request(a, "revoke", %{"invitation" => revoked})
    {:error, :unauthorized_pathway} = request(b, "regard", %{"invitation" => revoked})
    {:error, :unauthorized_pathway} = request(b, "receive", %{"invitation" => revoked})
    stale = offer(a, b)
    save(a, "Revised synthetic instruction")
    {:error, :unauthorized_pathway} = request(b, "receive", %{"invitation" => stale})
    initial_a = cards(a)

    outward = exchange(a, b, stranger)
    return = exchange(b, a, stranger)
    true = outward.from == return.toward and outward.toward == return.from
    true = outward.term != return.term and outward.native_receipt != return.native_receipt
    true = initial_a == cards(a) and initial_b == cards(b)
    true = untouched == row(stranger)
    nil = TheatreStanding.current_turn(cards(a))
    nil = TheatreStanding.current_turn(cards(b))

    %{
      identity_count: 2,
      unrelated_control: true,
      forward: outward,
      reciprocal: return,
      independent_card_motor_rows_unchanged: true,
      neither_received_a_turn: true,
      withdrawn_offer_unreadable: true,
      stale_offer_refused: true,
      withdrawal_scope: "unreceived offer, synthetic payload excluded from this evidence",
      relationship_scope: "two explicitly addressed native Situation Pathways",
      shared_parent_relation_id: nil,
      joined_card_station_law: nil
    }
  end

  defp exchange(from, toward, stranger) do
    invitation = offer(from, toward)
    denied = %{"invitation" => invitation}
    {:error, :unauthorized_pathway} = request(stranger, "regard", denied)
    {:error, :unauthorized_pathway} = request(stranger, "receive", denied)

    {:error, :unauthorized_pathway} =
      Grounding.situation_pathway(toward.token, "work", guard(toward), "receive", denied)

    {:ok, %{hailing: hailing}} = request(toward, "regard", denied)
    {:ok, %{received: receipt}} = request(toward, "receive", denied)
    true = hailing.term == receipt["digest"]
    {:ok, %{receipts: [reloaded]}} = request(toward, "read", %{})
    true = reloaded == receipt
    {:error, :unauthorized_pathway} = request(toward, "receive", denied)

    %{
      from: receipt["from"],
      toward: receipt["toward"],
      term: receipt["digest"],
      native_receipt: receipt["id"] || receipt["digest"],
      source_file_id: receipt["file"]["id"],
      source_file_revision: receipt["file"]["revision"],
      hailing_then_receive: true,
      exact_persisted_read: true,
      non_receiver_refused: true,
      wrong_holding_refused: true,
      replay_refused: true
    }
  end

  defp profile(role) do
    owner = Ecto.UUID.generate()
    name = "cr180-" <> role <> "-" <> String.slice(owner, 0, 8)
    {:ok, _} = Grounding.open_personal(owner, :ft)
    door = InauguralComingAboard.prepared()
    [pocket | _] = InauguralComingAboard.pockets(door)

    {:ok, prospect} =
      InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

    {:ok, _} = event(owner, "inaugural_seat", %{})
    {:ok, _} = event(owner, "inaugural_within", %{"direction" => 1})
    {:ok, _} = event(owner, "inaugural_rooming", %{"door" => door})
    {:ok, _} = event(owner, "inaugural_confirm", %{"lock" => prospect})

    {:ok, token} =
      CoStewardingProfile.claim(owner, name, "synthetic-private-passphrase",
        preserve_standing: true
      )

    %{name: name, owner: owner, token: token}
  end

  defp save(profile, text) do
    token = profile.token

    {:ok, _, file} =
      Grounding.ordinary_resources(token, "personal", ["garden"], "garden-notes", 0)

    {:ok, _} =
      event(token, "ordinary_text", %{
        "turn" => "0",
        "text" => text,
        "draft_source" => %{"path" => ["garden"], "descriptor" => file}
      })

    for locality <- ["one", "two"] do
      {:ok, current} = Grounding.rooming_fashion(token, "personal", "read", nil)

      {:ok, _} =
        Grounding.rooming_operation(token, :ft, "personal", nil, %{
          "action" => "save",
          "frame" => current["frame"]["identity"],
          "expected" => current["revision"],
          "locality" => locality,
          "digest" => current["stringRevision"]
        })
    end
  end

  defp offer(from, toward) do
    fields = %{"pupil" => toward.name, "purpose" => "situation-pathway"}
    {:ok, %{prepared: prepared}} = request(from, "preview", fields)

    {:ok, %{invitation: invitation}} =
      request(from, "offer", Map.put(fields, "prepared", prepared))

    invitation
  end

  defp event(token, operation, data),
    do: Grounding.card_event(token, :ft, operation, data, CardMotor.initial())

  defp request(profile, action, fields),
    do: Grounding.situation_pathway(profile.token, "personal", guard(profile), action, fields)

  defp guard(profile) do
    {:ok, current} = Grounding.read(profile.token)
    [current["scope"], current["revision"], current["cardMotor"]["sequence"]]
  end

  defp cards(profile) do
    {:ok, %{"cardMotor" => cards}} = Grounding.read(profile.token)
    cards
  end

  defp row(profile), do: Repo.get!(Standing, profile.owner, log: false)

  defp close!(a, b) when is_list(a) and is_list(b) do
    true = length(a) == length(b)
    Enum.zip_with(a, b, &close!/2)
  end

  defp close!(a, b), do: true = abs(a - b) < 1.0e-9
end

database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_cr180_xxvi_" <> _ = database
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
System.put_env("PSM_GROUNDWARD_CABINET_ROOT", System.fetch_env!("CR180_CABINET"))
{:ok, _} = Application.ensure_all_started(:public_situation_machine_turn_zero)
^database = PublicSituationMachineTurnZero.Repo.config()[:database]
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
[atlas, crosswalk, output] = System.argv()
read = fn path -> path |> File.read!() |> Jason.decode!() end
evidence = CR180ForwardJunctions.run(String.trim(head), read.(atlas), read.(crosswalk))
File.write!(output, Jason.encode!(evidence))
