defmodule EarlineCR185Readback do
  alias PublicSituationMachineTurnZero.Architecture.{
    CardMotor,
    CardRelationings,
    FurnishingSurface,
    SameMaterialSource
  }

  def read(head, peer, receipts) do
    %{point: point, zero: zero} = FurnishingSurface.fifth_projection()

    owners =
      for {cards, receipt} <- Enum.zip([head, peer], receipts) do
        %{binding: binding, turn: turn} = SameMaterialSource.read(cards)
        true = binding.turn == 1 and binding.predecessor == 0
        true = turn["succession"]["pin"] == turn["reciprocalSuccession"]["pinning"]
        true = is_binary(binding.file["id"]) and is_binary(binding.term)

        courses =
          for {chart, role} <- [{"A", :ft}, {"B", :tf}] do
            rows = Enum.map(0..9, &selected(cards, chart, role, &1))
            true = rows == Enum.reverse(Enum.map(9..0//-1, &selected(cards, chart, role, &1)))
            [refs] = Enum.uniq(Enum.map(rows, & &1.reference))

            %{
              chart: chart,
              cards: Enum.map(rows, & &1.id),
              reference: refs,
              bar_presentation_ordinals: for(row <- rows, row.bar_geometry, do: row.ordinal)
            }
          end

        true = receipt.issuing == 1 and receipt.receiving == 1

        %{
          turn: binding.turn,
          predecessor: binding.predecessor,
          source_verified: true,
          courses: courses
        }
      end

    addressing =
      for %{projected_hailing: hail} <- receipts do
        true = hail.from.office == "FIVE · Purchasing Surfacing"
        true = hail.toward.office == "TENTH · addressed Hailing"
        true = hail.toward.regarding_from == "own TWO"
        %{"A" => a, "B" => b} = hail.charts
        true = a.from_five == point
        true = CardRelationings.point(a.from_five, "B") == b.from_five
        true = CardRelationings.point(a.own_two, "B") == b.own_two

        true =
          Enum.map(a.receiving_screen, &CardRelationings.point(&1, "B")) == b.receiving_screen

        %{
          from: hail.from.office,
          toward: hail.toward.office,
          regarding: hail.toward.regarding_from,
          chart_a_own_two: a.own_two
        }
      end

    %{owners: owners, fifth: %{zero: zero, point: point}, addressing: addressing}
  end

  defp selected(cards, chart, role, ordinal) do
    {:ok, selected} = CardMotor.command(cards, role, "card", %{"ordinal" => ordinal})
    view = CardMotor.view(selected, chart)
    true = view.card["ordinal"] == ordinal
    true = view.counterpart["returnTo"] == view.card["id"]

    %{
      id: view.card["id"],
      ordinal: ordinal,
      reference: %{from: view.from, regarding: view.regarding.references},
      bar_geometry: Enum.any?(CardMotor.geometry(view), fn {id, _} -> id == "bar" end)
    }
  end
end
