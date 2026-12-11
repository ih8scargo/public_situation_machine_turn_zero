defmodule PublicSituationMachineTurnZero.Architecture.EighteenthFilingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.EighteenthFiling, as: Filing
  alias PublicSituationMachineTurnZeroWeb.EighteenthInspectioningLive, as: Appliance
  alias PublicSituationMachineTurnZeroWeb.PrivateMachine

  setup do
    {:ok, filing} = Filing.fetch()
    %{filing: filing, initial: Filing.initial(filing)}
  end

  test "the two actual files supply their independent retained sources and localities", context do
    [book, garden] = context.filing["materials"]
    assert book["filing"]["path"] != garden["filing"]["path"]
    assert book["filing"]["revision"] != garden["filing"]["revision"]
    assert book["inscription"] != garden["inscription"]

    {:ok, elected} = inspect_operation(context, :point, %{"id" => book["id"]})
    cross = %{"id" => garden["id"], "locus" => garden["id"] <> "/two-through-seven"}
    assert {:error, _} = inspect_operation(context, :hold, cross, elected)

    own = %{"id" => book["id"], "locus" => book["id"] <> "/two-through-seven"}

    assert {:error, _} =
             inspect_operation(context, :hold, %{own | "locus" => cross["locus"]}, elected)

    {:ok, held} = inspect_operation(context, :hold, own, elected)
    assert held.recovered["term"] == book["term"]
    assert held.recovered["hereHere"] == book["address"]
    assert held.recovered["receipt"] == nil
    assert {:error, _} = inspect_operation(context, :five, %{}, held)
    {:ok, from_ninth} = inspect_operation(context, :ninth, %{}, held)
    assert from_ninth.configuration == 9
    assert from_ninth.subject == "ninth"
    assert from_ninth.recovered == held.recovered
    assert {:ok, ^elected} = inspect_operation(context, :return, %{}, from_ninth)
    {:ok, gardening} = inspect_operation(context, :point, %{"id" => garden["id"]}, held)
    assert gardening.recovered == nil
    assert {:ok, second} = inspect_operation(context, :hold, cross, gardening)
    assert second.recovered["turn"] == garden["turn"]
  end

  test "an identified Thing, folding, lanterns and election preserve read-only authority",
       context do
    assert {:error, _} = inspect_operation(context, :point, %{"id" => "unregistered-room"})
    {:ok, selected} = inspect_operation(context, :point, %{"id" => "bar"})
    assert selected.configuration == 3
    {:ok, lowered} = inspect_operation(context, :fold, %{"direction" => "down"}, selected)
    assert lowered.apron == "down"
    {:ok, locally_lit} = inspect_operation(context, :lantern, %{"index" => 0}, lowered)
    assert locally_lit.lanterns == [false, true]

    {:ok, across} =
      inspect_operation(
        context,
        :configuration,
        %{"course" => "across", "ordinal" => 4},
        locally_lit
      )

    assert across.course == "across"
    assert across.configuration == 4
    assert across.registration == context.initial.registration
    assert across.authority == %{"acquisition" => false, "receipt" => nil, "writes" => false}
  end

  test "PUFFING and POOFING require separate and ordered PRETEND acts", context do
    assert {:error, _} = inspect_operation(context, :poof, %{})
    {:ok, within} = inspect_operation(context, :puff, %{})
    assert {:error, _} = inspect_operation(context, :poof, %{}, within)
    [room | _] = context.filing["theatre"]["rooms"]
    {:ok, elected} = inspect_operation(context, :point, %{"id" => room["id"]}, within)
    assert {:ok, %{stage: "pocketing"}} = inspect_operation(context, :poof, %{}, elected)
  end

  test "unknown and legacy material events are refused at the actual LiveView boundary",
       context do
    socket =
      Phoenix.Component.assign(%Phoenix.LiveView.Socket{},
        eighteenth: true,
        filing: context.filing,
        eighteenth_state: context.initial
      )

    for event <- ["confirm_readback", "fountain_acquire", "gallery_appoint", "sixteenth_paint"] do
      assert {:reply, %{error: message}, ^socket} = Appliance.handle_event(event, %{}, socket)
      assert message =~ "read-only"
    end

    for operation <- ["write", "acquire", "receipt", "re-step", "re-zippering", "install"] do
      assert {:reply, %{error: message}, ^socket} =
               Appliance.handle_event("eighteenth", %{"operation" => operation}, socket)

      assert message =~ "HELD"
    end
  end

  test "private build status reads the Eighteenth filing without the older database fixture" do
    conn =
      Plug.Test.conn(:get, "/machine/status")
      |> Plug.Test.init_test_session(%{
        "appliance_presentation" => "eighteenth",
        "appliance_build" => "eighteenth-fixture-witness"
      })
      |> PrivateMachine.status(%{})

    assert conn.status == 200
    assert conn.resp_body == "PSM private appliance eighteenth-fixture-witness"
  end

  defp inspect_operation(context, operation, fields, state \\ nil) do
    Filing.inspect(
      state || context.initial,
      context.filing,
      Map.put(fields, "operation", to_string(operation))
    )
  end
end
