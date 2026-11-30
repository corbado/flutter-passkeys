// ignore_for_file: constant_identifier_names

/// Defines how user mediation (interaction) should be handled during
/// credential operations.
enum MediationType {
  /// Credentials are presented in a non-modal dialog. User can dismiss by
  /// clicking outside.
  /// Used for scenarios where immediate user interaction is preferred but not
  /// required.
  /// Only available if the credential interfaces support conditional mediation.
  ///
  /// For a sign-in (`AuthenticateRequestType.mediation`) it requests passkey
  /// autofill on a text field instead of a modal sheet. Android does not
  /// support this for Flutter text fields yet and throws
  /// `ConditionalMediationUnsupportedException` without showing any UI, see
  /// https://github.com/flutter/flutter/issues/171408.
  ///
  /// For a create (`RegisterRequestType.mediation`) it requests a conditional
  /// (automatic) create: the platform creates a passkey without showing UI, or
  /// fails without showing UI.
  Conditional,

  /// Allows automatic credential handover if possible, but will prompt for user
  /// mediation if required. This is the default behavior for credential
  /// retrieval.
  Optional,

  /// Always requires user mediation for credential operations, even if silent
  /// access would be possible. Useful for reauthentication or user-switching
  /// scenarios.
  Required,

  /// Suppresses user mediation. Operations will return null if user interaction
  /// would be needed. Useful for "Keep me signed in" features where automatic
  /// sign-in should be attempted without bothering the user.
  Silent,
}
