import 'dart:convert';

import 'package:passkeys_platform_interface/types/credential.dart';
import 'package:passkeys_platform_interface/types/mediation.dart';

/// The [AuthenticateRequestType] is used to create an authentication request
/// and send it to the platform.
class AuthenticateRequestType {
  /// Constructs a new instance.
  const AuthenticateRequestType({
    required this.relyingPartyId,
    required this.challenge,
    required this.mediation,
    required this.preferImmediatelyAvailableCredentials,
    this.timeout,
    this.userVerification,
    this.allowCredentials,
    this.prf,
    this.canBeSecurityKey = true,
  });

  /// Constructs a new instance from a JSON string.
  factory AuthenticateRequestType.fromJsonString(
    String jsonString, {
    MediationType mediation = MediationType.Optional,
    bool preferImmediatelyAvailableCredentials = true,
    bool canBeSecurityKey = true,
  }) {
    final decoded = jsonDecode(jsonString);
    if (decoded is! Map<String, dynamic>) {
      throw FormatException('Expected JSON object, got ${decoded.runtimeType}');
    }
    return AuthenticateRequestType.fromJson(
      decoded,
      mediation: mediation,
      preferImmediatelyAvailableCredentials:
          preferImmediatelyAvailableCredentials,
      canBeSecurityKey: canBeSecurityKey,
    );
  }

  /// Constructs a new instance from a JSON map.
  factory AuthenticateRequestType.fromJson(
    Map<String, dynamic> json, {
    MediationType mediation = MediationType.Optional,
    bool preferImmediatelyAvailableCredentials = true,
    bool canBeSecurityKey = true,
  }) {
    final allowCredentials = json['allowCredentials'] as List<dynamic>?;

    return AuthenticateRequestType(
      challenge: json['challenge'] as String? ?? '',
      relyingPartyId: json['rpId'] as String? ?? '',
      timeout: json['timeout'] as int?,
      userVerification: json['userVerification'] as String?,
      allowCredentials: allowCredentials != null && allowCredentials.isNotEmpty
          ? allowCredentials
                .whereType<Map<String, dynamic>>()
                .map(CredentialType.fromJson)
                .toList()
          : null,
      mediation: mediation,
      preferImmediatelyAvailableCredentials:
          preferImmediatelyAvailableCredentials,
      prf: _prfSaltFromExtensions(json['extensions']),
      canBeSecurityKey: canBeSecurityKey,
    );
  }

  /// The relying party ID.
  /// This is typically the domain of the website that is requesting
  /// authentication.
  final String relyingPartyId;

  /// The Base64URL encoded challenge _without_ padding.
  final String challenge;

  /// The timeout in milliseconds.
  /// This is the maximum time the user has to respond to the authentication
  /// request.
  final int? timeout;

  /// The user verification requirement.
  /// This can be one of the following values:
  /// - `required`: The user must be verified.
  /// - `preferred`: The user may be verified, but it's not required.
  /// - `discouraged`: The user should not be verified, but it's not required.
  /// If this value is `null`, the default value is `preferred`.
  final String? userVerification;

  /// The list of allowed credentials that the user can use to authenticate.
  /// If this value is `null`, the user can use any credential.
  final List<CredentialType>? allowCredentials;

  /// The mediation type.
  /// This can be one of the following values:
  /// - `silent`: The authentication request is silent and does not require
  ///   user interaction.
  /// - `optional`: The authentication request is optional and may require
  ///   user interaction.
  /// - `conditional`: The authentication request is conditional and may require
  ///   user interaction.
  /// - `required`: The authentication request is required and must require
  ///   user interaction.
  ///
  /// `conditional` is not supported on Android yet, see
  /// [MediationType.Conditional].
  final MediationType mediation;

  /// The prefer immediately available credentials flag.
  /// If this value is `true`, the platform will prefer credentials that are
  /// immediately available, such as those that are stored on the device.
  final bool preferImmediatelyAvailableCredentials;

  /// Base64URL-encoded salt for the WebAuthn PRF extension (`prf.eval.first`).
  final String? prf;

  /// Whether a hardware security key may be offered as an authenticator.
  ///
  /// When `false`, the system sheet only offers passkeys and does not show
  /// options such as "Use Security Key" or "Scan QR Code". Set this to `false`
  /// when the relying party knows that none of the [allowCredentials] live on a
  /// roaming authenticator.
  ///
  /// This is only used on iOS and macOS. Security keys are never offered there
  /// when [preferImmediatelyAvailableCredentials] is `true` or when [mediation]
  /// is [MediationType.Conditional], regardless of this value.
  final bool canBeSecurityKey;

  /// Converts this instance to a JSON string.
  String toJsonString() => jsonEncode(toJson());

  /// Converts this instance to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'challenge': challenge,
      'rpId': relyingPartyId,
      'timeout': ?timeout,
      if (allowCredentials != null && allowCredentials!.isNotEmpty)
        'allowCredentials': allowCredentials!.map((e) => e.toJson()).toList(),
      'userVerification': ?userVerification,
      if (prf != null)
        'extensions': {
          'prf': {
            'eval': {'first': prf},
          },
        },
    };
  }
}

String? _prfSaltFromExtensions(Object? extensions) {
  if (extensions is! Map) return null;
  final prf = extensions['prf'];
  if (prf is! Map) return null;
  final eval = prf['eval'];
  if (eval is! Map) return null;
  return eval['first'] as String?;
}
