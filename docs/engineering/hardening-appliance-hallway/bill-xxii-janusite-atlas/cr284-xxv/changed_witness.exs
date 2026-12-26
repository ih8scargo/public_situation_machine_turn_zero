defmodule BillXXVCR284ChangedWitness do
  use ExUnit.Case

  import Phoenix.LiveViewTest

  alias PublicSituationMachineTurnZero.Architecture.CardRelationings
  import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1, sub: 2]

  def check_five(five, stage) do
    joined = five.purchase_section.engaging_menting
    placement = joined.authored_placement
    assert placement.scope.five_receipt == five.receipt
    assert placement.scope.author != placement.scope.recipient
    assert placement.first_missing == ["material_point", "material_datum"]
    assert joined.material_point == nil and joined.material_datum == nil
    assert placement.out_reading.after == nil
    assert placement.out_reading.return == stage.center.corners
    assert joined.bunting_reference.u13.prepared_next.dense_sample == 72
    assert joined.acquisition == nil and stage.turn == 0
  end

  def check_center(clip, stage) do
    course = clip.oag.centered_course
    fore = course.fore_edge
    registered = course.ribbon_registration
    assert fore.stock.fore_edge.id == "square-axle/fore-edge" and fore.stock.fore_edge.turn == 0
    assert fore.stock.fore_edge.reciprocal == Enum.reverse(fore.stock.fore_edge.forward)
    assert fore.stock.xt_to_xt.finite_face.disposition == :boundary_not_interior
    assert fore.stock.actual_receiver == nil
    assert fore.stock.yt_to_xt.axle_intersections == []
    assert_in_delta fore.historical_r58.transverse_comparison.gap, 0.06, 1.0e-9
    assert fore.projection.actual_occupied_passage == nil
    assert fore.projection.degrees == 90
    assert fore.projection.out_reading.return == fore.projection.original
    assert fore.screen.actual_left_offset == nil

    assert registered.bunting.u13.purchase == 0.5
    assert registered.bunting.u13.prepared_next.dense_sample == 72
    assert registered.bunting.n18.trailing.point == registered.bunting.n18.m19.point
    assert registered.joint.civic.key != registered.joint.transported.key
    assert registered.joint.out_reading.after == nil
    native_two = CardRelationings.native_point(registered.bunting.u13.point, stage.chart)
    assert norm(sub(native_two, [3, -0.75, -4.5])) < 1.0e-9
    assert course.return == stage.center.corners and course.material_effect == :none
  end

  def check_new_refs(view, request, stage) do
    datum = fn params ->
      render_hook(
        view,
        "at-rest-center-clip",
        Map.merge(Map.put(request, :action, "reference"), params)
      )
    end

    datum.(%{target: "fore-edge-raising", phase: "preview"})
    assert_reply(view, %{reference_phase: :preview, reference_stamp: stamp, reference_read: fore})
    assert fore.out_reading.scope.variation.degrees == 90
    return = [stage.center.point]
    datum.(%{target: "fore-edge-raising/-90", phase: "hold", reference_stamp: stamp})
    assert_reply(view, %{out_reading: %{after: nil, return: ^return}})
    datum.(%{target: "fore-edge-raising", phase: "hold", reference_stamp: stamp})
    assert_reply(view, %{reference_phase: :held, reference_stamp: held})
    datum.(%{target: "fore-edge-raising", phase: "regard", reference_stamp: held})
    assert_reply(view, %{reference_phase: :regarded, reference_read: ^fore})
    datum.(%{target: "bunting/u13/helical-two", phase: "preview"})
    assert_reply(view, %{reference_phase: :preview, reference_read: two})
    assert two.toward == stage.station_registration.ribbon_registration.bunting.u13.point
    datum.(%{target: "bunting/u13/13", phase: "preview"})
    assert_reply(view, %{out_reading: %{after: nil, return: ^return}})
    datum.(%{target: "four", phase: "return"})

    assert_reply(view, %{
      reference_phase: :returned,
      reference_read: %{out_reading: %{return: ^return}}
    })
  end
end
