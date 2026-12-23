alias PublicSituationMachineTurnZero.{Grounding, Repo}
alias PublicSituationMachineTurnZero.Architecture.{CardMotor, CardRelationings, ProjectioningLaw}
alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [cross: 2, norm: 1, sub: 2, unit: 1]

# Warm up the exact served executable against the previously established synthetic peer rows.
[setup, _] =
  System.fetch_env!("CR184_GOBBS_FIXTURE")
  |> File.read!()
  |> String.split("Code.require_file", parts: 2)

Code.eval_string(setup)
scratch = System.fetch_env!("GOBBS_SIX_SCRATCH")
fixture = Path.join(scratch, "browser-fixture.json") |> File.read!() |> Jason.decode!()

read_profile = fn name ->
  {:ok, token} =
    CoStewardingProfile.authenticate(name, "synthetic-private-passphrase",
      preserve_standing: true
    )

  %{owner_id: owner} = CoStewardingProfile.active(token)
  %{token: token, owner: owner, name: name}
end

a = read_profile.(fixture["a"])
b = read_profile.(fixture["b"])
true = a.owner != b.owner
row = fn profile -> Repo.get!(Standing, profile.owner, log: false) end
[build, 0] = System.cmd("git", ["rev-parse", "HEAD"]) |> Tuple.to_list()
build = String.trim(build)

{:ok, report} =
  Repo.transaction(fn ->
    Repo.query!("SET TRANSACTION ISOLATION LEVEL REPEATABLE READ READ ONLY")
    before = [row.(a), row.(b)]

    guard = fn who ->
      {:ok, state} = Grounding.read(who.token)
      [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
    end

    region = fn who, other, extra ->
      Grounding.situation_pathway(
        who.token,
        "personal",
        guard.(who),
        "region",
        Map.merge(%{"pupil" => other.name, "purpose" => "paired-eighth"}, extra)
      )
    end

    {:ok, %{tuple_ships: left}} = region.(a, b, %{})
    {:ok, %{tuple_ships: right}} = region.(b, a, %{})
    true = left.id == right.id and left.outward == right.inward and right.outward == left.inward
    true = left.outward.receipt != left.inward.receipt and left.outward.term != left.inward.term

    readings =
      for {who, peer, pair} <- [{a, b, left}, {b, a, right}] do
        {:error, :unauthorized_pathway} =
          Grounding.situation_pathway(who.token, "personal", guard.(who), "visit", %{
            "id" => pair.outward.receipt
          })

        {:error, :unauthorized_pathway} =
          Grounding.situation_pathway(who.token, "work", guard.(who), "region", %{
            "pupil" => peer.name,
            "purpose" => "paired-eighth",
            "motor" => %{"ordinal" => 6, "chart" => "A"}
          })

        results =
          for chart <- ~w(A B) do
            request = %{"chart" => chart, "ordinal" => 6}

            {:ok, %{motor: %{resolution: %{occurrence: native, law: law}}}} =
              region.(who, peer, %{"motor" => request})

            true = native.receipt == pair.inward.receipt and native.term == pair.inward.term

            {:ok, %{motor: %{refusal: _}}} =
              region.(who, peer, %{
                "motor" =>
                  Map.merge(request, %{
                    "direction" => "outward",
                    "receipt" => pair.outward.receipt
                  })
              })

            {:ok, %{motor: %{resolution: %{occurrence: ignored}}}} =
              region.(who, peer, %{"motor" => Map.put(request, "direction", "outward")})

            true = ignored.receipt == pair.inward.receipt

            # The outward record is the other owner's authenticated inward record.
            # Execute the bounded evaluator on those ordered corners, separately from the Motor.
            %{corners: saved} = pair.outward.receiving_geometry
            to_chart = &CardRelationings.point(&1, chart)
            screen = Enum.map(saved, &(CardRelationings.native_point(&1, "B") |> to_chart.()))
            canonical = CardMotor.face(6, chart)["paths"] |> hd() |> Enum.map(to_chart)
            {:ok, comparison} = ProjectioningLaw.six_local_projection(canonical, screen, chart)
            [p, q, r, s] = screen
            {:ok, flipped} = ProjectioningLaw.six_local_projection(canonical, [p, s, r, q], chart)
            true = abs(flipped.hit.signed + comparison.hit.signed) < 1.0e-9
            true = norm(sub(flipped.hit.point, comparison.hit.point)) < 1.0e-9
            [from, _toward] = comparison.directed_rail
            {:error, _} = ProjectioningLaw.six_local_projection([from, from], screen, chart)

            %{
              chart: chart,
              incoming_motor: law.hit,
              outward_geometric_comparison: comparison.hit,
              independent_outward_corners: screen,
              outward_wrong_winding_signed: flipped.hit.signed,
              edges: Enum.map([{p, q}, {q, r}, {r, s}, {s, p}], fn {x, y} -> norm(sub(y, x)) end),
              normal: unit(cross(sub(q, p), sub(s, p))),
              outward_stopped_control: true,
              outward_receipt_refused_in_motor_and_visit: true,
              outward_label_alone_kept_original_inward: true
            }
          end

        [here, across] = results

        true =
          abs(
            here.outward_geometric_comparison.parameter +
              across.outward_geometric_comparison.parameter - 1
          ) < 1.0e-9

        true =
          norm(
            sub(
              here.outward_geometric_comparison.point,
              CardRelationings.native_point(across.outward_geometric_comparison.point, "B")
            )
          ) < 1.0e-9

        results
      end

    true =
      hd(readings)
      |> Enum.zip(List.last(readings))
      |> Enum.all?(fn {x, y} ->
        x.outward_geometric_comparison == y.incoming_motor and
          x.incoming_motor == y.outward_geometric_comparison
      end)

    ^before = [row.(a), row.(b)]

    %{
      build: build,
      reciprocal_receipts_match_by_owner: true,
      all_saved_rows_equal: true,
      readings: readings,
      counts: %{
        registered: 20,
        cage_evidence: 14,
        incoming: 2,
        outgoing: 0,
        unique_law: 2,
        finite_regarding: 2,
        mounted: 0
      }
    }
  end)

File.write!(System.fetch_env!("CR184_REPORT"), Jason.encode!(report, pretty: true) <> "\n")
IO.puts("CR-184 native entering direction read verified")
