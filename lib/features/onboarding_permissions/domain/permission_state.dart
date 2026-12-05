enum PermissionGrantStatus { granted, denied, permanentlyDenied }

enum SetupStep {
  consent,
  usageAccess,
  overlay,
  location,
  notification,
  battery;

  static SetupStep? tryParse(String? raw) {
    if (raw == null) return null;
    for (final step in values) {
      if (step.name == raw) return step;
    }
    return null;
  }
}

class PermissionState {
  const PermissionState({
    required this.consentGiven,
    this.consentAt,
    required this.usageAccess,
    required this.overlay,
    required this.locationWhenInUse,
    required this.locationAlways,
    required this.notification,
    required this.batteryExemption,
    required this.wizardCompleted,
  });

  const PermissionState.empty()
    : consentGiven = false,
      consentAt = null,
      usageAccess = false,
      overlay = PermissionGrantStatus.denied,
      locationWhenInUse = PermissionGrantStatus.denied,
      locationAlways = PermissionGrantStatus.denied,
      notification = PermissionGrantStatus.denied,
      batteryExemption = PermissionGrantStatus.denied,
      wizardCompleted = false;

  final bool consentGiven;
  final DateTime? consentAt;
  final bool usageAccess;
  final PermissionGrantStatus overlay;
  final PermissionGrantStatus locationWhenInUse;
  final PermissionGrantStatus locationAlways;
  final PermissionGrantStatus notification;
  final PermissionGrantStatus batteryExemption;
  final bool wizardCompleted;

  bool get isOverlayGranted => overlay == PermissionGrantStatus.granted;
  bool get isLocationWhenInUseGranted =>
      locationWhenInUse == PermissionGrantStatus.granted;
  bool get isLocationGranted => locationAlways == PermissionGrantStatus.granted;
  bool get isNotificationGranted =>
      notification == PermissionGrantStatus.granted;
  bool get isBatteryGranted =>
      batteryExemption == PermissionGrantStatus.granted;

  bool get requiredComplete =>
      consentGiven && usageAccess && isNotificationGranted;

  bool get setupComplete => requiredComplete && wizardCompleted;

  List<SetupStep> get missingOptionalSteps {
    final missing = <SetupStep>[];
    if (!isOverlayGranted) missing.add(SetupStep.overlay);
    if (!isLocationGranted) missing.add(SetupStep.location);
    if (!isBatteryGranted) missing.add(SetupStep.battery);
    return missing;
  }

  PermissionState copyWith({
    bool? consentGiven,
    DateTime? consentAt,
    bool? usageAccess,
    PermissionGrantStatus? overlay,
    PermissionGrantStatus? locationWhenInUse,
    PermissionGrantStatus? locationAlways,
    PermissionGrantStatus? notification,
    PermissionGrantStatus? batteryExemption,
    bool? wizardCompleted,
  }) {
    return PermissionState(
      consentGiven: consentGiven ?? this.consentGiven,
      consentAt: consentAt ?? this.consentAt,
      usageAccess: usageAccess ?? this.usageAccess,
      overlay: overlay ?? this.overlay,
      locationWhenInUse: locationWhenInUse ?? this.locationWhenInUse,
      locationAlways: locationAlways ?? this.locationAlways,
      notification: notification ?? this.notification,
      batteryExemption: batteryExemption ?? this.batteryExemption,
      wizardCompleted: wizardCompleted ?? this.wizardCompleted,
    );
  }
}
