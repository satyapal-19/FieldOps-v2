import 'package:fieldops_api/fieldops_api.dart';

import '../../core/api/api_failure.dart';

/// What a failed check-in means for an appeal. Pure, so every code is tested.
class AppealRules {
  AppealRules._();

  /// The server refuses shorter explanations.
  static const minExplanation = 10;

  /// Nothing to appeal: the day is fine as it stands.
  static const _settled = {'ALREADY_CHECKED_IN', 'ALREADY_CHECKED_OUT', 'ON_LEAVE'};

  static bool canAppeal(String? code) => code != null && !_settled.contains(code);

  static CreateRegularizationDtoReasonTypeEnum reasonFor(String? code) => switch (code) {
        'FACE_MISMATCH' ||
        'FACE_NOT_ENROLLED' ||
        'FACE_PROVIDER_UNAVAILABLE' ||
        'CHALLENGE_EXPIRED' ||
        'CHALLENGE_INVALID' ||
        ApiCodes.faceCaptureFailed ||
        ApiCodes.cameraUnavailable =>
          CreateRegularizationDtoReasonTypeEnum.FACE_NOT_MATCHED,
        'LOCATION_TOO_INACCURATE' ||
        'OUTSIDE_GEOFENCE' ||
        ApiCodes.gpsDisabled ||
        ApiCodes.locationPermission =>
          CreateRegularizationDtoReasonTypeEnum.GPS_FAILED,
        ApiCodes.network => CreateRegularizationDtoReasonTypeEnum.OUT_OF_NETWORK,
        _ => CreateRegularizationDtoReasonTypeEnum.OTHER,
      };
}
