# Same-occurrence Hailing fixture adapted from Earline’s pinned moving-receiver replay.
defmodule PublicSituationMachineTurnZero.Grounding.GobbsCubicalScissoringWitness do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  setup do
    app = :public_situation_machine_turn_zero
    routes = Application.fetch_env(app, :dev_routes)
    database = System.get_env("PSM_COMPOSITION_FIXTURE_DB")
    Application.put_env(app, :dev_routes, true)
    System.put_env("PSM_COMPOSITION_FIXTURE_DB", Repo.config()[:database])

    on_exit(fn ->
      case routes do
        {:ok, value} -> Application.put_env(app, :dev_routes, value)
        :error -> Application.delete_env(app, :dev_routes)
      end

      if database,
        do: System.put_env("PSM_COMPOSITION_FIXTURE_DB", database),
        else: System.delete_env("PSM_COMPOSITION_FIXTURE_DB")
    end)
  end

  defp cards(token) do
    assert {:ok, %{"cardMotor" => cards}} = Grounding.read(token)
    cards
  end

  defp guard(token) do
    assert {:ok, standing} = Grounding.read(token)
    [standing["scope"], standing["revision"], get_in(standing, ["cardMotor", "sequence"])]
  end

  @tag :tmp_dir
  test "retained reciprocal Eye, sacral construction and separate EX-TENTIONING office", %{
    tmp_dir: root
  } do
    app = :public_situation_machine_turn_zero
    db = Repo.config()[:database]
    assert String.starts_with?(db, "psm_thirtieth_restep_")
    File.chmod!(root, 0o700)

    env = %{
      "PSM_DEV_DATABASE" => db,
      "PSM_TEST_SYNTHETIC_RESTEP" => "1",
      "PSM_GROUNDWARD_CABINET_ROOT" => root,
      "PSM_HERE_FIXTURE" => Path.join(root, "here.json")
    }

    prior = Map.new(env, fn {k, _} -> {k, System.get_env(k)} end)
    old = Application.fetch_env(app, :private_machine)

    on_exit(fn ->
      for {k, v} <- prior, do: if(v, do: System.put_env(k, v), else: System.delete_env(k))

      case old do
        {:ok, value} -> Application.put_env(app, :private_machine, value)
        :error -> Application.delete_env(app, :private_machine)
      end
    end)

    System.put_env(env)
    Application.put_env(app, :private_machine, database: db, synthetic_restep: true)
    path = Path.expand("test/browser/gobbs_seated_wall_facing_fixture.exs")
    [setup, _] = String.split(File.read!(path), "\npathway = fn", parts: 2)
    {_, ctx} = Code.eval_string(setup, [], file: path)
    visitor = ctx[:visitor]
    issuer = ctx[:issuer]
    inv = ctx[:invitation]
    exchange = ctx[:exchange]
    metadata = fn -> exchange.(visitor, "metadata", %{"invitation" => inv}) end

    answer = fn action, ticket ->
      exchange.(visitor, "respond", %{"invitation" => inv, "answer" => action, "guard" => ticket})
    end

    assert {:ok, %{guard: old_guard, receipt: nil}} = metadata.()
    local = cards(visitor.token)
    expected = guard(visitor.token)
    view = Grounding.here_engaging(visitor.token, "personal", expected, "A")

    assert {:ok, _} =
             Grounding.card_event(
               visitor.token,
               :ft,
               "ordinary_square",
               %{
                 "index" => 3,
                 "bearing" => view.bearing.degrees,
                 "expected_standing" => expected,
                 "expected_sequence" => local["sequence"],
                 "expected_holding" => "personal"
               },
               local
             )

    assert {:ok, %{guard: ticket, review: review}} = metadata.()
    assert review.elected_facing
    assert {:error, _} = answer.("receive-hailing", old_guard)
    before = {cards(issuer.token), cards(visitor.token)}
    assert {:ok, %{receipt: rec}} = answer.("receive-hailing", ticket)

    alias PublicSituationMachineTurnZero.Architecture.{
      AtRestScene,
      BoundedStageOne,
      CardRelationings,
      ConjointZero,
      EmbodiedRegarding,
      FurnishingSurface,
      ProjectioningManifold,
      ResponsiveApproach,
      SameMaterialSource,
      TheatreStanding
    }

    alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

    {a, b} = before

    assert %{binding: %{turn: 1, road: %{"registration" => registration}}} =
             SameMaterialSource.read(a)

    assert SameMaterialSource.read(b) == nil
    assert rec.bounds == [3, 9] and rec.issuing.turn == 1 and rec.receiving.turn == 0

    assert rec.optical_approach.furnishing.provenance !=
             rec.optical_approach.approaching.provenance

    assert rec.optical_course.same_forward_address == false
    assert rec.optical_approach.finite_following == nil

    source = AtRestScene.read().things |> Map.new(&{&1.id, &1})
    phase = BoundedStageOne.phase_registration(source)
    authored = a |> TheatreStanding.current_turn() |> FurnishingSurface.acquired_road()
    assert authored["registration"] == registration

    parties = [
      {"A", a, rec.issuing, rec.receiving,
       %{source: "authored issuer", ordered_road: authored["path"], material_identity: :retained}},
      {"B", b, rec.receiving, rec.issuing,
       %{source: "prepared receiver", ordered_road: nil, material_identity: nil}}
    ]

    summary =
      for {chart, own, own_face, other_face, string} <- parties, into: %{} do
        local = ConjointZero.ray_line(phase, string, chart)
        assert local.closed_crossing_witness
        assert local.regarding.hit.inside and not local.projectioning.hit.inside
        assert local.line.authored_road == string.ordered_road
        assert local.line.mounted_transfer == nil and local.mounted_common_pittoning == nil
        assert local.material_permission == nil

        pose = ResponsiveApproach.restore(get_in(own, ["native", "A"]))
        body = EmbodiedRegarding.read(pose.human_pivot, pose.seated_plane, nil, chart)
        assert body["eye"]["origin"] == own_face.rays["eye"].origin
        assert body["light"]["origin"] == own_face.rays["light"].origin
        assert body["eye"]["origin"] != body["sacral"]
        assert body["eye"]["origin"] != body["light"]["origin"]
        assert length(Map.keys(body["hips"])) == 2

        same_chart = fn p ->
          case chart do
            "A" -> CardRelationings.native_point(p, "B")
            "B" -> CardRelationings.point(p, "B")
          end
        end

        opposite = Enum.map(other_face.section, same_chart)

        for kind <- ~w(eye light) do
          ray = own_face.rays[kind]
          hit = ProjectioningManifold.incidence(opposite, ray.origin, ray.direction)
          refute match?(%{inside: true, parameter: t} when t > 0, hit)
        end

        [first, last | _] = own_face.section
        measure = V.norm(V.sub(last, first))
        assert_in_delta measure, 4, 1.0e-9
        assert_in_delta V.norm(V.sub(V.sub(last, first), V.sub(first, last))), 2 * measure, 1.0e-9
        assert rec.mounted == nil

        {chart,
         %{
           eye: body["eye"]["origin"],
           camera: body["camera"],
           light: body["light"]["origin"],
           seat: body["seat"],
           sacral: body["sacral"],
           hips: body["hips"],
           ordered_seventh_ex_tent: measure,
           closed_eye_forward_inside: true,
           closed_light_forward_inside: false,
           opposite_seventh_forward_inside: false,
           authored_road_present: is_list(local.line.authored_road),
           mounted_scissoring: nil
         }}
      end

    assert {:ok, %{guard: accepted_guard}} = metadata.()
    assert {:error, _} = answer.("receive-hailing", accepted_guard)
    assert {:ok, %{response: "returned"}} = answer.("returned", accepted_guard)
    assert {:ok, %{outcome: "returned", receipt: returned}} = metadata.()
    assert returned.registration == rec.registration
    assert returned.optical_approach == rec.optical_approach
    assert returned.reseating.receiving.facing == rec.reseating.receiving.facing
    assert returned.seam_accounts.material_receipt == nil
    assert before == {cards(issuer.token), cards(visitor.token)}

    if destination = System.get_env("PSM_CUBICAL_SCISSORING_METER") do
      File.write!(destination, Jason.encode!(summary, pretty: true))
    end
  end
end
