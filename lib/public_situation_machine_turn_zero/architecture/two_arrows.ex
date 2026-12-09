defmodule PublicSituationMachineTurnZero.Architecture.TwoArrows do
  @moduledoc "The prospective Head and held Tail in the ordinary TURN."

  alias PublicSituationMachineTurnZero.Architecture.{
    AnchoredProjectioning,
    CardRelationings,
    CivicInstrument,
    ConstitutionalAlignment,
    HeadTailRegistration,
    ProjectioningManifold
  }

  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon,
    only: [add: 2, cross: 2, dot: 2, norm: 1, scale: 2, sub: 2, unit: 1]

  @authority "2eb228f4641ab263115c5aca7463e6bb0854b6aa"
  @epsilon 1.0e-9

  def prepare(proposal, road, prior, dependencies \\ %{}) do
    held = Map.get_lazy(dependencies, :held, fn -> held(prior) end)
    head = Map.get_lazy(dependencies, :head, fn -> head(proposal, prior) end)
    receiver = proposal["plane"]
    closure = Map.get_lazy(dependencies, :closure, fn -> closing_read(proposal, held) end)

    %{
      "version" => "ordinary-two-arrows/1",
      "authority" => @authority,
      "occasion" => if(proposal["draftDigest"], do: "STAGING", else: "prepared"),
      "turn" => proposal["from"],
      "draftRevision" => proposal["draftDigest"],
      "head" => head,
      "tail" => %{
        "office" => "Tail POINTING",
        "held" => held,
        "closure" => closure
      },
      "landingDown" => %{
        "pocket" => proposal["pocket"],
        "address" => proposal["address"],
        "frame" => Map.take(receiver, ~w(center basis corners)),
        "bearing" => proposal["bearing"]
      },
      "projectioning" => %{
        "source" => road["source"],
        "road" => road["registration"],
        "developed" => road["developed"],
        "chart" => road["projection"],
        "inverse" => projection_inverse(road["projection"])
      }
    }
  end

  def receipt(prepared, turn, material, revision) do
    pin = get_in(turn, ["succession", "pin"])
    closure = prepared["tail"]["closure"]

    prepared
    |> Map.put("occasion", "qualified computational RE-STEP")
    |> Map.put("result", %{
      "turn" => turn["index"],
      "material" => material,
      "revision" => revision,
      "registeredPinning" => pin
    })
    |> put_in(["tail", "consequence"], %{
      "office" => "YT TOWARD YT FROM THERE",
      "pinning" => pin,
      "source" => prepared["head"]["precedingPinning"],
      "receivingEnd" => closure["end"],
      "standing" => closure["standing"]
    })
    |> put_in(["tail", "reZippering"], %{
      "office" => "RE-ZIPPERING OVER the S-E-A-M",
      "standing" => "held",
      "refusal" => "Mounted S-E-A-M joining, stock thickness and swept support are unregistered."
    })
  end

  def held(nil) do
    %{
      "source" => "ProjectioningManifold.prospective_tail/1 · reliable HERE",
      "landmark" => ProjectioningManifold.prospective_tail(nil)["center"],
      "origin" => nil,
      "direction" => nil,
      "predecessor" => nil,
      "refusal" => "The exact originating Tail ray and its mounted frame are unregistered."
    }
  end

  def held(prior) do
    receipt = prior["reciprocalSuccession"]
    source = AnchoredProjectioning.append(prior)

    [here, there] = source["line"]
    delta = sub(here, there)

    %{
      "source" => "AnchoredProjectioning.append/1 · acquired YT line from THERE toward HERE",
      "predecessor" => Map.take(receipt || %{}, ~w(turn material revision aperture)),
      "origin" => there,
      "direction" => if(norm(delta) > @epsilon, do: unit(delta)),
      "chart" => "native A",
      "reference" => source["anchor"],
      "mountedSource" => nil,
      "refusal" =>
        "The acquired YT chart requires exact Tail-to-line mounting and closure-side registration."
    }
  end

  def head(proposal, prior) do
    inherited = preceding_pinning(prior)

    result =
      case proposal["opticalPurchase"] do
        %{} = optical ->
          optical_meeting(optical)

        nil ->
          %{
            "standing" => "prepared",
            "refusal" => "Elect a native directed Pocketing for a new PINNING."
          }
      end

    %{
      "office" => "Head Regarding",
      "prospectivePinning" => result,
      "precedingPinning" => inherited
    }
  end

  defp preceding_pinning(nil) do
    %{
      "source" => "ProjectioningManifold.reliable/0 · reliable HERE",
      "point" => ProjectioningManifold.reliable()["here"]["center"],
      "crossing" => CivicInstrument.source()["cross"]["point"]
    }
  end

  defp preceding_pinning(prior) do
    receipt = prior["reciprocalSuccession"]

    elected =
      get_in(receipt, ["twoArrows", "head", "prospectivePinning"]) ||
        if(optical = get_in(receipt, ["opticalPurchase"]), do: optical_meeting(optical))

    terminal = ConstitutionalAlignment.terminal(prior)
    exact = elected && elected["point"] && norm(sub(elected["point"], terminal)) <= @epsilon

    %{
      "source" =>
        if(exact,
          do: "preceding Deformationing · Eye and Projectioning",
          else: "ConstitutionalAlignment.terminal/1 · preceding computational TURN"
        ),
      "point" => terminal,
      "predecessor" => Map.take(receipt || %{}, ~w(turn material revision aperture)),
      "address" => prior["address"],
      "projectioning" => if(exact, do: elected["source"]),
      "seven" => get_in(prior, ["anchored", "seven"]),
      "crossing" => CivicInstrument.source()["cross"]["point"]
    }
  end

  def optical_meeting(optical) do
    eye = optical["eye"]
    projection = optical["projection"]

    a = directed_incidence(eye, projection, :ray)
    b = directed_incidence(chart_ray(eye, "B"), chart_ray(projection, "B"), :ray)
    target = optical["target"]

    matched =
      a["point"] && b["point"] && optical["directedReceiving"] &&
        norm(sub(a["point"], target)) <= @epsilon &&
        norm(sub(CardRelationings.native_point(b["point"], "B"), a["point"])) <= @epsilon

    [opening | _] = CivicInstrument.source()["cross"]["paths"]

    %{
      "standing" => if(matched, do: "prospective PINNING", else: "refused"),
      "point" => if(matched, do: a["point"]),
      "refusal" =>
        unless(matched,
          do: a["refusal"] || "The forward meeting does not resolve the elected finite target."
        ),
      "source" => Map.take(optical, ~w(source pocket address pivot monitorDatum bearing)),
      "signedBearing" => %{"A" => optical["bearing"], "B" => -optical["bearing"]},
      "inverseResidual" =>
        if(matched, do: norm(sub(CardRelationings.native_point(b["point"], "B"), a["point"]))),
      "rays" => %{"eye" => eye, "projection" => projection},
      "charts" => %{"A" => a, "B" => b},
      "crossing" =>
        Map.new([{"eye", eye}, {"projection", projection}], fn {name, ray} ->
          {name,
           ProjectioningManifold.incidence(Enum.take(opening, 4), ray["origin"], ray["direction"])}
        end),
      "obstruction" => optical["monitorObstruction"]
    }
  end

  def closing_read(proposal, held) do
    receiver = proposal["plane"]
    closure(held, closing_line(receiver), receiver["basis"])
  end

  defp closing_line(%{"materialTowardHERE" => [from, toward]}) do
    %{
      "source" => "ProjectioningManifold.receiving/4 · materialTowardHERE",
      "from" => from,
      "toward" => toward,
      "domain" => [0, 1],
      "chart" => "native A"
    }
  end

  defp closing_line(_), do: nil

  defp closure(_, nil, _),
    do: %{
      "standing" => "held",
      "refusal" => "The elected Landinging has no registered ordered closing line."
    }

  defp closure(held, line, [across | _]) do
    segment = %{"origin" => line["from"], "direction" => sub(line["toward"], line["from"])}
    a = directed_incidence(held, segment, :segment)
    b = directed_incidence(chart_ray(held, "B"), chart_ray(segment, "B"), :segment)

    %{
      "office" => "YT TOWARD YT FROM THERE · Landinging DOWN",
      "line" => line,
      "comparison" => %{"A" => a, "B" => b},
      "comparativeEnd" =>
        if(
          a["point"] && b["point"] &&
            norm(sub(a["point"], CardRelationings.native_point(b["point"], "B"))) <= @epsilon,
          do: a["point"]
        ),
      "end" => nil,
      "signedComparativePurchase" =>
        if(held["direction"],
          do:
            HeadTailRegistration.signed_purchase(
              held["direction"],
              across,
              ProjectioningManifold.bearing_axis()
            )
        ),
      "standing" => "held",
      "refusal" => held["refusal"]
    }
  end

  def directed_incidence(
        %{"origin" => [_, _, _] = a, "direction" => [_, _, _] = u},
        %{"origin" => [_, _, _] = b, "direction" => [_, _, _] = v},
        domain
      ) do
    offset = sub(b, a)
    n = cross(u, v)
    divisor = dot(n, n)

    cond do
      norm(u) <= @epsilon or norm(v) <= @epsilon ->
        refused("A directed source has zero extent.")

      divisor <= @epsilon * @epsilon * dot(u, u) * dot(v, v) ->
        if norm(cross(offset, u)) / norm(u) <= @epsilon,
          do: refused("Coincident directions have no uniquely appointed boundary."),
          else: refused("Parallel directions are separate.")

      true ->
        t = dot(cross(offset, v), n) / divisor
        s = dot(cross(offset, u), n) / divisor
        p = add(a, scale(u, t))
        q = add(b, scale(v, s))
        residual = norm(sub(p, q))

        refusal =
          cond do
            residual > @epsilon ->
              "Skew directions have no common point."

            t < -@epsilon or s < -@epsilon ->
              "The meeting lies behind a directed origin."

            domain == :ray and (t <= @epsilon or s <= @epsilon) ->
              "The optical meeting must lie forward of both origins."

            domain == :segment and s > 1 + @epsilon ->
              "The meeting lies beyond the finite closing line."

            true ->
              nil
          end

        %{
          "point" => unless(refusal, do: p),
          "parameters" => [t, s],
          "residual" => residual,
          "refusal" => refusal
        }
    end
  end

  def directed_incidence(_, _, _), do: refused("An exact directed source is unavailable.")

  defp refused(refusal),
    do: %{"point" => nil, "parameters" => nil, "residual" => nil, "refusal" => refusal}

  defp chart_ray(%{"origin" => [_, _, _] = origin, "direction" => [_, _, _] = direction}, face) do
    %{
      "origin" => CardRelationings.point(origin, face),
      "direction" =>
        sub(CardRelationings.point(direction, face), CardRelationings.point([0, 0, 0], face))
    }
  end

  defp chart_ray(_, _), do: nil

  defp projection_inverse(%{"weight" => weight}) when abs(weight) > @epsilon,
    do: "Recover the native offset using the same developed address and chart weight."

  defp projection_inverse(_),
    do: "Recover the original source samples; this projection discards their offsets."
end
