defmodule PublicSituationMachineTurnZero.Architecture.InauguralInspectioningTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Architecture.InauguralInspectioning, as: Inspectioning
  alias PublicSituationMachineTurnZeroWeb.HumanApplianceGallery

  @constitution "docs/architecture/constitutional-operationings/developmental-inscriptionings.md"
  @adjudication "giraffe/GIRAFFE-M01-M18-ADJUDICATIONS.md"

  test "an unexecuted Inspectioning returns the entire objection and a lawful continuation" do
    assert {:ok, state} = Inspectioning.request(Inspectioning.empty(), "commission")

    assert %{
             "reference" => "IA-01 · Tenth §FOURTEEN",
             "work" => "commission",
             "laboring" => "Furnish the appointed PRETEND commissioning",
             "required_evidence" => evidence,
             "inspection_standing" => "incomplete",
             "continuation" => continuation,
             "standing" => "objection",
             "overrideable" => true
           } = state["decision"]

    assert evidence =~ "57 directed Relationings"
    assert continuation =~ "Execute the local Inspectioning"
    assert state["inspection"] == nil
    assert {:error, :unrelated_request} = Inspectioning.request(state, "invented-work")
  end

  test "the explicit scoped fixture override inscribes the original objection without completing Inspectioning" do
    {:ok, blocked} = Inspectioning.request(Inspectioning.empty(), "commission")
    reference = blocked["decision"]["reference"]

    assert {:error, :unavailable_override} =
             Inspectioning.inscribe_fixture_override(blocked, "commission", reference, :unknown)

    assert {:error, :unavailable_override} =
             Inspectioning.inscribe_fixture_override(
               blocked,
               "labor",
               reference,
               :appointed_fixture_human
             )

    assert {:error, :unavailable_override} =
             Inspectioning.inscribe_fixture_override(
               blocked,
               "commission",
               "invented-reference",
               :appointed_fixture_human
             )

    assert {:ok, overridden} =
             Inspectioning.inscribe_fixture_override(
               blocked,
               "commission",
               reference,
               :appointed_fixture_human
             )

    assert [inscription] = overridden["overrides"]
    assert inscription["reference"] == "IA-02"
    assert inscription["authority"] =~ "PRETEND Human fixture"
    assert inscription["work"] == "commission"
    assert inscription["original_objection"] == blocked["decision"]
    assert inscription["inspection_standing"] == "incomplete"
    assert overridden["inspection"] == nil
    assert overridden["decision"]["standing"] == "available"
    assert overridden["decision"]["inspection_standing"] == "incomplete"

    assert {:error, :unavailable_override} =
             Inspectioning.inscribe_fixture_override(
               overridden,
               "commission",
               reference,
               :appointed_fixture_human
             )

    assert {:ok, other} = Inspectioning.request(overridden, "labor")
    assert other["decision"]["standing"] == "objection"
  end

  test "completed local source checks and simulated Human authority cannot alter the external boundary" do
    {:ok, inspected} = Inspectioning.inspect_inherited(Inspectioning.empty())
    assert inspected["inspection"]["standing"] == "complete"
    assert {:ok, available} = Inspectioning.request(inspected, "labor")
    assert available["decision"]["standing"] == "available"
    assert available["decision"]["inspection_standing"] == "complete"

    assert {:ok, blocked} = Inspectioning.request(available, "external")

    assert %{
             "standing" => "objection",
             "reference" => reference,
             "overrideable" => false
           } = blocked["decision"]

    assert {:error, :unavailable_override} =
             Inspectioning.inscribe_fixture_override(
               blocked,
               "external",
               reference,
               :appointed_fixture_human
             )
  end

  @tag :tmp_dir
  test "an omitted source and a substituted registered composition refuse the actual check", %{
    tmp_dir: tmp
  } do
    expected = Inspectioning.source_expectations()

    Enum.each(expected, fn {path, _hash} ->
      target = Path.join(tmp, path)
      File.mkdir_p!(Path.dirname(target))
      File.cp!(path, target)
    end)

    assert {:ok, exact} = Inspectioning.inspect_inherited(Inspectioning.empty(), tmp)
    assert exact["inspection"]["standing"] == "complete"

    removed = "docs/architecture/constitutional-invariants/ninth-protection-register.json"
    changed = "docs/architecture/inspectioning/one-working-machine/composition.json"
    File.rm!(Path.join(tmp, removed))
    File.write!(Path.join(tmp, changed), "{\"different\":true}")

    {:ok, refused} = Inspectioning.inspect_inherited(Inspectioning.empty(), tmp)
    assert refused["inspection"]["standing"] == "incomplete"

    measured =
      Map.new(refused["inspection"]["sources"], fn evidence ->
        {evidence["path"], evidence}
      end)

    refute measured[removed]["verified"]
    assert measured[removed]["sha256"] == nil
    refute measured[changed]["verified"]
    assert is_binary(measured[changed]["sha256"])
    assert {:ok, decision} = Inspectioning.request(refused, "labor")
    assert decision["decision"]["standing"] == "objection"
  end

  test "the live Gallery words match exact public reciprocal and morphological sources" do
    excerpt = HumanApplianceGallery.developmental_sample()
    assert String.contains?(File.read!(@constitution), excerpt)
    assert excerpt =~ "Standing FROM the NINTH THROUGH the ZEROETH,"
    assert excerpt =~ "and standing FROM the ZEROETH TOWARD the NINTH,"
    morphology = File.read!(@adjudication)

    for bearing <- HumanApplianceGallery.bearings() do
      assert morphology =~ "**#{bearing.words}**"
    end
  end
end
