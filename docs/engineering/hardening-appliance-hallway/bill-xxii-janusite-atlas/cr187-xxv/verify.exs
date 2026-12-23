alias PublicSituationMachineTurnZero.Architecture.{
  CardRelationings,
  EmbodiedRegarding,
  FurnishingSurface,
  ProjectioningManifold,
  ReciprocalRegistration
}

import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
  only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

scratch = System.fetch_env!("GOBBS_CENTER_SCRATCH")
witness = File.read!(Path.join(scratch, "evidence.json")) |> Jason.decode!()
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
true = witness["build"] == String.trim(head)
"e0bc6ebd04b62e2b5fddaf6fd590cfad4ca5781a" = witness["build"]
near = fn a, b -> true = norm(sub(a, b)) < 1.0e-9 end
signed = &CardRelationings.point(&1, "B")
inverse = &CardRelationings.native_point(&1, "B")
vector = &sub(signed.(&1), signed.([0, 0, 0]))
close = fn x, y -> true = abs(x - y) < 1.0e-8 end

[ground, constitutional] =
  Enum.map(~w(grounded-HERE constitutional:HERE), fn id ->
    Enum.find(ReciprocalRegistration.source()["planes"], &(&1["id"] == id))
  end)

registered =
  for plane <- [ground, constitutional] do
    basis = Enum.map(~w(u v normal), &plane[&1])
    [u, v, n] = basis
    near.(cross(u, v), n)
    [p, q, r, s] = Enum.take(plane["boundary"], 4)
    edges = for {a, b} <- [{p, q}, {q, r}, {r, s}, {s, p}], do: norm(sub(b, a))
    Enum.each(edges, &close.(&1, 4.0))
    corners_b = Enum.map([p, q, r, s], signed)
    Enum.zip_with([p, q, r, s], corners_b, &near.(&1, inverse.(&2)))

    %{
      id: plane["id"],
      center_a: plane["center"],
      center_b: signed.(plane["center"]),
      basis_a: basis,
      basis_b: Enum.map(basis, vector),
      corners_a: [p, q, r, s],
      corners_b: corners_b,
      edges: edges
    }
  end

rotation =
  :math.atan2(
    dot(ground["u"], cross(ground["v"], constitutional["v"])),
    dot(ground["v"], constitutional["v"])
  ) * 180 / :math.pi()

close.(rotation, 149.133190549)

shape = FurnishingSurface.geometry(0)
[lo, hi] = shape.native_bar
two = scale(add(lo, hi), 0.5)
embodied = fn chart, degrees -> EmbodiedRegarding.read(degrees, "monitorPlane", nil, chart) end
b = embodied.("B", 0)
a = embodied.("A", 0)
sacral = a["sacral"]
two_b = signed.(two)
b_vector = sub(b["sacral"], two_b)
a_vector = sub(sacral, two)
near.(b_vector, vector.(a_vector))
near.(inverse.(add(two_b, b_vector)), sacral)
true = two != sacral
near.(scale(b_vector, -1), sub(two_b, b["sacral"]))

sections =
  Enum.zip_with(a["hipSections"], b["hipSections"], fn left, right ->
    [pivot, p, q, again] = left["vertices"]
    ^pivot = again
    near.(sacral, pivot)
    normal = unit(cross(sub(p, pivot), sub(q, pivot)))
    true = abs(dot(normal, a_vector)) > 1.0e-9
    t = dot(normal, sub(pivot, two)) / dot(normal, a_vector)
    close.(t, 1.0)
    near.(add(two, scale(a_vector, t)), pivot)
    Enum.zip_with(left["vertices"], right["vertices"], &near.(&1, inverse.(&2)))

    %{
      id: left["id"],
      vertices_a: left["vertices"],
      vertices_b: right["vertices"],
      section_normal_a: normal,
      section_normal_b: vector.(normal),
      ordered_line_parameter: t,
      incidence: "common sacral vertex"
    }
  end)

for angle <- [-9, 9] do
  pivoted = embodied.("A", angle)
  near.(a["sacral"], pivoted["sacral"])
  near.(a["seat"], pivoted["seat"])
  true = a["hips"] != pivoted["hips"]
end

stages =
  for owner <- ["b", "a"] do
    [s_a, s_b] = witness["native_staging"][owner]
    true = s_a["registration"] == s_b["registration"]
    true = s_a["path"]["receipt"] == s_b["path"]["receipt"]
    true = s_a["path"]["term"] == s_b["path"]["term"]
    nil = s_b["acquisition"]
    nil = s_a["acquisition"]
    p_a = s_a["center"]["point"]
    p_b = s_b["center"]["point"]
    near.(p_a, inverse.(p_b))
    corners = s_b["center"]["corners"]
    Enum.zip_with(s_a["center"]["corners"], corners, &near.(&1, inverse.(&2)))
    [left, right, _, up] = corners
    n = unit(cross(sub(right, left), sub(up, left)))
    direction = sub(p_b, s_b["bar"]["from"])
    hit = ProjectioningManifold.incidence(corners, s_b["bar"]["from"], direction)
    close.(hit.parameter, 1.0)
    near.(hit.point, p_b)

    %{parameter: short} =
      ProjectioningManifold.incidence(corners, s_b["bar"]["from"], scale(direction, 0.5))

    close.(short, 2.0)
    nil = ProjectioningManifold.incidence(corners, s_b["bar"]["from"], [0, 0, 0])
    wrong = ProjectioningManifold.incidence(Enum.reverse(corners), s_b["bar"]["from"], direction)
    close.(wrong.signed, -hit.signed)
    near.(wrong.point, hit.point)
    a_cut = s_a["six"]["cut"]["hit"]
    b_cut = s_b["six"]["cut"]["hit"]
    close.(a_cut["parameter"] + b_cut["parameter"], 1.0)
    near.(a_cut["point"], inverse.(b_cut["point"]))
    true = s_a["receiving_here"]["grounding"] != s_a["supplying_here"]["grounding"]

    %{
      first_chart: "B",
      center_b: p_b,
      center_a: p_a,
      ordered_receiver_b: corners,
      normal_b: n,
      bar_endpoint_b: hit,
      stopped_parameter: short,
      wrong_orientation_signed: wrong.signed,
      signed_six_a: a_cut,
      signed_six_b: b_cut,
      same_authored_path_in_both_charts: true,
      own_and_peer_grounding_distinct: true,
      stage_issues_no_acquisition: true
    }
  end

true = witness["exact_rows_after_staging"]
%{"turn" => 1, "refusal" => refusal} = witness["paired_local_lock"]

File.write!(
  Path.join(scratch, "xxv187.json"),
  Jason.encode!(
    %{
      executable: witness["build"],
      registered_planes: registered,
      signed_rotation_degrees: rotation,
      two_to_sacral: %{
        point_a: two,
        point_b: two_b,
        sacral_a: sacral,
        sacral_b: b["sacral"],
        vector_a: a_vector,
        vector_b: b_vector,
        length: norm(a_vector),
        sections: sections,
        moved_hips_at_opposing_nine_degree_controls: true
      },
      b_first_stages: stages,
      exact_rows_after_staging: true,
      paired_cross_lock_refusal: refusal,
      separate_local_turns:
        Enum.map(~w(zero one two), &get_in(witness, ["isolated_local_writer", &1, "turn"]))
    },
    pretty: true
  ) <> "\n"
)

IO.puts("CR-187 signed reciprocal planes and authorized staging verified")

if System.get_env("CR187_AUTH_READ") == "1" do
  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Architecture.CardMotor
  alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

  [setup, _] =
    File.read!(Path.join(scratch, "native.exs")) |> String.split("Code.require_file", parts: 2)

  Code.eval_string(setup)
  entering = File.read!(Path.join(scratch, "entering-fixture.json")) |> Jason.decode!()

  identities =
    for owner <- ~w(b a) do
      {:ok, token} =
        CoStewardingProfile.authenticate(entering[owner], "synthetic-private-passphrase",
          preserve_standing: true
        )

      %{owner_id: id} = CoStewardingProfile.active(token)
      %{side: owner, token: token, id: id}
    end

  [first_owner, second_owner] = identities
  true = first_owner.id != second_owner.id
  snapshot = fn -> Enum.map(identities, &Repo.get!(Standing, &1.id, log: false)) end
  before = snapshot.()

  results =
    for owner <- identities do
      {:ok, state} = Grounding.read(owner.token)
      cards = state["cardMotor"]
      guard = [state["scope"], state["revision"], cards["sequence"]]

      exchange = fn action, fields ->
        Grounding.harbor_exchange(
          owner.token,
          "personal",
          guard,
          action,
          Map.put(fields, "purpose", "harbor-regard")
        )
      end

      packet = %{"invitation" => entering["hailing"][owner.side]["invitation"]}
      {:ok, %{receipt: hailing}} = exchange.("metadata", packet)

      for chart <- ~w(B A) do
        center = hailing.projected_hailing.charts[chart].own_two

        request =
          Map.merge(packet, %{
            "chart" => chart,
            "center" => center,
            "registration" => hailing.registration
          })

        {:ok, %{stage: stage}} = exchange.("stage-center", request)
        ^center = stage.bar.toward

        {:error, :unauthorized_pathway} =
          exchange.("stage-center", Map.put(request, "term", "wrong"))

        bar = CardMotor.originating_bar(cards, chart, nil)
        {:ok, elected} = CardMotor.regard_bar(cards, bar, "1")
        {:ok, reciprocal_setting} = CardMotor.regard_bar(cards, bar, "-1")
        {:error, :unregistered_bar_station} = CardMotor.regard_bar(cards, bar, "6")
        true = elected.curve.held == reciprocal_setting.curve.held
        true = elected.toward == bar.five.point and elected.toward != bar.zero.pivot

        %{
          chart: chart,
          measured_owner_local_pivot: bar.zero.pivot,
          registered_two: bar.two.registered_cross,
          authored_center: center,
          seated: bar.one.seat,
          working_bar_target: elected.toward,
          workshop_parameter: stage.u13.workshop.forward.parameter
        }
      end
    end

  ^before = snapshot.()

  File.write!(
    Path.join(scratch, "xxv187-auth.json"),
    Jason.encode!(%{results: results, exact_rows_equal: true}, pretty: true) <> "\n"
  )
end
