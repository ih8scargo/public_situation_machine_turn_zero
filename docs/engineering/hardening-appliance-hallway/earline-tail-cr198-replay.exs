# Native read-only replay using already saved, independently authenticated Tail B fixture owners.
alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AcquiredTail,
  AtRestFieldSide,
  AtRestOnOn,
  AtRestPurchasingSurfacing,
  AtRestRestep,
  AtRestScene,
  CardRelationings,
  ClaspedSections,
  Computatorium,
  ConditionalCorrespondencing,
  EmbodiedRegarding,
  FurnishingSurface,
  NinthPerch,
  ProjectioningManifold,
  ResoundingReadiness,
  ResponsiveApproach,
  TraversalingPurchase
}

alias PublicSituationMachineTurnZero.Grounding.{AuthoredOrigin, CoStewardingProfile, Standing}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2]

db = Repo.config()[:database]
"psm_thirtieth_restep_earline_cr189_" <> _ = db
^db = System.fetch_env!("PSM_TEST_DATABASE")
{commit, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(commit)
"efd9d248673800bdbbf9342a3596ff2b69f10157" = build
app = :public_situation_machine_turn_zero
Application.put_env(app, :dev_routes, true)

Application.put_env(app, :private_machine,
  database: db,
  presentation: "thirtieth-at-rest",
  constitutional_shell: true,
  constitutional_succession: true,
  encompassing_cards: true,
  two_zero_localities: true
)

logins = System.fetch_env!("EARLINE_CR190_FIXTURE") |> File.read!() |> Jason.decode!()

profiles =
  for {name, chart} <- [{logins["b"], "B"}, {logins["a"], "A"}] do
    {:ok, token} =
      CoStewardingProfile.authenticate(name, "synthetic-private-passphrase",
        preserve_standing: true
      )

    %{chart: chart, token: token, owner: CoStewardingProfile.active(token).owner_id}
  end

2 = length(Enum.uniq_by(profiles, & &1.owner))
row = fn profile -> Repo.get!(Standing, profile.owner, log: false) end
saved = Enum.map(profiles, row)

digest = fn value ->
  :crypto.hash(:sha256, :erlang.term_to_binary(value, [:deterministic]))
  |> Base.encode16(case: :lower)
end

opposite = %{"B" => "A", "A" => "B"}
holding = "personal"
native = fn points, chart -> Enum.map(points, &CardRelationings.point(&1, chart)) end
back = fn from, across, chart -> norm(sub(from, CardRelationings.native_point(across, chart))) end

half =
  Enum.filter(Computatorium.registration().inscriptions, &(&1.id in ~w(half-here half-across)))

2 = length(half)
sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
instrument = AtRestOnOn.instrument(sources)
reference = Computatorium.reference()
perch = NinthPerch.read()
medium = TraversalingPurchase.medium()

{readings, contexts} =
  for p <- profiles, reduce: {[], []} do
    {results, contexts} ->
      chart = p.chart
      cards = Grounding.diorama_standing(p.token).cards
      {:ok, state} = Grounding.read(p.token)
      {:ok, local} = Grounding.rooming_fashion(p.token, holding, "read", nil)
      frame = local["frame"]
      saved_room = local["record"]
      pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
      body = EmbodiedRegarding.read(pose.human_pivot, pose.seated_plane, nil, "A")
      triple = [body["sacral"], body["hips"]["left"], body["hips"]["right"]]
      restep = AtRestRestep.read(cards, holding, nil)
      %{turn: 1, plane: %{"corners" => [_, _, _, _] = square}} = restep.acquired
      own = native.(triple, chart)
      other = native.(triple, opposite[chart])
      body_error = Enum.zip_with(triple, own, &back.(&1, &2, chart)) |> Enum.max()
      true = body_error < 1.0e-9
      ^own = native.(triple, chart)
      ref = AtRestPurchasingSurfacing.read(cards, restep)
      five = FurnishingSurface.fifth_projection(chart)
      %{from: from, toward: tip} = ref.charts[chart]
      true = from == five.point
      true = abs(norm(sub(tip, from)) - 0.01) < 1.0e-9
      alternative = add(from, scale(five.outward, 0.01))
      gap = norm(sub(tip, alternative))
      true = abs(gap - 0.005411961001) < 1.0e-10
      nil = ref.resolution.mounted_receiver
      tail = AcquiredTail.read(cards, chart)
      nil = tail.roundabout.supported_return
      current = List.last(cards["traversaling_purchase"]["turns"])
      occurrence = current["reciprocalSuccession"]

      %{"descriptor" => file, "folderPath" => path} =
        AuthoredOrigin.for_material(cards, occurrence["material"])

      {:ok, _, enrolled} =
        Grounding.ordinary_resources(p.token, holding, path, file["id"], 0,
          revision: file["revision"]
        )

      true = Map.take(enrolled, ~w(id source revision)) == Map.take(file, ~w(id source revision))
      expected = [state["scope"], state["revision"], cards["sequence"]]
      {:ok, pathway} = Grounding.situation_pathway(p.token, holding, expected, "read", %{})
      false = Enum.any?(pathway.receipts, &(&1["paired"] == true))

      %{qualified_resounding: nil, operative_tone: nil, observationing_bell: nil} =
        ResoundingReadiness.cupping(cards, 1)

      # Existing native Field-side/Bar geometry with immutable saved corners.
      # Equal station pairs can test a finite plane. Unequal station pairs retain
      # individual edge geometry and decline a single rectangular receiver.
      samples =
        for {l, r} <- [{0, 0}, {1, 1}, {-1, -1}, {1, -1}] do
          trial = AtRestOnOn.wall_registration(reference, l, r, square, instrument.eye.origin)
          result = AtRestFieldSide.read(trial)
          true = trial.registration.residual < 1.0e-9
          true = l == r == is_map(result)

          %{
            stations: [l, r],
            source_seam: native.(reference.seam, chart),
            ordered_seventh_edge_comparison:
              for(
                {side, indexes} <- [{"left", [0, 3]}, {"right", [1, 2]}],
                do: %{
                  office: side,
                  from: native.(Enum.map(indexes, &Enum.at(square, &1)), chart),
                  toward: native.(Enum.map(indexes, &Enum.at(trial.corners, &1)), chart)
                }
              ),
            inverse: trial.registration.residual,
            edge_displacements:
              Enum.zip_with(trial.corners, square, fn now, prior ->
                ClaspedSections.vector(sub(now, prior), chart)
              end),
            field:
              if(result,
                do:
                  Map.take(result.charts[chart], [
                    :field_side,
                    :from_field,
                    :toward_field,
                    :groundward
                  ])
              ),
            purchase: if(result, do: result.purchase),
            width: trial.registration.width
          }
        end

      [baseline, plus, minus, skew] = samples
      fixed = fn sample -> sample.field.field_side end
      true = fixed.(baseline) == fixed.(plus) and fixed.(baseline) == fixed.(minus)
      true = baseline.field.from_field.from == plus.field.from_field.from
      true = baseline.field.from_field.toward == plus.field.from_field.toward
      false = baseline.edge_displacements == plus.edge_displacements
      nil = skew.field

      cup = CardRelationings.point(medium["soundCup"], chart)
      cup_normal = ClaspedSections.vector(perch.readable.normal, chart)
      flat = native.(perch.readable.corners, chart)
      cup_side = dot(sub(cup, hd(flat)), cup_normal)
      cup_cut = ProjectioningManifold.incidence(flat, cup, cup_normal)
      true = abs(cup_side - 2.69) < 1.0e-9
      false = cup_cut.inside

      reading = %{
        chart: chart,
        synthetic_owner_hash: digest.(p.owner),
        frame_hash: digest.(frame["identity"]),
        term: restep.acquired.draft_revision,
        file: Map.take(file, ~w(id source revision)),
        occurrence_hash: digest.(occurrence),
        turn: 1,
        own_seat: CardRelationings.point(body["seat"], chart),
        registered_here: CardRelationings.point(perch.groundward.here["center"], chart),
        table_reference: %{
          center: CardRelationings.point(perch.protected.table.center, chart),
          radius: perch.protected.table.radius,
          commissioned_three_placement: nil
        },
        central_reference_path:
          Enum.find(Computatorium.joining_lines(), &(&1.id == "central-diorama"))
          |> then(fn path -> Map.put(path, :points, native.(path.points, chart)) end),
        own_pittoning: own,
        same_pose_other_chart: other,
        signed_inverse: body_error,
        retained_square: native.(square, chart),
        owner_square_center: CardRelationings.point(restep.acquired.plane["center"], chart),
        registered_monitor_center_local_chart:
          CardRelationings.point(perch.groundward.toward["center"], chart),
        monitor_square: native.(perch.groundward.toward["corners"], chart),
        medium: medium["standing"],
        half:
          Enum.map(half, fn item ->
            [a, b] = native.(item.points, chart)
            true = abs(norm(sub(b, a)) - 0.5) < 1.0e-9
            Map.merge(item, %{points: [a, b], displacement: sub(b, a), extent: norm(sub(b, a))})
          end),
        cup: %{
          center: cup,
          signed_side: cup_side,
          finite_orthogonal: cup_cut.inside,
          uv: cup_cut.uv
        },
        purchasing: %{
          extent: ref.resolution.extent,
          from: from,
          tip: tip,
          reverse_error: norm(sub(ref.charts[chart].returned, from)),
          unrotated_tip: alternative,
          signed_tip_difference: sub(tip, alternative),
          tip_gap: gap,
          relation_count: length(ref.charts[chart].relations)
        },
        local_pocketing: restep.acquired.pocket,
        local_saved_two_present: is_map(saved_room["two"]),
        authorized_paired_receipt_count: 0,
        filed_return: tail.roundabout.filed_return,
        supported_sacral_return: nil,
        field_source: "AtRestFieldSide · lawful-relationings.json#/squares/3",
        field_readings: samples
      }

      {results ++ [reading], contexts ++ [{frame, cards, saved_room, nil}]}
  end

[b, a] = readings
false = b.frame_hash == a.frame_hash
false = b.term == a.term
[left, right] = contexts
{:error, :unauthorized_pathway} = ConditionalCorrespondencing.mutual(left, right)
{:error, :unauthorized_pathway} = ConditionalCorrespondencing.mutual(right, left)
^saved = Enum.map(profiles, row)

evidence = %{
  build: build,
  owners: readings,
  unchanged_owner_rows: 2,
  no_new_turn: true,
  shared_reciprocal_ft_tf: nil,
  independent_owner_joint_rainbow: nil,
  field_hold_kind: "fixed-source native geometric comparison against saved receiver planes",
  camera_to_field_calibration: nil,
  standalone_sacral_mount: nil,
  actual_resounding: nil,
  twelfth_join: nil,
  table_three_owner_binding: nil,
  station_24_elected: false
}

File.write!(System.fetch_env!("EARLINE_CR198_EVIDENCE"), [
  Jason.encode_to_iodata!(evidence, pretty: true),
  "\n"
])
