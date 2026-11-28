defmodule PublicSituationMachineTurnZero.Floatationing.StorybookingTest do
  use PublicSituationMachineTurnZeroWeb.ConnCase, async: true

  alias PublicSituationMachineTurnZero.Floatationing.{
    Commissioning90544,
    Diorama,
    Storybooking,
    StorybookingStaging
  }

  setup_all do
    %{registration: Storybooking.registration(Diorama.build(), Commissioning90544.witness())}
  end

  test "two signed finite purchases remain separate and withhold Confirmationing", %{
    registration: r
  } do
    standing = r.standing.revision
    near = r.near["origin"]
    crossing = r.crossing["origin"]
    s = Storybooking.new(r, %{"revision" => 0})

    assert {:error, _} =
             Storybooking.operate(s, 0, {:crossing, r.crossing["id"], crossing, standing})

    assert {:error, _} =
             Storybooking.operate(s, 0, {:near, r.near["id"], [6, 1.45, -1.9], standing})

    assert {:error, _} = Storybooking.operate(s, 0, {:near, r.near["id"], near, "obsolete"})
    assert {:ok, one} = Storybooking.operate(s, 0, {:near, r.near["id"], near, standing})

    assert {:error, _} =
             Storybooking.operate(one, 0, {:crossing, r.crossing["id"], crossing, standing})

    assert {:error, _} = Storybooking.operate(one, 1, {:crossing, r.near["id"], near, standing})

    assert {:ok, two} =
             Storybooking.operate(one, 1, {:crossing, r.crossing["id"], crossing, standing})

    assert two.purchase.second.id == r.crossing["id"]
    assert two.notice =~ "YELLOW"
    assert two.sealed == s.sealed
    assert {:error, _} = Storybooking.operate(two, 2, :re_step)
    assert {:ok, released} = Storybooking.operate(two, 2, :cancel)
    assert released.purchase == nil
  end

  test "local Slate requires hold, preserves exact graphemes and seals once", %{registration: r} do
    id = Ecto.UUID.generate()
    save = &StorybookingStaging.save(id, &1, &2)
    s = Storybooking.new(r, StorybookingStaging.fetch(id))
    assert {:error, _} = Storybooking.operate(s, 0, {:seal, "first", save})
    assert {:ok, held} = Storybooking.operate(s, 0, {:hold_slate, r.slate.id, r.slate.revision})
    assert {:error, _} = Storybooking.operate(held, 1, {:seal, "   ", save})
    assert {:ok, sealed} = Storybooking.operate(held, 1, {:seal, " É ", save})
    assert Enum.map(sealed.sealed["letters"], & &1["grapheme"]) == [" ", "É", " "]
    assert sealed.sealed["text"] == " É "
    assert sealed.sealed["receipt"] == nil
    assert StorybookingStaging.fetch(id) == sealed.sealed
    assert {:error, _} = Storybooking.operate(sealed, 1, {:seal, "again", save})
    assert {:ok, reopened} = Storybooking.operate(held, 1, {:seal, "another tab", save})
    assert reopened.sealed == sealed.sealed
    assert reopened.notice =~ "newer authored revision"
    assert StorybookingStaging.fetch(id) == sealed.sealed
  end
end
