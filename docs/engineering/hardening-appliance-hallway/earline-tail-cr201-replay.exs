# Run in the existing Tail B synthetic fixtures. Set EARLINE_CR201_HARBOR
# only with the independent isolated Hailing database and synthetic setup.
if System.get_env("EARLINE_CR201_HARBOR") do
  # Separate authenticated exchange fixture. The existing setup supplies one
  # synthetic issuer TURN before the voluntary metadata receipt we inspect.
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestEmbodiedCob,
    AtRestRestep,
    AtRestScene,
    CardRelationings,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.Standing
  "psm_thirtieth_restep_earline_cr201_harbor" = Repo.config()[:database]
  {commit, 0} = System.cmd("git", ["rev-parse", "HEAD"])
  build = String.trim(commit)
  "bed480440067100e75a2c88f15a7bc3b2b7acc23" = build
  path = Path.expand("test/browser/cr130_fixture.exs")

  [setup, _] =
    File.read!(path) |> String.split("# Optional inspection of this exact pair", parts: 2)

  {_, bindings} = Code.eval_string(setup, [], file: path)

  %{
    issuer: origin,
    p: recipient,
    cards: cards,
    expected: expected,
    exchange: exchange,
    receipt: receipt,
    invitation: invitation,
    reply: preview,
    holding: holding
  } = Map.new(bindings)

  before = Enum.map([origin, recipient], cards)
  rows = Enum.map([origin, recipient], &Repo.get!(Standing, &1.owner, log: false))
  a = Grounding.here_engaging(recipient.token, holding, expected.(recipient), "A")
  b = Grounding.here_engaging(recipient.token, holding, expected.(recipient), "B")
  ^b = Grounding.here_engaging(recipient.token, holding, expected.(recipient), "B")
  true = b.frame == preview.review.prepared_receiver.frame
  true = a.frame == b.frame
  true = a.file == b.file
  nil = b.material_receipt
  nil = b.tone
  nil = TheatreStanding.current_turn(cards.(recipient))
  {:ok, %{receipt: ^receipt}} = exchange.(recipient, "metadata", %{"invitation" => invitation})
  {:error, :unauthorized_pathway} = exchange.(origin, "metadata", %{"invitation" => invitation})

  {:error, :unauthorized_pathway} =
    exchange.(recipient, "respond", %{
      "answer" => "receive-hailing",
      "guard" => preview.guard,
      "invitation" => invitation
    })

  false = receipt.finite_receiving.common_forward_light
  false = receipt.finite_receiving.through_selected_span
  nil = receipt.finite_receiving.mounted_width
  8 = length(receipt.correspondence.offered_endpoints)
  true = receipt.inverse < 1.0e-9

  true =
    Enum.zip(a.receiver.corners, b.receiver.corners)
    |> Enum.all?(fn {x, y} ->
      native = CardRelationings.native_point(y, "B")
      Enum.zip_with(x, native, &abs(&1 - &2)) |> Enum.max() |> Kernel.<(1.0e-9)
    end)

  stages =
    for chart <- ~w(B A), into: %{} do
      center = receipt.projected_hailing.charts[chart].own_two

      request = %{
        "invitation" => invitation,
        "chart" => chart,
        "registration" => receipt.registration,
        "center" => center,
        "direction" => "inward"
      }

      {:ok, %{stage: stage}} = exchange.(recipient, "stage-center", request)
      true = stage.center.point == center
      nil = stage.acquisition
      {:error, :unauthorized_pathway} = exchange.(origin, "stage-center", request)

      {:error, :unauthorized_pathway} =
        exchange.(recipient, "stage-center", %{request | "direction" => "outward"})

      {:error, :unauthorized_pathway} =
        exchange.(recipient, "stage-center", %{request | "registration" => "unrelated"})

      {chart,
       Map.take(stage, [:office, :center, :bar, :six, :turn, :acquisition, :succession])
       |> Map.put(:exact_directed_receipt, stage.registration)}
    end

  true = stages["A"].center.native == stages["B"].center.native
  ^before = Enum.map([origin, recipient], cards)
  ^rows = Enum.map([origin, recipient], &Repo.get!(Standing, &1.owner, log: false))

  # This local visual read is taken from the same authenticated recipient's
  # current cards. It has no native attachment to the staged receipt.
  body_sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
  own_cards = cards.(recipient)
  prepared = AtRestRestep.read(own_cards, holding, nil)

  local_params = %{
    "target" => "projectioning-crossing",
    "chart" => "B",
    "side" => "left",
    "pose" => "filed",
    "pivot" => 0
  }

  %{receiving: visual} = AtRestEmbodiedCob.read(body_sources, prepared, local_params)
  :visual_regarding = visual.modality
  nil = AtRestEmbodiedCob.read(body_sources, prepared, %{local_params | "target" => "hailing"})
  returned_state = fn -> exchange.(recipient, "metadata", %{"invitation" => invitation}) end
  {:ok, %{guard: current_guard, receipt: ^receipt}} = returned_state.()

  {:ok, %{response: "returned"}} =
    exchange.(recipient, "respond", %{
      "answer" => "returned",
      "invitation" => invitation,
      "guard" => current_guard
    })

  {:ok, %{outcome: "returned", hailingReceived: true}} =
    exchange.(origin, "outcome", %{"invitation" => invitation})

  {:ok, %{receipt: %{registration: registration}, outcome: "returned"}} = returned_state.()
  true = registration == receipt.registration
  ^before = Enum.map([origin, recipient], cards)
  nil = TheatreStanding.current_turn(cards.(recipient))

  seal = fn v ->
    :crypto.hash(:sha256, :erlang.term_to_binary(v, [:deterministic]))
    |> Base.encode16(case: :lower)
  end

  data = %{
    build: build,
    exact_hailing: receipt.registration,
    stages: stages,
    same_recipient_local_visual: visual,
    joined_center_to_visual_source: nil,
    native_return: %{
      response: "returned",
      exact_receipt_registration: registration,
      same_material_cards: true,
      sender_observed: true
    },
    offered_particular: receipt.particular,
    issuing_term: receipt.issuing_term,
    receiving_term_hash: seal.(receipt.receiving_term),
    scope: "Separate isolated issuer A → recipient B with an authorized Hailing",
    owner_local_frame_hash: seal.(b.frame),
    owner_local_file_hash: seal.(b.file),
    receiver: Map.take(b.receiver, [:origin, :corners, :basis, :inverse_residual]),
    ordered_marks: length(receipt.correspondence.offered_endpoints),
    inverse_residual: receipt.inverse,
    finite:
      Map.take(receipt.finite_receiving, [
        :common_forward_light,
        :through_selected_span,
        :mounted_width
      ]),
    signed_furnishing_parameters: Enum.map(receipt.receiving.traces, & &1.hit.parameter),
    before_and_after_turns: [1, 0],
    exact_material_rows_at_readback: 2,
    declined_duplicate: true,
    sender_as_receiver_refused: true,
    wrist_receiver: nil,
    sensor_source: nil,
    operative_tone: nil
  }

  File.write!(System.fetch_env!("EARLINE_CR201_HARBOR"), [
    Jason.encode_to_iodata!(data, pretty: true),
    "\n"
  ])
else
  # Replay on the sealed executable and explicitly isolated Tail B fixtures.
  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AcquiredTail,
    AtRestBodilySection,
    AtRestEmbodiedCob,
    AtRestCornering,
    AtRestOnOn,
    AtRestRestep,
    AtRestScene,
    AtRestSensory,
    CageCensus,
    ContinuityProduction,
    EmbodiedRegarding,
    OriginatingStanding,
    ResponsiveApproach,
    ResoundingReadiness,
    TerminalBearinging
  }

  alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]
  database = Repo.config()[:database]
  "psm_thirtieth_restep_earline_cr189_" <> _ = database
  ^database = System.fetch_env!("PSM_TEST_DATABASE")
  {out, 0} = System.cmd("git", ["rev-parse", "HEAD"])
  build = String.trim(out)
  "bed480440067100e75a2c88f15a7bc3b2b7acc23" = build
  app = :public_situation_machine_turn_zero
  Application.put_env(app, :dev_routes, true)

  Application.put_env(app, :private_machine,
    database: database,
    presentation: "thirtieth-at-rest",
    constitutional_shell: true,
    constitutional_succession: true,
    two_zero_localities: true,
    encompassing_cards: true
  )

  fixtures =
    for name <- ~w(EARLINE_CR130_FIXTURE EARLINE_CR190_FIXTURE) do
      System.fetch_env!(name) |> File.read!() |> Jason.decode!()
    end

  [previous, pair] = fixtures

  profiles =
    for name <- [previous["teacher"], previous["visitor"], pair["b"], pair["a"]] do
      {:ok, token} =
        CoStewardingProfile.authenticate(name, "synthetic-private-passphrase",
          preserve_standing: true
        )

      %{token: token, owner: CoStewardingProfile.active(token).owner_id}
    end

  4 = length(Enum.uniq_by(profiles, & &1.owner))
  row = fn profile -> Repo.get!(Standing, profile.owner, log: false) end
  saved = Enum.map(profiles, row)
  [adjacent, visitor, local_b, local_a] = profiles
  holding = "personal"
  scene = AtRestScene.read()
  sources = Map.new(scene.things, &{&1.id, &1})
  cross = sources["projectioning-crossing"]
  bar = AtRestOnOn.instrument(sources)
  nil = bar.piton.mount
  census = CageCensus.summary()
  cell = CageCensus.resolve("EIGHT/0/0/0")
  survey = ResponsiveApproach.source()
  native_pointer = survey["pointer"]
  true = abs(norm(sub(native_pointer["point"], native_pointer["from"])) - 0.5) < 1.0e-9
  pointable = OriginatingStanding.read()["pointing"]
  0.5 = pointable["extent"]
  doors = survey["doors"]
  8 = length(doors)
  atan = fn [x, _, z] -> :math.atan2(x, z) * 180 / :math.pi() end
  first_bearing = atan.(hd(doors)["bearing"])

  plan =
    for {d, index} <- Enum.with_index(doors) do
      [x, _, z] = d["threshold"]
      radius = norm([x - 3, 0, z + 3])
      path = norm(sub(d["threshold"], d["first"]))
      true = abs(radius - 3) < 1.0e-9 and abs(path - 1.5) < 1.0e-9
      measured = first_bearing - atan.(d["bearing"])
      relative = if measured < 0, do: measured + 360, else: measured

      %{
        address: d["id"],
        normal_degrees: 45 * index,
        survey_degrees: relative,
        radius: radius,
        first_to_threshold: path
      }
    end

  read = fn profile, chart ->
    {:ok, state} = Grounding.read(profile.token)
    cards = state["cardMotor"]
    expected = [state["scope"], state["revision"], cards["sequence"]]
    line = ContinuityProduction.source_line(cards, holding, chart, profile.token, expected)
    ^line = ContinuityProduction.source_line(cards, holding, chart, profile.token, expected)
    nil = ContinuityProduction.source_line(cards, holding, chart, visitor.token, expected)
    pose = ResponsiveApproach.restore(get_in(cards, ["native", "A"]))
    body = EmbodiedRegarding.read(pose.human_pivot, pose.seated_plane, nil, chart)
    restep = AtRestRestep.read(cards, holding, nil)

    read_embodied = fn side, pose, pivot ->
      AtRestEmbodiedCob.read(sources, restep, %{
        "target" => "projectioning-crossing",
        "chart" => chart,
        "side" => side,
        "pose" => pose,
        "pivot" => pivot
      })
    end

    normal = read_embodied.("left", "filed", 0)
    rotated = read_embodied.("right", "forearm", 9)
    true = normal.sleeve == rotated.sleeve
    true = abs(norm(sub(normal.sleeve.exit, normal.sleeve.entry)) - 1) < 1.0e-9
    nil = normal.sleeve.radius
    nil = rotated.wrist.sleeve_clearance
    false = normal.pointer.seam.finite
    true = normal.body == rotated.body
    true = normal.wrist.from != rotated.wrist.from
    true = rotated.wrist.inverse < 1.0e-9
    :visual_regarding = normal.receiving.modality

    nil =
      AtRestEmbodiedCob.read(sources, restep, %{
        "target" => "other",
        "chart" => chart,
        "side" => "left",
        "pose" => "filed",
        "pivot" => 0
      })

    bind = {chart, expected, normal.target.source}
    start = AtRestEmbodiedCob.transition(nil, "hold", nil, bind, normal.target.id)
    nil = AtRestEmbodiedCob.transition(start, "tap", start.handoff, bind, normal.target.id)
    lifted = AtRestEmbodiedCob.transition(start, "lift", start.handoff, bind, normal.target.id)
    nil = AtRestEmbodiedCob.transition(lifted, "tap", start.handoff, bind, normal.target.id)
    nil = AtRestEmbodiedCob.transition(lifted, "tap", lifted.handoff, bind, "cob")
    ready = AtRestEmbodiedCob.transition(lifted, "tap", lifted.handoff, bind, normal.target.id)
    true = AtRestEmbodiedCob.sweep_ready?(ready, bind, ready.handoff)
    false = AtRestEmbodiedCob.sweep_ready?(ready, bind, lifted.handoff)
    false = AtRestEmbodiedCob.sweep_ready?(ready, {:stale, bind}, ready.handoff)

    branch = AtRestBodilySection.bilateral(cross.origin, cross.registration["corners"], chart)
    nil = branch.installed_seat_to_wrist
    nil = branch.contact

    for hand <- [branch.left, branch.right] do
      nil = hand.digit_articulation
      nil = hand.index_origin
      true = hand.poses.filed.origin == hand.poses.forearm.origin
      true = hand.poses.filed.direction != hand.poses.forearm.direction
      true = hand.inverse_residual < 1.0e-9
    end

    {:ok, tactile} = AtRestSensory.table(cards, holding, {build, expected}, census, cell)
    {:error, _} = AtRestSensory.table(cards, "other", {build, expected}, census, cell)
    {:error, _} = AtRestSensory.lift(tactile, %{"token" => "obsolete"})
    phase = AtRestSensory.phase(census, cell, cards)
    {:error, refusal} = AtRestRestep.sweep(profile.token, cards, holding, nil, %{})
    corner = AtRestCornering.read(cards, nil, chart, "forward", line.turn)
    true = abs(corner.marks.shortfall - 0.550985928595) < 1.0e-9
    nil = corner.marks.spatial_mark
    25 = length(corner.letters)
    nil = corner.resounding.mounted_cup
    nil = corner.resounding.receiving.operative_tone
    residue = AcquiredTail.read(cards, chart)

    %{
      chart: chart,
      sleeve: normal.sleeve,
      native_local_receiving: normal.receiving,
      outbound: normal.outbound,
      selected_wrist: [normal.wrist, rotated.wrist],
      native_finger_comparison: normal.comparison,
      native_pointer: normal.pointer,
      context_refusals: [
        "tap before lift",
        "old handoff after lift",
        "changed target",
        "stale binding"
      ],
      exact_source: line.exact_return,
      body: Map.take(body, ~w(seat sacral hips eye light)),
      body_source: branch.source,
      archived_left: branch.left,
      archived_right: branch.right,
      retained_road: %{
        filed: line.course.filed.developed,
        prefix: line.course.interval,
        marks: corner.marks,
        spatial_mark: nil,
        finite_table_contact: nil,
        solid_table: Map.take(corner.table, [:source, :levels, :normal])
      },
      held_u13: corner.u13,
      held_stationing: corner.stationing,
      parked_tracks: line.collar.tracks,
      sensory: %{
        source: tactile["referenceRevision"],
        table: tactile["table"],
        context: Map.take(tactile["context"] || %{}, ~w(holding turn phase)),
        phase: Map.take(phase, ~w(cage phase)),
        erroneous_holding_refused: true,
        stale_lift_refused: true,
        sleeve_route: nil
      },
      no_election_refused: refusal,
      local_comp_return: residue.roundabout.filed_return,
      supported_wrist: nil,
      supported_sacral: residue.roundabout.supported_return
    }
  end

  b = read.(local_b, "B")
  a = read.(local_a, "A")
  ^b = read.(local_b, "B")
  false = b.exact_source.authored_revision == a.exact_source.authored_revision
  older = Grounding.diorama_standing(adjacent.token).cards

  %{terminal: %{"turn" => 1}, head: %{"turn" => 2}, mounted_terminal: nil} =
    handoff = TerminalBearinging.read(older)

  %{previous: %{tail: pin}, pin: pin, purchase_from: pin} = AcquiredTail.read(older, "B")

  %{operative_tone: nil, qualified_resounding: nil, observationing_bell: nil} =
    ResoundingReadiness.cupping(older, 2)

  ^saved = Enum.map(profiles, row)

  comparison =
    for deg <- [0, 45, 90, 135, 180] do
      %{
        degrees: deg,
        finger: 1,
        pointer: 0.5,
        developed: 1.5,
        chord: :math.sqrt(1.25 + :math.cos(deg * :math.pi() / 180))
      }
    end

  evidence = %{
    build: build,
    owners: [b, a],
    exact_rows: 4,
    distinct_owners: true,
    adjacent: %{handoff: handoff.charts["B"], pin: pin},
    gallery: plan,
    comparison: comparison,
    pointer: native_pointer,
    sleeve_candidate: %{
      native_match: nil,
      radius: nil,
      wrist_fit: nil,
      separate_lower_door: Map.take(survey["cylinder"], ~w(id source width height installed))
    },
    coupled_digit_to_cob: nil,
    calibrated_motion: nil,
    no_turn_or_actual_sound: true
  }

  File.write!(System.fetch_env!("EARLINE_CR201_LOCAL"), [
    Jason.encode_to_iodata!(evidence, pretty: true),
    "\n"
  ])
end
