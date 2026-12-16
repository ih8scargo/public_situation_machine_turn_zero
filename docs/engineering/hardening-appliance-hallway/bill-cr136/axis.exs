defmodule PublicSituationMachineTurnZero.Architecture.CarriedSection do
  @moduledoc """
  Read-only CR-136 comparison in one owner's signed chart. Only the centered
  transverse case is tested. A finite cut supplies no Table attachment.
  """
  alias PublicSituationMachineTurnZero.Architecture.{
    CardRelationings,
    Computatorium,
    HeldPurchase,
    SameMaterialSource
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, sub: 2, dot: 2, scale: 2, norm: 1]

  def read(cards, chart, token) when chart in ~w(A B) and is_binary(token) do
    with {%{turn: t, binding: b}, %{incidence: %{} = f, continuity: %{} = course} = held} <-
           HeldPurchase.resolve(cards, chart, token),
         receipt = t["reciprocalSuccession"],
         %{"pointer" => p, "receiving" => r, "originating" => o, "handle" => h} <-
           receipt["groundwardCoursing"],
         true <-
           p["authoredRevision"] == b.term and
             p["cubicalReservation"] == SameMaterialSource.reservation_fields(b.reservation),
         true <-
           {o["source"], o["address"], o["plane"], o["chart"]} ==
             {b.pocket, b.address, t["plane"], "A"},
         true <-
           {r["pocket"], r["address"], r["corners"], r["chart"]} ==
             {b.pocket, b.address, receipt["faceB"], "B"},
         true <-
           r["predecessor"] == b.predecessor and
             r["center"] == CardRelationings.point(t["plane"]["center"], "B"),
         true <-
           r["basis"] ==
             Enum.map(t["plane"]["basis"], fn d ->
               sub(CardRelationings.point(d, "B"), CardRelationings.point([0, 0, 0], "B"))
             end),
         [a, z | _] <- receipt["faceA"],
         true <-
           {h["turn"], h["source"], h["address"], h["from"], h["toward"], h["presented"]} ==
             {b.turn, b.pocket, b.address, a, z, Enum.take(receipt["faceB"], 2)},
         true <-
           h["direction"] ==
             PublicSituationMachineTurnZero.Workshop.MaterialRibbon.unit(sub(z, a)),
         point = &CardRelationings.point(&1, chart),
         true <- near(f.center, point.(receipt["headTail"]["tail"]["point"])),
         [left, right, far_right, far_left] <- Enum.map(t["deformation"]["carried"], point),
         [lo, hi] <- f.ends,
         true <-
           near(lo, scale(add(left, far_left), 0.5)) and
             near(hi, scale(add(right, far_right), 0.5)),
         half = Computatorium.measures().footing_here,
         true <- 2 * half <= f.length,
         comparison = for(s <- [-half, half], do: add(f.center, scale(f.u, s))),
         rows =
           Enum.map(
             [lo, hi] ++ comparison ++ [point.(a), point.(z), left, right],
             &measure(&1, f, chart)
           ),
         true <- Enum.all?(rows, &(&1.inverse < 1.0e-9)) do
      %{
        chart: chart,
        turn: b.turn,
        phase: held.phase,
        pocket: b.pocket,
        address: b.address,
        frame: Map.take(f, [:center, :u, :v, :normal]),
        section: Enum.take(rows, 2),
        centered_footing_trial: Enum.slice(rows, 2, 2),
        screen_handle: Enum.slice(rows, 4, 2),
        carried_edge: Enum.drop(rows, 6),
        pin: course.pin,
        purchase_from: course.purchase_from,
        reliable_start: course.current.here,
        extent: course.current.extent,
        table_axis: nil,
        supported_pivot: nil,
        fitted_segment_pinning: nil
      }
    else
      _ -> nil
    end
  end

  def read(_, _, _), do: nil

  defp near(a, b), do: norm(sub(a, b)) < 1.0e-9

  defp measure(p, f, chart) do
    axes = [f.u, f.v, f.normal]
    q = Enum.map(axes, &dot(sub(p, f.center), &1))
    back = Enum.zip(axes, q) |> Enum.reduce(f.center, fn {d, k}, acc -> add(acc, scale(d, k)) end)
    native = CardRelationings.native_point(p, chart)

    %{
      point: p,
      local: q,
      native: native,
      inverse: max(norm(sub(back, p)), norm(sub(CardRelationings.point(native, chart), p)))
    }
  end
end
