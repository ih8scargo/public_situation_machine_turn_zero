defmodule PublicSituationMachineTurnZero.Floatationing.Storybooking do
  @moduledoc "Standing-derived purchases for the read-only World and local authored staging."

  alias PublicSituationMachineTurnZero.Workshop.MaterialRibbon, as: V

  @version "storybooking-diorama-v1"
  @slate "cb:slate"
  @crossing "plane/regarding"
  @epsilon 1.0e-7

  def registration(world, comparisons) do
    slate = Enum.find(world.stock, &(&1.id == @slate))
    face = hd(slate.faces)
    center = face |> Enum.reduce([0, 0, 0], &V.add/2) |> V.scale(1 / length(face))

    %{
      version: @version,
      standing: %{
        id: "cab-post/zero",
        revision: world.digest,
        side: "HERE",
        office: "FOR STANDING"
      },
      axis: world.inspection.axis,
      rail: world.rail.visible_interval,
      near: comparisons["next_square"],
      crossing: Enum.find(comparisons["planes"], &(&1["id"] == @crossing)),
      slate: %{id: slate.id, revision: slate.hash, point: center},
      qualification:
        "YELLOW · mounted near Square, Crossing receiver and signed SEAM unregistered"
    }
  end

  def new(registration, sealed) do
    %{
      revision: 0,
      registration: registration,
      purchase: nil,
      hold: false,
      sealed: sealed,
      notice: nil
    }
  end

  def read(state) do
    Map.take(state, [:revision, :purchase, :hold, :sealed, :notice])
  end

  def operate(state, revision, command) when revision == state.revision do
    case apply_command(state, command) do
      {:ok, next} -> {:ok, %{next | revision: revision + 1}}
      {:error, reason} -> {:error, %{state | notice: reason}}
    end
  end

  def operate(state, _, _),
    do: {:error, %{state | notice: "The standing changed. Take purchase again."}}

  defp apply_command(%{hold: false, purchase: nil} = s, {:near, id, point, source_revision}) do
    if source_revision == s.registration.standing.revision and
         finite?(s.registration.near, id, point) do
      {:ok,
       %{
         s
         | purchase: %{
             first: id,
             point: point,
             revision: source_revision,
             standing: s.registration.standing.id
           },
           notice: "Near Square comparison retained. Take the second Crossing purchase."
       }}
    else
      {:error, "Take purchase inside the registered near Square at its current source revision."}
    end
  end

  defp apply_command(
         %{purchase: %{first: _, revision: revision}} = s,
         {:crossing, id, point, revision}
       ) do
    if not Map.has_key?(s.purchase, :second) and finite?(s.registration.crossing, id, point) do
      {:ok,
       %{
         s
         | purchase: Map.put(s.purchase, :second, %{id: id, point: point}),
           notice:
             s.registration.qualification <> ". The NAV-STEPPING COB has no Confirmationing."
       }}
    else
      {:error, "The second purchase requires a separate finite point on the Crossing comparison."}
    end
  end

  defp apply_command(s, :cancel) do
    {:ok,
     %{
       s
       | hold: false,
         purchase: nil,
         notice: "Purchase released. The retained standing is unchanged."
     }}
  end

  defp apply_command(%{hold: false, purchase: nil} = s, {:hold_slate, @slate, revision}) do
    if revision == s.registration.slate.revision do
      {:ok, %{s | hold: true, notice: "The Slate is held for local IN-Stringing-Menting."}}
    else
      {:error, "The Slate source changed. Take purchase again."}
    end
  end

  defp apply_command(%{hold: true} = s, {:seal, text, save})
       when is_binary(text) and is_function(save, 2) do
    with true <- String.valid?(text) and byte_size(text) <= 256 and String.trim(text) != "",
         next <- staged(text, s.registration, s.sealed["revision"] + 1),
         :ok <- save.(s.sealed["revision"], next) do
      {:ok,
       %{
         s
         | hold: false,
           sealed: next,
           notice: "Local authored staging sealed. Finite onward passage is YELLOW."
       }}
    else
      false ->
        {:error, "Enter a short IN-Stringing-Menting before you relinquish the Slate."}

      {:stale, latest} ->
        {:ok,
         %{
           s
           | hold: false,
             sealed: latest,
             notice: "A newer authored revision already stands. Take purchase again."
         }}
    end
  end

  defp apply_command(_, _), do: {:error, "That Affordmenting is unavailable FROM this standing."}

  defp finite?(%{"id" => id} = face, id, [x, y, z] = point)
       when is_number(x) and is_number(y) and is_number(z) and
              abs(x) <= 32 and abs(y) <= 32 and abs(z) <= 32 do
    offset = V.sub(point, face["origin"])
    [u, v] = face["half_spans"]

    abs(V.dot(offset, face["n"])) <= @epsilon and
      abs(V.dot(offset, face["u"])) <= u + @epsilon and
      abs(V.dot(offset, face["v"])) <= v + @epsilon
  end

  defp finite?(_, _, _), do: false

  defp staged(text, registration, revision) do
    letters =
      text
      |> String.graphemes()
      |> Enum.with_index(1)
      |> Enum.map(fn {grapheme, ordinal} ->
        %{"id" => "slate/#{revision}/#{ordinal}", "ordinal" => ordinal, "grapheme" => grapheme}
      end)

    %{
      "revision" => revision,
      "text" => text,
      "letters" => letters,
      "source" => @slate,
      "source_revision" => registration.slate.revision,
      "standing_revision" => registration.standing.revision,
      "office" => "STAGING FOR STANDING",
      "receipt" => nil
    }
  end
end
