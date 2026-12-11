# Run from eb79639e61619a95a1b619cf81fec75508832ec7 with MIX_ENV=test mix run --no-start.
alias PublicSituationMachineTurnZero.Architecture.{
  CageCensus,
  CardMotor,
  ClaspedSections,
  Computatorium,
  FurnishingSurface,
  HeadTailRegistration,
  InscriptionResolution,
  ResponsiveApproach,
  SeamContacts
}

import ExUnit.Assertions
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

cage = CageCensus.summary()
letters = InscriptionResolution.model()["letters"]
words = Enum.chunk_by(letters, & &1["word"])

assert Enum.map(words, &length/1) == [3, 6, 9, 7]
assert cage["addresses"] == 512 && cage["curvedInscriptionPositions"] == 25
assert cage["localFaces"] == 3_072 && cage["interiorInterfaces"] == 1_344
assert cage["boundaryFaces"] == 384

proposal = FurnishingSurface.ordinary_proposal(CardMotor.initial())

head_tail =
  HeadTailRegistration.read(proposal, FurnishingSurface.road_registration(proposal), nil)

assert head_tail["seam"]["crossing"]["contact"].inside
refute head_tail["seam"]["cage"]["contact"].inside
assert head_tail["seam"]["commonPoint"] == nil

valve = ClaspedSections.valve()
pan = ClaspedSections.seat_pan(valve.references["Station 24"], "A")
assert_in_delta pan["closureExtent"], 0.04, 1.0e-9
assert_in_delta pan["nativeStation24"]["margin"], -0.15, 1.0e-9
refute pan["nativeStation24"]["occupiedPassageAvailable"]

reference = Computatorium.reference()
seam = SeamContacts.read(reference.seam, "A")
assert seam["distinctContacts"] == 1

pointing =
  ResponsiveApproach.command(ResponsiveApproach.initial(), "point", %{"x" => 341, "y" => 263})

%{cob: origin, tip: terminal, extent: extent} = pointing.pointer
assert_in_delta norm(sub(terminal, origin)), extent, 1.0e-9
assert ResponsiveApproach.cob_base(pointing, true) == terminal
assert ResponsiveApproach.cob_base(pointing, false) == origin

IO.puts(
  Jason.encode!(
    %{
      "preparedCages" => cage,
      "orderedWords" => Enum.map(words, &%{"name" => hd(&1)["word"], "count" => length(&1)}),
      "circle" => head_tail["circle"],
      "sourceQuarter" => head_tail["seam"],
      "registeredSEAMContacts" => seam["distinctContacts"],
      "seatPan" => pan,
      "pointing" => %{"origin" => origin, "terminal" => terminal, "extent" => extent}
    },
    pretty: true
  )
)
