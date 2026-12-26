ExUnit.start()

defmodule BillXXVCR271SourceWitness do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestNativeIII,
    AtRestReceivingCourse,
    AtRestStanchion,
    CardMotor,
    CardRelationings,
    DirectedHarbor,
    FurnishingSurface,
    HelicalNext,
    InauguralComingAboard,
    ProjectioningManifold,
    ResponsiveApproach,
    RoomingLinePlacement,
    RoundaboutRegarding
  }

  alias PublicSituationMachineTurnZero.Floatationing.GalleryFlooring
  alias PublicSituationMachineTurnZero.Workshop.{GroceryFurnishing, RoomRibbon, Surfacing}

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @tolerance 1.0e-9

  test "B's native Seat and finite signed Square comparison leave the particular Gate held" do
    cards = confirmed_cards("synthetic-b")
    %{first: first} = AtRestNativeIII.locative_receipts(cards)
    wall = %{holding: "synthetic-b", turn: 0, wedge: %{from_occasion: first.sequence}}
    ground = %{holding: "synthetic-b", occurrence: first.sequence, locative: %{door: first.door}}
    # Bounded existing presentation face as a geometric control. It supplies no Gate election.
    corners = FurnishingSurface.geometry(0).pivot_lower
    [a, b, c, d] = corners
    %{normal: normal} = ProjectioningManifold.finite_basis(corners)
    center = scale(add(a, c), 0.5)
    outside = add(center, sub(b, a))

    closures =
      for chart <- ["B", "A"] do
        sign = &CardRelationings.point(&1, chart)
        inverse = &CardRelationings.native_point(&1, chart)
        read = AtRestReceivingCourse.turn_zero_closure(cards, wall, chart)
        stanchion = AtRestStanchion.read(ground, cards, %{}, chart)
        signed_face = Enum.map(corners, sign)
        origin = sign.(sub(center, normal))
        direction = sub(sign.(center), origin)
        hit = ProjectioningManifold.finite_incidence(signed_face, origin, direction)
        reversed = Enum.map([a, d, c, b], sign)
        reverse_hit = ProjectioningManifold.finite_incidence(reversed, origin, direction)

        assert read.status == :reference and read.seat == stanchion.own_seat
        assert read.seat_occasion < read.locative_occasion
        assert read.tongue.engagement == nil and read.tunnel_swing == nil
        assert read.operation == :none
        assert stanchion.shared_aperture == nil
        assert hit.inside and reverse_hit.inside
        assert_in_delta hit.signed, -reverse_hit.signed, @tolerance
        assert_in_delta hit.parameter, 1.0, @tolerance
        assert norm(sub(inverse.(hit.point), center)) < @tolerance
        assert norm(sub(inverse.(reverse_hit.point), center)) < @tolerance

        assert Enum.zip_with(signed_face, corners, &norm(sub(inverse.(&1), &2)))
               |> Enum.all?(&(&1 < @tolerance))

        assert %{inside: false} =
                 ProjectioningManifold.finite_incidence(
                   signed_face,
                   sign.(sub(outside, normal)),
                   direction
                 )

        assert AtRestReceivingCourse.turn_zero_closure(
                 cards,
                 put_in(wall.wedge.from_occasion, first.sequence + 1),
                 chart
               ) == %{status: :held, operation: :none}

        assert AtRestReceivingCourse.turn_zero_closure(
                 cards,
                 %{wall | holding: "synthetic-a"},
                 chart
               ) == %{status: :held, operation: :none}

        IO.inspect(
          {chart, signed_face, read.seat, sub(sign.(center), read.seat), hit.uv, hit.signed},
          label: "Presentation face, Seat, offset, finite UV and signed incidence"
        )

        read
      end

    [b_closure, a_closure] = closures
    assert b_closure.source_revision == a_closure.source_revision
    assert b_closure.pocket == a_closure.pocket
    assert b_closure.tongue.return_path == Enum.reverse(b_closure.tongue.ordered_path)
    assert {:error, _} = CardMotor.command(cards, :tf, "ordinary_square", %{"index" => 3})
    alternate = confirmed_cards("synthetic-b", :first)
    %{first: other} = AtRestNativeIII.locative_receipts(alternate)

    other_read =
      AtRestReceivingCourse.turn_zero_closure(
        alternate,
        put_in(wall.wedge.from_occasion, other.sequence),
        "B"
      )

    assert other_read.status == :reference
    refute other_read.pocket == b_closure.pocket
    refute other_read.source_revision == b_closure.source_revision
  end

  test "reciprocal helical comparison moves the model material around one fixed Seat" do
    reference = HelicalNext.reference()
    axis = unit(reference.next_pitch)
    angle = :math.pi() / 7

    returns =
      for chart <- ["B", "A"] do
        sign = &CardRelationings.point(&1, chart)
        inverse = &CardRelationings.native_point(&1, chart)
        reading = RoundaboutRegarding.read(reference.roundabout, chart)
        origin = sign.(reference.seat)
        signed_axis = sub(sign.(axis), sign.([0, 0, 0]))

        swept =
          Enum.map(reading.stations, fn station ->
            offset = station.seat_offset
            rotated = RoomRibbon.rotate(offset, signed_axis, angle)
            returned = RoomRibbon.rotate(rotated, signed_axis, -angle)
            radius = norm(sub(offset, scale(signed_axis, dot(offset, signed_axis))))

            assert_in_delta norm(sub(rotated, offset)),
                            2 * radius * :math.sin(angle / 2),
                            @tolerance

            assert norm(sub(add(origin, returned), station.regarded)) < @tolerance
            {radius, inverse.(add(origin, rotated))}
          end)

        assert reading.occupation.roller_feet == nil
        assert reading.junction.finite_entry == nil
        assert Enum.max(Enum.map(swept, &elem(&1, 0))) > 0

        IO.inspect(
          {chart, length(swept), reference.seat, axis,
           Enum.min_max(Enum.map(swept, &elem(&1, 0)))},
          label: "PRETEND helical sweep"
        )

        Enum.map(swept, &elem(&1, 1))
      end

    [b_sweep, a_sweep] = returns
    assert Enum.zip_with(b_sweep, a_sweep, &norm(sub(&1, &2))) |> Enum.all?(&(&1 < @tolerance))
  end

  test "B's resolved typed inputs preserve contribution identity but the Gallery and Needle refuse a provision write" do
    preparation = input("intent-1", 300, "g", "recipe-r1")
    second = input("intent-2", 300, "g", "recipe-r1")
    original = input("provision", 400, "g", "obs-r1")
    revised = input("provision", 125_000, "mg", "obs-r2")
    baseline = GroceryFurnishing.resolve("B", [preparation], [original])
    assert [%{required: 300_000, available: 400_000, unmet: 0}] = baseline.rows
    assert GroceryFurnishing.resolve("B", [preparation, preparation], [original]) == baseline

    assert [%{unmet: 200_000}] =
             GroceryFurnishing.resolve("B", [preparation, second], [original]).rows

    result = GroceryFurnishing.resolve("B", [preparation], [revised])
    assert [%{unmet: 175_000, provisions: [^revised], preparations: [^preparation]}] = result.rows

    assert %{rows: [%{status: :unresolved}]} =
             GroceryFurnishing.resolve("B", [preparation], [
               %{revised | amount: 0.125, unit: "kg"}
             ])

    assert %{status: :input_held} =
             GroceryFurnishing.resolve("B", [preparation, %{preparation | amount: 301}], [
               original
             ])

    assert %{status: :input_held} =
             GroceryFurnishing.resolve("B", [preparation], [%{revised | owner: "A"}])

    line = %{reference: "B/synthetic-jamb", revision: "jamb-r1"}
    current = %{binding: "B/synthetic-binding", surfacing: Surfacing.new()}
    read = %{status: :ok, binding: current.binding, line: line}
    proposal = %{"election" => "grocery-reappoint", "binding" => current.binding}
    preview = %{"election" => "grocery-regard", "binding" => current.binding}

    assert {%{status: :source_held}, ^current} = GalleryFlooring.operate(read, current, proposal)

    assert {%{grocery: %{scope: :prepared_pretend, rows: [%{unmet: 0}]}}, ^current} =
             GalleryFlooring.operate(
               read,
               current,
               Map.put(preview, "grocery_configuration", "independent")
             )

    assert {%{grocery: %{status: :source_held}}, ^current} =
             GalleryFlooring.operate(
               read,
               current,
               Map.put(preview, "grocery_configuration", "B-125g")
             )

    source = %{binding: current.binding}

    assert {:error, :line_placement_held} =
             RoomingLinePlacement.apply(source, %{}, Map.put(proposal, "expected", 0))

    assert {:error, :line_revision_held} =
             RoomingLinePlacement.apply(source, %{}, Map.put(proposal, "expected", 1))

    assert {:error, :line_source_held} =
             RoomingLinePlacement.apply(
               source,
               %{},
               Map.put(proposal, "binding", "A/synthetic-binding")
             )

    assert GroceryFurnishing.resolve("B", [preparation], [original]) == baseline
  end

  test "bounded authored selection cannot migrate by identical content alone" do
    original = %{id: "B/file/occurrence-1", extent: 6, text: "Recipe"}
    replacement = %{original | id: "B/file/occurrence-3"}
    params = %{"start" => 1, "count" => 6, "bearing" => "provision"}
    selection = DirectedHarbor.fashion(original, params) |> Map.put("occasion", "election-1")
    saved = %{"harborLooking" => %{original.id => selection}}

    assert DirectedHarbor.current(original, saved) == selection
    assert DirectedHarbor.current(replacement, saved) == nil

    assert DirectedHarbor.current(replacement, %{
             "harborLooking" => %{replacement.id => selection}
           }) == nil

    assert DirectedHarbor.fashion(replacement, %{params | "count" => 7}) == nil
    assert DirectedHarbor.fashion(replacement, params)["source"] == replacement.id
    assert DirectedHarbor.current(original, saved) == selection
  end

  defp input(id, amount, unit, revision) do
    %{
      owner: "B",
      id: id,
      ingredient: "recipe/tomatoes",
      amount: amount,
      unit: unit,
      source: %{id: "synthetic-B", revision: revision, line: id}
    }
  end

  defp confirmed_cards(holding), do: confirmed_cards(holding, :second)

  defp confirmed_cards(holding, which) do
    door = InauguralComingAboard.prepared()
    [first, second] = InauguralComingAboard.pockets(door)
    pocket = if which == :first, do: first, else: second

    {:ok, lock} =
      InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

    for {action, params} <- [
          {"inaugural_seat", %{}},
          {"inaugural_within", %{"direction" => 1}},
          {"inaugural_rooming", %{"door" => door}},
          {"inaugural_confirm", %{"lock" => lock}},
          {"ordinary_aboard", %{}}
        ],
        reduce: CardMotor.initial() do
      cards ->
        {:ok, next} = CardMotor.command(cards, :ft, action, Map.put(params, "holding", holding))
        next
    end
  end
end

if System.get_env("CR271_AUTHENTICATED") == "1" do
  Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")

  defmodule BillXXVCR271AuthenticatedBoundary do
    use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

    alias PublicSituationMachineTurnZero.{Grounding, Repo}
    alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}

    @moduletag :tmp_dir
    @recipe_file "garden-log"
    @folder ["garden", "plans"]

    setup %{tmp_dir: cabinet} do
      File.chmod!(cabinet, 0o700)
      app = :public_situation_machine_turn_zero
      routes = Application.fetch_env(app, :dev_routes)

      variables = %{
        "PSM_GROUNDWARD_CABINET_ROOT" => cabinet,
        "PSM_COMPOSITION_FIXTURE_DB" => Repo.config()[:database]
      }

      prior = Map.new(variables, fn {key, _} -> {key, System.get_env(key)} end)
      System.put_env(variables)
      Application.put_env(app, :dev_routes, true)

      on_exit(fn ->
        for {key, value} <- prior do
          if value, do: System.put_env(key, value), else: System.delete_env(key)
        end

        case routes do
          {:ok, value} -> Application.put_env(app, :dev_routes, value)
          :error -> Application.delete_env(app, :dev_routes)
        end
      end)

      :ok
    end

    test "authenticated B retains the exact Line and both Standing rows after unsupported grocery election" do
      b = CR058HarborFixture.profile()
      a = CR058HarborFixture.profile()
      b_file = open(b.token)
      a_file = open(a.token)
      assert {:ok, b_line} = conduct(b.token, "B", "durable-read")
      assert {:ok, a_line} = conduct(a.token, "A", "durable-read")
      refute a_line.binding == b_line.binding

      b_before = Repo.get!(Standing, b.owner)
      a_before = Repo.get!(Standing, a.owner)

      request = %{
        "binding" => b_line.binding,
        "expected" => b_line.revision,
        "amount" => 125,
        "unit" => "g"
      }

      assert {:error, :line_placement_held} = conduct(b.token, "B", "grocery-reappoint", request)
      assert {:error, :line_source_held} = conduct(a.token, "A", "grocery-reappoint", request)

      assert {:error, :line_placement_held} =
               conduct(b.token, "B", "recipient-grocery-notice", request)

      assert {:ok, ^b_line} = conduct(b.token, "B", "durable-read")
      assert {:ok, ^a_line} = conduct(a.token, "A", "durable-read")
      assert Repo.get!(Standing, b.owner) == b_before
      assert Repo.get!(Standing, a.owner) == a_before

      assert {:ok, renewed} =
               CoStewardingProfile.authenticate(b.name, "synthetic-private-passphrase",
                 preserve_standing: true
               )

      assert {:ok, b_other_chart} = conduct(renewed, "A", "durable-read")
      assert b_other_chart.binding == b_line.binding
      assert b_other_chart.placement == b_line.placement
      assert b_other_chart.condition == b_line.condition

      assert {:ok, _, ^b_file} =
               Grounding.ordinary_resources(renewed, "personal", @folder, @recipe_file, 0)

      assert {:ok, _, ^a_file} =
               Grounding.ordinary_resources(a.token, "personal", @folder, @recipe_file, 0)
    end

    defp open(token) do
      assert {:ok, _, file} =
               Grounding.ordinary_resources(token, "personal", @folder, @recipe_file, 0)

      assert {:ok, _} =
               CR058HarborFixture.event(token, "ordinary_text", %{
                 "text" => "Synthetic preparation",
                 "turn" => "0",
                 "draft_source" => %{"path" => @folder, "descriptor" => file}
               })

      file
    end

    defp conduct(token, chart, election), do: conduct(token, chart, election, %{})

    defp conduct(token, chart, election, extra) do
      assert {:ok, row} = Grounding.read(token)
      expected = [row["scope"], row["revision"], row["cardMotor"]["sequence"]]

      params = %{
        "level" => 0,
        "room" => "ROOMING/01",
        "kind" => "door",
        "visibility" => "own",
        "chart" => chart,
        "election" => election
      }

      Grounding.rooming_line_placement(token, "personal", expected, Map.merge(params, extra))
    end
  end
end
