# Run with the entering source_witness.exs on the exact subsequent Gobbs executable.
defmodule BillXXVCR279ChangedSourceWitness do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestPipeFaces,
    AtRestReceivingCourse,
    AtRestStationRegistration,
    CardRelationings,
    ClaspedSections
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [add: 2, norm: 1, sub: 2]

  @tolerance 1.0e-9

  test "emitted source faces read by exact identity and internal mesh geometry stays known but ineligible" do
    census = AtRestPipeFaces.census()
    assert census.directed_occurrences == 576
    assert census.emitted_boundary_occurrences == 200
    assert census.carried_outer_addresses == 96
    assert census.added_ordinary_boundary_addresses == 104
    assert census.native_internal_occurrences == 376

    {a, b} = {registered_stage("A"), registered_stage("B")}

    for id <- AtRestPipeFaces.additional_boundary_ids() do
      read_a = AtRestReceivingCourse.signed_reference(a, id)
      read_b = AtRestReceivingCourse.signed_reference(b, id)
      scope_a = read_a.out_reading.scope
      scope_b = read_b.out_reading.scope
      occurrence = AtRestPipeFaces.occurrence(id)
      assert occurrence.boundary and occurrence.outer_id == nil
      assert scope_a.native_occurrence == id and scope_b.native_occurrence == id
      assert scope_a.revision == census.revision and scope_b.revision == census.revision
      assert scope_a.ordered_corners == occurrence.corners

      assert scope_b.ordered_corners ==
               Enum.map(occurrence.corners, &CardRelationings.point(&1, "B"))

      assert read_b.inverse < @tolerance
      assert read_b.out_reading.before == read_b.out_reading.return
      assert read_b.out_reading.effect == :none
      assert norm(sub(read_b.vector, ClaspedSections.vector(read_a.vector, "B"))) < @tolerance
      assert [offset] = read_b.out_reading.offsets
      assert norm(add(offset.vector, offset.reciprocal)) < @tolerance
    end

    internal =
      for station <- 20..31,
          sector <- 0..7,
          face <- 0..5,
          id = "cb:yt-pipe/cell/#{station}/#{sector}/face/#{face}",
          not AtRestPipeFaces.occurrence(id).boundary,
          do: id

    assert length(internal) == 376

    for target <- internal do
      assert AtRestReceivingCourse.signed_reference(b, target) == nil

      assert %{knowledge: :known, registration: :native_only, consequence: :ineligible} =
               AtRestStationRegistration.datum_disposition(b.station_registration, target)
    end

    unknown = "cb:yt-pipe/cell/33/0/face/0"
    assert AtRestReceivingCourse.signed_reference(b, unknown) == nil

    assert %{knowledge: :unknown, registration: :unbound, consequence: :refused} =
             AtRestStationRegistration.datum_disposition(b.station_registration, unknown)
  end

  # Deliberately limited to the datum consumer's source-record contract. The
  # separate authenticated witness provides the actual ordinary receipt evidence.
  defp registered_stage(chart) do
    native = [3, 1, -3]

    %{
      chart: chart,
      registration: "prepared-datum-fixture",
      turn: 0,
      center: %{
        native: native,
        point: CardRelationings.point(native, chart),
        screen: "ordered-fixture"
      },
      receiving_here: %{center: CardRelationings.point([3, 0, -3], chart)},
      path: %{term: "same-source-fixture"},
      station_registration: %{
        chart: chart,
        scope: %{reference: "prepared-datum-fixture"},
        ring: AtRestStationRegistration.ring(chart)
      }
    }
  end
end
