defmodule CR183Successor do
  alias PublicSituationMachineTurnZero.Grounding

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestScene,
    BoundedStageOne,
    CardMotor,
    CardRelationings,
    ProjectioningLaw,
    ProjectioningManifold,
    TheatreStanding,
    VolumetricStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, norm: 1, scale: 2, sub: 2]

  def authenticate(profile) do
    {:ok, token} =
      CoStewardingProfile.authenticate(
        profile.name,
        "synthetic-private-passphrase",
        preserve_standing: true
      )

    %{profile | token: token}
  end

  def inspect_pair(profile, peer, vars) do
    motor = Keyword.fetch!(vars, :motor)
    pathway = Keyword.fetch!(vars, :pathway)
    cards = Keyword.fetch!(vars, :cards)
    row = Keyword.fetch!(vars, :row)
    holding = Keyword.fetch!(vars, :holding)
    before = {row.(profile), row.(peer)}
    original = cards.(profile)
    %{"index" => 1, "reciprocalSuccession" => occurrence} = TheatreStanding.current_turn(original)
    %{"issued" => 1, "remaining" => 1} = occurrence["isolatedExtent"]

    {:ok, %{tuple_ships: pair}} =
      pathway.(profile, "region", %{"pupil" => peer.name, "purpose" => "paired-eighth"})

    {:ok, %{receipts: [saved]}} = pathway.(profile, "read", %{})
    true = saved["id"] == pair.inward.receipt
    {:ok, visit} = pathway.(profile, "visit", %{"id" => saved["id"]})
    true = pair.inward.receiving_geometry.corners == visit.receiver.corners
    true = pair.inward.term == visit.term
    true = pair.inward.chaining.road == visit.road

    refusal = "This Card still needs its own appointed local receiver and Law."

    attempts =
      for chart <- ~w(A B), ordinal <- 0..9 do
        {:ok, %{motor: view}} = motor.(profile, peer, chart, ordinal, %{"receipt" => saved["id"]})
        expected = CardMotor.face(ordinal, chart)
        true = view.card["id"] == expected["id"]
        true = view.card["office"] == expected["office"]
        true = view.relation == pair.id

        case view.resolution do
          %{refusal: ^refusal} ->
            true = ordinal != 6
            %{chart: chart, card: view.card["id"], ordinal: ordinal, scope: "refused"}

          %{law: law, occurrence: bound, finite_receiver: screen} ->
            6 = ordinal
            ^holding = bound.holding
            true = bound.file == saved["file"] and bound.receipt == saved["id"]
            true = bound.from == visit.from and bound.toward == visit.toward
            true = bound.term == visit.term and bound.turn == visit.turn
            true = bound.station == pair.inward.station and bound.chaining.road == visit.road
            true = view.card["boundary"] == [6, 7]
            true = view.card["source"] == expected["source"]

            ^screen =
              Enum.map(visit.receiver.corners, fn point ->
                point |> CardRelationings.native_point("B") |> CardRelationings.point(chart)
              end)

            "Regarding" = law.scope
            [3, 4] = law.segment
            source = VolumetricStanding.registration()
            true = law.landinging_revision == source["sourceRevision"]
            segment = expected["paths"] |> hd() |> Enum.slice(3, 2)
            endpoints = Enum.map(segment, &CardRelationings.point(&1, chart))
            endpoints = if chart == "A", do: endpoints, else: Enum.reverse(endpoints)
            ^endpoints = law.directed_rail

            %{
              chart: chart,
              card: view.card["id"],
              ordinal: ordinal,
              scope: law.scope,
              law: law,
              receiver: screen
            }
        end
      end

    [a, b] = Enum.filter(attempts, &(&1.scope == "Regarding"))
    true = abs(a.law.hit.parameter - 0.6253058472707143) < 1.0e-9
    true = abs(a.law.hit.parameter + b.law.hit.parameter - 1) < 1.0e-9
    true = abs(a.law.hit.signed + b.law.hit.signed) < 1.0e-9

    true =
      norm(sub(a.law.hit.point, CardRelationings.native_point(b.law.hit.point, "B"))) < 1.0e-9

    true = Enum.zip(a.law.hit.uv, b.law.hit.uv) |> Enum.all?(fn {x, y} -> abs(x - y) < 1.0e-9 end)

    {:ok, %{motor: %{refusal: _}}} =
      motor.(profile, peer, "A", 6, %{"receipt" => pair.outward.receipt})

    {:ok, %{motor: %{refusal: _}}} = motor.(profile, peer, "C", 6, %{})

    {:error, :unauthorized_pathway} =
      Grounding.situation_pathway(profile.token, holding, nil, "region", %{
        "pupil" => peer.name,
        "purpose" => "paired-eighth",
        "motor" => %{"chart" => "A", "ordinal" => 6}
      })

    ^original = cards.(profile)
    ^before = {row.(profile), row.(peer)}

    %{
      faces: attempts,
      original_rows_equal: true,
      scope: "authenticated current incoming",
      chart_wrong_receipt_and_unguarded_motor_refused: true,
      adverse_geometry: geometry_controls(a)
    }
  end

  defp geometry_controls(a) do
    [first, second, third, fourth] = a.receiver
    [start, finish] = a.law.directed_rail
    direction = sub(finish, start)
    tangent = sub(second, first)
    wrong_winding = [first, fourth, third, second]
    {:error, _} = ProjectioningLaw.six_local_projection([start, start], a.receiver, "A")

    {:error, _} =
      ProjectioningLaw.six_local_projection([start, add(start, tangent)], a.receiver, "A")

    {:error, _} =
      ProjectioningLaw.six_local_projection(
        [start, add(start, scale(direction, 0.5))],
        a.receiver,
        "A"
      )

    {:error, _} =
      ProjectioningLaw.six_local_projection(
        [add(start, tangent), add(finish, tangent)],
        a.receiver,
        "A"
      )

    {:error, _} =
      ProjectioningLaw.six_local_projection(
        [start, add(start, scale(direction, -1))],
        a.receiver,
        "A"
      )

    {:error, _} = ProjectioningLaw.six_local_projection([start, finish, start], a.receiver, "A")
    %{signed: flipped} = ProjectioningManifold.incidence(wrong_winding, start, direction)
    true = abs(a.law.hit.signed + flipped) < 1.0e-9

    same_receiver_scans =
      for ordinal <- 0..9, chart <- ~w(A B) do
        rail =
          CardMotor.face(ordinal, chart)["paths"]
          |> hd()
          |> Enum.map(&CardRelationings.point(&1, chart))

        face = Enum.map(a.receiver, &CardRelationings.point(&1, chart))

        case ProjectioningLaw.six_local_projection(rail, face, chart) do
          {:ok, _} -> {ordinal, chart}
          {:error, _} -> nil
        end
      end

    [{6, "A"}, {6, "B"}] = Enum.reject(same_receiver_scans, &is_nil/1)

    %{
      stopped_parallel_beyond_outside_behind_and_non_unique_refused: true,
      wrong_winding_negative_signed_incidence: flipped,
      same_receiver_canonical_contacts: [[6, "A"], [6, "B"]]
    }
  end

  def installed_law do
    things = Map.new(AtRestScene.read().things, &{&1.id, &1})
    law = ProjectioningLaw.read(BoundedStageOne.phase_registration(things))
    {:error, [first | _]} = ProjectioningLaw.require_integrated(law)
    nil = law.extent_correspondence.ordered_signed_measure
    %{first_refusal: first, mounted_receivers: 0}
  end
end

{_, vars} = Code.eval_file(System.fetch_env!("CR183_GOBBS_SUCCESSOR_FIXTURE"))
get = &Keyword.fetch!(vars, &1)
"a138a127ddf41b3c8d0c96336df3831624564b38" = build = get.(:build)
a = CR183Successor.authenticate(get.(:a))
b = CR183Successor.authenticate(get.(:b))
row = get.(:row)
before = {row.(a), row.(b), row.(get.(:foreign))}
left = CR183Successor.inspect_pair(a, b, vars)
right = CR183Successor.inspect_pair(b, a, vars)
^before = {row.(a), row.(b), row.(get.(:foreign))}

get.(:write).("xxv-successor.json", %{
  build: build,
  independent_owners: [left, right],
  all_rows_equal: true,
  installed: CR183Successor.installed_law(),
  connected: get.(:result)
})

IO.puts("CR-183 independent connected successor verified")
