alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene,
  AtRestStorybooking,
  AtRestTableGauge,
  CardMotor,
  CardRelationings,
  ResponsiveApproach,
  SameMaterialCourse,
  SameMaterialSource,
  SituatedCamera,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: Vector

# Reuse the authored TURN 2, including its real matching custody and earlier TURN.
{fixture, 0} =
  System.cmd("git", [
    "show",
    "bb85f4b1b014d3bde7e9f154e06908aa479ba677:docs/engineering/hardening-appliance-hallway/bill-cr092/storybooking-witness.exs"
  ])

{_, fixture_binding} = Code.eval_string(fixture, [], file: "CR-092 pinned witness")
cards = Keyword.fetch!(fixture_binding, :cards)
current = Keyword.fetch!(fixture_binding, :current)
holding = Keyword.fetch!(fixture_binding, :holding)
binding = Keyword.fetch!(fixture_binding, :binding)
measure = fn a, b -> Vector.norm(Vector.sub(a, b)) end
close = fn a, b -> measure.(a, b) < 1.0e-9 end

sweep = fn state, delta ->
  ResponsiveApproach.command(state, "roundabout", %{"delta" => delta})
end

room = ResponsiveApproach.command(ResponsiveApproach.initial(), "arrive", %{"id" => "ROOMING/01"})
baseline = sweep.(room, 0)
left = sweep.(baseline, -24)
right = sweep.(baseline, 24)
true = sweep.(left, 24) == baseline
true = sweep.(right, -24) == baseline
true = sweep.(baseline, 91) == baseline
true = sweep.(baseline, -91) == baseline
true = ResponsiveApproach.command(baseline, "point", %{"x" => 601, "y" => 300}) == baseline
true = ResponsiveApproach.command(baseline, "point", %{"x" => 300, "y" => -1}) == baseline
returned = ResponsiveApproach.command(right, "return", %{})
true = returned == ResponsiveApproach.initial()

{:ok, seventh} = AtRestStorybooking.replay(current)
%{binding: ^binding, marks: [mark | _]} = SameMaterialSource.read(cards)
nil = SameMaterialCourse.read(cards, "A", "foreign", 1)
nil = SameMaterialCourse.read(cards, "A", binding.token, 0)

nil =
  SameMaterialCourse.selected_faces(
    cards,
    %{current | "aperture" => "ROOMING/01/01"},
    binding.term,
    1,
    1
  )

nil = SameMaterialCourse.selected_faces(cards, current, "foreign TERM", 1, 1)
nil = SameMaterialSource.read(put_in(cards, ["piece", "id"], "foreign material"))
:unavailable = AtRestStorybooking.replay(put_in(current, ["deformation", "fraction"], -1))

:unavailable =
  AtRestStorybooking.replay(
    put_in(current, ["deformation", "carried"], current["plane"]["corners"])
  )

# Signed distances to the surveyed ROOMING triangle, positive on its interior.
edge_distance = fn [ax, _, az], [bx, _, bz], [x, _, z] ->
  ((bx - ax) * (z - az) - (bz - az) * (x - ax)) /
    :math.sqrt((bx - ax) ** 2 + (bz - az) ** 2)
end

[a_vertex, b_vertex, interior, _] = perimeter = ResponsiveApproach.perimeter(room)
orientation = edge_distance.(a_vertex, b_vertex, interior)
side = if orientation > 0, do: 1, else: -1

reads =
  for pose <- [left, baseline, right] do
    with_pose = put_in(cards, ["native", "A"], pose)
    ^current = TheatreStanding.current_turn(with_pose)
    %{binding: scoped, marks: [^mark | _]} = SameMaterialSource.read(with_pose)
    nil = SameMaterialCourse.read(with_pose, "A", binding.token, 1)
    true = Map.delete(scoped, :token) == Map.delete(binding, :token)
    a = SameMaterialCourse.read(with_pose, "A", scoped.token, 1)
    b = SameMaterialCourse.read(with_pose, "B", scoped.token, 1)
    true = a.binding == b.binding and a.binding == scoped
    true = a.occurrence == b.occurrence and a.occurrence.identity == mark["identity"]
    true = a.seventh == b.seventh and a.seventh == current["deformation"]
    true = close.(CardRelationings.point(a.pointer.cob, "B"), b.pointer.cob)
    true = close.(CardRelationings.point(a.pointer.tip, "B"), b.pointer.tip)
    true = close.(CardRelationings.native_point(b.pointer.tip, "B"), a.pointer.tip)
    true = abs(measure.(a.pointer.cob, a.pointer.tip) - 0.5) < 1.0e-9
    true = abs(apply(measure, a.pointer.segment) - 0.01) < 1.0e-9
    true = a.pointer.inverse < 1.0e-9 and b.pointer.inverse < 1.0e-9
    nil = a.pinning
    nil = b.sleeve

    edge_distances =
      for [from, toward] <- Enum.chunk_every(perimeter, 2, 1, :discard) do
        side * edge_distance.(from, toward, a.pointer.tip)
      end

    %{
      yaw: pose.yaw,
      rooming_triangle_margin: Enum.min(edge_distances),
      a: [a.pointer.cob, a.pointer.tip],
      b: [b.pointer.cob, b.pointer.tip],
      pin_gap: a.pointer.pin_distance,
      inverse: max(a.pointer.inverse, b.pointer.inverse)
    }
  end

[negative, zero, positive] = reads
true = Enum.all?(reads, &(&1.rooming_triangle_margin < -0.48))
true = measure.(hd(negative.a), hd(zero.a)) > 1.0e-6
true = measure.(hd(positive.a), hd(zero.a)) > 1.0e-6
true = measure.(hd(negative.a), hd(positive.a)) > 1.0e-6
baseline_cards = put_in(cards, ["native", "A"], baseline)
reverse_cards = put_in(cards, ["native", "A"], sweep.(right, -24))
true = SameMaterialSource.read(baseline_cards) == SameMaterialSource.read(reverse_cards)
^current = TheatreStanding.current_turn(put_in(cards, ["native", "A"], returned))

card_reads =
  for ordinal <- 0..9, side <- ["A", "B"] do
    frame = CardMotor.view(%{cards | "ordinal" => ordinal}, side)
    %{upon: from, toward: tip} = frame.cob
    true = abs(measure.(from, tip) - 0.5) < 1.0e-9
    ^current = TheatreStanding.current_turn(frame.state)
    %{from: from, tip: tip}
  end

original_view = CardMotor.view(cards, "A")
{:ok, regarded} = CardMotor.command(cards, :ft, "regard", %{"delta" => 24})
{:error, _} = CardMotor.command(cards, :ft, "regard", %{"delta" => 91})
{:ok, restored_regard} = CardMotor.command(regarded, :ft, "regard", %{"delta" => -24})
regarded_view = CardMotor.view(regarded, "A")
restored_view = CardMotor.view(restored_regard, "A")
true = original_view.cob == regarded_view.cob and original_view.cob == restored_view.cob
true = original_view.regarding.bearing != regarded_view.regarding.bearing
true = original_view.regarding.bearing == restored_view.regarding.bearing
%{"consequential" => false} = hd(regarded["events"])
^current = TheatreStanding.current_turn(restored_regard)
true = SameMaterialSource.read(cards) == SameMaterialSource.read(restored_regard)

sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
reference = SituatedCamera.tamping_reference(cards, sources, holding)
{:ok, "tamp"} = SituatedCamera.tamping_step(reference, "square", "away")
{:ok, "square"} = SituatedCamera.tamping_step(reference, "tamp", "toward")
{:error, _} = SituatedCamera.tamping_step(reference, "square", "toward")
{:error, _} = SituatedCamera.tamping_step(reference, "tamp", "away")
square = SituatedCamera.tamping_comparison(reference, "square", "A")
tamp_a = SituatedCamera.tamping_comparison(reference, "tamp", "A")
tamp_b = SituatedCamera.tamping_comparison(reference, "tamp", "B")
true = abs(tamp_a.interval.extent - 1.0) < 1.0e-9
true = close.(CardRelationings.native_point(tamp_b.center, "B"), tamp_a.center)
true = square.center == square.native_center

IO.puts(
  Jason.encode!(
    %{
      pointer: reads,
      purchase_displacement: Enum.map([negative, positive], &measure.(hd(&1.a), hd(zero.a))),
      gauge: AtRestTableGauge.signed_half(),
      card_read_count: length(card_reads),
      first_pair: Enum.take(card_reads, 2),
      tenth_pair: Enum.take(card_reads, -2),
      tamping: %{
        a: tamp_a.interval,
        axis_a: tamp_a.axis,
        axis_b: tamp_b.axis,
        inverse: tamp_b.inverse_residual
      },
      retained: %{
        source: binding.file,
        term: binding.term,
        material: binding.material,
        turn: binding.turn,
        pocket: binding.pocket,
        order: binding.reservation.digest,
        occurrence: mark["identity"],
        road: binding.road["registration"],
        phase: AtRestStorybooking.phase(current),
        seventh: seventh
      }
    },
    pretty: true
  )
)
