defmodule PublicSituationMachineTurnZero.Grounding.FourAReturn do
  @moduledoc false

  alias PublicSituationMachineTurnZero.Architecture.FurnishingSurface
  alias PublicSituationMachineTurnZero.Grounding.SeventeenthReference

  def condition(nil, _draft), do: {:ok, nil}

  def condition(
        %{"resource" => resource, "threshold" => threshold},
        %{"digest" => term, "authored" => %{"descriptor" => %{"revision" => file} = descriptor}} =
          draft
      )
      when is_binary(resource) and byte_size(resource) in 1..64 and is_integer(threshold) and
             threshold in -100..100 and is_binary(term) and is_binary(file) do
    if is_nil(draft["course"]) do
      predicate = %{"resource" => resource, "threshold" => threshold}

      {:ok,
       Map.put(
         predicate,
         "revision",
         revision({Map.take(descriptor, ~w(id source revision)), term, predicate})
       )}
    else
      :error
    end
  end

  def condition(_, _), do: :error

  def received(receipt, %{"condition" => %{} = condition, "nonce" => nonce}) do
    occurrence = revision({receipt["id"], receipt["from"], receipt["toward"], condition, nonce})
    Map.merge(receipt, %{"id" => occurrence, "condition" => condition})
  end

  def received(receipt, _), do: receipt

  def election(
        %{"id" => id, "from" => author, "toward" => pupil, "condition" => condition} = receipt,
        %{"identity" => pupil},
        lane,
        standing_revision
      )
      when is_map(condition) do
    reference = lane["particularReference"]
    fountain = get_in(lane, ["fountain", "resource"])

    with true <- SeventeenthReference.current?(reference, lane["pittoning"]),
         %{"id" => resource, "kind" => "callable"} <- fountain,
         true <- resource == condition["resource"] do
      {:ok,
       %{
         "occurrence" => id,
         "author" => author,
         "pupil" => pupil,
         "term" => receipt["digest"],
         "sourceRevision" => receipt["file"]["revision"],
         "condition" => condition,
         "pinning" => reference_identity(reference),
         "operationRevision" => standing_revision
       }}
    end
  end

  def election(_, _, _, _), do: :error

  def current?(%{"pinning" => pinning}, lane) do
    reference = lane["particularReference"]

    SeventeenthReference.current?(reference, lane["pittoning"]) and
      reference_identity(reference) == pinning
  end

  defp reference_identity(reference), do: Map.take(reference, ~w(id revision pittoning))

  def public_result(record, %{"occurrence" => occurrence} = binding) do
    %{
      "id" => revision({binding, record}),
      "occurrence" => occurrence,
      "from" => binding["pupil"],
      "toward" => binding["author"],
      "conditionRevision" => binding["condition"]["revision"],
      "sourceRevision" => binding["sourceRevision"],
      "term" => binding["term"],
      "result" => Map.take(record["output"], ~w(turn value unit))
    }
  end

  defp revision(value),
    do: FurnishingSurface.digest(:erlang.term_to_binary(value, [:deterministic]))
end
