# Insert before the final end of SituationPathwayTest in a detached test copy.
test "the same owners exchange roles without transferring revision authority" do
  a = profile("origin-a")
  b = profile("origin-b")
  outsider = profile("outsider")

  read = fn user ->
    assert {:ok, %{receipts: receipts}} =
             Grounding.situation_pathway(user.token, "personal", guard(user.token), "read", %{})

    receipts
  end

  assert read.(a) == [] and read.(b) == []

  for {author, visitor, text} <- [{a, b, "First course"}, {b, a, "Independent second course"}] do
    save_source(author.token, text)

    course = fn ->
      Grounding.continuing_undertaking(author.token, "personal", guard(author.token))
    end

    assert {:ok, %{steps: [draft, file, folder, holding]}} = course.()
    assert folder.id == "garden" and holding.id == "personal"
    earlier = read.(author)
    original = cards(author.token)
    private = cards(visitor.token)
    revoked = offer(author.token, visitor.name)
    assert {:ok, %{revoked: true}} = operate(author.token, "revoke", revoked)
    assert {:error, :unauthorized_pathway} = operate(visitor.token, "receive", revoked)
    assert read.(visitor) == []
    invitation = offer(author.token, visitor.name)
    assert {:error, :unauthorized_pathway} = operate(outsider.token, "receive", invitation)
    assert {:error, :unauthorized_pathway} = operate(visitor.token, "revoke", invitation)
    assert {:error, :unauthorized_pathway} = operate(author.token, "receive", invitation)
    from = standing(author)
    toward = standing(visitor)
    assert {:ok, %{hailing: hail}} = operate(visitor.token, "regard", invitation)
    assert standing(author) == from and standing(visitor) == toward
    assert read.(visitor) == []
    assert {:ok, %{received: receipt}} = operate(visitor.token, "receive", invitation)
    assert receipt["text"] == text and receipt["digest"] == hail.term
    assert receipt["file"] == hail.source
    stored = standing(visitor)

    for evidence <- [invitation, receipt["id"]] do
      assert is_binary(evidence)

      assert {:error, :unauthorized} =
               Grounding.rooming_agent_draft(
                 author.token,
                 visitor.owner,
                 "personal",
                 receipt["toward"],
                 %{"grant" => evidence, "expected" => 0, "text" => "Unappointed draft"}
               )

      assert standing(visitor) == stored
    end

    assert receipt["digest"] == draft.revision
    assert receipt["file"]["revision"] == file.revision
    assert {:ok, %{steps: [^draft, ^file, ^folder, ^holding]}} = course.()
    assert is_binary(receipt["file"]["revision"])
    assert receipt["from"] != receipt["toward"]
    assert read.(author) == earlier
    assert read.(visitor) == [receipt]
    assert cards(author.token) == original and cards(visitor.token) == private
    assert {:error, :unauthorized_pathway} = operate(visitor.token, "receive", invitation)
    assert {:error, :unauthorized_pathway} = operate(author.token, "revoke", invitation)
    save_source(author.token, text <> " revised")
    assert {:ok, %{steps: [changed, same_file | _]}} = course.()
    refute changed.revision == draft.revision
    assert same_file.revision == file.revision
    assert read.(visitor) == [receipt]
    assert read.(author) == earlier
    assert cards(visitor.token) == private
    assert read.(outsider) == []
  end

  assert [first] = read.(b)
  assert [second] = read.(a)
  assert first["from"] == second["toward"] and first["toward"] == second["from"]
  refute first["digest"] == second["digest"]
end
