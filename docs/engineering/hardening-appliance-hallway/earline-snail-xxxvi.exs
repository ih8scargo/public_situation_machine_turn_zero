# Use the existing disposable synthetic CR130 harness, stopping before TURN 2.
path = System.fetch_env!("PSM_B_PREPARATION_EVIDENCE")
false = File.exists?(path)

[through_receipt, _] =
  String.split(
    File.read!("test/browser/cr130_fixture.exs"),
    "# Optional inspection of this exact pair",
    parts: 2
  )

Code.eval_string(
  through_receipt <>
    ~S"""

    File.write!(System.fetch_env!("PSM_CR109_FIXTURE_FILE"),
      Jason.encode!(%{teacher: issuer.name, visitor: approaching.name}))
    """
)

true = File.exists?(path)
