defmodule PublicSituationMachineTurnZero.Architecture.OrderedMarksTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGalleryFile,
    AtRestGalleryFraming,
    AtRestGalleryNav,
    CardMotor,
    CardThreshold,
    FurnishingSurface
  }

  test "ONE keeps the original ordered occurrences through BACK and refuses substitutions" do
    {:ok, cards} =
      CardMotor.command(CardMotor.initial(), :ft, "ordinary_aboard", %{"holding" => "own"})

    {:ok, seated} =
      CardMotor.command(CardMotor.initial(), :ft, "inaugural_seat", %{"holding" => "own"})

    touch = get_in(seated, ~w(inaugural_coming_aboard firstTouch))

    cards =
      Map.put(cards, "inaugural_coming_aboard", %{"holding" => "own", "firstTouch" => touch})

    source = %{"descriptor" => %{"id" => "file", "revision" => "first"}, "path" => ["folder"]}
    data = %{"text" => "ABAC", "turn" => "0", "draft_source" => source}
    {:ok, authored} = FurnishingSurface.ordinary_draft(cards, data)
    gallery = CardThreshold.gallery_rotation("ROOMING/01")

    params = %{
      "occasion" => touch["occasion"],
      "holding" => "own",
      "chart" => "A",
      "view" => "current"
    }

    {:ok, frame} = AtRestGalleryFraming.read(seated, "own", gallery, params)

    placement =
      AtRestGalleryFile.placement(frame, gallery, %{
        status: "registered",
        revision: "first",
        folder: "folder"
      })

    context = %{
      standing: %{turn: 0},
      generation: 4,
      scope: "local",
      receiver_revision: ["local", 1, seated["sequence"], frame.door]
    }

    fixture = Map.put(seated, "furnishing_surface", authored["furnishing_surface"])
    bind = fn c, p, k -> AtRestGalleryNav.mark_binding(c, source, "own", frame, p, k) end
    original = bind.(fixture, placement, context)
    assert original
    refute bind.(fixture, placement, Map.delete(context, :generation))
    refute bind.(fixture, put_in(placement.source.revision, "other"), context)
    refute AtRestGalleryNav.recover_marks(original, nil)
    refute AtRestGalleryNav.recover_marks(nil, original)
    read = fn c, p, k -> AtRestGalleryNav.recover_marks(bind.(c, p, k), original) end
    marks = read.(fixture, placement, context)
    assert marks.forward == get_in(authored, ~w(furnishing_surface authoredMarks marks))
    assert Enum.map(marks.back, & &1["address"]) == [4, 3, 2, 1]
    assert Enum.map_join(marks.back, & &1["mark"]) == "CABA"
    assert is_nil(marks.positions)
    [a, b, other, c] = marks.forward
    refute a["identity"] == other["identity"]
    swap = [%{a | "identity" => other["identity"]}, b, %{other | "identity" => a["identity"]}, c]

    refute read.(
             put_in(fixture, ~w(furnishing_surface authoredMarks marks), swap),
             placement,
             context
           )

    refute read.(
             put_in(fixture, ~w(furnishing_surface authoredMarks region turn), 1),
             placement,
             context
           )

    refute read.(fixture, placement, put_in(context.standing.turn, 1))

    refute read.(
             put_in(fixture, ~w(inaugural_coming_aboard firstTouch occasion), -1),
             placement,
             context
           )

    refute read.(Map.put(fixture, "piece", %{"id" => "foreign"}), placement, context)
    refute read.(fixture, %{placement | original_point: frame.eye}, context)
    refute read.(fixture, put_in(placement.source.folder, "foreign"), context)
    {:ok, cleared} = FurnishingSurface.ordinary_draft(authored, %{data | "text" => ""})
    {:ok, reopened} = FurnishingSurface.ordinary_draft(cleared, data)

    assert reopened["furnishing_surface"]["authoredMarks"] ==
             authored["furnishing_surface"]["authoredMarks"]

    refute read.(
             Map.put(fixture, "furnishing_surface", reopened["furnishing_surface"]),
             placement,
             %{context | generation: 6}
           )

    assert read.(fixture, placement, context) == marks
    assert touch["chaining"]["A"] |> Enum.reverse() == [[3.5, 1, -3.5], [3, 1, -3.5], [3, 1, -3]]
  end

  test "confirmed ONE carries an authored I through observed pose changes only" do
    alias PublicSituationMachineTurnZero.Architecture.{InauguralComingAboard, ResponsiveApproach}
    door = InauguralComingAboard.prepared()
    [pocket | _] = InauguralComingAboard.pockets(door)

    {:ok, lock} =
      InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

    cards =
      Enum.reduce(
        [
          {"inaugural_seat", %{}},
          {"inaugural_within", %{"direction" => 1}},
          {"inaugural_rooming", %{"door" => door}},
          {"inaugural_confirm", %{"lock" => lock}},
          {"ordinary_aboard", %{}}
        ],
        CardMotor.initial(),
        fn {op, params}, cards ->
          {:ok, next} = CardMotor.command(cards, :ft, op, Map.put(params, "holding", "own"))
          next
        end
      )

    source = %{"descriptor" => %{"id" => "file", "revision" => "first"}, "path" => ["folder"]}

    {:ok, authored} =
      FurnishingSurface.ordinary_draft(cards, %{
        "text" => "IBIC",
        "turn" => "0",
        "draft_source" => source
      })

    touch = get_in(cards, ~w(inaugural_coming_aboard firstTouch))
    gallery = CardThreshold.gallery_rotation(door)

    {:ok, frame} =
      AtRestGalleryFraming.read(authored, "own", gallery, %{
        "occasion" => touch["occasion"],
        "holding" => "own",
        "chart" => "A",
        "view" => "current"
      })

    placement =
      AtRestGalleryFile.placement(frame, gallery, %{
        status: "registered",
        revision: "first",
        folder: "folder"
      })

    before = %{
      frame: :here,
      standing: %{turn: 0},
      generation: 4,
      scope: "local",
      receiver_revision: ["local", 1, cards["sequence"], door]
    }

    inspect_read = fn state, ctx, epoch ->
      AtRestGalleryNav.inspect_marks(
        state,
        source,
        "own",
        frame,
        placement,
        Map.put(ctx, :gallery_epoch, epoch)
      )
    end

    assert {nil, "Empty draft." <> _} = inspect_read.(cards, before, 0)
    assert {%{road: %{visits: [_, _ | _]}} = first, nil} = inspect_read.(authored, before, 1)
    away = %{before | frame: :away, generation: 5}
    back = %{before | generation: 6}
    assert 1 == AtRestGalleryNav.observe(1, before, away, authored, authored)
    assert 1 == AtRestGalleryNav.observe(1, away, back, authored, authored)
    assert {^first, nil} = inspect_read.(authored, back, 1)
    assert 2 == AtRestGalleryNav.observe(1, before, back, authored, authored)
    assert 2 == AtRestGalleryNav.observe(1, before, away, authored, cards)
    {changed, nil} = inspect_read.(authored, back, 2)
    assert AtRestGalleryNav.divergence(changed, first, nil) =~ "continuity lost"
    refute AtRestGalleryNav.recover_marks(changed, first)
    marks = AtRestGalleryNav.recover_marks(first, first)
    assert marks.wrist.pocket == frame.first.source
    assert marks.wrist.revision == source["descriptor"]["revision"]
    assert marks.wrist.predecessor == first.region["predecessor"]
    assert byte_size(marks.wrist.ancestry) == 64
    assert Enum.map_join(marks.back, & &1["mark"]) == "CIBI"
    refute hd(marks.forward)["identity"] == Enum.at(marks.forward, 2)["identity"]
  end

  test "Waistband FIVE, Groundward SIX and the signed Rail remain separate" do
    alias PublicSituationMachineTurnZero.Architecture.AtRestHeadTrial

    for chart <- ["A", "B"] do
      h = AtRestHeadTrial.read(chart)
      w = h.waistband

      assert w.origins ==
               Enum.map(
                 [[3, 0, -3], [3, 0, 0], [3, 0, 3]],
                 &PublicSituationMachineTurnZero.Architecture.CardRelationings.point(&1, chart)
               )

      assert List.last(w.native_center) + 6 == 5
      assert length(h.rail) == 41

      for row <- h.rail do
        for {actual, expected} <- Enum.zip(row.back, row.source),
            do: assert_in_delta(actual, expected, 1.0e-9)
      end

      assert is_nil(w.wobbling)
    end
  end
end
