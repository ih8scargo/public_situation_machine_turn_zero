# Run from an exact executable checkout with MIX_ENV=test mix run --no-start.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestOnOn,
  AtRestRestep,
  AtRestScene,
  AtRestStorybooking,
  CardMotor,
  CardRelationings,
  Computatorium,
  FurnishingSurface,
  InauguralComingAboard,
  NinthPerch,
  ResponsiveApproach,
  SeventhStaging,
  SituatedCamera,
  TheatreStanding,
  TransverseRegarding
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

{:defmodule, _, [_, [do: {:__block__, _, forms}]]} =
  "test/cr143_framing_test.exs" |> File.read!() |> Code.string_to_quoted!()

{:setup_all, _, [[do: setup]]} = Enum.find(forms, &match?({:setup_all, _, _}, &1))
{fixture, _} = Code.eval_quoted(setup, [], __ENV__)

command = fn cards, operation, data ->
  CardMotor.command(cards, :ft, operation, Map.put_new(data, "holding", "test"))
end

turn = &TheatreStanding.current_turn/1
succession = &Map.fetch!(turn.(&1), "reciprocalSuccession")

versioned =
  Code.ensure_loaded?(SeventhStaging) and function_exported?(SeventhStaging, :observation, 2)

observe = fn cards, owner -> apply(SeventhStaging, :observation, [cards, owner]) end

perch = NinthPerch.reciprocal_regard().from
frame = FurnishingSurface.geometry(0)
reference = %{seam: frame.seam, bar: frame.bar}
true = norm(sub(perch, [1.97, 3.91, -1])) < 1.0e-12
true = norm(sub(List.first(frame.seam), [1, 1.10, -1])) < 1.0e-12
true = norm(sub(List.last(frame.seam), [5, 1.10, -1])) < 1.0e-12
true = norm(sub(List.first(frame.bar), [1.8, 1.10, -1])) < 1.0e-12
true = norm(sub(List.last(frame.bar), [4.2, 1.10, -1])) < 1.0e-12
nil = AtRestOnOn.instrument(fixture.sources).bar.what_for.mounting

inscriptions = Map.new(Computatorium.registration().inscriptions, &{&1.id, &1.points})
[seat, junction] = inscriptions["half-here"]
[^junction, across] = inscriptions["half-across"]
true = sub(junction, seat) == [0, 0, -0.5]
true = sub(across, junction) == [0.5, 0, 0]

{:ok, prior} = command.(fixture.paired, "appoint_needle_from", %{"preceding" => 2})
true = turn.(prior) == turn.(fixture.paired)
appointed = prior["needle_from"]
initial = ResponsiveApproach.restore(prior["native"]["A"])
nil = SeventhStaging.current(prior)
2 = turn.(prior)["index"]

staged_rows =
  for station <- [-1, 1] do
    pose =
      ResponsiveApproach.command(initial, "bar-regarding", %{"station" => to_string(station)})

    facing = %{pose | bar_scan: -station}
    elected = SeventhStaging.token(prior, pose)
    args = %{"token" => elected, "regarding" => pose}
    {:error, _} = command.(prior, "stage_seventh", Map.put(args, "holding", "foreign"))
    {:error, _} = command.(prior, "stage_seventh", Map.put(args, "regarding", facing))
    {:error, _} = CardMotor.command(prior, :tf, "stage_seventh", Map.put(args, "holding", "test"))
    {:ok, staged} = command.(prior, "stage_seventh", args)
    stage = SeventhStaging.current(staged)
    id = SeventhStaging.id(stage)
    ^station = stage["station"]
    0.2 = stage["fraction"]
    true = stage["foldDegrees"] == station * 9
    true = turn.(prior) == turn.(staged)
    true = prior["piece"] == staged["piece"]
    true = stage["inherited"]["material"] == succession.(prior)["material"]
    0 = AtRestStorybooking.phase(turn.(staged)).carried

    a = get_in(stage, ~w(readings A seam))
    b = get_in(stage, ~w(readings B seam))
    1 = get_in(a, ~w(nativeFold distinctContacts))
    1 = get_in(b, ~w(nativeFold distinctContacts))
    a_contact = hd(get_in(a, ~w(nativeFold contacts)))
    b_contact = hd(get_in(b, ~w(nativeFold contacts)))
    true = CardRelationings.point(a_contact.point, "B") == b_contact.point
    residual = a["prospectiveNearest"].residual
    true = residual > 0
    true = residual == b["prospectiveNearest"].residual

    moved = TransverseRegarding.move_section(reference, pose, frame.bar)

    true =
      Enum.zip(moved.inverse, frame.bar) |> Enum.all?(fn {p, q} -> norm(sub(p, q)) < 1.0e-12 end)

    {:ok, declined} = command.(staged, "release_seventh", %{"staging" => id})
    nil = SeventhStaging.current(declined)
    true = turn.(prior) == turn.(declined)

    draft = fixture.draft.(staged, "THIRD · paired station native witness", 2)
    proposal = FurnishingSurface.ordinary_proposal(draft, pose.yaw)

    data = %{
      "token" => FurnishingSurface.token(draft, proposal),
      "bearing" => pose.yaw,
      "regarding" => pose
    }

    {:error, _} = command.(draft, "surface_open", data)
    {:error, _} = command.(draft, "surface_open", Map.put(data, "staging", "0"))
    data = Map.put(data, "staging", id)
    {:ok, accepted} = command.(draft, "surface_open", data)
    {:error, _} = command.(accepted, "surface_open", data)
    nil = SeventhStaging.current(accepted)
    3 = turn.(accepted)["index"]
    ^stage = SeventhStaging.acquired(accepted)["staged"]
    0 = AtRestStorybooking.phase(turn.(accepted)).carried
    nil = SeventhStaging.acquired(accepted)["sound"]
    older = succession.(prior)
    newer = succession.(accepted)
    true = older["authoredHead"] != newer["authoredHead"]
    true = older["headTail"]["tail"] == newer["headTail"]["tail"]
    true = older["headTail"]["carrier"] == newer["headTail"]["carrier"]
    true = older["pinning"] == newer["pinning"]
    ^appointed = newer["needleFrom"]["appointment"]

    if Code.ensure_loaded?(PublicSituationMachineTurnZero.Architecture.SameNeedleAssembly) do
      for chart <- ~w(A B) do
        reference = SituatedCamera.tamping_reference(accepted, fixture.sources, "test")
        section = SituatedCamera.tamping_comparison(reference, "square", chart).material_section
        assembly = section.seventh_assembly
        true = assembly.needle["occasion"] == newer["needleFrom"]["occasion"]
        %{filed: %{fraction: 0.2, station: ^station}, carried_fraction: 0} = assembly.stage
        0 = assembly.seam["distinctContacts"]
        0 = assembly.bar["distinctContacts"]
        [%{extent: "segment endpoint"}] = assembly.ordered_opening
        true = Enum.all?(assembly.issued, fn {_office, value} -> is_nil(value) end)
      end
    end

    if versioned do
      %{turn: 2, prepared: %{station: ^station, fraction: 0.2}, filed: nil, carried_fraction: 0} =
        observe.(staged, "test")

      %{turn: 3, prepared: nil, filed: %{station: ^station, fraction: 0.2}, carried_fraction: 0} =
        filed = observe.(accepted, "test")

      ^filed = observe.(Jason.decode!(Jason.encode!(accepted)), "test")
      nil = observe.(accepted, "foreign")
      nil = Map.get(AtRestRestep.read(accepted, "foreign", nil), :seventh_staging)

      altered =
        update_in(
          accepted,
          ["events", Access.at(0), "reading"],
          &Map.delete(&1, "seventhStaging")
        )

      nil = observe.(altered, "test")

      displaced =
        update_in(staged, ["events", Access.at(0), "reading"], &Map.put(&1, "station", -station))

      nil = observe.(displaced, "test")
    end

    %{
      station: station,
      fold: stage["foldDegrees"],
      reference_contact: Map.take(a_contact, ~w(address point)a),
      nearest_residual: residual,
      prepared: stage["fraction"],
      carried: AtRestStorybooking.phase(turn.(accepted)).carried
    }
  end

# A new aperture is a separate elected continuation of the prior pin and Needle.
opening_draft = fixture.draft.(prior, "THIRD · elective new aperture", 2)

{:ok, new_placement} =
  command.(opening_draft, "ordinary_regarding", %{
    "occasion" => FurnishingSurface.ordinary_occasion(opening_draft),
    "action" => "point",
    "along" => 0,
    "address" => [0.125, -0.25],
    "pivot" => 9
  })

true = turn.(new_placement) == turn.(prior)
proposal = FurnishingSurface.ordinary_proposal(new_placement)

{:ok, new_aperture} =
  command.(new_placement, "surface_open", %{
    "token" => FurnishingSurface.token(new_placement, proposal)
  })

%{"index" => 3, "succession" => %{"office" => "new-aperture"}} = turn.(new_aperture)
true = turn.(new_aperture)["plane"] != turn.(prior)["plane"]
new_receipt = succession.(new_aperture)
^appointed = new_receipt["needleFrom"]["appointment"]
true = new_receipt["pinning"] == succession.(prior)["headTail"]["tail"]["point"]

IO.puts(
  Jason.encode!(%{
    native_observation: versioned,
    stages: staged_rows,
    ninth: perch,
    bar: frame.bar,
    seam: frame.seam,
    halves: [seat, junction, across]
  })
)

# When supplied, replay the exact published six-TURN independent inverse fixture.
case System.argv() do
  [prior_path] ->
    alias PublicSituationMachineTurnZero.Architecture.AcquiredTail
    {_, earlier} = Code.eval_file(prior_path)
    held = Keyword.fetch!(earlier, :sixth)
    sources = Keyword.fetch!(earlier, :sources)
    current = turn.(held)
    signed = succession.(held)
    holding = current["ship"]
    true = AcquiredTail.valid?(held, current)

    read = fn cards, selected_holding, side ->
      cards
      |> SituatedCamera.tamping_reference(sources, selected_holding)
      |> SituatedCamera.tamping_comparison("square", side)
      |> Map.fetch!(:material_section)
    end

    a = read.(held, holding, "A")
    b = read.(held, holding, "B")
    nil = read.(held, "foreign", "A")
    nil = read.(held, "foreign", "B")

    if Map.has_key?(a.table_projection, :ordinary) do
      table = a.table_projection.ordinary
      table_b = b.table_projection.ordinary
      true = table.source == table_b.source
      true = table.filed_pivot == table.prospective.pivot
      true = CardRelationings.point(table.filed_pivot, "B") == table_b.filed_pivot

      pose = ResponsiveApproach.restore(held["native"]["A"])
      tipped = ResponsiveApproach.command(pose, "tip-table", %{"delta" => 12})
      leaned = put_in(held, ["native", "A"], tipped)
      new_table = read.(leaned, holding, "A").table_projection.ordinary
      true = new_table.filed_rim == table.filed_rim
      true = new_table.prospective.rim != table.prospective.rim
      true = current == turn.(leaned)
      true = held["piece"] == leaned["piece"]

      borrowed = put_in(held, ["piece", "ordinaryTable", "tableSource", "entry"], "foreign")

      case read.(borrowed, holding, "A") do
        nil -> :ok
        section -> nil = section.table_projection.ordinary
      end
    end

    if Map.has_key?(a, :seventh_assembly) do
      assembly = a.seventh_assembly
      reciprocal = b.seventh_assembly
      true = assembly.material == Map.take(signed, ~w(turn material revision))
      true = assembly.material == reciprocal.material
      true = assembly.second_yt_reference == a.second_yt_reference
      true = reciprocal.second_yt_reference == b.second_yt_reference
      true = assembly.road == reciprocal.road
      signed_needle = Keyword.fetch!(earlier, :third)
      needle_a = read.(signed_needle, holding, "A").seventh_assembly
      needle_b = read.(signed_needle, holding, "B").seventh_assembly
      true = is_integer(needle_a.needle["occasion"])
      true = needle_a.needle["occasion"] == needle_b.needle["occasion"]
      true = needle_a.needle["source"] == needle_b.needle["source"]

      true =
        Enum.map(needle_a.needle["shaft"], &CardRelationings.point(&1, "B")) ==
          needle_b.needle["shaft"]

      true = Enum.all?(needle_a.issued, fn {_office, value} -> is_nil(value) end)

      for side <- [assembly, reciprocal] do
        0 = side.seam["distinctContacts"]
        0 = side.bar["distinctContacts"]
        true = Enum.all?(side.issued, fn {_office, value} -> is_nil(value) end)
        [%{extent: "segment endpoint"}] = side.ordered_opening
      end

      true =
        abs(assembly.seam["nearest"].residual - reciprocal.seam["nearest"].residual) < 1.0e-12

      true = abs(assembly.bar["nearest"].residual - reciprocal.bar["nearest"].residual) < 1.0e-12

      replaced =
        update_in(
          signed_needle,
          ["traversaling_purchase", "turns", Access.at(-1)],
          &put_in(&1, ["reciprocalSuccession", "needleFrom", "source"], %{"id" => "foreign"})
        )

      nil = read.(replaced, holding, "A")
      nil = read.(replaced, holding, "B")

      IO.puts(
        Jason.encode!(%{
          material_turn: a.turn,
          bar_residual: assembly.bar["nearest"].residual,
          seam_residual: assembly.seam["nearest"].residual,
          opening: assembly.ordered_opening,
          issued: assembly.issued,
          appointed_needle_turn: needle_a.material["turn"],
          appointed_needle_seam_residual: needle_a.seam["nearest"].residual,
          appointed_needle_bar_residual: needle_a.bar["nearest"].residual,
          appointed_needle_opening: needle_a.ordered_opening
        })
      )
    end

  [] ->
    :ok
end
