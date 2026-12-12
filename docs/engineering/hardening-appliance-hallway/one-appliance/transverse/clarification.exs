alias PublicSituationMachineTurnZero.Architecture.{
  AtRestGlass,
  CardMotor,
  CardRelationings,
  CardThreshold,
  ClosingFraming,
  Computatorium,
  ConjointDiorama,
  FurnishingSurface,
  HeadTailRegistration,
  OrdinaryFraming,
  ProjectioningManifold,
  ResponsiveApproach,
  TerminalBearinging,
  TransverseRegarding
}

alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

cards = CardMotor.initial()
source = ProjectioningManifold.reliable()
reference = Computatorium.reference()
proposal = FurnishingSurface.ordinary_proposal(cards)
road = FurnishingSurface.road_registration(proposal)
start = ResponsiveApproach.initial()
to_b = &CardRelationings.point(&1, "B")
to_a = &CardRelationings.native_point(&1, "B")
close? = fn a, b -> V.norm(V.sub(a, b)) < 1.0e-12 end

seam = source["seam"]

waistband_sections =
  for id <- ~w(here staging), into: %{} do
    section = source[id]
    [a, b, c, d] = section["corners"]
    4 = section["extent"]
    true = Enum.zip_with(seam, [a, b], close?) |> Enum.all?()
    true = abs(V.norm(V.sub(c, b)) - 4) < 1.0e-12
    true = abs(V.norm(V.sub(d, a)) - 4) < 1.0e-12
    b_origin = to_b.(section["center"])

    {id,
     %{
       a: section,
       b: %{
         center: b_origin,
         corners: Enum.map(section["corners"], to_b),
         basis: Enum.map(section["basis"], &V.sub(to_b.(V.add(section["center"], &1)), b_origin))
       }
     }}
  end

^start = ResponsiveApproach.command(start, "bar-regarding", %{"station" => "6"})
^start = ResponsiveApproach.command(start, "curvature-lock", %{"reference" => "both"})
^start = ResponsiveApproach.command(start, "curvature-lock", %{"reference" => "UP"})

locks =
  for name <- ~w(from toward), station <- [-5, 0, 5] do
    state = start |> ResponsiveApproach.command("curvature-lock", %{"reference" => name})

    state =
      ResponsiveApproach.command(state, "bar-regarding", %{
        "station" => Integer.to_string(station)
      })

    a = TransverseRegarding.locked_curve(reference, state, proposal, "A")
    b = TransverseRegarding.locked_curve(reference, state, proposal, "B")
    comparison = TransverseRegarding.read(reference, state, proposal, "A")
    %{"OUT" => "held", "UP" => "held", "ACROSS" => "free"} = comparison["lockings"]
    true = Enum.reverse(a.approaching) == a.returning
    true = Enum.reverse(b.approaching) == b.returning
    true = Enum.zip_with(a.approaching, b.approaching, &close?.(&1, to_a.(&2))) |> Enum.all?()
    held_endpoint = if name == "from", do: hd(a.approaching), else: List.last(a.approaching)
    true = close?.(held_endpoint, a.held)
    true = abs(a.road.unscrolled + a.road.re_rolled - a.road.source_length) < 1.0e-12
    inverse = TransverseRegarding.move_section(reference, state, source["here"]["corners"])
    true = Enum.zip_with(inverse.inverse, source["here"]["corners"], close?) |> Enum.all?()

    %{
      reference: name,
      station: station,
      a: a,
      b: b,
      grip: comparison["grip"],
      section_inverse: inverse.inverse
    }
  end

floor_and_ceiling = ConjointDiorama.framing([], "A")
floor = floor_and_ceiling.floor
ceiling = floor_and_ceiling.ceiling
prepared = %{"floor" => floor, "ceiling" => ceiling, "standing" => "prepared"}
admitted = %{prepared | "standing" => "acquired"}
offset = %{admitted | "floor" => V.add(floor, [0.01, 0, 0])}
synthetic = fn record -> [%{"index" => 1, "wholeFraming" => record}] end

^floor_and_ceiling = ConjointDiorama.framing(synthetic.(prepared), "A")
^floor_and_ceiling = ConjointDiorama.framing(synthetic.(offset), "A")
a_successor = ConjointDiorama.framing(synthetic.(admitted), "A")
b_successor = ConjointDiorama.framing(synthetic.(admitted), "B")
true = close?.(a_successor.floor, ceiling)
true = close?.(a_successor.floor, to_a.(b_successor.floor))
true = close?.(a_successor.ceiling, to_a.(b_successor.ceiling))
true = close?.(floor_and_ceiling.camera, a_successor.camera)

[_, previous, succeeding, _] = offices = ClosingFraming.offices()
true = close?.(previous.a.center, succeeding.a.center)
true = close?.(V.add(previous.a.normal, succeeding.a.normal), [0, 0, 0])
true = close?.(V.add(previous.b.normal, succeeding.b.normal), [0, 0, 0])
false = ClosingFraming.read("A")["source"]["actualAcquired"]
nil = ClosingFraming.read("A")["source"]["receipt"]
{:error, native_guard} = OrdinaryFraming.admit(cards, "whole")
nil = TerminalBearinging.read(cards)

glass = AtRestGlass.read(cards)
author_origin = glass.glass.head
author_basis = glass.glass.basis
author_origin_b = to_b.(author_origin)
author_basis_b = Enum.map(author_basis, &V.sub(to_b.(V.add(author_origin, &1)), author_origin_b))

glass_addresses =
  for address <- glass.addresses do
    [u, v] = address.address
    source_uv = [u, v, 0]
    true = close?.(source_uv, CardThreshold.chart(address.glass, author_origin, author_basis))

    true =
      close?.(source_uv, CardThreshold.chart(address.b.glass, author_origin_b, author_basis_b))

    true = close?.(address.glass, to_a.(address.b.glass))
    false = address.physical

    Map.take(address, [
      :label,
      :address,
      :one,
      :glass,
      :b,
      :two,
      :reverse,
      :computational,
      :physical,
      :stock_hit
    ])
  end

[true, true, false, false] = Enum.map(glass_addresses, & &1.computational)
prepared_head_tail = HeadTailRegistration.read(proposal, road, nil)

result = %{
  wall_succession: %{
    appointed_offices: offices,
    starting_frame: floor_and_ceiling,
    next_a: a_successor,
    next_b: b_successor,
    prepared_and_shifted_refused: true,
    same_world_camera_fixture: a_successor.camera,
    authenticated_guard: native_guard,
    receipt: nil,
    actual_acquired: false
  },
  waistbands: waistband_sections,
  lockings: %{projection: %{OUT: "held", UP: "held", ACROSS: "free"}, endpoint_samples: locks},
  glass: %{
    stock: glass.glass.bounds,
    native_author_frame: %{A: [author_origin, author_basis], B: [author_origin_b, author_basis_b]},
    relay: glass_addresses
  },
  road: Map.take(road, ~w(identity interval developed chord fromFrame receivingFrame)),
  prepared_head_tail: Map.take(prepared_head_tail, ~w(head tail receiving)),
  actual_terminal_transport: nil
}

IO.puts(Jason.encode!(result))
