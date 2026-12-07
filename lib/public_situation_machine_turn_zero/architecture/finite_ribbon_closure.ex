defmodule PublicSituationMachineTurnZero.Architecture.FiniteRibbonClosure do
  @moduledoc "Source-addressed finite Ribbon handoffs and their measured qualification in the ordinary Holding."

  alias PublicSituationMachineTurnZero.Architecture.{
    Bearingings,
    CardRelationings,
    CardThreshold,
    CivicInstrument,
    Computatorium,
    EmbodiedRegarding,
    FurnishingSurface,
    ProjectioningManifold,
    SeamContacts,
    TheatreStanding
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [norm: 1, sub: 2, unit: 1]

  @source_revision "38bd0b490124a7bf8c1ddbbd245690b9004c46b5"
  @comparison_epsilon 1.0e-9

  def read(cards, ribbon, upstanding, approach, reference \\ nil) do
    [wall, ninth, wedging, mixing, gallery] = ribbon["joints"]
    carrier = ribbon["section"]
    reservation = ribbon["reservation"]
    identity = ribbon["identity"]

    receipt =
      matching_receipt(TheatreStanding.current_turn(cards)["reciprocalSuccession"], identity)

    crossing = crossing(ribbon, upstanding, approach)
    stock = stock(ribbon)

    rows = [
      row(
        "P1",
        "Bodily issue and first occupied section",
        nil,
        ["P2", "P5"],
        "twentieth-c-relationings.json#/paths/c-voice/0 · civic-registration.json#/registration",
        ["bodilyOrigin.exactOrigin", "mountedVoiceToCage", "carrierThickness"],
        "Recover the source-bound bodily origin, mounted Voice/Cage transform and thickness of this same authored carrier.",
        %{
          "body" => reservation["bodilyOrigin"],
          "mouthToCage" => reservation["voiceToOpeningResidual"],
          "cageFrame" => reservation["frame"],
          "comparisonVoiceTransform" => reservation["proposedVoiceTransform"],
          "mountedVoiceToCage" => nil,
          "comparisonCap" => reservation["leadingCap"],
          "opening" => reservation["opening"],
          "capRimMargins" => reservation["capRimMargins"],
          "sourceInverseResidual" => reservation["sourceInverseResidual"],
          "section" => stock
        }
      ),
      row(
        "P2",
        "Inner aperture, held Bar and Wall S-E-A-M",
        "P1",
        ["P3", "P6"],
        "twentieth-c-relationings.json#/seam/halfSections · TransverseRegarding.elected_incidence/5",
        ["P1.occupiedExit", "mountedWallAperture", "secondDirectedContact"],
        "Recover the P1 occupied exit and the mounted Wall aperture before qualifying a second directed material contact.",
        wall_reading(wall, carrier)
      ),
      row(
        "P3",
        "Central Crossing and approaching PINNING",
        "P2",
        ["P4", "P6"],
        "civic-registration.json#/cross · twentieth-c-relationings.json#/paths/c-seam-quarter/0",
        ["P2.occupiedExit", "mountedApproachingPinning", "directedFiniteEntry"],
        "The native quarter supplies a directed Crossing comparison. The occupied carrier and its approaching PINNING mount remain unqualified.",
        crossing
      ),
      row(
        "P4",
        "HERE/THERE, Tongue and Landinging",
        "P3",
        ["P7"],
        "twentieth-c-relationings.json#/tongue · ConstitutionalAlignment.read_turn/3",
        ["P3.directedFiniteEntry", "mountedTongueHeightRegister", "P7.receivingPurchase"],
        "Recover the mounted Tongue height and finite receiving purchase before a second occupied RE-STEP.",
        wedging_reading(wedging, upstanding)
      ),
      row(
        "P5",
        "Valve, Collar and Horn",
        "P1",
        ["P7"],
        "ClaspedSections.valve/0 · operating-witness.json#/route/native/refusals/0",
        [
          "P1.carrierThickness",
          "occupiedValveExit",
          "orderedCollarEntry",
          "occupiedHornContinuation"
        ],
        "Station 24 refuses in the native Pan. The actual shared Valve exit, Collar entry and Horn continuation are still open.",
        Map.take(
          mixing,
          ~w(frames sectionReadings station24 aboveClosure cylinder nativeValveSections collar horn historicalFiniteEntries seat workingTable)
        )
      ),
      row(
        "P6",
        "Mounted NINTH and RE-Surfacing Return",
        "P2",
        ["P8"],
        "Computatorium.ninth_join/0 · perch-plates/measurements.json#/perchTrial",
        [
          "P2.mountedWallAperture",
          "P3.mountedApproachingPinning",
          "P8.returningSection",
          "fittedMount"
        ],
        "The registered DOWN/OUT optical read has its own scope. The returning occupied section and its mounted NINTH receiver are unregistered.",
        ninth_reading(ninth, upstanding)
      ),
      row(
        "P7",
        "Gallery Floor, Road and Footing",
        "P4",
        ["P8"],
        "RoadRelationings.read/4 · J05/J06 · CardThreshold pockets",
        ["P4.occupiedPurchase", "finiteFootingSupport", "sweptStockClearance"],
        "The inherited Footing probe is outside the receiving footprint. The supporting surface and swept occupied clearance remain open.",
        Map.take(gallery, ~w(frames sectionReadings road footing finiteFootingProbe))
      ),
      row(
        "P8",
        "Continuing Return and RE-CLASPING",
        "P7",
        [],
        "FurnishingSurface · signed reciprocalSuccession · return-interval.json",
        [
          "P3.directedFiniteEntry",
          "P5.occupiedHornContinuation",
          "P6.fittedMount",
          "P7.finiteFootingSupport",
          "measuredLoadedAxialTransport"
        ],
        "The exact computational receipt can Return. RE-CLASPING requires a mounted receiving section and a measured loaded axial transport on this material.",
        %{
          "receipt" =>
            receipt &&
              Map.take(receipt, ~w(turn material revision bearingSource predecessor needles)),
          "tail" => ribbon["tail"],
          "currentDatedClasp" => receipt && receipt["regardingClasp"],
          "orientationControls" => get_in(upstanding, ["ribbonOrientation"]),
          "mountedReceivingSection" => nil,
          "loadedAxialTransport" => nil,
          "historicalScope" => "N18→M19 and R58 · asymmetric G · archived orientation controls",
          "addedRotation" => nil
        }
      )
    ]

    phase = ribbon["standing"]
    rows = qualify(rows, stock, receipt, reference)
    first_unmet = Enum.find_value(rows, & &1["firstUnmet"])

    token =
      {identity, phase, cards["sequence"], reference && reference["bar"]["coordinate"],
       reference && reference["bar"]["lock"]}
      |> :erlang.term_to_binary([:deterministic])
      |> FurnishingSurface.digest()

    %{
      "sourceRevision" => @source_revision,
      "identity" => identity,
      "section" => stock,
      "standing" => phase,
      "token" => token,
      "tolerance" => %{
        "value" => @comparison_epsilon,
        "office" => "numerical chart reconciliation"
      },
      "rows" => rows,
      "firstUnclosed" => first_unmet && first_unmet["station"],
      "firstUnmet" => first_unmet,
      "closed" => Enum.all?(rows, &(&1["disposition"] == "acquired qualification"))
    }
  end

  def probe(%{"token" => current, "rows" => rows}, token, station) do
    if current == token do
      case Enum.find(rows, &(&1["id"] == station)) do
        nil ->
          {:error, "Elect a registered finite Ribbon handoff."}

        row ->
          {:ok,
           Map.take(row, ~w(id office disposition required refusal qualification firstUnmet))}
      end
    else
      {:error, "The finite Ribbon purchase is stale. Recover the exact current section and TURN."}
    end
  end

  defp qualify(rows, _stock, _receipt, nil) do
    Enum.map(rows, fn row ->
      row
      |> Map.put("disposition", "open")
      |> Map.put("firstUnmet", %{"station" => row["id"], "field" => List.first(row["required"])})
    end)
  end

  defp qualify(rows, stock, receipt, reference) do
    prepared_receiver = Enum.find(rows, &(&1["id"] == "P7"))
    receiver_chart = get_in(prepared_receiver, ["measurements", "finiteFootingProbe", "receiver"])

    # The P7 chart is available before the P4 purchase. P8 stock belongs to the later occasion.
    Enum.map(rows, fn row ->
      id = row["id"]
      measurements = row["measurements"]
      prepared = prepared_evidence(id, measurements, reference)
      checks = consequential_checks(id, measurements, stock)
      missing = Enum.find(checks, &(&1["state"] != "measured"))

      elected =
        is_binary(reference["prospect"]["draftDigest"]) || receipt != nil ||
          reference["bar"]["coordinate"] != 0

      accepted = receipt != nil && is_nil(missing)
      refusal = receipt && Enum.find(checks, &(&1["state"] == "refused"))

      prospective =
        cond do
          !elected -> "unelected"
          missing -> "awaiting qualification"
          true -> "qualified purchase"
        end

      consequential =
        cond do
          refusal -> "refused"
          accepted -> "acquired qualification"
          receipt -> "blocked"
          true -> "pending"
        end

      disposition =
        cond do
          consequential in ["refused", "acquired qualification"] -> consequential
          receipt && missing["state"] == "structural gap" -> "structural gap"
          elected -> prospective
          prepared != nil -> "ready"
          true -> "structural gap"
        end

      row
      |> Map.put("qualification", %{
        "prepared" => prepared,
        "antecedent" =>
          reference["preceding"] && Map.take(reference["preceding"], ~w(turn material revision)),
        "election" => Map.take(reference["bar"], ~w(coordinate degrees lock)),
        "prospectiveReceiver" => if(id in ["P4", "P7"], do: receiver_chart),
        "prospective" => prospective,
        "consequential" => consequential,
        "checks" => checks,
        "computationalReceipt" => receipt && Map.take(receipt, ~w(turn material revision)),
        "refusedPredicate" => refusal,
        "blockedBy" => missing && missing["dependency"]
      })
      |> Map.put("required", Enum.map(checks, & &1["field"]))
      |> Map.put("disposition", disposition)
      |> Map.put("firstUnmet", if(elected && missing, do: Map.put(missing, "station", id)))
    end)
  end

  defp prepared_evidence("P1", m, _reference), do: m["cageFrame"]
  defp prepared_evidence("P2", m, _reference), do: m["nativeContact"]
  defp prepared_evidence("P3", m, _reference), do: m["approachingPinning"]["incidence"]
  defp prepared_evidence("P4", _m, reference), do: reference["four"]
  defp prepared_evidence("P5", m, _reference), do: Map.take(m, ~w(station24 aboveClosure))
  defp prepared_evidence("P6", m, _reference), do: m["downForRegarding"]
  defp prepared_evidence("P7", m, _reference), do: get_in(m, ["finiteFootingProbe", "receiver"])
  defp prepared_evidence("P8", m, _reference), do: m["tail"]

  defp consequential_checks("P1", m, stock) do
    [
      mounted("bodilyOrigin.exactOrigin", get_in(m, ["body", "exactOrigin"])),
      mounted("mountedVoiceToCage", m["mountedVoiceToCage"]),
      mounted("carrierThickness", stock["thickness"])
    ]
  end

  defp consequential_checks("P2", m, _stock) do
    [
      requires("P1.occupiedExit"),
      mounted("mountedWallAperture", m["mountedWallAperture"]),
      mounted("secondDirectedContact", m["secondContact"])
    ]
  end

  defp consequential_checks("P3", m, _stock) do
    traces = m["traceIncidences"]

    hits =
      Enum.count(
        Enum.concat([traces["centerline"] | traces["ribbonEdges"]]),
        & &1["withinInterval"]
      )

    [
      requires("P2.occupiedExit"),
      mounted("mountedApproachingPinning", m["approachingPinning"]["actualMount"]),
      %{
        "field" => "directedFiniteEntry",
        "state" => if(hits == 0, do: "refused", else: "awaiting qualification"),
        "observed" => hits,
        "scope" => "sampled line segments of the current computational section"
      }
    ]
  end

  defp consequential_checks("P4", m, _stock) do
    [
      requires("P3.directedFiniteEntry"),
      mounted("mountedTongueHeightRegister", get_in(m, ["tongue", "mountedHeight"])),
      requires("P7.prospectiveReceiver", m["qualifiedSecondPurchase"])
    ]
  end

  defp consequential_checks("P5", m, _stock) do
    [
      requires("P1.carrierThickness"),
      mounted("mountedPanDatumForPlusPoint15", m["mountedPanDatum"]),
      mounted("occupiedValveExit", m["occupiedValveExit"]),
      mounted("orderedCollarEntry", m["orderedCollarEntry"]),
      mounted("occupiedHornContinuation", m["occupiedHornContinuation"])
    ]
  end

  defp consequential_checks("P6", m, _stock) do
    [
      requires("P2.mountedWallAperture"),
      requires("P3.mountedApproachingPinning"),
      mounted("fittedMount", m["mount"]),
      requires("P8.returningSection")
    ]
  end

  defp consequential_checks("P7", m, _stock) do
    [
      requires("P4.occupiedPurchase"),
      mounted("finiteFootingSupport", m["finiteFootingSupport"]),
      mounted("sweptStockClearance", m["sweptStockClearance"])
    ]
  end

  defp consequential_checks("P8", m, _stock) do
    [
      requires("P3.directedFiniteEntry"),
      requires("P5.occupiedHornContinuation"),
      requires("P6.fittedMount"),
      requires("P7.finiteFootingSupport"),
      mounted("mountedReceivingSection", m["mountedReceivingSection"]),
      mounted("measuredLoadedAxialTransport", m["loadedAxialTransport"])
    ]
  end

  defp mounted(field, value) do
    %{
      "field" => field,
      "state" => if(is_nil(value), do: "structural gap", else: "measured"),
      "observed" => value
    }
  end

  defp requires(field, receipt \\ nil) do
    %{
      "field" => field,
      "state" => if(is_nil(receipt), do: "blocked", else: "measured"),
      "dependency" => field,
      "observed" => receipt
    }
  end

  defp matching_receipt(nil, _identity), do: nil

  defp matching_receipt(receipt, identity) do
    fields = ~w(turn material revision)
    if Map.take(receipt, fields) == Map.take(identity, fields), do: receipt
  end

  defp row(id, office, predecessor, successor, source, required, refusal, measured) do
    %{
      "id" => id,
      "office" => office,
      "predecessor" => predecessor,
      "successors" => successor,
      "source" => source,
      "sourceRevision" => @source_revision,
      "result" => station_result(id, measured),
      "required" => required,
      "refusal" => refusal,
      "measurements" => measured
    }
  end

  defp station_result("P1", m), do: Map.take(m["section"], ~w(width thickness))
  defp station_result("P2", m), do: Map.take(m["nativeContact"], ~w(distinctContacts))

  defp station_result("P3", m) do
    %{
      "nativeQuarterChart" => m["approachingPinning"]["incidence"],
      "acquiredTerminalDistance" => m["acquiredTerminalDistance"],
      "inverseResidual" => m["inverseResidual"]
    }
  end

  defp station_result("P4", m), do: Map.take(m["tongue"], ~w(halfExtentReference mountedHeight))
  defp station_result("P5", m), do: Map.take(m["station24"], ~w(point margin))
  defp station_result("P6", m), do: Map.take(m, ~w(displacement mount))
  defp station_result("P7", m), do: Map.take(m["finiteFootingProbe"] || %{}, ~w(local clearances))
  defp station_result("P8", m), do: Map.take(m, ~w(mountedReceivingSection loadedAxialTransport))

  defp stock(ribbon) do
    section = ribbon["section"]

    %{
      "standing" => ribbon["standing"],
      "sourceSpecimen" => ribbon["sourceSpecimen"],
      "authoredHead" => ribbon["reservation"]["authored"],
      "width" => ribbon["ribbonWidth"],
      "thickness" => section["carrierThickness"],
      "from" => section["from"],
      "toward" => section["toward"],
      "leadingToe" => section["leadingToe"],
      "trailingToe" => section["trailingToe"],
      "edges" => section["ribbon"],
      "centerline" => section["centerline"],
      "leadingCap" => hd(section["faces"]),
      "trailingCap" => Enum.at(section["faces"], 1)
    }
  end

  defp wall_reading(wall, carrier) do
    traces = [carrier["centerline"] | carrier["ribbon"]]
    measured = Enum.map(traces, &SeamContacts.finite_course(wall["seam"], &1, "A"))

    wall
    |> Map.take(
      ~w(frames sectionReadings innerRim nativeContact secondContact held bar seam historicalHornSeamMisses)
    )
    |> Map.put("carrierComparisons", measured)
  end

  defp crossing(ribbon, upstanding, approach) do
    cross_source = CivicInstrument.source()["cross"]
    [opening | _] = cross_source["paths"]
    aperture = Enum.take(opening, 4)
    center = cross_source["point"]
    quarter = hd(CardThreshold.source()["paths"]["c-seam-quarter"])
    [cross_end, approach_sample | _] = quarter
    approach_axis = unit(sub(cross_end, approach_sample))
    signed = &CardRelationings.point(&1, "B")
    inverse = &CardRelationings.native_point(signed.(&1), "B")
    body = EmbodiedRegarding.read(approach.human_pivot, approach.seated_plane, nil, "A")
    carrier = ribbon["section"]
    entrance = carrier["from"]["origin"]
    native_points = aperture ++ [approach_sample, cross_end, entrance]

    %{
      "center" => center,
      "aperture" => aperture,
      "body" => Map.take(body, ~w(seat sacral hipRegistration axis sacralRay cross)),
      "rodXT" => Bearingings.zeroeth("A"),
      "tailComparator" => ProjectioningManifold.prospective_tail(nil),
      "heldTailPointing" => get_in(upstanding, ["tail"]),
      "approachingPinning" => %{
        "source" => "twentieth-c-relationings.json#/paths/c-seam-quarter/0/0–1",
        "origin" => approach_sample,
        "axis" => approach_axis,
        "toward" => cross_end,
        "normalizedAxisResidual" => abs(norm(approach_axis) - 1),
        "incidence" =>
          ProjectioningManifold.incidence(
            aperture,
            approach_sample,
            sub(cross_end, approach_sample)
          ),
        "actualMount" => nil,
        "translationToAcquiredTerminal" =>
          upstanding && sub(upstanding["pin"]["point"], cross_end)
      },
      "acquiredTerminal" => upstanding && upstanding["pin"],
      "acquiredTerminalDistance" => get_in(upstanding, ["crossing", "pinResidual"]),
      "eye" => get_in(upstanding, ["crossing", "eye"]),
      "projection" => get_in(upstanding, ["crossing", "projection"]),
      "wallSeam" => Computatorium.reference().seam,
      "reliableSeam" => ProjectioningManifold.reliable()["seam"],
      "traceIncidences" => %{
        "centerline" => trace(aperture, carrier["centerline"]),
        "ribbonEdges" => Enum.map(carrier["ribbon"], &trace(aperture, &1))
      },
      "frameB" => Enum.map(native_points, signed),
      "inverseToA" => Enum.map(native_points, inverse),
      "inverseResidual" => Enum.max(Enum.map(native_points, &norm(sub(&1, inverse.(&1)))))
    }
  end

  defp trace(aperture, path) do
    path
    |> Enum.chunk_every(2, 1, :discard)
    |> Enum.with_index()
    |> Enum.map(fn {[a, b], index} ->
      hit = ProjectioningManifold.incidence(aperture, a, sub(b, a))

      %{
        "segment" => index,
        "from" => a,
        "toward" => b,
        "incidence" => hit,
        "withinInterval" => match?(%{inside: true, parameter: t} when t >= 0 and t <= 1, hit)
      }
    end)
  end

  defp ninth_reading(ninth, upstanding) do
    [perch, opening] = ninth["downForRegarding"]

    ninth
    |> Map.take(~w(frames sectionReadings mount downForRegarding monitorObstruction))
    |> Map.put("displacement", sub(opening, perch))
    |> Map.put("crossingRay", get_in(upstanding, ["ninth", :crossingRay]))
    |> Map.put("opticalControls", get_in(upstanding, ["optics"]))
  end

  defp wedging_reading(wedging, upstanding) do
    source = CardThreshold.source()
    tongue = source["tongue"]

    %{
      "signedWedging" =>
        Map.take(
          wedging,
          ~w(frames sectionReadings address bearing bearingSource presentationExtents roadApertureExtents)
        ),
      "tongue" => %{
        "halfExtentReference" => source["seam"]["half"],
        "footingDirection" => tongue["footingDirection"],
        "axleDirection" => tongue["axleDirection"],
        "nativeNeedle" => tongue["needle"],
        "mountedHeight" => nil
      },
      "directions" => %{
        "landinging" => "DOWN FROM XT TOWARD YT",
        "rod" => "XT TOWARD XT FROM HERE"
      },
      "successor" => get_in(upstanding, ["nextLandinging"]),
      "qualifiedSecondPurchase" => nil
    }
  end
end
