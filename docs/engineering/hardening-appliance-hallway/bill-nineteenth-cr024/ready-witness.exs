# Run in the exact held or CR-020 candidate checkout with mix run --no-start.
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestHarbor,
  AtRestScene,
  CardMotor,
  CardRelationings,
  EncompassingCards,
  GroundwardUpstanding,
  SituatedCamera,
  TheatreStanding,
  TraversalingPurchase
}

alias PublicSituationMachineTurnZero.Workshop.SnailBody
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

{sha, 0} = System.cmd("git", ["rev-parse", "HEAD"])
sha = String.trim(sha)

true =
  sha in ~w(cd260779fb16940173cfbdb7a62874ecf84a407d 66025c47c647a68cea2fbe04aae1d1859e5bfca6 3480968a63073c5edb5446de094645f8283b2868)

initial = CardMotor.initial()
scene = Map.new(AtRestScene.read().things, &{&1.id, &1})

context = %{
  revision: "fixture",
  geometry_revision: "fixture-geometry",
  scope: "fixture-scope",
  owner_scope: "fixture-owner",
  turn: 0,
  draft_digest: "fixture-draft"
}

signed = Map.new(context, fn {key, value} -> {Atom.to_string(key), value} end)
without_occasions = &Map.drop(&1, ["sequence", "events"])

facings =
  for n <- 0..9, {role, side} <- [{:ft, "A"}, {:tf, "B"}] do
    entry = Map.put(initial, "ordinal", n)
    opening = CardMotor.view(entry, side)
    {:ok, exercised} = CardMotor.command(entry, role, "regard", %{"delta" => 15})
    current = CardMotor.view(exercised, side)
    {:ok, returned} = CardMotor.command(exercised, role, "regard", %{"delta" => -15})
    {:error, out_of_bounds} = CardMotor.command(entry, role, "regard", %{"delta" => 91})
    true = without_occasions.(returned) == without_occasions.(entry)
    true = current.card["id"] == opening.card["id"]
    true = current.regarding.references == opening.regarding.references
    true = current.regarding.bearing != opening.regarding.bearing
    true = current.account["turn"] == exercised["sequence"]
    true = Enum.all?(returned["events"], &(&1["consequential"] == false))
    0 = TraversalingPurchase.index(TraversalingPurchase.course(returned))
    nil = TheatreStanding.current_turn(returned)

    params =
      Map.merge(signed, %{
        "ordinal" => n,
        "chart" => side,
        "mode" => "thing",
        "elected" => true,
        "source" => opening.card["id"]
      })

    {:ok, read} = EncompassingCards.read(params, context, scene)
    {:ok, ^read} = EncompassingCards.read(Map.put(params, "mode", "pretending"), context, scene)
    {:error, :stale_turn} = EncompassingCards.read(Map.put(params, "turn", 1), context, scene)

    {:error, :wrong_source} =
      EncompassingCards.read(Map.put(params, "source", opening.counterpart["id"]), context, scene)

    {:error, :missing_election} =
      EncompassingCards.read(Map.put(params, "elected", false), context, scene)

    true = read.card == opening.card["id"]
    true = read.native_return_to == opening.counterpart["id"]
    measuring = read[:measuring]

    if measuring do
      path = hd(if side == "A", do: opening.card["paths"], else: opening.card["across"])
      [dx, dy, dz] = sub(List.last(path), hd(path))
      expected_plan = if side == "A", do: norm([dx, 0, dz]), else: norm([dx, dy, 0])

      expected_developed =
        Enum.zip(path, tl(path))
        |> Enum.sum_by(fn {a, b} -> norm(sub(b, a)) end)

      true = measuring.samples == length(path)
      true = abs(measuring.spatial - norm([dx, dy, dz])) < 1.0e-12
      true = abs(measuring.projected - expected_plan) < 1.0e-12
      true = abs(measuring.developed - expected_developed) < 1.0e-12
    end

    %{
      measuring:
        if(measuring,
          do:
            Map.take(measuring, [
              :unit,
              :spatial,
              :projected,
              :plane,
              :developed,
              :samples,
              :comparison
            ])
        ),
      ordinary_consumer:
        Map.take(read, [
          :thing,
          :anchor_source,
          :direction,
          :observations,
          :standing,
          :native_return_to,
          :story_digest
        ]),
      ordinal: n,
      side: side,
      address: opening.card["id"],
      counterpart: opening.counterpart["id"],
      subject: Map.take(opening.subject, ~w(id name point source)),
      bearing: opening.account["bearing"],
      chart_reference: opening.regarding.references,
      rendered_cob_reference: opening.cob,
      regard: %{
        entering: opening.regarding.bearing,
        exercised: current.regarding.bearing,
        returned: CardMotor.view(returned, side).regarding.bearing,
        account_turn_before: opening.account["turn"],
        account_turn_after: current.account["turn"],
        material_turn_count: 0,
        exact_pose_and_selection: true,
        refusal: out_of_bounds
      },
      accepted: opening.account["accepted"],
      refused: opening.account["refused"]
    }
  end

# Keep the ordered prepared Groundward pair distinct from each Card's display lead.
ground_a = GroundwardUpstanding.plate("A")
ground_b = GroundwardUpstanding.plate("B")
half_a = ground_a.prepared_step
half_b = ground_b.prepared_step
relation_paths = fn ground ->
  Enum.filter(ground.paths, &(&1.id in ~w(xt-to-xt xt-toward-yt yt-toward-yt yt-to-xt)))
  |> Enum.map(&Map.take(&1, [:id, :source, :points]))
end
true = abs(half_a.developed - 1.0) < 1.0e-12
true = abs(half_b.developed - 1.0) < 1.0e-12
true = abs(half_a.chord - :math.sqrt(0.5)) < 1.0e-12
true = abs(half_b.chord - :math.sqrt(0.5)) < 1.0e-12

for {a, b} <- Enum.zip(half_a.points, half_b.points) do
  true = norm(sub(a, CardRelationings.native_point(b, "B"))) < 1.0e-12
end

# A/B readback of a published trial is independent of its missing Harbor mount.
workshop_ref = "9df3cb1e1013f75f449c704d8921951567470f86"

workshop_path =
  "docs/engineering/hardening-appliance-hallway/one-appliance/workshop-needle-collar/evidence.json"

{workshop_bytes, 0} = System.cmd("git", ["show", workshop_ref <> ":" <> workshop_path])
workshop = Jason.decode!(workshop_bytes)["reciprocal_course"]
sections = workshop["finite_footing_sections"]

for section <- sections do
  native_corners = section["corners_A"]
  reciprocal_corners = section["corners_B"]

  true =
    Enum.all?(Enum.zip(native_corners, reciprocal_corners), fn {a, b} ->
      norm(sub(a, CardRelationings.native_point(b, "B"))) < 1.0e-12
    end)

  [a, b, c, _] = native_corners
  true = abs(norm(sub(a, b)) - 0.25) < 1.0e-12
  true = abs(norm(sub(b, c)) - 0.25) < 1.0e-12
  nil = section["mounted_support"]
end

arc = SnailBody.reference_arc()

footings =
  for {from, toward} <- [{12, 24}, {36, 48}] do
    a = Enum.at(arc.samples, from)
    b = Enum.at(arc.samples, toward)

    %{
      stations: [from, toward],
      from: a,
      toward: b,
      developed: b.address - a.address,
      chord: norm(sub(b.point, a.point))
    }
  end

radius = 0.85
rise_per_radian = 1.5 / (3 * :math.pi())
curvature = radius / (radius * radius + rise_per_radian * rise_per_radian)

bellows = AtRestHarbor.read(scene).bellows
true = is_nil(bellows.outer_rim.mounted_wedging) and is_nil(bellows.four_join)
tamping = SituatedCamera.tamping_reference(initial, scene, nil)
{:ok, "tamp"} = SituatedCamera.tamping_step(tamping, "square", "away")
{:ok, "square"} = SituatedCamera.tamping_step(tamping, "tamp", "toward")
{:error, tamp_refusal} = SituatedCamera.tamping_step(tamping, "tamp", "away")

tamping_views =
  for side <- ["A", "B"], into: %{} do
    {side,
     for position <- ["square", "tamp"], into: %{} do
       response = SituatedCamera.tamping_comparison(tamping, position, side)
       true = response.inverse_residual < 1.0e-12 and is_nil(response.joint)

       {position,
        Map.take(response, [
          :center,
          :interval,
          :displacement,
          :inverse_residual,
          :joint,
          :refusal
        ])}
     end}
  end

IO.puts(
  Jason.encode!(
    %{
      executable: sha,
      scope: "Offline native producer exercise. No connected runtime or material operation.",
      facings: facings,
      half: %{a: half_a, b: half_b},
    ground_relations: %{a: relation_paths.(ground_a), b: relation_paths.(ground_b)},
      bellows: Map.take(bellows, [:source, :clear, :blocked, :outer_rim, :four_join]),
      tamping: %{views: tamping_views, refusal: tamp_refusal},
      workshop_footings: %{
        source: workshop_ref <> ":" <> workshop_path,
        finite_sections: sections,
        mounted_map: workshop["physical_wall_terminal_to_five_transform"],
        lily_identity_and_bump: workshop["lily_pad_identity_and_bump_profile"]
      },
      native_snail: %{
        source: arc.version,
        curvature: curvature,
        radius: radius,
        from_toward: footings
      },
      nav_station_ids: Enum.map(TheatreStanding.stations(), & &1["id"])
    },
    pretty: true
  )
)
