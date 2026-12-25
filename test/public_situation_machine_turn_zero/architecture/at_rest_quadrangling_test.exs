defmodule PublicSituationMachineTurnZero.Architecture.AtRestQuadranglingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestGroundwardIncidence,
    AtRestQuadrangling,
    AtRestScene,
    CardRelationings,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, sub: 2]

  test "sixteen native addresses share the finite NINTH across both signed charts" do
    crossing = AtRestScene.projectioning_crossing()
    square = Enum.find(CardRelationings.source()["squares"], &(&1["id"] == "grounded-HERE"))

    [a, b] =
      for chart <- ~w(A B) do
        manifold = ProjectioningManifold.crossing_regard(crossing, chart)

        result =
          AtRestQuadrangling.regarding(manifold, CardRelationings.point(square["center"], chart))

        assert result.target.id == "ninth-flat"
        assert Enum.map(result.choices, & &1.address) == Enum.to_list(0..15)

        assert Enum.map(Enum.chunk_every(result.choices, 4), fn rows ->
                 Enum.map(rows, & &1.corner)
               end) == List.duplicate([1, 2, 3, 4], 4)

        assert Enum.count(Enum.uniq_by(result.choices, & &1.source)) == 4
        assert length(manifold.entrances) == 4
        assert length(manifold.local_squares) == 4

        for row <- result.choices do
          assert row.ninth.target == result.target.id
          assert add(row.direction, row.reciprocal_direction) == [0, 0, 0]
          assert row.inverse < 1.0e-9

          if row.ninth.approach[:parameter] do
            assert_in_delta row.ninth.approach.parameter + row.ninth.reciprocal.parameter,
                            1,
                            1.0e-9

            assert length(row.ninth.approach.margins) == 4
          else
            assert row.ninth.approach.status == "parallel or zero direction"
          end
        end

        result
      end

    for {a_row, b_row} <- Enum.zip(a.choices, b.choices) do
      assert a_row.source == b_row.source
      assert a_row.ninth.approach.status == b_row.ninth.approach.status
      assert a_row.ninth.reciprocal.status == b_row.ninth.reciprocal.status

      for {a_point, b_point} <- Enum.zip(a_row.native_endpoints, b_row.native_endpoints),
          delta <- sub(a_point, b_point) do
        assert_in_delta delta, 0, 1.0e-9
      end
    end
  end

  test "an out-of-range or nonintegral corner yields no Groundward read" do
    clip = %{chart: "A", grounded: %{}, surface: %{}}

    for corner <- [-1, 16, "0", 1.5] do
      assert is_nil(AtRestGroundwardIncidence.read(clip, nil, %{"corner" => corner}))
    end
  end

  test "the ordered HALF lines retain flat CENTER while UP TWO changes only the straight comparison" do
    for chart <- ~w(A B) do
      geometry = AtRestQuadrangling.comparison(chart)
      assert geometry.founding == "XT TO XT"
      assert geometry.legs == ["XT TOWARD XT", "XT TOWARD YT", "YT TOWARD YT", "YT TOWARD XT"]
      assert hd(geometry.circuit) == List.last(geometry.circuit)
      assert geometry.pinning_origin == "XT TOWARD YT"

      for [first, second] <- [geometry.ascending_b, geometry.descending_a] do
        assert first.office == "HALF FOR HERE TOWARD CENTER"
        assert second.office == "HALF FOR OVER ACROSS FROM CENTER"
        assert first.toward == geometry.center
        assert second.from == geometry.center
        assert_in_delta first.chord, 2 * :math.sqrt(2), 1.0e-9
        assert_in_delta second.chord, first.chord, 1.0e-9
      end

      assert length(geometry.two_cube) == 8
      assert is_nil(geometry.material_half_endpoints)
      assert_in_delta geometry.raised_b.chord, 6, 1.0e-9
      assert_in_delta geometry.raised_b.rise, 2, 1.0e-9
      assert_in_delta geometry.raised_b.developed_six_max_rise, 2, 1.0e-9
      assert_in_delta geometry.raised_b.plan_degrees, 45, 1.0e-9
      assert_in_delta geometry.raised_b.elevation_degrees, 19.471220634, 1.0e-9
    end
  end
end
