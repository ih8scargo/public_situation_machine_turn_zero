alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestOnOn,
  AtRestPurchasingSurfacing,
  AtRestRestep,
  AtRestScene,
  CardRelationings,
  ClaspedSections,
  Computatorium,
  ContinuityProduction,
  EmbodiedRegarding,
  FurnishingSurface,
  NinthPerch,
  ProjectioningManifold,
  ResponsiveApproach,
  RetainedFifth,
  TheatreStanding,
  TraversalingPurchase
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

database = System.fetch_env!("PSM_DEV_DATABASE")
"psm_thirtieth_restep_" <> _ = database
true = Mix.env() == :dev
fixture_path = System.fetch_env!("XXV_CR198_FIXTURE")
output = System.fetch_env!("XXV_CR198_EVIDENCE")
{sha, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"efd9d248673800bdbbf9342a3596ff2b69f10157" = build = String.trim(sha)
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
System.put_env("PSM_GROUNDWARD_CABINET_ROOT", Path.join(fixture_path, "cabinet"))
{:ok, _} = Application.ensure_all_started(:public_situation_machine_turn_zero)
^database = Repo.config()[:database]

fixture = fixture_path |> Path.join("entering-fixture.json") |> File.read!() |> Jason.decode!()

users =
  for side <- ~w(b a) do
    {:ok, token} = CoStewardingProfile.authenticate(fixture[side], "synthetic-private-passphrase")
    {side, token, CoStewardingProfile.active(token).owner_id}
  end

true = users |> Enum.map(&elem(&1, 2)) |> Enum.uniq() |> length() == 2
rows = fn -> Enum.map(users, fn {_, _, id} -> Repo.get!(Standing, id, log: false) end) end
cards = fn {_, token, _} -> Grounding.diorama_standing(token).cards end
before = rows.()
close = fn a, b -> norm(sub(a, b)) < 1.0e-10 end
sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
crossing = sources["projectioning-crossing"]
medium = TraversalingPurchase.medium()
perch = NinthPerch.read()
[p, q, _, s] = perch.readable.corners
u = sub(q, p)
v = sub(s, p)
quant = fn offset, axis -> dot(offset, axis) / dot(axis, axis) end
normal = perch.readable.normal
cup_offset = sub(medium["soundCup"], p)
distance = dot(cup_offset, normal)
projected_offset = sub(cup_offset, scale(normal, distance))

cup = %{
  source: perch.source,
  normal: normal,
  signed_side: distance,
  plane_coordinates: [quant.(projected_offset, u), quant.(projected_offset, v)]
}

true = abs(distance - 2.69) < 1.0e-10

owners =
  users
  |> Enum.zip(Enum.reverse(users))
  |> Map.new(fn {{side, token, _} = owner, peer} ->
    c = cards.(owner)
    {:ok, readback} = Grounding.read(token)
    revision = [readback["scope"], readback["revision"], readback["cardMotor"]["sequence"]]
    {:ok, room} = Grounding.rooming_fashion(token, "personal", "read", nil)
    hold = AtRestRestep.read(c, "personal", nil)
    reading = AtRestPurchasingSurfacing.read(c, hold, crossing)
    native = reading.charts["A"]
    signed = reading.charts["B"]
    true = close.(CardRelationings.native_point(signed.toward, "B"), native.toward)
    five = FurnishingSurface.fifth_projection("A")
    separate_endpoint = add(five.point, scale(unit(five.outward), reading.resolution.extent))
    discrepancy = norm(sub(native.toward, separate_endpoint))
    nil = reading.resolution.mounted_receiver
    current = TheatreStanding.current_turn(c)
    1 = current["index"]
    nil = RetainedFifth.read(c, current, "A").purchase["fifthPoint"]
    {:error, _} = AtRestRestep.sweep(token, c, "personal", nil, %{})

    {:ok, state} = AtRestOnOn.begin(c, sources, "personal", revision)
    [left, right] = state.instrument.bar.endpoints

    packet = fn chart, dl, dr ->
      %{
        "token" => state.token,
        "side" => chart,
        "source" => state.instrument.bar.source,
        "contacts" => [
          %{"id" => 1, "point" => left, "delta" => dl},
          %{"id" => 2, "point" => right, "delta" => dr}
        ]
      }
    end

    preview = fn chart, dl, dr ->
      {:ok, ^state, %{pair: result}} =
        AtRestOnOn.preview_pair(state, revision, c, "personal", packet.(chart, dl, dr))

      result
    end

    {:error, _} =
      AtRestOnOn.preview_pair(
        state,
        ["substituted" | tl(revision)],
        c,
        "personal",
        packet.("A", 0, 0)
      )

    {:error, _} =
      AtRestOnOn.preview_pair(
        state,
        revision,
        c,
        "personal",
        Map.put(packet.("A", 0, 0), "source", "substituted")
      )

    {:error, _} =
      AtRestOnOn.preview_pair(state, revision, cards.(peer), "personal", packet.("A", 0, 0))

    approach = ResponsiveApproach.restore(get_in(c, ["native", "A"]))
    table = FurnishingSurface.ordinary_table(c)
    local_table = %{table: table["tablePath"], table_point: table["table"]}
    table_before = ResponsiveApproach.table_section(approach, local_table)
    delta = if approach.table_tilt < 45, do: 7, else: -7
    tipped = ResponsiveApproach.command(approach, "tip-table", %{"delta" => delta})
    table_after = ResponsiveApproach.table_section(tipped, local_table)
    table_return = ResponsiveApproach.command(tipped, "tip-table", %{"delta" => -delta})
    ^table_before = ResponsiveApproach.table_section(table_return, local_table)
    true = table_before.point == table_after.point and table_before.axis == table_after.axis
    true = table_before.path != table_after.path

    true =
      Enum.zip(table_before.path, table_after.path)
      |> Enum.all?(fn {a, b} ->
        abs(norm(sub(a, table_before.point)) - norm(sub(b, table_after.point))) < 1.0e-10
      end)

    charts =
      for chart <- ~w(B A), into: %{} do
        acquired_line = ContinuityProduction.source_line(c, "personal", chart, token, revision)
        true = acquired_line.turn == current["index"]
        neutral = preview.(chart, 0, 0)
        fixed = neutral.directed.charts[chart]
        nil = neutral.directed.purchase

        solutions =
          for {l, r} <- [{0, 0}, {1, 0}, {-1, 0}, {0, 1}, {0, -1}, {1, 1}, {-1, -1}] do
            result = preview.(chart, l, r)
            true = result.subject == neutral.subject
            true = result.seam_preview.fixed_reference == neutral.seam_preview.fixed_reference
            nil = result.seam_preview.mounted_deformation

            cuts =
              if l == r do
                true = result.directed.source == neutral.directed.source
                operated = result.directed.charts[chart]

                true =
                  operated.field_side == fixed.field_side and
                    operated.groundward == fixed.groundward

                true =
                  operated.from_field.from == fixed.from_field.from and
                    operated.from_field.toward == fixed.from_field.toward

                if operated.from_field[:parameter] do
                  true =
                    abs(operated.from_field.parameter + operated.toward_field.parameter - 1) <
                      1.0e-9
                end

                Map.take(operated, [:from_field, :toward_field, :toward_pocketing])
              else
                nil = result.directed
                nil
              end

            %{
              contacts: [l, r],
              corners: Enum.map(result.corners, &CardRelationings.point(&1, chart)),
              cuts: cuts,
              seam: result.seam_preview
            }
          end

        ^neutral = preview.(chart, 0, 0)
        ^acquired_line = ContinuityProduction.source_line(c, "personal", chart, token, revision)
        crossing_read = ProjectioningManifold.crossing_regard(crossing, chart)
        pose = EmbodiedRegarding.read(0, "monitorPlane", nil, chart)

        {chart,
         %{
           wobble: solutions,
           acquired_course: %{
             addresses: acquired_line.segmentationings,
             developed: acquired_line.course.filed.developed,
             intervals: acquired_line.course.intervals,
             exact_after_preview: true
           },
           field_source: neutral.directed.source,
           field: fixed.field_side,
           groundward: fixed.groundward,
           crossing: crossing_read.center,
           named_crossing_halves: crossing_read.diagonals,
           common_square_binding: crossing_read.common_square_binding,
           monitor_and_ground_squares: crossing_read.native_squares,
           hip_sections: pose["hipSections"],
           seat: pose["seat"],
           sacral: pose["sacral"],
           hips: pose["hips"],
           structural_table:
             Map.take(ClaspedSections.table(chart), [:center, :top, :underside, :radius, :bore]),
           local_working_table: CardRelationings.point(table["table"], chart),
           cross_to_table:
             sub(CardRelationings.point(table["table"], chart), crossing_read.center),
           tabletop_pivot: %{
             source: table["tableSource"],
             delta_degrees: delta,
             point: CardRelationings.point(table_before.point, chart),
             axis: ClaspedSections.vector(table_before.axis, chart),
             sample_before: CardRelationings.point(hd(table_before.path), chart),
             sample_after: CardRelationings.point(hd(table_after.path), chart),
             maximum_displacement:
               Enum.zip_with(table_before.path, table_after.path, &norm(sub(&1, &2)))
               |> Enum.max(),
             exact_return: true
           },
           fifth:
             Map.take(reading.charts[chart], [
               :from,
               :toward,
               :direction,
               :displacement,
               :returned
             ]),
           outreadings: length(reading.charts[chart].relations)
         }}
      end

    {:ok, returned, %{returned: true, station: station}} =
      AtRestOnOn.operate(state, revision, %{"token" => state.token, "operation" => "return"})

    true = station == state.prior.bar_scan and returned.approach == state.prior
    true = returned.token != state.token
    {:error, _} = AtRestOnOn.preview_pair(returned, revision, c, "personal", packet.("A", 0, 0))

    {:ok, reselected, %{pair: _}} =
      AtRestOnOn.preview_pair(
        returned,
        revision,
        c,
        "personal",
        Map.put(packet.("A", 0, 0), "token", returned.token)
      )

    ^returned = reselected

    {side,
     %{
       turn: current["index"],
       local_room_frame_present: is_binary(room["frame"]["identity"]),
       charts: charts,
       tip_alternate_endpoint_gap: discrepancy,
       exact_return: true,
       no_lock_refused: true
     }}
  end)

^before = rows.()
heights = Computatorium.registration().inscriptions

halves =
  for row <- heights, row.id in ["half-here", "half-across", "six", "seven"], do: row

evidence = %{
  build: build,
  owners: owners,
  complete_owner_rows_equal: true,
  cup: cup,
  native_inscriptions: halves,
  common_rainbow_binding: nil,
  evidence_limit:
    "Native ordered Bar edges with filed fixed Field-side rays. Camera-chosen target lock and device-driven SEVENTH update are separate."
}

File.write!(output, Jason.encode!(evidence, pretty: true) <> "\n")
