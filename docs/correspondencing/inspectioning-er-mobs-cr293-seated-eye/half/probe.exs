defmodule Passage30Test do
  use ExUnit.Case

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestDrawbridge,
    AtRestTupleship,
    AtRestPipeFaces,
    AtRestStationRegistration,
    AtRestTransverseRegarding,
    CardMotor,
    CardThreshold
  }

  test "Station changes, occurrence and comparator boundary" do
    {:ok, cards} =
      CardMotor.command(CardMotor.initial(), :ft, "inaugural_seat", %{"holding" => "own"})

    touch = get_in(cards, ~w(inaugural_coming_aboard firstTouch))
    g = CardThreshold.gallery_rotation("ROOMING/01")

    p = %{
      "holding" => "own",
      "occasion" => touch["occasion"],
      "station" => 27,
      "chart" => "A",
      "operation" => "read"
    }

    read = fn owner, updates ->
      AtRestDrawbridge.read(cards, owner, "own", g, Map.merge(p, updates))
    end

    {:ok, a} = read.("first", %{})
    assert {:error, _} = read.("first", %{"occasion" => 0})
    assert {:error, _} = read.("first", %{"holding" => "other"})
    assert {:error, _} = read.("first", %{"operation" => "purchase"})
    assert {:ok, ^a} = read.("second", %{})
    assert {:ok, ^a} = read.("first", %{"face" => "opposite", "depth" => -1})

    charts =
      Map.new(~w(A B), fn k ->
        rows =
          Enum.map([27, 28, 27], fn i ->
            {:ok, x} = read.("first", %{"chart" => k, "station" => i})
            assert x.receiving_face == nil and x.halves.road == nil and x.material_step == nil
            assert x.actual == nil and x.halves.entered_half == nil

            Map.take(x, [
              :station,
              :camera,
              :source,
              :reference,
              :seat,
              :bar,
              :halves,
              :actual,
              :authored_i,
              :occasion,
              :receiving_face,
              :material_step
            ])
          end)

        assert hd(rows) == List.last(rows)

        {k,
         %{
           rows: rows,
           faces: Enum.slice(AtRestStationRegistration.ring(k).faces, 56, 8),
           sections: AtRestTransverseRegarding.bellows_slices(AtRestTupleship.ribbon_sections(k))
         }}
      end)

    for op <- ~w(withhold back re-clasp),
        do: assert({:ok, ^a} = read.("first", %{"operation" => op}))

    IO.puts(
      "DATA " <>
        Jason.encode!(%{
          charts: charts,
          cells:
            for(
              s <- 0..7,
              f <- 0..5,
              do:
                AtRestPipeFaces.occurrence("cb:yt-pipe/cell/27/#{s}/face/#{f}")
                |> Map.take([:id, :boundary, :corners, :outer_id])
            ),
          foreign_holding: :refused,
          owner_scalar_only: :same_preview,
          extra_face_depth: :ignored,
          purchase: :refused
        })
    )
  end
end
