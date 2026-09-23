/// Represents the user's choice when presented with an in-app review prompt.
enum ReviewChoice {
  /// The user agreed to rate the app.
  rate,

  /// The user wants to be reminded later.
  later,

  /// The user declined to rate the app.
  decline,
}
