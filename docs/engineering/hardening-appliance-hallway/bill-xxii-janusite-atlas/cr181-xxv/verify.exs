defmodule CR181Reciprocal do
  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestHailingMarble,
    AtRestScene,
    AtRestTableGauge,
    BoundedStageOne,
    CageCensus,
    CardRelationings,
    HelicalNext,
    ProjectioningLaw,
    ProjectioningManifold,
    ReceivedHailing,
    SeamContacts,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @epsilon 1.0e-9
  @gauge "624d084dc915f1406f7dc08236e0f80019674e59:docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr179-gauge-receiver/evidence.json"
  @six "9e6428096:docs/architecture/inspectioning/one-working-machine/round-one/cr180-connected-successor.json"
  @crosswalk "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr177/crosswalk.json"

  def prepare_existing_fixture(path) do
    fixture = File.read!("test/browser/cr130_fixture.exs")
    open = "{:ok, %{receipt: receipt}} =\n  exchange.(p, \"respond\","
    close = "# Optional inspection of this exact pair"
    [prefix, _later_restep] = String.split(fixture, close, parts: 2)
    [before_receipt, after_receipt] = String.split(prefix, open, parts: 2)

    File.write!(
      path,
      before_receipt <>
        "before_hailing = CR181Reciprocal.before(issuer, p)\n\n" <>
        open <>
        after_receipt <> "\nCR181Reciprocal.capture(before_hailing, issuer, p, reply, receipt)\n"
    )
  end

  def before(issuer, receiver) do
    ensure!(issuer.owner != receiver.owner, :independent_owners)
    %{rows: [row(issuer), row(receiver)], native: [native(issuer), native(receiver)]}
  end

  def capture(before, issuer, recipient, original_metadata, receipt) do
    issued = native(issuer)
    own = native(recipient)
    ensure!([issued, own] == before.native, :unchanged_native_authority)
    after_rows = [row(issuer), row(recipient)]

    ensure!(
      Enum.zip_with(before.rows, after_rows, &(&1 != &2)) == [true, true],
      :two_row_hailing_receipt
    )

    scene = AtRestScene.read()
    things = Map.new(scene.things, &{&1.id, &1})
    after_reply = %{receipt: receipt, hailingReceived: true}
    %{"frame" => receiver_frame} = signed_room(recipient)
    %{"frame" => issuer_frame} = signed_room(issuer)
    ensure!(issuer_frame["identity"] != receiver_frame["identity"], :distinct_rooming)

    ensure!(
      issuer_frame["two"]["address"] == receiver_frame["two"]["address"],
      :same_local_address
    )

    ensure!(
      original_metadata.review.prepared_receiver.frame == receiver_frame["identity"],
      :actual_receiver
    )

    bound_origin = original_metadata.review.prepared_receiver.receiver.origin
    close!(bound_origin, receiver_frame["two"]["pointB"], :own_two)
    marble = AtRestHailingMarble.present("metadata", original_metadata, own, things)
    ensure!(Map.has_key?(marble, :marble), :authorized_marble)

    ensure!(
      AtRestHailingMarble.present("metadata", after_reply, own, things) == after_reply,
      :post_receipt_marble_scope
    )

    field = receipt.optical_approach
    source = field.furnishing.ray
    transported = field.furnished_ray_in_approaching_chart
    ray = field.approaching.ray
    light = field.approaching.light

    close!(
      CardRelationings.native_point(transported.origin, "B"),
      source.origin,
      :transported_origin
    )

    close!(
      CardRelationings.native_point(add(transported.origin, transported.direction), "B"),
      add(source.origin, source.direction),
      :transported_bearing
    )

    ensure!(ray.origin != light.origin, :independent_royal_rays)

    ensure!(
      field.approaching.provenance != field.furnishing.provenance,
      :independent_owners_ray_provenance
    )

    ensure!(receipt.issuing.turn == 1 and receipt.receiving.turn == 0, :held_turns)

    ensure!(
      Enum.all?(
        receipt.correspondence.offered_endpoints,
        &(&1.forward_residual < @epsilon && &1.reverse_residual < @epsilon)
      ),
      :ordered_source_inverse
    )

    # The same three directed lines and receiving rectangle measured in both world charts.
    screen = field.approaching.own_screen

    measurements =
      for {office, beam} <- [furnished: transported, own_ray: ray, own_light: light], into: %{} do
        b = projection(screen, beam.origin, beam.direction)
        native = &CardRelationings.native_point(&1, "B")

        a =
          projection(
            Enum.map(screen, native),
            native.(beam.origin),
            sub(native.(add(beam.origin, beam.direction)), native.(beam.origin))
          )

        near!(a.forward.parameter, b.forward.parameter, {office, :same_signed_incidence})
        close!(a.forward.point, native.(b.forward.point), {office, :same_hit})
        {office, %{a: a, b: b}}
      end

    [a_pin, b_pin] =
      Enum.map([issued, own], fn cards ->
        get_in(TheatreStanding.current_turn(cards), ["reciprocalSuccession", "pinning"])
      end)

    account =
      get_in(TheatreStanding.current_turn(issued), ["reciprocalSuccession", "isolatedExtent"])

    ensure!(field.finite_following == nil, :finite_following_absent)
    ensure!(receipt.finite_receiving.common_forward_light == false, :common_light_refused)
    ensure!(receipt.finite_receiving.through_selected_span == false, :selected_span_refused)

    data = %{
      executable: commit(),
      receipt:
        Map.take(receipt, [:registration, :issuing_term, :receiving_term, :bounds, :inverse]),
      directed_peer: %{
        original_from: issuer_frame["identity"],
        receiving: receiver_frame["identity"],
        own_two_b: bound_origin,
        native_before_after_equal: true,
        rows_changed_for_receipt: 2,
        turns: [1, 0],
        acquired_pin: a_pin,
        receiver_has_no_pin: is_nil(b_pin),
        acquired_account: account
      },
      hailing_metadata: %{
        figure: "FIVE",
        charts:
          Map.new(marble.marble.charts, fn {chart, chart_data} ->
            {chart,
             %{
               installed_join: chart_data.installed_join,
               count: length(chart_data.stations),
               fifth_source: chart_data.fifth_source
             }}
          end),
        after_native_receipt: :unchanged
      },
      following: %{
        own_screen_b: screen,
        accepted_finite_receiving: receipt.finite_receiving,
        issuing_frame_inverse: transported.inverse_residual,
        finite_following: field.finite_following,
        required: field.required,
        coincident_model_eye_origins: ray.origin == transported.origin,
        lines: measurements
      },
      ledging_comparison: ledging_candidate(),
      gauge: gauge(),
      card_law: card_law(things)
    }

    write!(data)
  end

  def capture_served(issuer, visitor, unrelated, invitation, preview, before_cards) do
    {:ok, token} =
      CoStewardingProfile.authenticate(visitor.name, "synthetic-private-passphrase",
        preserve_standing: true
      )

    recipient = %{visitor | token: token}
    relevant = [issuer, recipient, unrelated]
    before_rows = Enum.map(relevant, &row/1)
    ensure!(Enum.map(relevant, &native/1) == before_cards, :same_card_motors_from_before_hailing)

    {:ok, receiver_state} = Grounding.read(token)

    scope = [
      receiver_state["scope"],
      receiver_state["revision"],
      receiver_state["cardMotor"]["sequence"]
    ]

    fields = %{"invitation" => invitation, "purpose" => "harbor-regard"}

    {:ok, %{receipt: receipt, hailingReceived: true}} =
      Grounding.harbor_exchange(token, "personal", scope, "metadata", fields)

    {:error, :unauthorized_pathway} =
      Grounding.harbor_exchange(token, "work", nil, "metadata", fields)

    {:error, :unauthorized_pathway} =
      Grounding.harbor_exchange(unrelated.token, "personal", nil, "metadata", fields)

    {:error, :unauthorized_pathway} =
      Grounding.harbor_exchange(token, "personal", ["personal", -1, -1], "metadata", fields)

    projected = receipt.projected_hailing

    ensure!(
      projected == preview && receipt.registration == projected.registration,
      :same_prepared_and_received
    )

    ensure!(projected.from.rooming != projected.toward.rooming, :independent_owners)
    ensure!(projected.toward.office == "TENTH · addressed Hailing", :addressed_tenth)
    ensure!(projected.toward.regarding_from == "own TWO", :own_two_office)
    %{"frame" => room} = signed_room(recipient)
    ensure!(projected.toward.rooming == room["identity"], :actual_receiving_origin)
    a = projected.charts["A"]
    b = projected.charts["B"]
    close!(a.from_five, CardRelationings.native_point(b.from_five, "B"), :five_inverse)
    close!(a.own_two, CardRelationings.native_point(b.own_two, "B"), :two_inverse)
    close!(b.own_two, room["two"]["pointB"], :saved_two)

    for {p, q} <- Enum.zip(a.receiving_screen, b.receiving_screen),
        do: close!(p, CardRelationings.native_point(q, "B"), :screen_inverse)

    optics = receipt.optical_approach
    following = optics.finite_following
    ensure!(following.screen == b.receiving_screen, :bound_screen)
    ensure!(is_nil(following.common_forward_point), :actual_screen_miss)

    beams = %{
      furnished: optics.furnished_ray_in_approaching_chart,
      own_ray: optics.approaching.ray,
      own_light: optics.approaching.light
    }

    for {name, beam} <- beams do
      check = projection(following.screen, beam.origin, beam.direction)
      ensure!(following.cuts[name].standing == "outside finite Screen", name)
      close!(following.cuts[name].hit.point, check.forward.point, name)
      ensure!(is_nil(following.cuts[name].return_to_origin), :no_fabricated_return)
    end

    ensure!(before_rows == Enum.map(relevant, &row/1), :exact_post_receipt_rows)
    ensure!(Enum.map(relevant, &native/1) == before_cards, :native_read_retains_cards)
    scene = AtRestScene.read()
    things = Map.new(scene.things, &{&1.id, &1})

    write!(%{
      executable: commit(),
      projected_hailing: projected,
      actual_screen_following: following,
      exact_rows_after_reread: true,
      turns: Enum.map(before_cards, &((TheatreStanding.current_turn(&1) || %{})["index"] || 0)),
      own_two: b.own_two,
      controls: [:foreign_rooming, :wrong_scope, :stale_receiver],
      independent_screen_controls: finite_controls(a.receiving_screen),
      ledging_comparison: ledging_candidate(),
      gauge: gauge(),
      card_law: card_law(things)
    })
  end

  defp finite_controls([a, b, _, d] = screen) do
    u = sub(b, a)
    v = sub(d, a)
    n = unit(cross(u, v))
    target = add(a, scale(add(u, v), 0.5))
    starts = [sub(target, n), add(target, add(u, scale(n, -2))), add(target, add(v, scale(n, 3)))]
    rays = Enum.map(starts, &%{origin: &1, direction: sub(target, &1)})
    [source, own, light] = rays

    check = fn from, ray, beam, frame ->
      ReceivedHailing.finite_following(frame, from, %{"eye" => ray, "light" => beam})
    end

    pass = check.(source, own, light, screen)
    close!(pass.common_forward_point, target, :synthetic_shared_interior)

    for {office, origin} <- Enum.zip([:furnished, :own_ray, :own_light], starts) do
      [arrived, returned] = pass.cuts[office].return_to_origin
      close!(arrived, target, :same_stop)
      close!(returned, origin, :each_original_from)
    end

    sign = &CardRelationings.point(&1, "B")

    shift = fn ray ->
      %{
        origin: sign.(ray.origin),
        direction: sub(sign.(add(ray.origin, ray.direction)), sign.(ray.origin))
      }
    end

    signed = check.(shift.(source), shift.(own), shift.(light), Enum.map(screen, sign))

    close!(
      CardRelationings.native_point(signed.common_forward_point, "B"),
      target,
      :control_inverse
    )

    controls =
      for {label, direction, expected} <- [
            {:reverse, scale(source.direction, -1), "behind or at origin"},
            {:parallel, u, "parallel"},
            {:stopped, [0, 0, 0], "stopped"},
            {:outside, add(source.direction, u), "outside finite Screen"},
            {:unequal, add(source.direction, scale(u, 0.125)), "forward interior"}
          ],
          into: %{} do
        result = check.(%{source | direction: direction}, own, light, screen)

        ensure!(
          result.cuts.furnished.standing == expected &&
            is_nil(result.common_forward_point),
          label
        )

        {label, result.cuts.furnished.standing}
      end

    %{
      finite_point_a: pass.common_forward_point,
      finite_point_b: signed.common_forward_point,
      own_returns:
        Enum.map(pass.cuts, fn {office, cut} -> {office, cut.return_to_origin} end) |> Map.new(),
      controls: controls
    }
  end

  defp native(profile), do: Grounding.diorama_standing(profile.token).cards
  defp row(profile), do: Repo.get!(Standing, profile.owner, log: false)

  defp signed_room(profile) do
    {:ok, room} = Grounding.rooming_fashion(profile.token, "personal", "read", nil)
    room
  end

  defp projection(corners, origin, direction) do
    forward = ProjectioningManifold.incidence(corners, origin, direction)

    reverse =
      ProjectioningManifold.incidence(corners, add(origin, direction), scale(direction, -1))

    flipped = ProjectioningManifold.incidence(Enum.reverse(corners), origin, direction)
    near!(forward.parameter + reverse.parameter, 1, :reciprocal_parameter)
    near!(forward.signed + reverse.signed, 0, :reciprocal_bearing)
    near!(forward.signed + flipped.signed, 0, :wrong_winding)
    close!(forward.point, reverse.point, :same_plane_contact)
    close!(forward.point, flipped.point, :point_does_not_select_winding)
    ensure!(is_nil(ProjectioningManifold.incidence(corners, origin, [0, 0, 0])), :scrub)
    [left, right | _] = corners
    ensure!(is_nil(ProjectioningManifold.incidence(corners, origin, sub(right, left))), :parallel)
    %{forward: forward, reverse: reverse, opposite_winding_signed: flipped.signed}
  end

  def ledging_candidate do
    {json, 0} = System.cmd("git", ["show", @six])
    comparisons = Jason.decode!(json)["prepared_finite_receiver_comparisons"]
    registered = Jason.decode!(File.read!(@crosswalk))["cards"]

    located =
      for peer <- comparisons do
        [record] = peer["finite_card_rail_contacts"]

        card =
          Enum.find(registered, &(&1["id"] == record["card"] and &1["chart"] == "A"))

        ensure!(card["ordinal"] == 6, :six_card)

        [start, stop] =
          card["geometry"]["rail"]
          |> Enum.slice(record["segment"], 2)
          |> Enum.map(&CardRelationings.point(&1, peer["chart"]))

        ray = sub(stop, start)
        face = peer["corners"]
        reading = projection(face, start, ray)

        ensure!(
          reading.forward.inside and reading.forward.parameter > 0 and
            reading.forward.parameter < 1,
          :prepared_finite_receiver
        )

        near!(reading.forward.parameter, record["hit"]["parameter"], :six_parameter)
        close!(reading.forward.point, record["hit"]["point"], :six_stop)
        stopped = ProjectioningManifold.incidence(face, start, scale(ray, 0.5))
        ensure!(stopped.parameter > 1, :stopped_before_six)
        [a, b | _] = face
        displaced = add(start, sub(b, a))
        ensure!(not ProjectioningManifold.incidence(face, displaced, ray).inside, :outside_six)

        %{
          direction: peer["direction"],
          chart: peer["chart"],
          card: card["id"],
          endpoint_pair: [start, stop],
          hit: reading.forward,
          reverse: reading.reverse,
          wrong_winding_signed: reading.opposite_winding_signed,
          stopped_parameter: stopped.parameter
        }
      end

    a = Enum.find(located, &(&1.chart == "A"))

    for b <- Enum.filter(located, &(&1.chart == "B")) do
      near!(a.hit.parameter, b.hit.parameter, :cross_chart_parameter)
      close!(a.hit.point, CardRelationings.native_point(b.hit.point, "B"), :six_inverse)
    end

    [left, right] =
      registered
      |> Enum.find(&(&1["ordinal"] == 2 and &1["chart"] == "A"))
      |> get_in(["geometry", "rail"])
      |> Enum.slice(1, 2)

    issuing = CageCensus.resolve([3, 1, 3])
    receiving = CageCensus.resolve([3, 1, 4])
    outgoing = Enum.find(issuing["faces"], &String.ends_with?(&1["id"], "/Z/1"))
    oncoming = Enum.find(receiving["faces"], &(&1["id"] == outgoing["opposite"]))
    ensure!(oncoming["opposite"] == outgoing["id"], :opposed_ledging)
    a = projection(oncoming["corners"], left, sub(right, left))
    sign = &CardRelationings.point(&1, "B")

    b =
      projection(
        Enum.map(outgoing["corners"], sign),
        sign.(right),
        sub(sign.(left), sign.(right))
      )

    ensure!(a.forward.inside && b.forward.inside, :finite_opposed_ledging)
    near!(a.forward.parameter + b.forward.parameter, 1, :opposed_ledging_inverse)

    close!(
      a.forward.point,
      CardRelationings.native_point(b.forward.point, "B"),
      :opposed_ledging_stop
    )

    %{
      prepared_six_comparison: located,
      elected_ledging: nil,
      prepared_cage_edge: %{
        id: outgoing["interface"],
        issuing_face: outgoing["id"],
        receiving_face: oncoming["id"],
        forward_a: a.forward,
        reverse_b: b.forward
      }
    }
  end

  defp gauge do
    {json, 0} = System.cmd("git", ["show", @gauge])
    historical = Jason.decode!(json)
    interval = historical["effective_interval"]
    section = AtRestTableGauge.gauge().section

    misses =
      for chart <- ~w(A B), reverse <- [false, true] do
        path = if reverse, do: Enum.reverse(interval), else: interval
        signed_section = if reverse, do: Enum.reverse(section), else: section
        read = SeamContacts.finite_course(signed_section, path, chart)
        ensure!(read["distinctContacts"] == 0, :acquired_motion_miss)
        near!(read["nearest"].residual, 0.756992307, :filed_gauge_miss)
        %{chart: chart, reverse: reverse, gap: read["nearest"].residual}
      end

    inspection =
      for chart <- ~w(A B) do
        sign = &CardRelationings.point(&1, chart)
        [start, stop] = Enum.map(section, sign)
        faces = historical["faces_a"]

        crossings =
          for face <- faces do
            corners = Enum.map(face["corners"], sign)
            hit = projection(corners, start, sub(stop, start))

            ensure!(
              hit.forward.inside && hit.reverse.inside &&
                hit.forward.parameter > 0 && hit.forward.parameter < 1,
              :registered_inspection
            )

            hit
          end

        [first, second] = crossings

        ensure!(
          first.forward.parameter < second.forward.parameter &&
            first.reverse.parameter > second.reverse.parameter,
          :reciprocal_inspection_order
        )

        %{chart: chart, intersections: crossings}
      end

    %{
      effective_interval: interval,
      readback: misses,
      inspection: inspection,
      helical_gauge_binding: HelicalNext.reference().gauge_station_binding
    }
  end

  defp card_law(things) do
    cards = Jason.decode!(File.read!(@crosswalk))["cards"]
    law = ProjectioningLaw.read(BoundedStageOne.phase_registration(things))
    {:error, requirements} = ProjectioningLaw.require_integrated(law)

    %{
      registered_faces: length(cards),
      installed_law: Enum.count(cards, &(not is_nil(get_in(&1, ["law", "localBinding"])))),
      installed_receivers:
        Enum.count(cards, &(not is_nil(get_in(&1, ["consumers", "finiteReceiver"])))),
      first_missing: hd(requirements),
      ordered_signed_measure: law.extent_correspondence.ordered_signed_measure
    }
  end

  defp commit do
    {revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
    String.trim(revision)
  end

  defp close!(point, expected, label), do: near!(norm(sub(point, expected)), 0, label)

  defp near!(actual, expected, label),
    do: ensure!(abs(actual - expected) < @epsilon, {label, actual, expected})

  defp ensure!(ok, label), do: if(not ok, do: raise("CR-181 witness mismatch: #{inspect(label)}"))

  defp write!(data) do
    path = System.fetch_env!("CR181_NATIVE_EVIDENCE")
    File.write!(path, Jason.encode!(data, pretty: true) <> "\n")
    IO.puts("CR-181 native Hailing and reciprocal finite controls checked.")
  end
end

if path = System.get_env("CR181_GENERATE_NATIVE_FIXTURE") do
  CR181Reciprocal.prepare_existing_fixture(path)
end
