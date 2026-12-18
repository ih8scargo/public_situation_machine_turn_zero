defmodule PublicSituationMachineTurnZero.Architecture.TerminalBearinging do
  @moduledoc "Reciprocal terminal and Head frames recovered from consecutive material receipts."

  alias PublicSituationMachineTurnZero.Architecture.{
    Bearingings,
    CardRelationings,
    CardThreshold,
    ConstitutionalAlignment,
    ProjectioningManifold,
    TraversalingPurchase
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, sub: 2]

  @origin [0, 0, 0]
  @axes [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
  @epsilon 1.0e-9

  def offices do
    %{
      incoming: %{
        inscription: "THIS ONE BEARINGING ARCHWAY",
        direction: "XT TOWARD YT TOWARD OVER ACROSS THERE",
        relation: "HERE OVER ACROSS HERE"
      },
      outgoing: %{
        inscription: "THIS ONE OTHER BEARINGING ARCHWAY",
        direction: "YT TOWARD YT TOWARD HERE",
        relation: "OVER ACROSS FROM HERE TOWARD THERE"
      }
    }
  end

  def read(cards) do
    with %{"ship" => ship, "turns" => turns} <- TraversalingPurchase.course(cards),
         [prior, current] <- Enum.take(turns, -2),
         %{"id" => material} <- cards["piece"],
         %{"material" => ^material} <- current["reciprocalSuccession"] do
      between(ship, prior, current)
    else
      _ -> nil
    end
  end

  def archway(%{"turn" => turn, "material" => material, "bearing" => bearing} = receipt, transfer)
      when is_integer(turn) and is_binary(material) and is_number(bearing) do
    %{incoming: incoming, outgoing: outgoing} = offices()

    %{
      zeroeth:
        "The Human stands ALONG THROUGH for their FROM Standing and toward its succeeding standing.",
      from: get_in(receipt, ["needles", "from"]),
      incoming:
        if(transfer,
          do:
            Map.merge(incoming, %{
              receipt: transfer.terminal,
              address: transfer.terminal_address,
              frame: transfer.charts["A"].terminal
            })
        ),
      outgoing:
        Map.merge(outgoing, %{
          receipt: Map.take(receipt, ~w(turn material revision bearing)),
          frame: get_in(receipt, ["needles", "toward"])
        })
    }
  end

  def archway(_, _), do: nil

  def between(
        ship,
        %{"ship" => ship, "index" => index} = prior,
        %{"ship" => ship, "preceding" => index, "index" => received} = current
      )
      when is_binary(ship) and is_integer(index) and received == index + 1 do
    with {:ok, earlier, terminal} <- bound_frame(ship, prior),
         {:ok, later, head} <- bound_frame(ship, current),
         %{"turn" => ^index, "material" => material} <- later["predecessor"],
         true <- earlier["material"] == material,
         true <- later["needles"]["from"] == terminal,
         %{"interval" => [start, finish], "developed" => developed} <- later["road"],
         true <- start >= 0 and finish > start and developed >= finish do
      %{
        terminal: Map.take(earlier, ~w(turn material revision bearing)),
        head: Map.take(later, ~w(turn material revision bearing)),
        terminal_address: terminal["address"],
        head_address: head["address"],
        road: %{
          registration: later["road"]["registration"],
          interval: [start, finish],
          remainder: developed - (finish - start)
        },
        charts: Map.new(["A", "B"], &{&1, chart(terminal, head, &1)}),
        mounted_terminal: nil,
        landing_receipt: nil
      }
    else
      _ -> nil
    end
  end

  def between(_, _, _), do: nil

  defp bound_frame(ship, %{"index" => index, "aperture" => aperture, "address" => address} = turn) do
    with %{
           "turn" => ^index,
           "material" => material,
           "revision" => revision,
           "aperture" => ^aperture,
           "ribbonSection" => %{
             "holding" => receipt_holding,
             "material" => material,
             "turn" => ^index,
             "revision" => revision,
             "roadRegistration" => road
           },
           "road" => %{"registration" => road},
           "needles" => %{
             "toward" =>
               %{"address" => [^index, ^aperture, ^address], "point" => point, "basis" => basis} =
                 frame
           }
         } = receipt <- turn["reciprocalSuccession"],
         true <- receipt_holding == ship or (index == 1 and is_nil(receipt_holding)),
         true <- is_binary(material) and is_binary(revision) and is_binary(road),
         true <- point == ConstitutionalAlignment.terminal(turn),
         true <- basis == get_in(turn, ["plane", "basis"]) and proper_basis?(basis),
         true <- frame["reciprocal"] == CardRelationings.point(point, "B") do
      {:ok, receipt, frame}
    else
      _ -> :error
    end
  end

  defp proper_basis?([a, b, c] = basis) do
    norm(sub(cross(a, b), c)) <= @epsilon and
      Enum.all?(basis, &(abs(norm(&1) - 1) <= @epsilon)) and
      abs(dot(a, b)) <= @epsilon
  end

  defp proper_basis?(_), do: false

  defp chart(terminal, head, face) do
    start = CardRelationings.point(terminal["point"], face)
    finish = CardRelationings.point(head["point"], face)
    start_basis = Enum.map(terminal["basis"], &vector(&1, face))
    finish_basis = Enum.map(head["basis"], &vector(&1, face))
    forward = Enum.map(@axes, &transport(&1, start_basis, finish_basis))
    inverse = Enum.map(@axes, &transport(&1, finish_basis, start_basis))
    probes = [start | Enum.map(start_basis, &add(start, &1))]

    residual =
      probes
      |> Enum.map(fn point ->
        moved = add(finish, transport(sub(point, start), start_basis, finish_basis))
        restored = add(start, transport(sub(moved, finish), finish_basis, start_basis))
        norm(sub(restored, point))
      end)
      |> Enum.max()

    %{
      terminal: start,
      head: finish,
      terminal_basis: start_basis,
      head_basis: finish_basis,
      translation: sub(finish, start),
      forward_columns: forward,
      inverse_columns: inverse,
      signed_degrees:
        Bearingings.signed_angle(
          hd(start_basis),
          hd(finish_basis),
          vector(ProjectioningManifold.bearing_axis(), face)
        ),
      return_residual: residual
    }
  end

  defp transport(vector, from, toward) do
    vector |> CardThreshold.chart(@origin, from) |> CardThreshold.resolve(@origin, toward)
  end

  defp vector(point, face),
    do: sub(CardRelationings.point(point, face), CardRelationings.point(@origin, face))
end
