defmodule PublicSituationMachineTurnZero.Architecture.U13IndependentTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: false

  alias PublicSituationMachineTurnZero.{Grounding, Repo}

  alias PublicSituationMachineTurnZero.Architecture.{
    HeadTailRegistration,
    AtRestRestep,
    CardMotor,
    RibbonSection,
    AtRestStringing,
    FurnishingSurface,
    InauguralComingAboard,
    ResponsiveApproach
  }

  setup do
    app = :public_situation_machine_turn_zero
    prior_routes = Application.fetch_env(app, :dev_routes)
    prior_db = System.get_env("PSM_COMPOSITION_FIXTURE_DB")
    Application.put_env(app, :dev_routes, true)
    System.put_env("PSM_COMPOSITION_FIXTURE_DB", Repo.config()[:database])

    on_exit(fn ->
      case prior_routes do
        {:ok, value} -> Application.put_env(app, :dev_routes, value)
        :error -> Application.delete_env(app, :dev_routes)
      end

      if prior_db,
        do: System.put_env("PSM_COMPOSITION_FIXTURE_DB", prior_db),
        else: System.delete_env("PSM_COMPOSITION_FIXTURE_DB")
    end)
  end

  test "U13 retains source identity across detached Road trials" do
    owner = seat()
    assert {:ok, _} = operate(owner, "ordinary_aboard", %{})

    snapshots =
      for word <- ["I", "J", "II", "I"] do
        draft(owner, ["garden"], "garden-notes", word)
        cards = Grounding.diorama_standing(owner).cards
        assert {:ok, _} = AtRestRestep.regard(owner, cards, "personal", 9)
        current = read(owner)

        req = %{
          "frame" => current["frame"]["identity"],
          "digest" => current["stringRevision"],
          "gallery_extent" => "0.025",
          "gallery_locality" => "one"
        }

        assert {:ok, r} =
                 Grounding.rooming_fashion(owner, "personal", {:interpolation_read, req}, nil)

        g = r.gallery
        c = g.charts["A"].upstaging.cage

        IO.inspect(
          {word, c.identity["cage"], c.identity["sourceInterval"], g.available,
           g.output.projected, g.source["revision"] == current["stringRevision"], g.mounted,
           g.turn}
        )

        {req, g, c}
      end

    [{q, a, c}, {q2, b, d}, {_, e, _}, {_, f, _}] = snapshots

    assert {:error, _} =
             Grounding.rooming_fashion(owner, "personal", {:interpolation_read, q2}, nil)

    IO.inspect(
      {:compare, q == q2, a.source == b.source, c.identity == d.identity, c.toes == d.toes,
       c.projected_toes == d.projected_toes, a.output == b.output, a.output == e.output, a == f}
    )

    assert q != q2 and a.source != b.source
    assert c == d and a.output == b.output and a.output == e.output and a == f
    cards = Grounding.diorama_standing(owner).cards
    p = FurnishingSurface.ordinary_proposal(cards)
    assert p["draftDigest"] == q["digest"]

    inspect_road = fn proposal ->
      assert proposal["authoringFrame"] == p["authoringFrame"]
      assert proposal["draftDigest"] == p["draftDigest"]
      {:ok, viewed, _} = FurnishingSurface.gallery_extent(proposal, 0.025)
      road = FurnishingSurface.road_registration(viewed)
      s = HeadTailRegistration.read(viewed, road, nil)
      {road, s["carrier"]}
    end

    {r, h} = inspect_road.(p)
    # Synthetic material keys test equality only, never mint or insert a receipt.
    head = get_in(cards, ["inaugural_coming_aboard", "firstHead"])

    bind = fn road, material ->
      RibbonSection.binding(road, "personal", 0, material, p["draftDigest"], head)
    end

    original = bind.(r, "trial-A")
    changed_material = bind.(r, "trial-B")
    assert original != changed_material
    assert Map.delete(original, "material") == Map.delete(changed_material, "material")
    assert original == bind.(r, "trial-A")
    assert is_nil(AtRestStringing.returned_section(cards, "personal"))
    IO.inspect({r["road"], r["developed"], length(r["path"]), Map.keys(h)})
    # Detached copies only. No altered record goes to a command, save or receipt.
    renamed = put_in(p, ["receiving", "road"], "station30:detached-second-road")
    {r2, h2} = inspect_road.(renamed)
    assert r2["registration"] != r["registration"]
    assert r2["path"] == r["path"] and r2["projection"] == r["projection"]
    assert h2["identity"] != h["identity"] and h2["projectedToes"] == h["projectedToes"]
    [start, next | rest] = p["wedgings"]
    moved = update_in(next, ["center"], fn [x, y, z] -> [x + 0.125, y, z] end)
    {r3, h3} = inspect_road.(Map.put(renamed, "wedgings", [start, moved | rest]))
    assert r3["registration"] != r2["registration"]
    assert r3["developed"] != r["developed"]
    assert h3["identity"]["cage"] == h["identity"]["cage"]
    assert h3["identity"]["sourceInterval"] == h["identity"]["sourceInterval"]
    assert h3["nativeToes"] != h["nativeToes"]
    assert h3["identity"]["roadRegistration"] == r3["registration"]
    IO.inspect({:toes, h["nativeToes"], h3["nativeToes"]})

    IO.inspect(
      {:changed, r3["developed"], h3["projectedToes"] == h["projectedToes"],
       r["projection"]["seven"]["available"], r3["projection"]["seven"]["available"]}
    )

    assert inspect_road.(p) == {r, h}
    assert Grounding.diorama_standing(owner).cards == cards
    lim = r["projection"]["seven"]["available"]

    for val <- [lim - 1.0e-8, lim, lim + 1.0e-8] do
      limit_req = Map.put(q, "gallery_extent", Float.to_string(val))

      case Grounding.rooming_fashion(owner, "personal", {:interpolation_read, limit_req}, nil) do
        {:ok, reading} ->
          assert val <= lim and reading.gallery.extent == val
          assert is_nil(reading.gallery.mounted)

          for side <- ~w(A B) do
            five = reading.gallery.charts[side].upstaging.five

            IO.inspect(
              {side, val, reading.gallery.output.remaining, five.finite.parameter, five.finite.uv}
            )

            assert is_nil(five.fifth_point)
          end

        {:error, _} ->
          assert val > lim
      end
    end

    assert Grounding.diorama_standing(owner).cards == cards
  end

  defp seat do
    owner = Ecto.UUID.generate()
    assert {:ok, _} = Grounding.open_personal(owner, :ft)
    door = InauguralComingAboard.prepared()
    [source | _] = InauguralComingAboard.pockets(door)

    {:ok, prospect} =
      InauguralComingAboard.prospect(door, source["key"], [0, 0], ResponsiveApproach.initial())

    assert {:ok, _} = operate(owner, "inaugural_seat", %{})
    assert {:ok, _} = operate(owner, "inaugural_within", %{"direction" => 1})
    assert {:ok, _} = operate(owner, "inaugural_rooming", %{"door" => door})
    assert {:ok, _} = operate(owner, "inaugural_confirm", %{"lock" => prospect})
    owner
  end

  defp draft(owner, path, id, text) do
    assert {:ok, _, exact} = Grounding.ordinary_resources(owner, "personal", path, id, 0)

    assert {:ok, _} =
             operate(owner, "ordinary_text", %{
               "turn" => "0",
               "text" => text,
               "draft_source" => %{"path" => path, "descriptor" => exact}
             })

    exact
  end

  defp read(owner) do
    assert {:ok, reading} = Grounding.rooming_fashion(owner, "personal", "read", nil)
    reading
  end

  defp operate(owner, operation, data),
    do: Grounding.card_event(owner, :ft, operation, data, CardMotor.initial())
end
