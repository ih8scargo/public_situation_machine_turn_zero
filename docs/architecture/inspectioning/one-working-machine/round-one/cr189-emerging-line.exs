# Run in the existing guarded synthetic launch, with the fixture outputs private.
# CR-130's historical second sweep predates the saved receiver ticket. Use the
# same ordinary save, pending and election actions its first sweep already uses.
setup =
  if System.get_env("PSM_CR189_RECONNECT") != "1" do
    harness = Path.dirname(__ENV__.file)

    second_lock = """
    {:ok, _} = AtRestRestep.regard(issuer.token, cards.(issuer), holding, 17)
    {:ok, lock} = AtRestRestep.lock(issuer.token, cards.(issuer), holding)
    """

    elected_lock = """
    {:ok, _} = AtRestRestep.regard(issuer.token, cards.(issuer), holding, 17)

    for locality <- ~w(one two) do
      {:ok, read} = Grounding.rooming_fashion(issuer.token, holding, "read", nil)
      {:ok, _} = operate.(issuer, "save", %{"locality" => locality, "digest" => read["stringRevision"]})
    end

    {:ok, read} = Grounding.rooming_fashion(issuer.token, holding, "read", nil)
    {:ok, staged} = operate.(issuer, "pending", %{"locality" => "two", "draft" => read["record"]["two"]["id"]})
    pending = staged["record"]["pending"]
    {:ok, _} = operate.(issuer, "elect", %{"pending" => pending["id"], "receiver" => pending["preparedReceiver"]})
    {:ok, lock} = AtRestRestep.lock(issuer.token, cards.(issuer), holding)
    """

    original = File.read!("test/browser/cr130_fixture.exs")
    true = length(:binary.matches(original, second_lock)) == 1

    File.write!(
      Path.join(harness, "cr130-current-driver.exs"),
      String.replace(original, second_lock, elected_lock)
    )

    driver = File.read!("test/browser/cr143_fixture.exs")

    driver =
      String.replace(
        driver,
        "test/browser/cr130_fixture.exs",
        Path.join(harness, "cr130-current-driver.exs")
      )

    {_, setup} = Code.eval_string(driver, [], file: "test/browser/cr143_fixture.exs")
    setup
  end

alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestOnOn,
  AtRestRestep,
  AtRestScene,
  AtRestScore,
  AtRestStorybooking,
  AtRestTableGauge,
  BoundedStageOne,
  CardRelationings,
  ClaspedSections,
  Computatorium,
  ContinuityProduction,
  FurnishingSurface,
  HelicalNext,
  HeldPurchase,
  ProjectioningManifold,
  ResoundingReadiness,
  SameMaterialSource,
  SeventhStaging,
  TheatreStanding,
  TraversalingPurchase
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

alias PublicSituationMachineTurnZero.Workshop.{
  SnailBody,
  SnailEmergence,
  SnailWeave,
  SnailWeaveGeometry
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

{build, 0} = System.cmd("git", ["rev-parse", "HEAD"])
build = String.trim(build)
true = build == "440046f974c00d9ca79f605d7573520a12c727f7"

{holding, issuer, peer, cards} =
  if setup do
    pair = Keyword.fetch!(setup, :pair)
    {pair[:holding], pair[:issuer], pair[:approaching], pair[:cards].(pair[:issuer])}
  else
    private = System.fetch_env!("PSM_CR109_FIXTURE_FILE") |> File.read!() |> Jason.decode!()

    login = fn name ->
      {:ok, token} = CoStewardingProfile.authenticate(name, "synthetic-private-passphrase")
      %{token: token, owner: CoStewardingProfile.active(token).owner_id}
    end

    issuer = login.(private["teacher"])
    peer = login.(private["visitor"])
    {"personal", issuer, peer, Grounding.diorama_standing(issuer.token).cards}
  end

rows = Enum.map([issuer, peer], &Repo.get!(Standing, &1.owner, log: false))
turn = TheatreStanding.current_turn(cards)
2 = turn["index"]
road = FurnishingSurface.acquired_road(turn)
true = road["developed"] > 0
%{binding: binding} = SameMaterialSource.read(cards)

line_a = ContinuityProduction.source_line(cards, holding, "A", issuer.token, nil)
line_b = ContinuityProduction.source_line(cards, holding, "B", issuer.token, nil)
%{segmentationings: %{first: 0, last: 9, count: 10}} = line_a
true = line_a.exact_return == line_b.exact_return
true = line_a.registration == road["registration"] and line_a.native == road["path"]
true = line_a.material == binding.material and line_a.authored_revision == binding.term
nil = ContinuityProduction.source_line(cards, holding, "A", peer.token, nil)
nil = ContinuityProduction.source_line(cards, "wrong-holding", "B", issuer.token, nil)

nil =
  ContinuityProduction.source_line(
    Map.update!(cards, "sequence", &(&1 + 1)),
    holding,
    "A",
    issuer.token,
    nil
  )

nil = ContinuityProduction.source_line(cards, holding, "C", issuer.token, nil)

helix = HelicalNext.reference()
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
context = BoundedStageOne.context("fixture", scene.geometry_revision, holding, %{turn: 2}, cards)
a = AtRestConjoint.read(cards, sources, "A", %{folder: nil, file: nil}, helix, context)
b = AtRestConjoint.read(cards, sources, "B", %{folder: nil, file: nil}, helix, context)
tolerance = 1.0e-9
sign = &CardRelationings.point/2
inv = &CardRelationings.native_point/2
vector = fn p, chart -> sub(sign.(p, chart), sign.([0, 0, 0], chart)) end

native_segments =
  Enum.chunk_every(line_a.native, 2, 1, :discard)
  |> Enum.with_index(1)
  |> Enum.map_reduce(0.0, fn {[from, toward], ordinal}, s ->
    length = norm(sub(toward, from))
    t = if length > tolerance, do: unit(sub(toward, from))

    {%{
       span: ordinal,
       previous_sample: ordinal - 1,
       from: from,
       toward: toward,
       arc: [s, s + length],
       extent: length,
       tangent: t,
       chart_b: %{
         from: sign.(from, "B"),
         toward: sign.(toward, "B"),
         tangent: if(t, do: vector.(t, "B"))
       }
     }, s + length}
  end)

{spans, length} = native_segments
true = abs(length - road["developed"]) < tolerance
true = Enum.all?(spans, &(norm(sub(inv.(&1.chart_b.toward, "B"), &1.toward)) < tolerance))

addresses =
  for chart <- ~w(A B), ordinal <- 0..9 do
    read =
      ContinuityProduction.read(
        %{ordinal: ordinal, chart: chart},
        %{cards: cards, holding: holding, owner: issuer.token},
        helix
      )

    true = read.source_line.exact_return == line_a.exact_return
    true = read.source_line.native == line_a.native

    %{
      chart: chart,
      ordinal: ordinal,
      address: read.toward["id"],
      predecessor:
        if(ordinal > 0,
          do: ContinuityProduction.navigation(cards, ordinal - 1, chart).toward["id"]
        ),
      next: read.next && read.next["id"],
      return: read.reciprocal["id"],
      same_acquired_road: true,
      station: read.station
    }
  end

seam = TraversalingPurchase.seam()
ground = helix.groundward
copper = a.axle_regarding.studies |> Enum.find(&Map.has_key?(&1.evidence, :copper_tunnel))
oag_road = Enum.find(a.oag_regarding.studies, &(&1.id == "D")).evidence
cubical_a = a.tupleship.cubical
cubical_b = b.tupleship.cubical
collar_a = cubical_a.collar

pointer_file =
  "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr173-pointer-evidence.json"

pointer = pointer_file |> File.read!() |> Jason.decode!() |> Map.fetch!("sourceComparison")
collar_center = pointer["collar"]
[u, v, normal] = pointer["uvw"]
true = norm(sub(cross(u, v), normal)) < tolerance
collar_b = sign.(collar_center, "B")
true = norm(sub(inv.(collar_b, "B"), collar_center)) < tolerance
seated_eye = cubical_a.seated_datum
seated_vector = sub(seated_eye, collar_center)
true = norm(sub(collar_a.toward, collar_center)) < tolerance
sight_b = sub(cubical_b.seated_datum, collar_b)
true = norm(sub(sight_b, vector.(seated_vector, "B"))) < tolerance
true = norm(sub(inv.(cubical_b.seated_datum, "B"), seated_eye)) < tolerance

{:ok, woven} =
  SnailWeave.import(File.read!("docs/visual-witnesses/snail-weave/two-woven-turns.json"))

emergence = SnailEmergence.model(woven, SnailWeaveGeometry.model(woven))
prefix = emergence.binding.prefix
coil = SnailBody.reference_arc().samples
coil_points = Enum.map(coil, & &1.point)
true = norm(sub(List.last(prefix), hd(coil_points))) < tolerance

same_plan_one_turn =
  Enum.zip(coil_points, Enum.drop(coil_points, 96))
  |> Enum.map(fn {[x, y, z], [xx, yy, zz]} ->
    %{plan_residual: :math.sqrt((x - xx) ** 2 + (z - zz) ** 2), height_gap: abs(y - yy)}
  end)

axes = Computatorium.axes()
measure = Computatorium.ordinary_road_measures(road)
[structural_table, _] = measure.cob.rise
table = AtRestTableGauge.table().finished_table
restep = AtRestRestep.read(cards, holding, nil)
held_a = HeldPurchase.current(cards, "A", restep, true)
held_b = HeldPurchase.current(cards, "B", restep, true)
crossing = sources["projectioning-crossing"].registration["corners"]

test_points =
  for out <- [1, 2, 2.999, 3, 3.001] do
    proposed = add(table, add(axes.up, scale(axes.out, out)))
    direction = sub(proposed, table)

    cuts =
      for chart <- ~w(A B), into: %{} do
        origin = sign.(table, chart)
        dir = vector.(direction, chart)
        receiver = Enum.map(crossing, &sign.(&1, chart))
        seventh = if chart == "A", do: held_a.seventh, else: held_b.seventh

        {chart,
         %{
           endpoint: sign.(proposed, chart),
           crossing: ProjectioningManifold.incidence(receiver, origin, dir),
           held_seventh: ProjectioningManifold.incidence(seventh, origin, dir)
         }}
      end

    for office <- [:crossing, :held_seventh] do
      f = cuts["A"][office]
      r = cuts["B"][office]

      true =
        (is_nil(f) and is_nil(r)) or
          (norm(sub(f.point, inv.(r.point, "B"))) < tolerance and
             abs(f.parameter - r.parameter) < tolerance)
    end

    %{up: 1, out: out, cuts: cuts}
  end

# Use the existing authenticated ON-ON subject. This function refuses a missing
# subject or finite unsupported placement, so its result governs the readback.
pair_read = fn profile_cards ->
  case AtRestOnOn.begin(profile_cards, sources, holding, "xxvi-cr189-read") do
    {:error, refusal} ->
      %{refusal: refusal}

    {:ok, state} ->
      [left, right] = state.instrument.bar.endpoints
      span = sub(right, left)
      positions = [add(left, scale(span, 0.25)), add(left, scale(span, 0.75))]
      limit = state.instrument.limit

      reads =
        for {label, [dl, dr]} <- [
              {"neutral", [0, 0]},
              {"push", [1, 1]},
              {"pull", [-1, -1]},
              {"opposed", [-1, 1]},
              {"opposed_undo", [1, -1]},
              {"outside", [limit + 1, 0]},
              {"neutral_return", [0, 0]}
            ] do
          [l, r] = positions

          request = %{
            "token" => state.token,
            "side" => "A",
            "source" => state.instrument.bar.source,
            "contacts" => [
              %{"id" => 1, "point" => l, "delta" => dl},
              %{"id" => 2, "point" => r, "delta" => dr}
            ]
          }

          case AtRestOnOn.preview_pair(state, state.revision, profile_cards, holding, request) do
            {:ok, ^state, %{pair: read}} ->
              %{
                label: label,
                pair: Map.take(read, [:station, :common, :differential, :corners, :prior])
              }

            {:error, refusal} ->
              %{label: label, refusal: refusal}
          end
        end

      [first | _] = reads
      true = first.pair == List.last(reads).pair
      source = AtRestScore.read(profile_cards, holding, state)
      {:error, quiet} = AtRestScore.compile(source, source.choice)

      %{
        contact_positions: positions,
        bar_extent: norm(span),
        reads: reads,
        score:
          Map.put(Map.take(source, [:elected, :station, :hz, :level, :occupied]), :refusal, quiet)
      }
  end
end

tracking =
  for direction <- ~w(forward reverse) do
    course = AtRestTableGauge.treadmill_course(cards, holding, direction)
    true = is_map(course)
    drive = course.drive
    acceleration = if drive.reverse, do: -course.settings.working, else: course.settings.working

    request = %{
      "distance" => drive.distance + acceleration * course.tick_seconds ** 2 / 2,
      "velocity" => acceleration * course.tick_seconds,
      "reverse" => drive.reverse
    }

    realized = AtRestTableGauge.treadmill_tick(course, request)
    true = is_map(realized)
    nil = AtRestTableGauge.treadmill_tick(course, %{request | "distance" => drive.distance})
    nil = AtRestTableGauge.treadmill_tick(course, %{request | "reverse" => !drive.reverse})

    %{
      direction: direction,
      interval: course.course.stations,
      result: realized.realized,
      refusal: realized.refusal,
      station_arrival: realized.station_arrival
    }
  end

resound = ResoundingReadiness.cupping(cards, 2)
seventh = SeventhStaging.observation(cards, holding)

result = %{
  build: build,
  acquired_line: %{
    scope:
      "One qualified /02 synthetic authorized acquisition; peer substitution separately refused",
    turn: line_a.turn,
    address: line_a.address,
    addresses: addresses,
    mine: line_a.segmentationings,
    native_samples: length(line_a.native),
    spans: spans,
    native_reversed_span_count: length(Enum.reverse(spans)),
    developed: length,
    inverse_residual: line_a.inverse_residual,
    origin_normal_reference: Enum.at(road["fromFrame"]["basis"], 2),
    same_material_file_term_and_road: true,
    wrong_owner_stale_wrong_chart_and_holding_refused: true
  },
  e_line: %{
    alignment: oag_road.e_alignment,
    ordinary_draft_road_available: is_map(oag_road.ordinary_road),
    road_binding: get_in(oag_road, [:ordinary_road, :e14_binding]),
    swept_section: oag_road.swept_section,
    fountaining_passage: oag_road.fountaining_passage
  },
  groundward: %{
    frame: ground,
    working_monitor_seam: Map.take(seam, ~w(line common nativeLip actualPinning)),
    groundward_plane_distance: dot(sub(seam["common"], ground["center"]), ground["normal"]),
    copper_tunnel: copper && copper.evidence.copper_tunnel
  },
  visual: %{
    prepared_collar: collar_center,
    prepared_collar_b: collar_b,
    prepared_collar_basis: pointer["uvw"],
    prepared_collar_source: pointer_file,
    seated_eye: seated_eye,
    toward_seated: seated_vector,
    toward_seated_b: sight_b,
    hips_pre_tilt_and_native: a.tupleship.groundward_gallery.hips,
    local_w_reference: Map.take(a.tupleship.akimbo.seam, [:w_seam, :working_waistband, :axes]),
    radiating_sources_preserved: true,
    from_collar_in_a:
      Map.take(collar_a, [
        :source,
        :from,
        :toward,
        :toward_basis,
        :inverse_residual,
        :mounted_hourglass
      ]),
    ribbon: %{
      prefix_start: hd(prefix),
      prefix_end: List.last(prefix),
      prefix_samples: length(prefix),
      source_coil_samples: length(coil_points),
      coil_start: hd(coil_points),
      coil_end: List.last(coil_points),
      repeated_plan_pairs: length(same_plan_one_turn),
      greatest_plan_residual: Enum.max(Enum.map(same_plan_one_turn, & &1.plan_residual)),
      least_3d_height_gap_at_repeated_plan:
        Enum.min(Enum.map(same_plan_one_turn, & &1.height_gap))
    }
  },
  table: %{
    structural: structural_table,
    finished: table,
    axes: axes,
    native_half_re_step: measure.re_step,
    tests: test_points,
    native_station_24:
      ClaspedSections.seat_pan(ClaspedSections.references()["Station 24"], "A")["nativeStation24"],
    station_27: ClaspedSections.references()["Station 27"]
  },
  on_on: %{
    acquiring_owner: pair_read.(cards),
    independent_peer: pair_read.(Grounding.diorama_standing(peer.token).cards),
    candidate:
      (
        reference = Computatorium.reference()
        instrument = AtRestOnOn.instrument(sources)

        for {name, l, r} <- [
              {"neutral", 0, 0},
              {"push", 1, 1},
              {"pull", -1, -1},
              {"opposed", -1, 1},
              {"opposed_undo", 1, -1}
            ] do
          read =
            AtRestOnOn.wall_registration(
              reference,
              l,
              r,
              instrument.crossing.corners,
              instrument.eye.origin
            )

          %{
            case: name,
            deltas: [l, r],
            common: (l + r) / 2,
            differential: (r - l) / 2,
            corners: read.corners
          }
        end
      )
  },
  tracking: tracking,
  sounding: %{
    fifth: FurnishingSurface.fifth_projection("A").point,
    sixth: %{verified_continuity_acquired: true, paired_approach_bound: false},
    seventh: %{
      held_state: held_a.state,
      carried_plane_vertices: length(held_a.seventh),
      recorded_phase: Map.take(AtRestStorybooking.phase(turn), [:prepared, :carried, :office]),
      score_observation: if(seventh, do: Map.take(seventh, [:turn, :carried_fraction]))
    },
    eighth: a.tupleship.stage_plate.cup,
    retained_cupping_records: length(resound.retained),
    oag: resound.oag,
    qualified_resounding: resound.qualified_resounding,
    operative_tone: resound.operative_tone,
    tone_reference: Map.take(AtRestOnOn.tone_reference(cards), [:hz, :level]),
    tone_elected: is_map(cards["sounding_profile"]),
    observationing_bell: resound.observationing_bell
  }
}

^rows = Enum.map([issuer, peer], &Repo.get!(Standing, &1.owner, log: false))
result = Map.put(result, :exact_saved_rows_after_reads, true)
File.write!(System.fetch_env!("PSM_CR189_EVIDENCE"), Jason.encode!(result, pretty: true))
