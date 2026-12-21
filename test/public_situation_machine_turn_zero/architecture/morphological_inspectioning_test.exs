defmodule PublicSituationMachineTurnZero.Architecture.MorphologicalInspectioningTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.InauguralInspectioning, as: Inspectioning
  alias PublicSituationMachineTurnZero.Architecture.MorphologicalInspectioning, as: Morphology

  test "new deformations require a recognizable shape and a unique inherited office" do
    assert %{"received" => "Bob-bining", "form" => "BOBBINING", "status" => "recognized"} =
             Morphology.recognize("Bob-bining", "The Stringing Line gathers from the supply.")

    assert %{"form" => "CO-BOBBINING", "status" => "recognized"} =
             Morphology.recognize("Co Bobbinin", "Chaining retains a reciprocal tether.")

    assert %{"status" => "unresolved", "form" => nil} =
             Morphology.recognize("Bob-bining", "This apparatus remains somewhere.")

    assert %{"status" => "unresolved", "form" => nil} =
             Morphology.recognize(
               "BOBBINING",
               "The Stringing Line has supply and a separate buoyant behavior on water."
             )

    assert %{"status" => "unresolved", "form" => nil} =
             Morphology.recognize("A rectangular frame", "Chaining retains the tether.")
  end

  test "the Twenty-Fourth correction applies to the differentiated reciprocal offices" do
    assert %{"received" => "COMING ONWARD", "form" => "COMMON ONWARD", "status" => "recognized"} =
             Morphology.recognize(
               "COMING ONWARD",
               "THREE furnishes the occasion with its reciprocal FOUR."
             )

    assert %{"form" => nil, "status" => "unresolved"} =
             Morphology.recognize("COMING ONWARD", "The next train is near.")
  end

  test "ceremonial, handling, contemporary and Gobbs offices retain their exact scope" do
    handling = "THIS ONE STEWARDLY CO-CAPTAIN CO-BOBBINING THING"
    ceremony = "The Stewardly Co-Bobbing"

    assert %{"received" => ^handling, "form" => ^handling, "office" => "historical handling"} =
             Morphology.recognize(handling, "")

    assert %{"received" => ^ceremony, "form" => ^ceremony, "office" => "ceremonial"} =
             Morphology.recognize(ceremony, "")

    assert %{"form" => "THIS STEWARDLY CO-CAPTAIN COB", "office" => "contemporary stewardly COB"} =
             Morphology.recognize("THIS STEWARDLY CO-CAPTAIN COB", "")

    assert %{"status" => "protected", "office" => "HELD Engineering constructioning"} =
             Morphology.recognize("Gobbs", "")

    assert %{"status" => "unresolved"} =
             Morphology.recognize("Gobs", "The Stringing Line gathers from the supply.")
  end

  test "the reappointed words require their particular contemporary office" do
    contemporary = "UP BY ONE THROUGH BY OUT BY ONE"
    earlier = "UP BY ONE THROUGHBY OUT BY ONE"

    assert %{"form" => ^contemporary, "status" => "protected"} =
             Morphology.recognize(contemporary, "")

    assert %{"received" => ^earlier, "form" => ^contemporary, "status" => "superseded"} =
             Morphology.recognize(earlier, "Contemporary Standing and Projectioning.")

    assert %{"received" => ^earlier, "form" => ^earlier, "status" => "historical"} =
             Morphology.recognize(earlier, "Historical signed Standing and Projectioning.")

    assert %{"status" => "unresolved", "form" => nil} = Morphology.recognize(earlier, "")

    assert %{"status" => "unresolved", "form" => nil} =
             Morphology.recognize(
               earlier,
               "Historical and contemporary Standing and Projectioning."
             )

    assert %{"status" => "unresolved", "form" => nil} =
             Morphology.recognize(
               "UP BY ONE, THROUGH BY OUT BY ONE",
               "Contemporary Standing and Projectioning."
             )

    assert %{"form" => "EX-TENTION-ING", "status" => "recognized"} =
             Morphology.recognize("extensioning", "The Line FOR Projectioning.")

    assert %{"form" => "EX-TENTS", "status" => "protected"} =
             Morphology.recognize("EX-TENTS", "A measured length.")

    assert %{"form" => "EN-VISIONIZING", "status" => "recognized"} =
             Morphology.recognize("ENVISIONIZING", "Contemporary formative Visionizing.")

    assert %{"status" => "unresolved"} =
             Morphology.recognize("Engineering", "Contemporary formative Visionizing.")

    assert %{"status" => "recognized", "form" => "RE-CLASPING"} =
             Morphology.recognize("reclasping", "The prepared Standing FROM WITHIN.")

    assert %{"status" => "recognized", "form" => "DE-FERING DE-FENCINGING"} =
             Morphology.recognize(
               "deferring defencing",
               "Determination and boundary removal and Placementing."
             )

    assert %{"status" => "unresolved"} =
             Morphology.recognize("deferring defencing", "Boundary removal.")

    assert %{"status" => "protected", "office" => "seated Standing"} =
             Morphology.recognize("RESTFULLYINGINGLYMENT", "")
  end

  @tag :tmp_dir
  test "omitted and substituted sources or specimen results keep morphology incomplete", %{
    tmp_dir: root
  } do
    Enum.each(Morphology.source_expectations(), fn {path, _expected} ->
      target = Path.join(root, path)
      File.mkdir_p!(Path.dirname(target))
      File.cp!(path, target)
    end)

    evidence = Morphology.inspect_morphologies(root)
    assert evidence["standing"] == "complete"
    assert Morphology.complete?(evidence)

    assert [first | rest] = evidence["specimens"]
    replaced = %{first | "form" => "BOBBINGING"}
    refute Morphology.complete?(%{evidence | "specimens" => [replaced | rest]})
    relocated = %{first | "context" => "Historical signed source."}
    refute Morphology.complete?(%{evidence | "specimens" => [relocated | rest]})
    refute Morphology.complete?(%{evidence | "specimens" => [first | evidence["specimens"]]})

    missing = "giraffe/REGISTER-OF-RECOGNIZABLE-DEFORMATIONINGS.md"
    protected = "giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md"

    historical = %{
      protected => "2c88047dccb6f9e2eb8841769cb3d842042528248b3c45dcd84f6ca0d1a2020b",
      missing => "1687a1e2a3762b00303a153c7d19f443a96f1dbc3fc29deabcaa584dd9932344"
    }

    prior_sources =
      Enum.map(evidence["sources"], fn source ->
        Map.put(source, "sha256", Map.get(historical, source["path"], source["sha256"]))
      end)

    assert Morphology.complete?(%{evidence | "sources" => prior_sources})

    mixed =
      Enum.map(evidence["sources"], fn
        %{"path" => ^missing} = source -> %{source | "sha256" => historical[missing]}
        source -> source
      end)

    refute Morphology.complete?(%{evidence | "sources" => mixed})

    changed = "docs/machine-instructionings/cob-alongside-source.txt"
    File.rm!(Path.join(root, missing))
    File.write!(Path.join(root, changed), "A different ceremonial source")

    failure = Morphology.inspect_morphologies(root)
    sources = Map.new(failure["sources"], &{&1["path"], &1})
    assert failure["standing"] == "incomplete"
    refute Morphology.complete?(failure)
    assert sources[missing]["sha256"] == nil
    refute sources[changed]["verified"]
  end

  test "incoming commissioning requires both IA-01 and IA-03 evidence" do
    assert {:ok, state} = Inspectioning.request(Inspectioning.empty(), "incoming")

    assert %{
             "reference" => "IA-03 · Eleventh §TWENTY-ONE",
             "inherited_standing" => "incomplete",
             "morphological_standing" => "incomplete",
             "inspection_standing" => "incomplete",
             "standing" => "objection"
           } = state["decision"]

    assert {:ok, inherited} = Inspectioning.inspect_inherited(state)
    assert inherited["decision"]["standing"] == "objection"
    assert inherited["decision"]["morphological_standing"] == "incomplete"

    assert {:ok, morphology} = Inspectioning.inspect_morphologies(state)
    assert morphology["decision"]["standing"] == "objection"
    assert morphology["decision"]["inherited_standing"] == "incomplete"

    assert {:ok, both} = Inspectioning.inspect_morphologies(inherited)
    assert both["decision"]["standing"] == "available"
    assert both["decision"]["inspection_standing"] == "complete"
    assert both["decision"]["morphological_standing"] == "complete"
  end

  test "the Eleventh fixture override retains the original objection and leaves both checks unfinished" do
    {:ok, blocked} = Inspectioning.request(Inspectioning.empty(), "incoming")
    reference = blocked["decision"]["reference"]

    assert {:error, :unavailable_override} =
             Inspectioning.inscribe_fixture_override(blocked, "incoming", reference, :unappointed)

    assert {:ok, overridden} =
             Inspectioning.inscribe_fixture_override(
               blocked,
               "incoming",
               reference,
               :appointed_fixture_human
             )

    assert [inscription] = overridden["overrides"]
    assert inscription["authority"] =~ "Eleventh"
    assert inscription["reference"] == "IA-02"
    assert inscription["checkpoint"] == Morphology.checkpoint()
    assert inscription["original_objection"] == blocked["decision"]
    assert inscription["inspection_standing"] == "incomplete"
    assert overridden["inspection"] == nil
    assert overridden["morphology"] == nil
    assert overridden["decision"]["standing"] == "available"
    assert overridden["decision"]["morphological_standing"] == "incomplete"

    assert {:ok, legacy} = Inspectioning.request(overridden, "commission")
    assert legacy["decision"]["standing"] == "objection"
    assert legacy["decision"]["reference"] == "IA-01 · Tenth §FOURTEEN"

    assert {:ok, external} = Inspectioning.request(overridden, "external")
    refute external["decision"]["overrideable"]

    assert {:error, :unavailable_override} =
             Inspectioning.inscribe_fixture_override(
               external,
               "external",
               external["decision"]["reference"],
               :appointed_fixture_human
             )
  end
end
