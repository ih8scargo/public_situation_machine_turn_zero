defmodule PublicSituationMachineTurnZero.Architecture.ProjectioningLawTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.{
    AtRestHarbor,
    AtRestScene,
    BoundedStageOne,
    CardMotor,
    CardRelationings,
    ConditionalCorrespondencing,
    HelicalNext,
    InscriptionResolution,
    ProjectioningLaw,
    RoundaboutRegarding
  }

  test "the available Cage and signed phase observations keep integrated qualification closed" do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    phase = BoundedStageOne.phase_registration(sources)
    law = ProjectioningLaw.read(phase)
    assert law.catalogue.inscription == "THE PUBLIC SITUATION MACHINE"
    assert length(law.catalogue.letters) == 25

    assert [
             %{id: "inscription-letter-18", glyph: "N", interval: [0.68, 0.72]},
             %{id: "inscription-letter-19", glyph: "M", interval: [0.72, 0.76]}
           ] = Enum.slice(law.catalogue.letters, 17, 2)

    assert_in_delta phase.margin, -0.15, 1.0e-9
    assert phase.closed_eye.a.hit.inside
    refute phase.closed_light.a.hit.inside
    refute phase.closed_light.b.hit.inside
    assert law.opening.phase.moving_pan_polygon == nil
    assert {:error, [bar, opening, half_turn, gallery]} = ProjectioningLaw.require_integrated(law)
    assert bar =~ "26-to-25"
    assert opening =~ "forward"
    assert half_turn =~ "ASSENT"
    assert gallery =~ "Cage-to-Gallery"

    letters = InscriptionResolution.letters()
    [first, second | remaining] = letters

    for changed <- [
          Enum.drop(letters, 3),
          [second, first | remaining],
          [first, first | remaining],
          put_in(letters, [Access.at(17), "samples", Access.at(-1), "purchase"], 17.5)
        ] do
      assert {:error, [refusal]} =
               phase |> ProjectioningLaw.read(changed) |> ProjectioningLaw.require_integrated()

      assert refusal =~ "ordered native 25-letter"
    end
  end

  test "Harbor and Gauge Regarding keep the positive signed read and the actual block" do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    harbor = AtRestHarbor.read(sources)
    phase = BoundedStageOne.phase_registration(sources)
    result = ProjectioningLaw.harbor_mouthing(harbor, phase, CardMotor.initial())
    assert result.gauge.title == "THIS ONE OSCILLATIONING AIRINESS GAUGE"
    assert result.authority == "50413a6d8308522dba4876ce8d1e9ddd88879d1f"

    for face <- ["A", "B"] do
      sign = result.charts[face]
      assert sign.regarding.available
      assert_in_delta sign.regarding.finite_four.forward_parameter, 1.0, 1.0e-12
      assert sign.regarding.finite_four.exterior_uv |> hd() > 1
      assert sign.regarding.inverse_residual < 1.0e-12
      assert sign.passage.standing == "REFUSED"
      [entry, exit] = sign.passage.interval
      assert_in_delta entry, 0.18367346938775564, 1.0e-12
      assert_in_delta exit, 0.30612244897959245, 1.0e-12
      assert sign.passage.extent > 0
      assert_in_delta sign.passage.seat_pan_margin, -0.15, 1.0e-9
      refute sign.passage.closed_light.inside
      assert sign.passage.opened_polygon == nil
    end

    assert Enum.map(result.charts["A"].passage.signed_block, &CardRelationings.point(&1, "B")) ==
             result.charts["B"].passage.signed_block
  end

  test "the elected Horn uses the signed Ribbon trial and the surveyed column with release held" do
    sources = Map.new(AtRestScene.read().things, &{&1.id, &1})
    phase = BoundedStageOne.phase_registration(sources)
    trials = ProjectioningLaw.horn_trials()
    cards = CardMotor.initial()
    selected = %{"ship" => "approaching", "hand" => -1, "receiver" => phase.receiver}
    assert {:ok, a} = ProjectioningLaw.horn_regarding(trials, phase, cards, "A", selected)

    assert {:ok, b} =
             ProjectioningLaw.horn_regarding(trials, phase, cards, "B", %{selected | "hand" => 1})

    assert a.steering_column.endpoints == [[3, 1.5, -2.48], [3, 1.5, -2.36]]

    assert Enum.map(a.steering_column.endpoints, &CardRelationings.point(&1, "B")) ==
             b.steering_column.endpoints

    assert Enum.map(a.receiving.prepared_face, &CardRelationings.point(&1, "B")) ==
             b.receiving.prepared_face

    assert a.ribbon.appointed_hand == nil
    assert a.steering_column.signed_ribbon_to_column == nil

    for {actual, expected} <- [
          {Enum.take_every(a.ribbon.trace, 4), [0, -90, -180]},
          {Enum.take_every(b.ribbon.trace, 4), [0, 90, 180]}
        ] do
      Enum.zip_with(actual, expected, &assert_in_delta(&1.degrees, &2, 1.0e-9))
    end

    refute Enum.at(a.ribbon.trace, 4).normal == Enum.at(b.ribbon.trace, 4).normal

    own = %{selected | "ship" => "own"}

    assert {:ok, %{ribbon: nil, receiving: %{own_ship_reference: "ZERO,ZERO"}}} =
             ProjectioningLaw.horn_regarding(trials, phase, cards, "A", own)

    assert {:error, "The same Letter refuses a duplicate roll."} =
             ProjectioningLaw.horn_release(phase, Map.put(selected, "already_rolled", true))

    assert {:error, "The Horn refuses the wrong receiving locality."} =
             ProjectioningLaw.horn_release(phase, %{selected | "receiver" => "ROOMING/02"})

    assert {:error, hand} = ProjectioningLaw.horn_release(phase, %{selected | "hand" => 0})
    assert hand =~ "unregistered hand"
    assert {:error, refusal} = ProjectioningLaw.horn_release(phase, selected)
    assert refusal =~ "assenting"
  end

  test "the Horn reads the exact pending Return without qualifying an early release" do
    cards = CardMotor.initial()
    pocket = "rooming:pretend/01/pocketing/02"

    story = %{
      phase: "prepared",
      chart: "A",
      term: "term",
      turn: 2,
      pocket: pocket,
      address: [0, 0],
      order: "order",
      road: "road"
    }

    lock = %{
      token: "lock",
      pending_buttoning: %{
        "frame" => "frame",
        "pending" => "pending",
        "election" => "election",
        "pin" => "pin"
      },
      prepared: %{
        draft_revision: story.term,
        preceding: story.turn,
        pocket: pocket,
        address: story.address,
        documented_source: %{"descriptor" => %{"id" => "file", "revision" => "revision"}},
        head: %{"source" => "head"},
        tail: %{"source" => "tail"}
      }
    }

    assert {:ok, reading} = ConditionalCorrespondencing.pending_return(story, lock, "lock", cards)
    assert reading.pocket == pocket
    assert reading.file["revision"] == "revision"
    assert reading.cupping.requested
    assert reading.cupping.twist.applied == false
    assert reading.ear.prepared.cup == [3, 1.81, -3.69]
    assert reading.ear.retained == []
    assert reading.ear.oag == nil
    assert reading.ear.qualified_resounding == nil
    assert reading.ear.operative_tone == nil
    assert reading.ear.observationing_bell == nil
    assert reading.direction == "Sail Cloth FROM BEHIND standing TOWARD"
    assert reading.released == false
    assert reading.out_reading == nil

    assert {:error, "The Lanterning Bugs have not qualified this UN-BUTTONING."} =
             CardMotor.command(cards, :ft, "ordinary_unbutton", %{
               "turn" => "2",
               "digest" => "term"
             })

    earlier_rule =
      put_in(cards, ["theatre_standing"], %{
        "ordinary_rule" => %{"revision" => "earlier", "antecedent" => 1, "count" => 2}
      })

    assert {:ok, %{lanterning: nil}} =
             ConditionalCorrespondencing.pending_return(story, lock, "lock", earlier_rule)

    for {corrupt_story, corrupt_lock, token} <- [
          {story, lock, "old"},
          {%{story | chart: "B"}, lock, "lock"},
          {%{story | phase: "acquired"}, lock, "lock"},
          {%{story | term: "changed"}, lock, "lock"},
          {%{story | turn: 3}, lock, "lock"},
          {%{story | pocket: "other"}, lock, "lock"},
          {%{story | address: [1, 0]}, lock, "lock"},
          {story, %{lock | pending_buttoning: nil}, "lock"},
          {story, put_in(lock, [:prepared, :documented_source], nil), "lock"}
        ] do
      assert {:error, _} =
               ConditionalCorrespondencing.pending_return(
                 corrupt_story,
                 corrupt_lock,
                 token,
                 cards
               )
    end
  end

  test "World coil and historical Rail rows recover separate signed course measures" do
    reference = HelicalNext.reference().roundabout
    a = RoundaboutRegarding.read(reference, "A")
    b = RoundaboutRegarding.read(reference, "B")
    assert a.quarters == [0, 24, 48, 72, 96, 120, 144]
    assert length(a.stations) == 145
    station = Enum.at(a.stations, 96)
    assert station.degrees == 360
    assert_in_delta station.axial_a, -1, 1.0e-12
    assert_in_delta station.developed, 5.433521576, 1.0e-9
    assert_in_delta station.chord, 1, 1.0e-12
    assert Enum.at(b.stations, 96).regarded == CardRelationings.point(station.a, "B")
    assert a.rail.count == 169
    [_, at_24, _, _, at_96] = a.rail.stations
    assert at_24.a == [4, 1.43, -2.62]
    assert at_96.a == [7.4, 0.71, -4.52]
    assert station.a != at_96.a
    assert a.next_landing.receiving == nil

    rows =
      "docs/architecture/inspectioning/machine-atlas/third/rail-source.json"
      |> File.read!()
      |> Jason.decode!()
      |> Map.fetch!("samples")

    assert %{refusal: _} = RoundaboutRegarding.register_rail(Enum.reverse(rows), reference.seat)

    reflected = update_in(rows, [Access.at(96), "source", Access.at(0)], &(-&1))
    assert %{refusal: _} = RoundaboutRegarding.register_rail(reflected, reference.seat)
  end
end
