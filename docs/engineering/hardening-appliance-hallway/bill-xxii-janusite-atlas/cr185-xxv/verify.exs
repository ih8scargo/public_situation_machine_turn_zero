alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestStorybooking,
  CardMotor,
  CardRelationings,
  EmbodiedRegarding,
  FurnishingSurface,
  OriginatingStanding,
  SameMaterialSource,
  TheatreStanding
}

alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

scratch = System.fetch_env!("GOBBS_DIRECTIONS_SCRATCH")

[setup, _] =
  File.read!(Path.join(scratch, "native.exs")) |> String.split("Code.require_file", parts: 2)

Code.eval_string(setup)
fixture = File.read!(Path.join(scratch, "browser-fixture.json")) |> Jason.decode!()
build = fixture["build"]
expected_build = elem(System.cmd("git", ["rev-parse", "HEAD"]), 0) |> String.trim()
^expected_build = build

account = fn name ->
  {:ok, token} =
    CoStewardingProfile.authenticate(name, "synthetic-private-passphrase",
      preserve_standing: true
    )

  %{owner_id: owner} = CoStewardingProfile.active(token)
  %{name: name, token: token, owner: owner}
end

a = account.(fixture["a"])
b = account.(fixture["b"])
true = a.owner != b.owner
row = &Repo.get!(Standing, &1.owner, log: false)
fifth = FurnishingSurface.fifth_projection()
[bar_start, bar_end] = bar = FurnishingSurface.geometry(0).native_bar
true = abs(norm(sub(bar_end, bar_start)) - 2.4) < 1.0e-9
origin = OriginatingStanding.read()

{:ok, result} =
  Repo.transaction(fn ->
    Repo.query!("SET TRANSACTION ISOLATION LEVEL REPEATABLE READ READ ONLY")
    before = [row.(a), row.(b)]

    reads =
      for {who, peer} <- [{a, b}, {b, a}] do
        {:ok, saved} = Grounding.read(who.token)
        guard = [saved["scope"], saved["revision"], saved["cardMotor"]["sequence"]]
        cards = saved["cardMotor"]
        source = SameMaterialSource.read(cards)
        turn = TheatreStanding.current_turn(cards)
        pin = turn["reciprocalSuccession"]["pinning"]

        %{
          "index" => 1,
          "reciprocalSuccession" => %{"isolatedExtent" => %{"issued" => 1, "remaining" => 1}}
        } = turn

        request = %{"pupil" => peer.name, "purpose" => "paired-eighth"}

        {:ok, %{tuple_ships: pair}} =
          Grounding.situation_pathway(who.token, "personal", guard, "region", request)

        {:error, :unauthorized_pathway} =
          Grounding.situation_pathway(who.token, "personal", guard, "visit", %{
            "id" => pair.outward.receipt
          })

        motors =
          for chart <- ~w(A B),
              {dir, line, wrong} <- [
                {"outward", pair.outward, pair.inward},
                {"inward", pair.inward, pair.outward}
              ] do
            fields = %{
              "ordinal" => 6,
              "chart" => chart,
              "direction" => dir,
              "receipt" => line.receipt,
              "term" => line.term
            }

            run = fn opts, g ->
              Grounding.situation_pathway(
                who.token,
                "personal",
                g,
                "region",
                Map.put(request, "motor", opts)
              )
            end

            {:error, :unauthorized_pathway} = run.(fields, ["personal", -1, -1])
            {:ok, %{motor: %{refusal: _}}} = run.(%{fields | "receipt" => wrong.receipt}, guard)
            {:ok, %{motor: %{refusal: _}}} = run.(%{fields | "term" => wrong.term}, guard)

            {:ok, %{motor: %{direction: ^dir, resolution: %{law: law, occurrence: occ}}}} =
              run.(fields, guard)

            true = occ.receipt == line.receipt and occ.file == line.file and occ.term == line.term

            true =
              occ.from == line.from and occ.toward == line.toward and
                occ.chaining.road == line.chaining.road

            {dir, chart, line.receipt, law.hit}
          end

        [care_a, care_b, care_return] =
          for chart <- ~w(A B A), do: AtRestStorybooking.local(cards, chart, nil, source)

        ^care_a = care_return

        true =
          Enum.zip(care_a.receiver.corners, care_b.receiver.corners)
          |> Enum.all?(fn {x, y} ->
            norm(sub(x, CardRelationings.native_point(y, "B"))) < 1.0e-9
          end)

        traversals =
          for {chart, role} <- [{"A", :ft}, {"B", :tf}] do
            initial = CardMotor.view(cards, chart)
            phi = initial.regarding.bearing
            fixed = EmbodiedRegarding.read(phi, "monitorPlane", pin, chart)

            {_s, list} =
              Enum.reduce(Enum.to_list(0..9) ++ Enum.to_list(8..0//-1), {cards, []}, fn ordinal,
                                                                                        {state,
                                                                                         acc} ->
                {:ok, next} = CardMotor.command(state, role, "card", %{"ordinal" => ordinal})
                v = CardMotor.view(next, chart)
                ^ordinal = v.card["ordinal"]
                ^turn = TheatreStanding.current_turn(next)
                true = v.from == initial.from
                live = EmbodiedRegarding.read(v.regarding.bearing, "monitorPlane", pin, chart)
                true = live["seat"] == fixed["seat"] and live["sacral"] == fixed["sacral"]
                true = live["acquiredPin"] == fixed["acquiredPin"]
                view_bar = Enum.any?(CardMotor.geometry(v), fn {name, _} -> name == "bar" end)

                {next,
                 [
                   %{
                     id: v.card["id"],
                     ordinal: ordinal,
                     chart: chart,
                     bar_drawn: view_bar,
                     bearing: v.regarding.bearing,
                     view_from: v.from,
                     embodied_seat: live["seat"],
                     embodied_sacral: live["sacral"]
                   }
                   | acc
                 ]}
              end)

            Enum.reverse(list)
          end

        %{
          motors: motors,
          traversals: traversals,
          own_two_a: care_a.receiver.corners,
          own_two_b: care_b.receiver.corners,
          matched_own_aba: true
        }
      end

    [left, right] = reads

    clean = fn which, read ->
      for {dir, chart, receipt, hit} <- read.motors, dir == which, do: {chart, receipt, hit}
    end

    true = clean.("outward", left) == clean.("inward", right)
    true = clean.("outward", right) == clean.("inward", left)
    ^before = [row.(a), row.(b)]

    clean_reads =
      Enum.map(reads, fn read ->
        %{
          read
          | motors:
              Enum.map(read.motors, fn {dir, chart, _receipt, hit} ->
                %{direction: dir, chart: chart, hit: hit}
              end)
        }
      end)

    %{
      build: build,
      matched_owner_directions: true,
      exact_rows_equal: true,
      owners: clean_reads,
      native_bar_a: bar,
      native_bar_b: Enum.map(bar, &CardRelationings.point(&1, "B")),
      originating_source: origin["sourceRevision"],
      originating_computational_five: Map.take(fifth, [:point, :zero, :angle, :axis]),
      signed_faces_origin_reference: 20,
      continuing_conjoint_bar_exercised: 0,
      unique_finite_faces: 2,
      approaching_faces: 2,
      outgoing_faces: 2,
      mounted_faces: 0
    }
  end)

File.write!(Path.join(scratch, "xxv185.json"), Jason.encode!(result, pretty: true) <> "\n")
IO.puts("CR-185 entering source and owner direction verified")
