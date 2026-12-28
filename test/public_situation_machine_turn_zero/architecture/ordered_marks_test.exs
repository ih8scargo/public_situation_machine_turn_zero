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
end
