defmodule CR183Six do
  alias PublicSituationMachineTurnZero.Grounding

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    AtRestStorybooking,
    BoundedStageOne,
    CageCensus,
    CardMotor,
    CardRelationings,
    HeadTailRegistration,
    ProjectioningLaw,
    ProjectioningManifold,
    SameMaterialSource,
    TheatreStanding,
    VolumetricStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @epsilon 1.0e-9
  @cage "EIGHT/face/X/5/3/5"

  def read(from, toward, vars) do
    cards = Keyword.fetch!(vars, :cards)
    native = cards.(from)
    pathway = Keyword.fetch!(vars, :pathway)
    snapshot = Keyword.fetch!(vars, :row)
    holding = Keyword.fetch!(vars, :holding)
    guard = Keyword.fetch!(vars, :guard)
    before = {snapshot.(from), snapshot.(toward)}

    {:ok, %{tuple_ships: pair}} =
      pathway.(from, "region", %{"pupil" => toward.name, "purpose" => "paired-eighth"})

    {:ok, %{receipts: [filed]}} = pathway.(from, "read", %{})
    true = filed["id"] == pair.inward.receipt
    true = filed["file"] == pair.inward.file

    {:ok, visit} = pathway.(from, "visit", %{"id" => pair.inward.receipt})
    {:error, :unauthorized_pathway} = pathway.(from, "visit", %{"id" => pair.outward.receipt})

    {:error, :unauthorized_pathway} =
      Grounding.situation_pathway(from.token, "work", guard.(from), "visit", %{
        "id" => filed["id"]
      })

    {:error, :unauthorized_pathway} =
      Grounding.situation_pathway(from.token, holding, ["personal", -1, -1], "visit", %{
        "id" => filed["id"]
      })

    {:ok, signed_room} = Grounding.rooming_fashion(from.token, holding, "read", nil)
    frame = signed_room["frame"]
    true = frame["identity"] == pair.inward.toward
    nil = AtRestStorybooking.visit(native, frame, Map.put(filed, "toward", pair.inward.from))
    own = SameMaterialSource.read(native)
    turn = TheatreStanding.current_turn(native)
    %{"index" => 1, "ship" => ^holding} = turn
    true = own.binding.term == pair.outward.term
    true = own.binding.road["registration"] == pair.outward.chaining.road
    true = visit.term == pair.inward.term and visit.road == pair.inward.chaining.road
    true = visit.receiver.corners == pair.inward.receiving_geometry.corners
    true = visit.receiver.axes == pair.inward.receiving_geometry.axes
    true = visit.turn == 1 and visit.address == pair.inward.station.address
    %{"issued" => 1, "remaining" => 1} = turn["reciprocalSuccession"]["isolatedExtent"]

    views = for {chart, role} <- [{"A", :ft}, {"B", :tf}], do: traverse(native, chart, role)
    [%{six: six_a}, %{six: six_b}] = views
    true = six_a.card["id"] == six_b.counterpart["id"]
    true = six_b.card["id"] == six_a.counterpart["id"]
    6 = six_a.card["ordinal"]
    6 = six_b.card["ordinal"]
    rail = hd(six_a.card["paths"])
    ^rail = hd(six_b.card["paths"])

    %{
      face_a: card_faces(six_a, six_b),
      all_views: Enum.flat_map(views, & &1.faces),
      measured: joined_geometry(visit.receiver, views),
      source: %{
        saved_inbox_file_matches_peer_return: true,
        distinct_inward_outward_receipts: pair.inward.receipt != pair.outward.receipt,
        own_and_peer_terms_distinct: pair.inward.term != pair.outward.term,
        exact_saved_incoming_file_term_road_frame: true,
        turn: visit.turn,
        pocketing: pair.inward.station.pocketing,
        address: visit.address,
        holding: holding,
        account_remaining: 1
      }
    }
    |> tap(fn _ -> ^before = {snapshot.(from), snapshot.(toward)} end)
  end

  defp traverse(native, chart, role) do
    ordinals = Enum.to_list(0..9) ++ Enum.to_list(8..0//-1)
    original_turn = TheatreStanding.current_turn(native)

    {readings, _} =
      Enum.map_reduce(ordinals, native, fn ordinal, state ->
        {:ok, next} = CardMotor.command(state, role, "card", %{"ordinal" => ordinal})
        view = CardMotor.view(next, chart)
        ^ordinal = view.card["ordinal"]
        ^original_turn = TheatreStanding.current_turn(next)
        {view, next}
      end)

    true = hd(readings).card == List.last(readings).card

    %{
      six: Enum.at(readings, 6),
      faces:
        for(
          v <- Enum.take(readings, 10),
          do: %{
            id: v.card["id"],
            chart: v.side,
            account_office: v.account["bearing"],
            view_fields: Enum.sort(Map.keys(v)),
            account_fields: Enum.sort(Map.keys(v.account)),
            local_law: Map.get(v, :local_law),
            finite_receiver: Map.get(v, :finite_receiver)
          }
        )
    }
  end

  defp card_faces(a, b) do
    for v <- [a, b] do
      %{
        id: v.card["id"],
        ordinal: v.card["ordinal"],
        side: v.side,
        bearing: v.account["bearing"],
        authority: v.authority,
        subject: v.subject["id"]
      }
    end
  end

  defp joined_geometry(receiver, [a, b]) do
    b_to_a = &CardRelationings.native_point(&1, "B")
    faces_b = receiver.corners
    faces_a = Enum.map(faces_b, b_to_a)
    [first, second, _, fourth] = faces_b
    normal_b = unit(cross(sub(second, first), sub(fourth, first)))
    close(normal_b, receiver.axes.receipt_normal)
    forward = hits(a.six.card["paths"] |> hd(), faces_a, "A")
    returned = hits(b.six.card["paths"] |> hd(), faces_b, "B")
    [{3, start, finish, contact}] = forward
    [{3, start_b, finish_b, other}] = returned
    direction = sub(finish, start)
    reverse = ProjectioningManifold.incidence(faces_b, finish_b, sub(start_b, finish_b))

    winding =
      ProjectioningManifold.incidence(
        [first, fourth, Enum.at(faces_b, 2), second],
        start_b,
        sub(finish_b, start_b)
      )

    near(contact.parameter, 0.6253058472707143)
    near(contact.parameter + reverse.parameter, 1)
    near(contact.signed + reverse.signed, 0)
    near(other.signed + winding.signed, 0)
    close(contact.point, b_to_a.(reverse.point))
    close(other.point, winding.point)
    for {u, v} <- Enum.zip(contact.uv, reverse.uv), do: near(u, v)
    stopped = ProjectioningManifold.incidence(faces_a, start, scale(direction, 0.5))
    true = stopped.parameter > 1
    behind = ProjectioningManifold.incidence(faces_a, start, scale(direction, -1))
    true = behind.parameter < 0
    nil = ProjectioningManifold.incidence(faces_a, start, [0, 0, 0])
    tangent = sub(Enum.at(faces_a, 1), hd(faces_a))
    nil = ProjectioningManifold.incidence(faces_a, start, tangent)
    %{inside: false} = ProjectioningManifold.incidence(faces_a, add(start, tangent), direction)
    [] = hits(CardMotor.face(5, "A")["paths"] |> hd(), faces_a, "A")

    landinging = VolumetricStanding.registration()["landinging"]
    radius = landinging["diameter"] / 2
    [x, y, z] = sub(contact.point, landinging["base"])
    radial = norm([x, 0, z])
    true = radial < radius and y > 0 and y < landinging["height"]
    nil = landinging["mountedGroundwardBinding"]

    cage_face = CageCensus.resolve([4, 3, 5])["faces"] |> Enum.find(&(&1["interface"] == @cage))

    receiving_cage_face =
      CageCensus.resolve([5, 3, 5])["faces"] |> Enum.find(&(&1["interface"] == @cage))

    true = cage_face["opposite"] == receiving_cage_face["id"]
    true = receiving_cage_face["opposite"] == cage_face["id"]
    nil = cage_face["office"]
    nil = cage_face["seam"]
    nil = cage_face["stitch"]
    nil = HeadTailRegistration.selected_cell(CageCensus.resolve([4, 3, 5]))["latticeToCarrier"]
    [{cage_segment, _, _, separate}] = hits(hd(a.six.card["paths"]), cage_face["corners"], "A")
    cage_distance = dot(sub(CardRelationings.point(separate.point, "B"), first), normal_b)
    near(cage_distance, 0.03681268727897352)

    %{
      station_interval: [6, 7],
      segment: [3, 4],
      a_endpoints: [start, finish],
      b_return_endpoints: [finish_b, start_b],
      a_receiver: faces_a,
      b_receiver: faces_b,
      a_contact: contact,
      b_contact: other,
      b_return: reverse,
      inverse_residual: norm(sub(contact.point, b_to_a.(reverse.point))),
      negative: %{
        wrong_winding_signed: winding.signed,
        stopped_parameter: stopped.parameter,
        behind_parameter: behind.parameter,
        scrub_no_incidence: true,
        parallel_no_incidence: true,
        outside_rejected: true,
        ordinal_five_no_finite_contact: true
      },
      landinging: %{
        source: landinging["source"],
        bounds: landinging["bounds"],
        radius: radius,
        radial: radial,
        radial_clearance: radius - radial,
        height: y,
        containment: true
      },
      separate_cage: %{
        interface: @cage,
        ordered_pair: [cage_face["id"], receiving_cage_face["id"]],
        segment_index: cage_segment,
        contact: separate,
        signed_distance_from_peer_plane: cage_distance
      }
    }
  end

  defp hits(native_rail, receiver, chart) do
    for {[p, q], i} <- native_rail |> Enum.chunk_every(2, 1, :discard) |> Enum.with_index(),
        a = CardRelationings.point(p, chart),
        b = CardRelationings.point(q, chart),
        hit = ProjectioningManifold.incidence(receiver, a, sub(b, a)),
        is_map(hit) and hit.inside and hit.parameter > @epsilon and hit.parameter < 1 - @epsilon do
      {i, a, b, hit}
    end
  end

  def law do
    things = Map.new(AtRestScene.read().things, &{&1.id, &1})
    law = ProjectioningLaw.read(BoundedStageOne.phase_registration(things))
    {:error, [first | _]} = ProjectioningLaw.require_integrated(law)
    {:ok, a} = ProjectioningLaw.workshop_projection(law, "A")
    {:ok, b} = ProjectioningLaw.workshop_projection(law, "B")
    near(a.forward.parameter, 0.6)
    near(a.reverse.parameter, 0.4)
    close(a.center, CardRelationings.native_point(b.center, "B"))
    nil = law.extent_correspondence.ordered_signed_measure

    %{
      integrated_first_refusal: first,
      signed_measure_installed: false,
      u13_workshop_positive: %{oncoming: a.forward.parameter, reciprocal: a.reverse.parameter}
    }
  end

  defp near(a, b), do: true = abs(a - b) < @epsilon
  defp close(a, b), do: true = norm(sub(a, b)) < @epsilon
end

fixture = System.fetch_env!("CR183_GOBBS_PEER_FIXTURE")
{_, vars} = Code.eval_file(fixture)
get = &Keyword.fetch!(vars, &1)
"ed91a07d515c38f8c0e4f6dfb5bdb8ad5d9d765e" = build = get.(:build)

authenticate = fn profile ->
  {:ok, token} =
    PublicSituationMachineTurnZero.Grounding.CoStewardingProfile.authenticate(
      profile.name,
      "synthetic-private-passphrase",
      preserve_standing: true
    )

  %{profile | token: token}
end

a = authenticate.(get.(:a))
b = authenticate.(get.(:b))
row = get.(:row)
before = {row.(a), row.(b), row.(get.(:foreign))}
left = CR183Six.read(a, b, vars)
right = CR183Six.read(b, a, vars)
^before = {row.(a), row.(b), row.(get.(:foreign))}
faces = left.all_views
20 = faces |> Enum.map(& &1.id) |> Enum.uniq() |> length()
true = Enum.all?(faces, &(is_nil(&1.local_law) and is_nil(&1.finite_receiver)))
true = left.measured.a_contact == right.measured.a_contact

get.(:write).("xxv-six.json", %{
  executable: build,
  owner_readbacks: [left.source, right.source],
  native_register_and_selection: faces,
  selected_four_face_observations: [left.face_a, right.face_a],
  measured_from_each_actual_finite_receiver: [left.measured, right.measured],
  native_local_law_executions: 0,
  native_installed_finite_receivers: 0,
  law: CR183Six.law(),
  row_turn_pin_file_and_debit_unchanged_on_read: true,
  connected_peer_reload_count: get.(:result)["results"] |> Enum.count(& &1["exactReload"])
})

IO.puts("CR-183 exact native SIX baseline verified")
