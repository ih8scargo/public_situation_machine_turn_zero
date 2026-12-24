# Existing owner B laboratory fixture. No material command or Harbor grant.
alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestConjoint,
  AtRestEmbodiedCob,
  AtRestGroundwardIncidence,
  AtRestLetterClosure,
  AtRestOagRegarding,
  AtRestOnOn,
  AtRestScene,
  AtRestStorybooking,
  BowStringRegard,
  BoundedStageOne,
  CardRelationings,
  Computatorium,
  ConjointZero,
  ContinuityProduction,
  FurnishingSurface,
  HelicalNext,
  ProjectioningManifold,
  ResponsiveApproach,
  SameMaterialSource,
  TransverseCircuit
}

alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

[fixture_file, source_file, output] = System.argv()
app = :public_situation_machine_turn_zero
"psm_thirtieth_restep_earline_cr206_owner" = db = System.fetch_env!("PSM_TEST_DATABASE")
Application.put_env(app, :dev_routes, true)

Application.put_env(
  app,
  Repo,
  Keyword.put(Application.fetch_env!(app, Repo), :pool, DBConnection.ConnectionPool)
)

Application.put_env(app, :private_machine,
  database: db,
  presentation: "thirtieth-at-rest",
  constitutional_shell: true,
  constitutional_succession: true,
  two_zero_localities: true,
  encompassing_cards: true,
  synthetic_restep: true,
  fixture_extents: 2
)

System.put_env("PSM_GROUNDWARD_CABINET_ROOT", "/workspace/scratch/earline-cr206-owner/cabinet")
System.put_env("PSM_COMPOSITION_FIXTURE_DB", db)
{:ok, _} = Application.ensure_all_started(app)
^db = Repo.config()[:database]
{revision, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"ebf2577267e50a27bcea4506ccd173bc0eecadbb" = build = String.trim(revision)
load = fn path -> path |> File.read!() |> Jason.decode!() end
names = load.(fixture_file)
old = load.(source_file)
"dc5044ae0547c62776f5b7f85ac3801c99f418c5" = old["executable"]

auth = fn role ->
  {:ok, token} = CoStewardingProfile.authenticate(names[role], "synthetic-private-passphrase")
  token
end

owner = auth.("b")
foreign = auth.("a")
{:ok, before} = Grounding.read(owner)
{:ok, peer_before} = Grounding.read(foreign)
cards = before["cardMotor"]
holding = before["folder"]["id"]
revision_guard = [before["scope"], before["revision"], cards["sequence"]]
context = %{owner: owner, holding: holding, receiver_revision: revision_guard}
nil = Grounding.here_engaging(owner, holding, revision_guard, "B")
nil = ContinuityProduction.source_line(cards, holding, "B", foreign, revision_guard)
nil = ContinuityProduction.source_line(cards, holding, "wrong", owner, revision_guard)
%{turn: turn} = SameMaterialSource.read(cards)
scene = AtRestScene.read()
sources = Map.new(scene.things, &{&1.id, &1})
crossing = sources["projectioning-crossing"]
phase = BoundedStageOne.context(build, scene.geometry_revision, "tail-b-cr208", %{turn: 1}, cards)
wall = TransverseCircuit.longhouse_wall()
tolerance = 1.0e-9
eq = fn a, b -> norm(sub(a, b)) < tolerance end
extent = fn p, q -> norm(sub(q, p)) end

cut = fn face, [from, toward] ->
  ProjectioningManifold.incidence(face, from, sub(toward, from))
end

# The CR-197 source compares two .01 endpoints FROM the same structural FIVE P.
five_a = FurnishingSurface.fifth_projection("A")
rotated = unit(five_a.offset)
exported = unit(sub([6, 3, -2], [3, 0, -2]))
delta = scale(sub(rotated, exported), 0.01)
true = abs(norm(delta) - 0.00541196100146197) < 1.0e-11

numeric = %{
  source: "CR-197 served rotated vs exported ZERO → structural Table, same P",
  zero: [3, 0, -2],
  structural_table: [6, 3, -2],
  p: five_a.point,
  rotated: rotated,
  exported: exported,
  endpoints_a: [add(five_a.point, scale(rotated, 0.01)), add(five_a.point, scale(exported, 0.01))],
  difference_a: delta,
  difference_b: sub(CardRelationings.point(delta, "B"), CardRelationings.point([0, 0, 0], "B")),
  separation: norm(delta),
  interpolationing_law: nil
}

# Position diagnostics on the same SEAM. No paired material contact is elected.
reference = Computatorium.reference()
monitor_a = ProjectioningManifold.reliable()["monitor"]["corners"]

diagnostics =
  Enum.map([{0, 0}, {1, 1}, {0, 1}, {-1, 1}], fn {l, r} ->
    read = AtRestOnOn.wall_registration(reference, l, r, monitor_a, [3, 1.63, -3])
    true = read.registration.residual < tolerance
    if l != r, do: nil = read.registration.cuts
    Map.take(read, [:stations, :degrees, :registration])
  end)

rooms = Enum.map(ResponsiveApproach.doors(%{locality: nil}), & &1["id"])

rows =
  Map.new(~w(B A), fn chart ->
    sign = &CardRelationings.point(&1, chart)
    native = &CardRelationings.native_point(&1, chart)
    line = ContinuityProduction.source_line(cards, context, chart)
    cob = AtRestStorybooking.cob(cards, chart)
    1 = line.turn
    1 = cob.turn
    nil = cob.mounting
    nil = line.regarding.e14.binding
    nil = line.regarding.e14.segment_addresses

    bow = BowStringRegard.read(wall, chart) |> BowStringRegard.with_recorded(turn, chart)
    screen = bow.screen
    stock = bow.bow_string
    own = bow.own_screen
    "recorded" = own.phase
    true = own.center_residual < tolerance
    nil = stock.mounted
    nil = stock.finite_passage
    nil = own.mounted
    [a, b, _, d] = screen.corners
    along = unit(sub(b, a))
    normal = unit(cross(sub(b, a), sub(d, a)))
    aimed = cut.(screen.corners, stock.center_return)
    true = aimed.inside and abs(aimed.parameter - 1) < tolerance
    boundary = cut.(screen.corners, [hd(stock.center_return), bow.triangle.edge_midpoint])
    false = boundary.inside
    translated = Enum.map(stock.center_return, &add(&1, scale(along, 0.45)))
    translated_cut = cut.(screen.corners, translated)
    false = translated_cut.inside
    own_aim = cut.(own.corners, own.bow_comparison)
    true = own_aim.inside and abs(own_aim.parameter - 1) < tolerance

    existing =
      AtRestConjoint.read(
        cards,
        sources,
        chart,
        %{folder: nil, file: nil, acquired_file: nil},
        HelicalNext.reference(),
        phase
      )

    standing = existing.oag_regarding

    far = old["geometry"][chart]["far"]

    stage = %{
      chart: chart,
      center: %{point: far["center"], corners: far["corners"], screen: :public_geometry},
      path: %{term: :public_geometry},
      turn: 1,
      registration: :public_geometry,
      receiving_here: %{center: sign.([3, 2.4, -3])}
    }

    geometry = AtRestEmbodiedCob.harbor_clip(stage, "center")
    selected = cut.(geometry.surface.corners, [geometry.grounded.center, geometry.surface.center])
    true = selected.inside and abs(selected.parameter - 1) < tolerance
    near_face = Enum.map(crossing.registration["corners"], sign)
    near_aim = cut.(near_face, [geometry.grounded.center, geometry.surface.center])

    true =
      is_nil(near_aim) or !near_aim.inside or near_aim.parameter < 0 or near_aim.parameter > 1

    gallery =
      Enum.map(rooms, fn id ->
        spatial = AtRestLetterClosure.read(cards, context, geometry, id, "spatial", %{})
        front = AtRestLetterClosure.read(cards, context, geometry, id, "face-on", %{})
        true = spatial.e.paths == front.e.paths
        held = AtRestGroundwardIncidence.read(geometry, crossing, %{"rooming" => id})
        16 = length(held.choices)
        4 = Enum.count(held.choices, &(&1.near.status == "finite prospective cut"))
        0 = Enum.count(held.choices, &(&1.far.status == "finite prospective cut"))

        prepared =
          geometry
          |> Map.put(
            :groundward_incidence,
            Map.merge(held, %{e: spatial.e, closure: Map.delete(spatial, :e)})
          )

        oag = AtRestOagRegarding.authorized_harbor(prepared, holding)
        true = eq.(oag.selection.tip, geometry.surface.center)
        true = eq.(oag.groundward.center, geometry.grounded.center)
        true = eq.(oag.terminal.from |> Map.fetch!(:endpoints) |> List.last(), spatial.trial.e25)
        nil = oag.terminal.pinning.seat
        nil = oag.terminal.pinning.interval
        nil = oag.terminal.pinning.support

        %{
          rooming: id,
          table: held.gallery.table,
          threshold: held.gallery.threshold,
          floor_source: held.gallery.floor_source,
          table_source: held.gallery.table_source,
          unchanged_oag_centers: true,
          center_ray: selected,
          near_control: near_aim,
          full_screen_center: screen.center,
          actual_local_bow_source_transform: nil,
          same_e_views: true,
          e_gap: spatial.trial.separation
        }
      end)

    8 = length(gallery)
    8 = MapSet.size(MapSet.new(gallery, & &1.table))
    terminal = AtRestLetterClosure.read(cards, context, geometry, hd(rooms), "spatial", %{})
    yt_link = cob.yt_toward_yt
    e25 = terminal.trial.e25
    head_tail = %{head: cob.head, tail: cob.tail, pin: cob.pin, yt: yt_link, xt: cob.xt_toward_yt}
    %{oag_regarding: ^standing} = existing
    placed = existing.placed_inscriptions
    reference = Enum.find(placed.fixed, &(&1.id == "six-arc"))
    raw_line = line.native |> Enum.map(sign)

    underlying_variation = %{
      reference: reference,
      particular_acquired_polyline: raw_line,
      particular_reverse: Enum.reverse(raw_line),
      owner_screen_return: own.bow_comparison,
      reference_pin_attachment: nil,
      paid_out_balance: nil,
      owner_pretend_elevation_pair: nil
    }

    true = eq.(native.(screen.center), wall.face["center"])

    {chart,
     %{
       full_screen: screen,
       recorded_owner_screen: own,
       bow: stock,
       triangle: bow.triangle,
       cuts: %{
         aimed_full_center: aimed,
         translated_plus_edge_half: translated_cut,
         head_edge_only: boundary,
         original_sample_chord:
           cut.(screen.corners, [List.last(stock.forward), hd(stock.forward)]),
         recorded_owner_center: own_aim
       },
       head_tail: head_tail,
       e25: e25,
       e25_gap: terminal.trial.separation,
       e25_to_acquired_yt_start: extent.(e25, hd(yt_link)),
       e25_to_acquired_pin: extent.(e25, cob.pin),
       geometry: %{
         grounded: geometry.grounded.center,
         five: geometry.surface.center,
         native_full_screen_normal: normal
       },
       gallery: gallery,
       paired_native_variation: underlying_variation
     }}
  end)

{:ok, ^before} = Grounding.read(owner)
{:ok, ^peer_before} = Grounding.read(foreign)

result = %{
  build: build,
  fresh_b_owner_line: true,
  connected_harbor_not_exercised: true,
  compatible_prepared_two: false,
  exact_rows_before_after: true,
  charts: rows,
  structural_out_endpoint_difference: numeric,
  native_elevation: ConjointZero.signed_resolution(),
  held_seam_differential: diagnostics,
  cob_cushioning_interval: nil,
  human_stop: true
}

File.write!(output, [Jason.encode_to_iodata!(result, pretty: true), "\n"])
