# Connected ordinary LiveView witness. The filed CR058 helper establishes
# disposable profiles. No fixture acquisition or synthetic RE-STEP is used.
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")

defmodule BillXXVICR274NativeCourse do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  import Phoenix.LiveViewTest

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestRestep,
    AtRestGlass,
    AtRestReceivingCourse,
    CardRelationings,
    ThereHereRegard,
    InauguralComingAboard,
    TheatreStanding
  }

  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile
  alias PublicSituationMachineTurnZeroWeb.AtRestLive
  alias CR058HarborFixture, as: Fixture

  @holding "personal"
  @moduletag :tmp_dir

  setup %{tmp_dir: root} do
    database = Repo.config()[:database]
    assert database == "psm_bill_xxvi_cr274_test"
    File.chmod!(root, 0o700)
    variables = %{"PSM_COMPOSITION_FIXTURE_DB" => database, "PSM_GROUNDWARD_CABINET_ROOT" => root}
    previous = Map.new(variables, fn {key, _} -> {key, System.get_env(key)} end)
    app = :public_situation_machine_turn_zero
    routes = Application.fetch_env(app, :dev_routes)
    machine = Application.fetch_env(app, :private_machine)
    System.put_env(variables)
    Application.put_env(app, :dev_routes, true)
    Application.put_env(app, :private_machine, constitutional_succession: true)
    refute AtRestRestep.synthetic?()

    on_exit(fn ->
      Enum.each(previous, fn {key, value} ->
        if is_nil(value), do: System.delete_env(key), else: System.put_env(key, value)
      end)

      for {key, saved} <- [dev_routes: routes, private_machine: machine] do
        case saved do
          {:ok, value} -> Application.put_env(app, key, value)
          :error -> Application.delete_env(app, key)
        end
      end
    end)
  end

  test "the same ordinary owner-local course furnishes content and refuses unqualified material",
       %{conn: conn} do
    for {direction, charts} <- [{:forward, ~w(A B)}, {:reciprocal, ~w(B A)}] do
      [a, b, third] = Enum.map(1..3, fn _ -> Fixture.profile() end)
      {origin, receiver} = if direction == :forward, do: {a, b}, else: {b, a}
      [label, peer] = charts
      text = "#{label} authored String for exact extent"
      prepare(origin, text)
      prepare(receiver, "#{peer} independently authored receiving String")
      issuer_view = open(conn, origin)
      receiver_view = open(conn, receiver)
      third_view = open(conn, third)
      built = {cards(origin), cards(receiver), cards(third)}
      assert Enum.all?(Tuple.to_list(built), &is_nil(TheatreStanding.current_turn(&1)))

      [first_chart | _] = charts
      kind = %{kind: "saved", chart: first_chart}
      assert %{harbor: own} = harbor(issuer_view, "own", kind)

      selection =
        Map.merge(kind, %{
          binding: own.source,
          occasion: nil,
          bearing: "provision",
          start: 3,
          count: 8
        })

      assert %{ticket: inquiry} = harbor(issuer_view, "inquire", selection)

      assert %{harbor: elected} =
               harbor(issuer_view, "fashion", Map.put(selection, :ticket, inquiry))

      assert %{harbor: %{selected: %{extent: [3, 10], particular: "authored"}}} =
               harbor(issuer_view, "own", kind)

      section_offer =
        Map.merge(kind, %{
          binding: elected.source,
          occasion: elected.occasion,
          pupil: receiver.name,
          includeSection: true
        })

      assert %{refusal: unavailable} = harbor(issuer_view, "prepare", section_offer)
      assert unavailable =~ "current signed source"

      assert %{refusal: ^unavailable} =
               harbor(issuer_view, "own", %{kind: "acquired", chart: first_chart})

      course = %{purpose: "situation-pathway", pupil: receiver.name}

      assert %{preview: cancelled, conditioning: prepared} =
               cartridge(issuer_view, "preview", course)

      assert prepared.derivative["text"] == text
      assert prepared.derivative["file"]["id"] == "garden-notes"
      refute Map.has_key?(prepared.derivative, "course")
      assert %{cancelled: true} = cartridge(issuer_view, "cancel-preview", %{})

      assert %{refusal: "Read what would be furnished again before offering."} =
               cartridge(issuer_view, "offer", Map.put(course, :preview, cancelled))

      assert %{preview: preview, conditioning: standing} =
               cartridge(issuer_view, "preview", course)

      assert standing.term == prepared.term

      assert %{invitation: token} =
               cartridge(issuer_view, "offer", Map.put(course, :preview, preview))

      invitation = %{invitation: token}
      assert %{refusal: refusal} = cartridge(third_view, "regard", invitation)
      assert refusal =~ "current recipient invitation"

      for _ <- charts do
        assert %{hailing: hailing} = cartridge(receiver_view, "regard", invitation)
        assert hailing.term == standing.term
        assert hailing.receiving.rooming != hailing.originating.rooming
        refute Map.has_key?(hailing, :derivative)
      end

      assert %{refusal: ^unavailable} = harbor(receiver_view, "stage-center", invitation)

      assert %{
               refusal:
                 "Recover this owner's current grant, retained Screen and signed local FOUR."
             } =
               hook(receiver_view, "at-rest-incoming-five", %{
                 action: "read-five",
                 chart: first_chart
               })

      assert %{received: received} = cartridge(receiver_view, "receive", invitation)
      assert received == standing.derivative
      assert %{refusal: ^refusal} = cartridge(receiver_view, "receive", invitation)
      assert %{returned: true} = harbor(receiver_view, "return", %{})

      {:ok, new_token} =
        CoStewardingProfile.authenticate(receiver.name, "synthetic-private-passphrase",
          preserve_standing: true
        )

      receiver = %{receiver | token: new_token}
      fresh = open(conn, receiver)
      assert %{receipts: [^received]} = cartridge(fresh, "read", %{})
      unchanged = {cards(origin), cards(receiver), cards(third)} == built
      assert unchanged
      reads = Enum.map(charts, &ThereHereRegard.read(cards(receiver), &1))

      openings =
        Enum.map(
          charts,
          &Grounding.here_engaging(receiver.token, @holding, expected(receiver), &1)
        )

      assert Enum.all?(
               openings,
               &match?(%{wall_facing: nil, receiver: %{corners: [_, _, _, _]}}, &1)
             )

      for chart <- charts do
        %{first: %{sequence: confirmation}} =
          PublicSituationMachineTurnZero.Architecture.AtRestNativeIII.locative_receipts(
            cards(receiver)
          )

        wall = %{holding: @holding, turn: 0, wedge: %{from_occasion: confirmation}}
        held = AtRestReceivingCourse.tf_aperture(cards(receiver), wall, chart)
        assert held.missing_operand == :own_directed_square_election
        assert held.square == nil and held.closure.tongue.engagement == nil
        assert held.closure.tunnel_swing == nil and held.closure.operation == :none
      end

      for {read, chart} <- Enum.zip(reads, charts) do
        assert read.safety == %{
                 shared_e_receiver: nil,
                 installed_fold: nil,
                 joined_five_incidence: nil
               }

        assert read.opening.mounted == nil
        glass = AtRestGlass.engagingmenting(cards(receiver), chart)
        assert glass.mounted_e3_transform == nil and glass.mounted_independent_receiver == nil
        assert glass.current.eye != glass.current.light
        assert glass.current.front != glass.current.back
        assert Enum.all?(glass.current.samples, &(!&1.material_passage))
        assert glass.archive.mounted == nil

        if System.get_env("PSM_CR274_REPORT") == "1" do
          IO.inspect(
            %{
              chart: chart,
              current_monitor: glass.current.monitor,
              current_samples:
                Enum.map(
                  glass.current.samples,
                  &Map.take(&1, [:finite_computation, :material_passage, :inverse_residual])
                ),
              historical_between: glass.archive.through.between,
              historical_outside: glass.archive.through.outside
            },
            label: "CR-274 optical read"
          )
        end
      end

      [a, b] = Enum.zip(reads, charts) |> Enum.sort_by(&elem(&1, 1)) |> Enum.map(&elem(&1, 0))

      for ray <- [:eye, :light],
          {returned, expected} <-
            Enum.zip(CardRelationings.native_point(b[ray].origin, "B"), a[ray].origin) do
        assert_in_delta returned, expected, 1.0e-9
      end

      refute AtRestRestep.synthetic?()
      {:ok, regarded} = AtRestRestep.regard(receiver.token, cards(receiver), @holding, 9)
      {:ok, lock} = AtRestRestep.lock(receiver.token, regarded, @holding)
      locked = cards(receiver)

      assert {:error, load} =
               AtRestRestep.sweep(receiver.token, locked, @holding, lock, %{
                 "token" => lock.token,
                 "face" => "A",
                 "from" => [300, 0],
                 "toward" => [300, 54]
               })

      assert load =~ "Missing loaded Seat-to-Wrist support" or
               load =~ "Missing /02 signed pointerInterval"

      assert {:error, "Consequential RE-STEPPING is HELD."} =
               Grounding.ordinary_sweep(receiver.token, lock.command, locked)

      unchanged_after_refusal = cards(receiver) == locked
      assert unchanged_after_refusal
      if System.get_env("PSM_CR274_REPORT") == "1", do: IO.puts(load)
    end
  end

  defp prepare(profile, text) do
    current = cards(profile)
    candidate = InauguralComingAboard.successor_candidate(current)

    {:ok, lock} =
      InauguralComingAboard.successor_prospect(
        current,
        Map.merge(candidate, %{"address" => [0, 0], "placement" => "from-within"})
      )

    {:ok, _} =
      Fixture.event(profile.token, "inaugural_successor", %{
        "lock" => lock,
        "face" => "A",
        "expected_sequence" => current["sequence"],
        "expected_holding" => @holding
      })

    {:ok, _, file} =
      Grounding.ordinary_resources(profile.token, @holding, ["garden"], "garden-notes", 0)

    {:ok, _} =
      Fixture.event(profile.token, "ordinary_text", %{
        "turn" => "0",
        "text" => text,
        "draft_source" => %{"path" => ["garden"], "descriptor" => file}
      })

    for locality <- ~w(one two) do
      {:ok, read} = Grounding.rooming_fashion(profile.token, @holding, "read", nil)

      {:ok, _} =
        Grounding.rooming_operation(profile.token, :ft, @holding, nil, %{
          "action" => "save",
          "frame" => read["frame"]["identity"],
          "expected" => read["revision"],
          "locality" => locality,
          "digest" => read["stringRevision"]
        })
    end
  end

  defp open(conn, profile) do
    assert {:ok, view, _html} =
             live_isolated(conn, AtRestLive,
               session: %{
                 "appliance_presentation" => "thirtieth-at-rest",
                 "appliance_build" => "e4ae6272a99e0c33a756e48d80719fda6675e3c1",
                 "tenth_machine_owner" => profile.token,
                 "steward_profile_name" => profile.name
               }
             )

    render_hook(view, "at-rest-regard", %{"address" => "ninth-perch"})

    assert_reply view, %{
      context: %{selected: %{id: "ninth-perch"}, standing: %{identity: :recognized}}
    }

    view
  end

  defp harbor(view, action, fields),
    do:
      hook(
        view,
        "at-rest-harbor-exchange",
        Map.merge(fields, %{action: action, purpose: "harbor-regard"})
      )

  defp cartridge(view, action, fields),
    do: hook(view, "at-rest-situation-pathway", Map.put(fields, :action, action))

  defp hook(view, event, fields) do
    render_hook(view, "at-rest-context", %{})
    assert_reply view, %{context: context}

    packet =
      Map.merge(Map.take(context, [:scope, :geometry_revision, :receiver_revision]), fields)

    render_hook(view, event, Map.put(packet, :source, context.selected.source))
    assert_reply view, reply
    reply
  end

  defp cards(profile), do: Grounding.diorama_standing(profile.token).cards

  defp expected(profile) do
    {:ok, state} = Grounding.read(profile.token)
    [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
  end
end
