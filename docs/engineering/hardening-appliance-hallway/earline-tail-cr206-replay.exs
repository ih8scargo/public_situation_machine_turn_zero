# B-first comparison of public registered source data; never starts the application.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestEmbodying,
  AtRestGroundwardIncidence,
  AtRestScene,
  AuthoredMarkAddresses,
  BoundedStageOne,
  CardMotor,
  CardRelationings,
  ProjectioningLaw,
  SameMaterialSource,
  SeventhReference
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

[served_file, head_file, historical_file, cord_file, owner_file, output] = System.argv()
read = fn path -> path |> File.read!() |> Jason.decode!() end
{hex, 0} = System.cmd("git", ["rev-parse", "HEAD"])
"dc5044ae0547c62776f5b7f85ac3801c99f418c5" = build = String.trim(hex)
served = read.(served_file)
public_head = read.(head_file)
owner = read.(owner_file)
historical = read.(historical_file)["machineOverlay"]
road_prior = hd(read.(cord_file)["owners"])["road"]
^build = served["executable"]
"7909b9a5871bb8f10312d5006303f47d8e384923" = public_head["served"]
tol = 1.0e-9
near = fn a, b -> norm(sub(a, b)) < tol end
sign = fn p -> CardRelationings.point(p, "B") end
native = fn p -> CardRelationings.native_point(p, "B") end
points = AtRestScene.read().things |> Map.new(&{&1.id, &1})
crossing = points["projectioning-crossing"]
phase = BoundedStageOne.phase_registration(points)
law = ProjectioningLaw.read(phase)
25 = length(law.catalogue.letters)
%{bar_extents: 26, letter_extents: 25, ordered_signed_measure: nil} = law.extent_correspondence
{:error, [first_law_hold | _] = held_law} = ProjectioningLaw.require_integrated(law)
true = String.contains?(first_law_hold, "26-to-25")

[bar_for, bar_four] = SeventhReference.inscription_references()
bunting = SeventhReference.inscription_ancestry()
25 = bar_for["letters"]
26 = bar_four["letters"]
[_, "N", _] = bar_for["centering"]
[_, "", _] = bar_four["centering"]
[_, "U", _] = bunting["centering"]
bare = fn s -> s["text"] |> String.replace(" ", "") |> String.graphemes() end
numbered = Enum.with_index(bare.(bar_four), 1)

reserve = fn rows, reserved ->
  if rows == numbered and reserved == 17 and Enum.at(rows, 16) == {"U", 17} do
    held = Enum.reject(rows, fn {_, i} -> i == reserved end)
    {:ok, held}
  else
    {:error, :lexical_scope_or_reserved_address}
  end
end

{:ok, complementary} = reserve.(numbered, 17)
true = Enum.map(complementary, &elem(&1, 0)) == bare.(bar_for)
{:error, _} = reserve.(numbered, 13)
{:error, _} = reserve.(Enum.reverse(numbered), 17)
{:error, _} = reserve.(numbered ++ [List.last(numbered)], 17)
glyphs = String.graphemes(bar_four["text"])
"U" = Enum.at(glyphs, 19)
true = bar_for["text"] == Enum.join(List.delete_at(glyphs, 19))

bar = [[1.8, 1.1, -1], [4.2, 1.1, -1]]

measure_miss = fn record, chart ->
  project = &CardRelationings.point(&1, chart)
  [a, b] = Enum.map(bar, project)
  p = project.(record["toe"])
  axis = sub(b, a)
  t = dot(sub(p, a), axis) / dot(axis, axis)
  residual = norm(sub(p, add(a, scale(axis, min(1, max(0, t))))))
  true = t > 1
  true = abs(t - record["barParameter"]) < tol
  true = abs(residual - record["residual"]) < tol
  %{source: record["source"], parameter: t, residual: residual, finite_contact: false}
end

seven =
  for pass <- ~w(one half), into: %{} do
    7 = length(historical[pass])

    {pass,
     Map.new(~w(B A), fn chart ->
       {chart, Enum.map(historical[pass], &measure_miss.(&1, chart))}
     end)}
  end

pairs =
  Enum.zip_with(Enum.slice(numbered, 7, 7), Enum.drop(law.catalogue.letters, 18), fn {glyph,
                                                                                      ordinal},
                                                                                     cage ->
    ^glyph = cage.glyph
    %{bar_lexical: ordinal, cage_lexical: cage.index, glyph: glyph, cage_source: cage.id}
  end)

corner_control =
  Map.new(~w(B A), fn chart ->
    prior = served["geometry"][chart]
    project = &CardRelationings.point(&1, chart)
    ground = Enum.find(CardRelationings.source()["squares"], &(&1["id"] == "grounded-HERE"))

    clip = %{
      chart: chart,
      registration: :public_geometry_only,
      grounded: %{
        center: project.(ground["center"]),
        corners: Enum.map(Enum.take(ground["boundary"], 4), project)
      },
      surface: %{source: prior["far"]["source"], corners: prior["far"]["corners"]}
    }

    args = %{"corner" => 15, "e_source" => "inscription-letter-25"}
    read = AtRestGroundwardIncidence.read(clip, crossing, args)
    face_on = AtRestGroundwardIncidence.read(clip, crossing, Map.put(args, "e_view", "face-on"))
    16 = AtRestGroundwardIncidence.read(clip, crossing, Map.put(args, "corner", 16))

    %{e: nil} =
      AtRestGroundwardIncidence.read(
        clip,
        crossing,
        Map.put(args, "e_source", "inscription-letter-14")
      )

    16 = length(read.choices)
    4 = Enum.count(read.choices, &(&1.near.status == "finite prospective cut"))
    0 = Enum.count(read.choices, &(&1.far.status == "finite prospective cut"))
    true = read.e.paths == face_on.e.paths and read.e.face_on == face_on.e.face_on
    nil = read.e.receipt
    nil = read.e.head_of_string
    nil = read.e.station_binding
    directions = Enum.map(read.e.paths, fn [p, q] -> sub(q, p) end)
    [post | bars] = directions
    true = Enum.all?(bars, &(abs(dot(post, &1)) < tol))
    {:ok, u13} = ProjectioningLaw.workshop_projection(law, chart)
    {chart, %{selected: read.selected, slots: read.choices, e25: read.e, u13: u13}}
  end)

for {b, a} <- Enum.zip(corner_control["B"].slots, corner_control["A"].slots),
    do: true = near.(native.(b.point), a.point)

# Same exact archived native Road, recovered using public provenance. The
# occurrence's settled partition is checked against its own total and prefix.
b_line = public_head["authorized_lines"]["b"]["lines"]["B"]
a_line = public_head["authorized_lines"]["b"]["lines"]["A"]
true = public_head["authorized_lines"]["b"]["row_exact"]
true = public_head["authorized_lines"]["b"]["wrong_owner_refused"]
1 = b_line["turn"]
true = a_line["registration"] == b_line["registration"]
true = a_line["term"] == b_line["term"]
true = a_line["file"] == b_line["file"]
nil = b_line["prior_pin"]
nil = b_line["held_lexical_e"]["binding"]
nil = b_line["held_lexical_e"]["segment_addresses"]
[head, tail] = b_line["head_tail"]
false = near.(head["reference"], tail["reference"])

true =
  Enum.zip_with(a_line["head_tail"], b_line["head_tail"], fn a, b ->
    near.(a["reference"], native.(b["reference"]))
  end)
  |> Enum.all?()

middle =
  Enum.map(public_head["native_current_carry"]["studies"]["b"]["curve"]["corners"], & &1["point"])

archived_b = [road_prior["first"] | Enum.map(middle, sign)] ++ [road_prior["last"]]
true = owner["term_file_registration_exact_across_charts"]
true = owner["before_after_exact"]
true = owner["foreign_and_wrong_holding_refused"]
true = owner["wrong_chart_refused"]
false = owner["compatible_prepared_two"]
1 = owner["acquired_turn"]
fresh_b = owner["b_owner"]["B"]
nil = fresh_b["e14"]["binding"]
nil = fresh_b["e14"]["segment_addresses"]
true = fresh_b["head_tail"] == b_line["head_tail"]
road_b = Enum.map(fresh_b["native_road"], sign)
true = Enum.zip_with(road_b, archived_b, near) |> Enum.all?()
segments = road_b |> Enum.chunk_every(2, 1, :discard) |> Enum.map(fn [p, q] -> sub(q, p) end)
developed = Enum.sum_by(segments, &norm/1)
chord = norm(sub(List.last(road_b), hd(road_b)))
true = abs(developed - road_prior["filed_developed"]) < tol
true = abs(chord - road_prior["reported_chord"]) < tol
true = developed > chord
reverse_b = Enum.reverse(road_b)

reverse_segments =
  reverse_b |> Enum.chunk_every(2, 1, :discard) |> Enum.map(fn [p, q] -> sub(q, p) end)

true =
  Enum.zip_with(segments, Enum.reverse(reverse_segments), fn f, r -> near.(f, scale(r, -1)) end)
  |> Enum.all?()

[0, prefix] = road_prior["prepared_prefix"]
[0, ^prefix] = b_line["prefix"]
[0, ^prefix] = fresh_b["course"]["interval"]
straight = scale(unit(sub(List.last(road_b), hd(road_b))), developed)
true = abs(norm(straight) - developed) < tol

# Independent finite azimuth control in the registered near-opening basis.
[u, v, n] = served["geometry"]["B"]["near"]["basis"]

bearing = fn delta ->
  x = dot(delta, u)
  y = dot(delta, v)

  if norm(delta) < tol or :math.sqrt(x * x + y * y) < tol do
    :undefined
  else
    %{
      azimuth_degrees: :math.atan2(y, x) * 180 / :math.pi(),
      normal_degrees: :math.atan2(dot(delta, n), :math.sqrt(x * x + y * y)) * 180 / :math.pi()
    }
  end
end

:undefined = bearing.([0, 0, 0])
:undefined = bearing.(n)

azimuths =
  Enum.map([0, 15, 30, 45], fn deg ->
    r = deg * :math.pi() / 180
    d = add(scale(u, :math.cos(r)), scale(v, :math.sin(r)))
    a = bearing.(d)
    true = abs(a.azimuth_degrees - deg) < tol
    %{degrees: deg, signed: a}
  end)

[chart_a, chart_b] = Enum.map(~w(A B), &AtRestEmbodying.read(CardMotor.initial()).charts[&1].oag)
true = near.(native.(List.last(chart_b.endpoints)), List.last(chart_a.endpoints))
true = abs(chart_b.length - 0.01) < tol

source = %{
  "descriptor" => %{"id" => "synthetic-file", "revision" => "read-only"},
  "path" => ["synthetic"]
}

region = %{"pocket" => "rooming:pretend/01/pocketing/02"}
marks = AuthoredMarkAddresses.revise("ABC", nil, region, source)
^marks = AuthoredMarkAddresses.revise("ABC", marks, region, source)
plus = AuthoredMarkAddresses.revise("ABCD", marks, region, source)
edit = AuthoredMarkAddresses.revise("ABXC", plus, region, source)
%{extent: 3} = m0 = SameMaterialSource.reserve(marks)
%{extent: 4} = m1 = SameMaterialSource.reserve(plus)
%{extent: 4} = m2 = SameMaterialSource.reserve(edit)
true = m1.extent - m0.extent == 1 and m1.digest != m2.digest
nil = SameMaterialSource.reserve(Map.put(plus, "revision", marks["revision"]))
[first, second | more] = plus["marks"]
duplicate = [%{first | "identity" => second["identity"]}, second | more]
nil = SameMaterialSource.reserve(%{plus | "marks" => duplicate})

result = %{
  build: build,
  owner_authorization_scope:
    "Fresh owner B native acquired Line and independently sourced published predecessor comparison",
  authenticated_b_current: owner,
  references: %{for: bar_for, four: bar_four, bunting: bunting},
  lexical_26: Enum.map(numbered, fn {glyph, address} -> %{glyph: glyph, address: address} end),
  lexical_25:
    Enum.map(complementary, fn {glyph, address} ->
      %{glyph: glyph, four_lexical_address: address}
    end),
  candidate_unused_lexical_address: 17,
  metric_reserve: nil,
  ordered_cages: law.catalogue.letters,
  integrated_refusals: held_law,
  glyph_pairs: pairs,
  historical_held_bar: seven,
  signed_successor: corner_control,
  recorded_line: %{
    turn: 1,
    term_file_registration_equal: true,
    head: head,
    tail: tail,
    prior_pin: nil,
    e14: b_line["held_lexical_e"],
    printed_own_scope: :head_a_public_receipt
  },
  cord: %{
    forward_b: road_b,
    return_b: reverse_b,
    signed_forward_segments: segments,
    signed_return_segments: reverse_segments,
    developed: developed,
    chord: chord,
    scoped_prefix: prefix,
    remaining_developed: developed - prefix,
    straight_uncoiled_displacement: straight,
    physical_balance: nil
  },
  purchasing_angle: %{
    scope: "native near-opening basis, planar 0..45-degree sample, not physical calibration",
    azimuths: azimuths,
    actual_road_incoming: bearing.(hd(segments)),
    actual_road_outgoing_reversal: bearing.(List.last(reverse_segments)),
    coincident_and_normal_only: :undefined
  },
  fixed_out_comparison: %{a: chart_a, b: chart_b},
  mark_checks: %{
    qualified_synthetic_reservation_delta: 1,
    repeat_stable: true,
    equal_count_edit_distinct: true,
    stale_term_refused: true,
    duplicate_occurrence_refused: true,
    physical_airplane_position: nil
  },
  no_new_turn: true
}

File.write!(output, [Jason.encode_to_iodata!(result, pretty: true), "\n"])
