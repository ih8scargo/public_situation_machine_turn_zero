# Run from an exact executable checkout with MIX_ENV=test mix run --no-start.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestOnOn,
  AtRestRestep,
  AtRestScene,
  AtRestStorybooking,
  CardMotor,
  CardRelationings,
  FurnishingSurface,
  InauguralComingAboard,
  NinthPerch,
  ResponsiveApproach,
  SeventhStaging,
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
versioned = Code.ensure_loaded?(SeventhStaging) and function_exported?(SeventhStaging, :observation, 2)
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

prior = fixture.paired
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

IO.puts(
  Jason.encode!(%{
    native_observation: versioned,
    stages: staged_rows,
    ninth: perch,
    bar: frame.bar,
    seam: frame.seam
  })
)
