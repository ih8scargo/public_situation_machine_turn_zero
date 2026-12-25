defmodule PublicSituationMachineTurnZero.Floatationing.CageRegardingTest do
  use ExUnit.Case, async: true

  alias PublicSituationMachineTurnZero.Floatationing.{CageRegarding, Diorama}

  setup_all do
    %{reference: CageRegarding.reference(Diorama.build())}
  end

  test "every native address has six exact directed faces with finite reciprocal interfaces", %{
    reference: reference
  } do
    assert length(Enum.uniq(reference.addresses)) == 512
    assert reference.summary["localFaces"] == 3072

    pairs =
      for address <- reference.addresses, suffix <- ~w(X/-1 X/1 Y/-1 Y/1 Z/-1 Z/1) do
        params = query(reference, address, suffix)
        selected = CageRegarding.read(params, reference)
        assert selected.status == :ok
        assert selected.address == address
        assert selected.face["id"] == params["face"]
        assert selected.signed.origin == selected.face["originB"]
        assert selected.signed.basis == selected.face["basisB"]
        assert selected.signed.inverse_origin == selected.face["origin"]
        assert selected.signed.inverse_corners == selected.face["corners"]

        crossed = CageRegarding.read(%{params | "direction" => "reciprocal"}, reference)

        if selected.face["neighbor"] do
          assert crossed.status == :ok
          assert crossed.address == selected.face["neighbor"]
          assert crossed.face["id"] == selected.face["opposite"]
          assert crossed.face["interface"] == selected.face["interface"]
          assert crossed.face["forward"] == selected.face["inverse"]
          assert crossed.face["origin"] == selected.signed.inverse_origin

          back =
            CageRegarding.read(
              %{
                params
                | "address" => crossed.address,
                  "face" => crossed.face["id"],
                  "direction" => "reciprocal"
              },
              reference
            )

          assert back == selected
          {:paired, crossed.face["interface"]}
        else
          assert crossed == %{selected | status: :boundary}
          refute crossed.face["forward"]
          {:boundary, crossed.face["interface"]}
        end
      end

    interfaces = Enum.frequencies(pairs)
    assert Enum.count(interfaces, &match?({{:paired, _}, 2}, &1)) == 1344
    assert Enum.count(interfaces, &match?({{:boundary, _}, 1}, &1)) == 384
    assert map_size(interfaces) == 1728
  end

  test "retains signed native A and refuses stale, foreign and malformed addresses", %{
    reference: reference
  } do
    params = %{query(reference, "EIGHT/3/3/3", "Y/-1") | "chart" => "A"}
    result = CageRegarding.read(params, reference)
    assert result.signed.origin == result.face["origin"]
    assert result.signed.basis == result.face["basis"]
    assert result.signed.corners == result.face["corners"]
    assert result.face["office"] == nil
    assert result.face["stitch"] == nil

    for overrides <- [
          %{"address" => [3, 3, 3]},
          %{"address" => "EIGHT/8/3/3"},
          %{"face" => "EIGHT/3/2/3/face/Y/1"},
          %{"chart" => "owner-A"},
          %{"direction" => "other"}
        ] do
      assert CageRegarding.read(Map.merge(params, overrides), reference) == %{status: :invalid}
    end

    assert CageRegarding.read(%{params | "census" => "stale"}, reference) == %{status: :stale}
  end

  defp query(reference, address, suffix) do
    %{
      "census" => reference.summary["sourceDigest"],
      "address" => address,
      "face" => address <> "/face/" <> suffix,
      "chart" => "B",
      "direction" => "selected"
    }
  end
end
