class Routes {
  static const splash = '/splash';
  static const configMissing = '/config-missing';
  static const devTheme = '/dev/theme';
  static const auth = '/auth';

  // Pairing routes
  static const parentPair = '/parent/pair';
  static const childPair = '/child/pair';
  static const childScan = '/child/pair/scan';
  static const linked = '/linked';

  static String linkedPath(String name) =>
      Uri(path: linked, queryParameters: {'name': name}).toString();

  // Child onboarding setup routes
  static const childSetup = '/child/setup';
  static const childSetupStep = '/child/setup/:step';
  static String childSetupStepPath(String step) => '/child/setup/$step';

  // Parent routes
  static const parentHome = '/parent/home';
  static const parentApps = '/parent/apps';
  static const parentAppLimit = '/parent/apps/limit';
  static const parentLocation = '/parent/location';
  static const parentLocationHistory = '/parent/location/history';
  static const parentChat = '/parent/chat';
  static const parentSettings = '/parent/settings';

  // Child routes
  static const childHome = '/child/home';
  static const childChat = '/child/chat';
  static const childSettings = '/child/settings';

  static const splashName = 'splash';
  static const configMissingName = 'config-missing';
  static const devThemeName = 'dev-theme';
  static const authName = 'auth';
}
