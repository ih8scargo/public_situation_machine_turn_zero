# On exact 057a9837: mix run --no-start --no-compile <this> <Gobbs entering> <Earline retained> <fresh browser> <Gobbs successor> <JSON> <CSV>
import ExUnit.Assertions

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, sub: 2, scale: 2, norm: 1, dot: 2, cross: 2, unit: 1]

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRegarding,
  AtRestTableGauge,
  CardMotor,
  CardRelationings,
  EmbodiedRegarding,
  FurnishingSurface,
  HeadTailRegistration,
  InauguralComingAboard,
  ProjectioningManifold,
  ResponsiveApproach,
  TheatreStanding,
  ConjointZero,
  UpstandingRegarding
}

[entering_path, retained_path, browser_path, successor_path, json_path, csv_path] = System.argv()
read = fn name -> name |> File.read!() |> Jason.decode!() end
entering = read.(entering_path)["synthetic_owner_local_roads"]
retained = read.(retained_path)["ledger"]
browser = read.(browser_path)
successor = read.(successor_path)["guarded_synthetic_in_order"]
tol = 1.0e-10
native = &CardRelationings.native_point/2
point = &CardRelationings.point/2
vector = fn value, chart -> sub(point.(value, chart), point.([0, 0, 0], chart)) end
max_distance = fn one, other -> Enum.zip_with(one, other, &norm(sub(&1, &2))) |> Enum.max() end

{:ok, diameter} =
  AtRestTableGauge.table_reference(CardMotor.initial(), "table-left", "table-right")

{:ok, reversed} =
  AtRestTableGauge.table_reference(CardMotor.initial(), "table-right", "table-left")

{:ok, support} =
  AtRestTableGauge.table_reference(CardMotor.initial(), "table-center", "table-support-1")

assert_in_delta diameter.offset.across, 3, tol
assert diameter.offset == reversed.versus_return
assert_in_delta support.offset.out_by, 1.5, tol

projection = ProjectioningManifold.reliable()
footing = ProjectioningManifold.projected_footing(projection["here"])["reliable"]
[from, center, toward] = Enum.map(~w(from purchase toward), &footing[&1])
assert_in_delta norm(sub(center, from)), 1.5, tol
assert_in_delta norm(sub(toward, center)), 1.5, tol

oag = fn [x, y, z] -> [x, y - z, :math.sqrt(2) * z] end
restore = fn [x, u, o] -> [x, u + o / :math.sqrt(2), o / :math.sqrt(2)] end

diagnostic =
  for offset <- [-0.25, 0.0, 0.25] do
    apparent_split = add(center, restore.([offset, 0, 0]))
    signed_axis = restore.([0, 0, offset])
    projected_center = add(center, signed_axis)
    a_left = sub(center, from)
    true_left = oag.(a_left)
    rel = sub(projected_center, from)
    shown = oag.(rel)
    assert norm(sub(rel, restore.(shown))) < tol

    %{
      changed_comparator_a: projected_center,
      changed_comparator_b: point.(projected_center, "B"),
      source_shift_a: signed_axis,
      displaced_reference_residual: norm(signed_axis),
      invariant_here: true_left,
      invariant_over_across: oag.(sub(toward, center)),
      apparent_split_a: apparent_split,
      apparent_split_b: point.(apparent_split, "B"),
      apparent_here_oag: oag.(sub(apparent_split, from)),
      apparent_over_across_oag: oag.(sub(toward, apparent_split)),
      apparent_left_return: oag.(sub(from, apparent_split)),
      transverse_offset_test: shown,
      transverse_offset_return: oag.(scale(rel, -1)),
      calibration_change: nil
    }
  end

# The across-only display comparator is separate from the deliberately displaced fixed frame.
for %{apparent_here_oag: [here, 0, 0], apparent_over_across_oag: [there, 0, 0]} <- diagnostic do
  assert_in_delta here + there, 3, tol
end

frame_refs = AtRestRegarding.standings("A")
two = Enum.find(frame_refs, &(&1.id == "two"))
four = Enum.find(frame_refs, &(&1.id == "monitor"))
table = AtRestTableGauge.table()
three = table.finished_table
fifth = FurnishingSurface.geometry(0).fifth
ray = sub(fifth, three)
two_cut = ProjectioningManifold.incidence(two.corners, three, ray)
four_cut = ProjectioningManifold.incidence(four.corners, three, ray)
assert not two_cut.inside
assert not four_cut.inside

vp = fn source, target, up, direction ->
  forward = unit(sub(target, source))
  across = unit(cross(up, forward))
  vertical = cross(forward, across)
  coords = [dot(across, direction), dot(vertical, direction), dot(forward, direction)]
  image = if abs(List.last(coords)) > tol, do: scale(coords, 1 / List.last(coords))

  %{
    eye: source,
    target: target,
    basis: [across, vertical, forward],
    homogeneous: coords,
    unit_focal_image: image
  }
end

axis = unit(diameter.charts["A"].displacement)

views =
  for {face, view} <- [{"B", two.toward}, {"A", two.from}], into: %{} do
    origin = point.(view.eye, face)
    target = point.(view.focus, face)
    up = vector.([0, 1, 0], face)
    direction = vector.(axis, face)
    a = vp.(origin, target, up, direction)
    b = vp.(origin, target, up, scale(direction, -1))
    assert norm(sub(a.unit_focal_image, b.unit_focal_image)) < tol
    {face, %{across: a, return: b}}
  end

neutral_eye = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")["eye"]["origin"]
neutral_vp = vp.(neutral_eye, add(neutral_eye, [0, 0, 1]), [0, 1, 0], axis)
assert neutral_vp.unit_focal_image == nil
[ex, ey, ez] = neutral_eye
[tx, _, _] = three
opposite_eye = [2 * tx - ex, ey, ez]
focal_scale = :math.tan(22 * :math.pi() / 180)

table_views =
  for {face, origin} <- [{"B", opposite_eye}, {"A", neutral_eye}], into: %{} do
    v =
      vp.(
        point.(origin, face),
        point.(three, face),
        vector.([0, 1, 0], face),
        vector.(axis, face)
      )

    [x, y, _] = v.unit_focal_image
    {face, Map.put(v, :normalized_44_degree_square, [-x / focal_scale, y / focal_scale])}
  end

assert_in_delta hd(table_views["B"].normalized_44_degree_square), 0.901213380, tol
assert_in_delta hd(table_views["A"].normalized_44_degree_square), -0.901213380, tol

native_three = projection["here"]["center"]
native_four = UpstandingRegarding.prepared()["preparedThere"]["center"]
seven = sub(native_four, native_three)
assert_in_delta norm(seven), 5.059600849318831, tol
assert norm(sub(native_three, add(native_four, scale(seven, -1)))) < tol
seat = EmbodiedRegarding.read(0, "monitorPlane", nil, "A")["seat"]
up = add(three, [0, 1, 0])

constant_extent =
  for degrees <- [30, 45, 60] do
    theta = degrees * :math.pi() / 180
    trial = [0, 1.5 * :math.cos(theta), 1.5 * :math.sin(theta)]
    components = oag.(trial)
    assert_in_delta norm(trial), 1.5, tol
    assert norm(sub(trial, restore.(components))) < tol

    %{
      axis_angle_from_up: degrees,
      a: trial,
      b: vector.(trial, "B"),
      oag: components,
      inverse_oag: oag.(scale(trial, -1))
    }
  end

boundary = fn order, n ->
  assert order == Enum.to_list(1..n)
  pairs = Enum.zip(order, tl(order))
  reverse = Enum.zip(Enum.reverse(order), tl(Enum.reverse(order)))
  assert Enum.map(pairs, fn {one, two} -> {two, one} end) == Enum.reverse(reverse)
  assert length(pairs) == n - 1
  refute {n, 1} in pairs
  refute {0, 1} in pairs

  valid = fn addresses, links -> addresses == Enum.to_list(1..n) and links == pairs end

  controls = %{
    exact: valid.(order, pairs),
    missing_first: valid.(tl(order), tl(pairs)),
    extra_zero: valid.([0 | order], [{0, 1} | pairs]),
    false_wrap: valid.(order, pairs ++ [{n, 1}])
  }

  assert controls == %{exact: true, missing_first: false, extra_zero: false, false_wrap: false}

  %{
    forward: Enum.map(pairs, &Tuple.to_list/1),
    reciprocal: Enum.map(reverse, &Tuple.to_list/1),
    count: n,
    authored_order: order,
    endpoint_controls: controls
  }
end

archive_rows =
  for {key, count} <- [{"first", 31}, {"second", 17}], into: %{} do
    old = entering[key]
    assert old["adjacencies"] == count - 1
    assert old["turn"] == 1 and old["predecessor"] == 0
    a = old["geometry"]["A"]["forward"]
    b = old["geometry"]["B"]["forward"]

    # Some packets use the local reverse for B. Compare restored coordinates by registration order.
    errors = [
      max_distance.(a, Enum.map(b, &native.(&1, "B"))),
      max_distance.(a, Enum.map(Enum.reverse(b), &native.(&1, "B")))
    ]

    assert Enum.min(errors) < tol

    developed =
      a
      |> Enum.chunk_every(2, 1, :discard)
      |> Enum.map(fn [x, y] -> norm(sub(y, x)) end)
      |> Enum.sum()

    chord = norm(sub(List.last(a), hd(a)))
    assert_in_delta developed, old["shape"]["developed"], tol
    assert_in_delta chord, old["shape"]["end_chord"], tol

    {key,
     %{
       order: boundary.(old["authored_order"], count),
       geometry: old["geometry"],
       section: old["section"],
       shape: old["shape"],
       originating_native_face: old["originating_native_face"],
       where: old["where"],
       locked_square: old["exact_square"],
       left: old["left_writing"],
       budget: old["budget"],
       predecessor: old["predecessor"],
       turn: old["turn"],
       exact_reciprocal: old["same_file_term_and_budget_in_both_charts"],
       assigned_mark_positions: nil
     }}
  end

assert archive_rows["first"].shape == archive_rows["second"].shape
assert retained["same_receipt_return"] and retained["authored"]["count"] == 17
assert retained["ROAD"]["registration"] == archive_rows["second"].geometry["A"]["registration"]

operate = fn cards, action, params ->
  {:ok, next} = CardMotor.command(cards, :ft, action, Map.put(params, "holding", "replay"))
  next
end

door = InauguralComingAboard.prepared()
[_first, pocket | _] = InauguralComingAboard.pockets(door)

{:ok, elected_room} =
  InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

sample = fn cards ->
  marks = FurnishingSurface.read(cards)["authoredMarks"]
  current = TheatreStanding.current_turn(cards)

  %{
    turn: (current && current["index"]) || 0,
    marks: (marks && Enum.map(marks["marks"], & &1["address"])) || [],
    authored_revision: marks && marks["revision"],
    receipt: current && get_in(current, ["reciprocalSuccession", "headTail", "result"])
  }
end

probe_phase = fn report, count ->
  phrase = Enum.map_join(report["marks"]["marks"], & &1["mark"])

  file = %{
    "path" => ["gallery-probe"],
    "descriptor" => %{"id" => "scope-#{count}", "revision" => "synthetic-file"}
  }

  entered = operate.(CardMotor.initial(), "inaugural_seat", %{})
  within = operate.(entered, "inaugural_within", %{"direction" => 1})
  room = operate.(within, "inaugural_rooming", %{"door" => door})
  seated = operate.(room, "inaugural_confirm", %{"lock" => elected_room})
  unmarked = operate.(seated, "ordinary_aboard", %{})

  written =
    operate.(unmarked, "ordinary_text", %{"text" => phrase, "turn" => "0", "draft_source" => file})

  squared = operate.(written, "ordinary_square", %{"index" => 3})

  regard =
    operate.(squared, "ordinary_regarding", %{
      "occasion" => FurnishingSurface.ordinary_occasion(squared),
      "action" => "point",
      "along" => 0,
      "pivot" => 0
    })

  plan = FurnishingSurface.ordinary_proposal(regard)
  road = FurnishingSurface.road_registration(plan)
  token = FurnishingSurface.token(regard, plan)
  head = HeadTailRegistration.read(plan, road, nil)
  assert head["acquisition"] == "prospective"
  assert sample.(unmarked).marks == []
  assert sample.(written).marks == Enum.to_list(1..count)
  assert sample.(regard).turn == 0
  assert sample.(regard).receipt == nil
  filed = operate.(regard, "surface_open", %{"token" => token})
  turn = TheatreStanding.current_turn(filed)
  assert turn["index"] == 1
  assert turn["reciprocalSuccession"]["authoredMarks"]["count"] == count

  assert Enum.map(turn["reciprocalSuccession"]["authoredMarks"]["marks"], & &1["address"]) ==
           sample.(written).marks

  b_first = HeadTailRegistration.acquired(turn, "B")
  a = HeadTailRegistration.acquired(turn, "A")
  assert b_first == HeadTailRegistration.acquired(turn, "B")
  assert a.term == b_first.term and a.turn == b_first.turn

  assert {:error, _} =
           CardMotor.command(filed, :ft, "surface_open", %{
             "holding" => "replay",
             "token" => token
           })

  %{
    before_writing: sample.(unmarked),
    after_writing: sample.(written),
    prepared_regard: sample.(regard),
    immediately_before_open: sample.(regard),
    immediately_after_open: sample.(filed),
    persisted_ledger: turn["reciprocalSuccession"]["authoredMarks"],
    head: head["head"],
    prepared_tail: head["tail"],
    filed_head_tail: turn["reciprocalSuccession"]["headTail"],
    source_authored_head: turn["reciprocalSuccession"]["authoredHead"],
    signed_inverse: [b_first.inverse_error, a.inverse_error, b_first.inverse_error],
    mounted_viewpoint: nil,
    browser_reload_of_this_replay: nil
  }
end

phase_31 = probe_phase.(browser["result"], 31)
phase_17 = probe_phase.(browser["independent"], 17)

cell = fn value ->
  text = to_string(value)
  "\"" <> String.replace(text, "\"", "\"\"") <> "\""
end

rows =
  for {scope, old, fresh} <- [
        {"entering-31", archive_rows["first"], browser["result"]["marks"]["marks"]},
        {"entering-17-control", archive_rows["second"], browser["independent"]["marks"]["marks"]}
      ],
      id <- old.order.authored_order do
    n = old.order.count
    mark = Enum.at(fresh, id - 1)

    [
      scope,
      if(id > 1, do: id - 1, else: "ENDPOINT"),
      id,
      if(id < n, do: id + 1, else: "ENDPOINT"),
      "TURN 1 / predecessor TURN 0",
      old.originating_native_face,
      old.geometry["A"]["registration"],
      "same ordinal; 1→#{n} and #{n}→1 read without a new issue",
      cond do
        id == 1 -> "first authored slot; whole Road Head separately registered"
        id == n -> "last authored slot; whole Road Tail separately registered"
        true -> "interior authored slot; no per-address Head/Tail position"
      end,
      "NIL — six spatial samples are Road-level only",
      "NIL — authored transverse position/hand unbound",
      mark["mark"],
      mark["identity"]
    ]
  end

header =
  ~w(archive previous address next phase native_origin_face road_registration reciprocal_read endpoint_relation
            world_xyz signed_letter_frame fresh_browser_mark fresh_browser_mark_identity)

File.write!(csv_path, Enum.map_join([header | rows], "\n", &Enum.map_join(&1, ",", cell)) <> "\n")

result = %{
  executable_for_fresh_probe: "057a98376de25379ea069bb8c4c61104d2e2f288",
  archive_build: "55581d3d99ee0bb2af50c1f8e9b81a6832925054",
  table: %{
    diameter: diameter,
    reverse: reversed,
    native_support_reference: support,
    fixed_crossing_footing: footing,
    appearance_and_displaced_controls: diagnostic,
    neutral_vanishing: neutral_vp,
    prepared_two_side_vanishing_views: views,
    table_facing_vanishing_views: table_views,
    fixed_length_out_by_appearance: constant_extent,
    native_two_toward_finished_three: %{
      a: [seat, three],
      b: Enum.map([seat, three], &point.(&1, "B"))
    },
    table_up_one: %{a: [three, up], b: Enum.map([three, up], &point.(&1, "B"))},
    native_three_four: %{
      three_a: native_three,
      four_a: native_four,
      three_b: point.(native_three, "B"),
      four_b: point.(native_four, "B"),
      forward_a: seven,
      forward_b: vector.(seven, "B"),
      reverse_a: scale(seven, -1),
      reverse_b: vector.(scale(seven, -1), "B"),
      extent: norm(seven),
      appointed_angle: ConjointZero.signed_resolution()
    },
    two_a: two.from.focus,
    three_table_a: three,
    four_a: four.from.focus,
    three_to_four_a: sub(four.from.focus, three),
    four_to_three_a: sub(three, four.from.focus),
    three_to_four_b: vector.(sub(four.from.focus, three), "B"),
    four_to_three_b: vector.(sub(three, four.from.focus), "B"),
    fifth_a: fifth,
    fifth_b: point.(fifth, "B"),
    candidate_five_via_two: two_cut,
    candidate_five_via_four: four_cut,
    established_loaded_territory_join: nil
  },
  original_archive: archive_rows,
  retained_earline_17: %{
    authored: retained["authored"],
    road: retained["ROAD"],
    inverse: retained["same_receipt_return"],
    same_owner_unchanged: retained["same_owner_unchanged"]
  },
  native_phase_replay: %{a31: phase_31, b17: phase_17},
  separate_browser_marks_provenance:
    Map.new([{"a31", browser["result"]}, {"b17", browser["independent"]}], fn {label, record} ->
      {label, Map.take(record["marks"], ~w(revision source road termOrder count))}
    end),
  exact_successor:
    Enum.map(
      successor,
      &Map.take(
        &1,
        ~w(owner_course turn preceding pivot optical_bearing ordered_addresses adjacencies originating_native_face square writing where road_shape signed_purchasing_angle_ab reciprocal_angle_ab material_debit incremental_debit same_file_term_and_budget budget)
      )
    )
}

ordered = fn walk, value ->
  cond do
    is_map(value) ->
      value
      |> Enum.sort_by(fn {key, _} -> to_string(key) end)
      |> Enum.map(fn {key, item} -> {to_string(key), walk.(walk, item)} end)
      |> Jason.OrderedObject.new()

    is_list(value) ->
      Enum.map(value, &walk.(walk, &1))

    true ->
      value
  end
end

File.write!(json_path, Jason.encode!(ordered.(ordered, result), pretty: true) <> "\n")
