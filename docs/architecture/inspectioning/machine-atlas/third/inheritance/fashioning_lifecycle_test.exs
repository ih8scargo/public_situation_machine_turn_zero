defmodule PublicSituationMachineTurnZero.Inspectioning.FashioningLifecycleTest do
  use ExUnit.Case, async: true

  import Ecto.Query
  alias Ecto.Adapters.SQL.Sandbox

  alias PublicSituationMachineTurnZero.Floatationing.{
    Commissioning90544,
    Diorama,
    Storybooking,
    StorybookingStaging
  }

  alias PublicSituationMachineTurnZero.Repo
  alias PublicSituationMachineTurnZero.Workshop.SnailBody

  setup_all do
    %{registration: Storybooking.registration(Diorama.build(), Commissioning90544.witness())}
  end

  setup do
    owner = Sandbox.start_owner!(Repo)
    on_exit(fn -> Sandbox.stop_owner(owner) end)
    %{browser: Ecto.UUID.generate()}
  end

  test "a local hold protects the sealed result through refusal, cancel, and local seal", ctx do
    r = ctx.registration
    initial = Storybooking.new(r, StorybookingStaging.fetch(ctx.browser))
    hold = {:hold_slate, r.slate.id, r.slate.revision}
    save = &StorybookingStaging.save(ctx.browser, &1, &2)

    assert {:error, _} = command(initial, {:seal, "Ordinary input", save})
    assert {:ok, held} = command(initial, hold)
    assert held.hold and held.purchase == nil

    for attempt <- [
          hold,
          {:near, r.near["id"], r.near["origin"], r.standing.revision},
          {:seal, " ", save},
          :re_step
        ] do
      assert {:error, refused} = command(held, attempt)
      assert Map.delete(refused, :notice) == Map.delete(held, :notice)
      assert StorybookingStaging.fetch(ctx.browser) == initial.sealed
    end

    assert {:ok, released} = command(held, :cancel)
    refute released.hold
    assert released.registration == held.registration
    assert released.sealed == held.sealed
    assert revisions(ctx.browser) == []

    assert {:ok, again} = command(released, hold)
    assert {:ok, sealed} = command(again, {:seal, "Écho", save})
    refute sealed.hold
    assert sealed.sealed["office"] == "STAGING FOR STANDING"
    assert sealed.sealed["source_revision"] == r.slate.revision
    assert sealed.sealed["receipt"] == nil
    assert Enum.map(sealed.sealed["letters"], & &1["grapheme"]) == ["É", "c", "h", "o"]
    assert {:error, denied} = command(sealed, :re_step)
    assert Map.delete(denied, :notice) == Map.delete(sealed, :notice)
    assert revisions(ctx.browser) == [{1, sealed.sealed}]
  end

  test "two local holds can coexist; compare-and-save protects sealed versions, not the hold",
       ctx do
    r = ctx.registration
    hold = {:hold_slate, r.slate.id, r.slate.revision}
    same_start = StorybookingStaging.fetch(ctx.browser)
    save = &StorybookingStaging.save(ctx.browser, &1, &2)

    # Equivalent to two mounts that both fetched the same browser-local record.
    assert {:ok, first} = command(Storybooking.new(r, same_start), hold)
    assert {:ok, second} = command(Storybooking.new(r, same_start), hold)
    assert first.hold and second.hold

    assert {:ok, sealed_one} = command(first, {:seal, "First revision", save})
    assert {:ok, stale} = command(second, {:seal, "Competing draft", save})
    assert stale.notice =~ "newer authored revision"
    refute stale.hold
    assert stale.sealed == sealed_one.sealed

    initial_two = Storybooking.new(r, StorybookingStaging.fetch(ctx.browser))
    assert {:ok, next} = command(initial_two, hold)
    assert {:ok, sealed_two} = command(next, {:seal, "Second revision", save})
    assert revisions(ctx.browser) == [{1, sealed_one.sealed}, {2, sealed_two.sealed}]
    assert StorybookingStaging.fetch(ctx.browser) == sealed_two.sealed

    # Storage readback of the older row is evidence of retention, not a File File operation.
    assert sealed_one.sealed["text"] == "First revision"
    assert sealed_two.sealed["text"] == "Second revision"
    assert sealed_one.sealed["receipt"] == nil and sealed_two.sealed["receipt"] == nil
  end

  test "historical Needle return accounts for loose String before another take" do
    assert {:ok, held} = SnailBody.operate(SnailBody.new(), :take)
    assert {:ok, issued} = SnailBody.operate(held, {:withdraw, 1500})
    assert {:ok, written} = SnailBody.operate(issued, {:quill, "Preserve the authored specimen"})
    assert {:ok, returned} = SnailBody.operate(written, :return)
    assert returned["held"] == nil
    assert returned["needle"] == "gathering"
    assert returned["outstanding"] == 1500
    assert returned["material"] == written["material"]
    assert {:error, :condition} = SnailBody.operate(returned, :take)
    assert {:error, :condition} = SnailBody.operate(returned, {:gather, 1501})

    assert {:ok, partial} = SnailBody.operate(returned, {:gather, 1000})
    assert partial["outstanding"] == 500
    assert {:error, :condition} = SnailBody.operate(partial, :take)
    assert {:ok, recovered} = SnailBody.operate(partial, {:gather, 500})
    assert recovered["needle"] == "inkwell"
    assert recovered["outstanding"] == 0
    assert recovered["withdrawn"] == recovered["gathered"]
    assert recovered["ready_for_pinning"]
    assert recovered["material"] == written["material"]

    assert {:ok, next} = SnailBody.operate(recovered, :take)
    refute next["held"] == held["held"]
    assert next["material"] == written["material"]
  end

  defp command(state, operation), do: Storybooking.operate(state, state.revision, operation)

  defp revisions(id) do
    Repo.all(
      from r in "storybooking_staging_records",
        where: r.id == ^id,
        order_by: r.revision,
        select: {r.revision, r.standing}
    )
  end
end
