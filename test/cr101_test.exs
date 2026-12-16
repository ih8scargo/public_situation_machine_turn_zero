defmodule CR101Test do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestStorybooking,
    DirectedSleeve,
    DirectedHarbor,
    FurnishingSurface
  }

  test "edge proximity does not put the plane on the directed segment" do
    plane = [[0, 0, 2], [1, 0, 2], [1, 1, 2], [0, 1, 2]]

    for {z, position} <- [{1, "beyond"}, {2, "boundary"}, {4, "boundary"}] do
      r = DirectedSleeve.trace([-1.0e-10, 0.5, 0], [-1.0e-10, 0.5, z], plane, "A")
      assert r.near_edge and r.position == position
      assert r.hit.parameter == 2 / z
      refute r.hit.inside
    end
  end

  test "a retained election never overwrites the carried section. A fresh aperture must agree" do
    t = %{
      "succession" => %{"office" => "retained-tunnel"},
      "deformation" => %{"fraction" => 0},
      "regarding" => %{"interpolation" => 0},
      "reciprocalSuccession" => %{"interpolation" => %{"fraction" => 0.75}}
    }

    assert %{prepared: 0.75, carried: 0} = AtRestStorybooking.phase(t)
    refute AtRestStorybooking.phase(put_in(t, ["succession", "office"], "new-aperture"))
    refute AtRestStorybooking.phase(put_in(t, ["deformation", "fraction"], 0.25))
    refute DirectedSleeve.read(t, "A", nil, nil, nil)
  end

  test "only an exact, confirmed range of graphemes on TWO survives readback" do
    text = "a 👩🏽‍🔬z"

    draft = %{
      "text" => text,
      "source" => "p",
      "address" => 3,
      "id" => "d",
      "digest" => FurnishingSurface.digest(text),
      "authored" => %{"descriptor" => %{"revision" => "r", "id" => "i", "path" => ["private"]}}
    }

    frame = %{"anchor" => %{}, "identity" => "f", "two" => %{"source" => "p", "address" => 3}}
    source = DirectedHarbor.source(frame, "saved", draft, nil)
    assert source.extent == 4
    refute DirectedHarbor.source(frame, "saved", Map.put(draft, "text", "other"), nil)
    refute DirectedHarbor.source(frame, "saved", Map.put(draft, "address", 2), nil)
    pick = %{"start" => 3, "count" => 1, "bearing" => "provision"}

    for invalid <- [
          %{"count" => 257},
          %{"count" => 3},
          %{"start" => 2},
          %{"start" => 0},
          %{"bearing" => "other"}
        ] do
      refute DirectedHarbor.fashion(source, Map.merge(pick, invalid))
    end

    range = DirectedHarbor.fashion(source, pick)
    record = Map.put(range, "occasion", "confirmed")
    save = fn r -> %{"harborLooking" => %{source.id => r}} end
    assert record == DirectedHarbor.current(source, save.(record))
    refute DirectedHarbor.current(source, save.(range))
    refute DirectedHarbor.current(source, save.(Map.put(record, "extra", true)))

    changed =
      DirectedHarbor.source(
        frame,
        "saved",
        put_in(draft, ["authored", "descriptor", "revision"], "s"),
        nil
      )

    refute DirectedHarbor.current(changed, save.(record))
    metadata = DirectedHarbor.metadata(source, record)
    assert metadata.particular == "👩🏽‍🔬"
    assert metadata.file == %{"id" => "i", "revision" => "r"}
    refute Map.has_key?(range, "text")
    refute Map.has_key?(metadata, :occasion)
  end

  test "the confirmed range has its own account independent of ROOMING receipts and grants" do
    frame = %{"identity" => "here", "holding" => "personal", "two" => %{"address" => [0, 0]}}

    source = %{
      id: "source",
      term: "term",
      file: %{"revision" => "file"},
      folder: [],
      pocket: "p",
      index: 1,
      phase: nil,
      text: "abc",
      extent: 3
    }

    pick = %{
      "source" => "source",
      "start" => 1,
      "count" => 2,
      "bearing" => "provision",
      "occasion" => "one"
    }

    ref = DirectedHarbor.metadata(source, pick).reference

    saved = %{
      "pathwayReceipts" => %{"x" => %{"toward" => "here"}},
      "agentGrants" => %{"g" => %{"rooming" => "here", "draftOnly" => true}},
      "pathwayOffers" => %{
        "k" => %{"from" => "here", "binding" => ref, "response" => "declined"},
        "other" => %{"from" => "elsewhere", "binding" => ref, "response" => "returned"}
      }
    }

    current = DirectedHarbor.inquiry(source, frame, saved, pick)
    assert current.received_here == 1 and current.draft_only
    assert current.particular.recorded_outcomes == %{"declined" => 1}
    assert current.particular.draft_on_original == "unappointed"
    next = DirectedHarbor.inquiry(source, frame, saved, Map.put(pick, "occasion", "two"))
    assert next.particular.recorded_outcomes == %{}
    empty = DirectedHarbor.inquiry(source, frame, saved, nil)
    assert empty.particular.replace_or_withdraw == "unavailable"
    assert empty.particular.recorded_outcomes == %{}
  end
end
