class Strings {
  static const appName = 'SafeScreen';
  static const appTagline = 'Keep your loved ones safe';

  static const configTitle = 'Missing configuration';
  static const configBody =
      'SafeScreen needs a Supabase URL and anon key before it can start.';
  static const configStep1 = 'Copy env.example.json to env.json.';
  static const configStep2 = 'Fill in SUPABASE_URL and SUPABASE_ANON_KEY.';
  static const configStep3 =
      'Run the app with flutter run --dart-define-from-file=env.json.';

  static const genericError = 'Something went wrong. Please try again.';
  static const offlineError = 'No connection. Check your internet and retry.';
  static const retry = 'Try again';
  static const back = 'Back';
  static const signOut = 'Sign out';
  static const unread = 'unread messages';

  static const updatedJustNow = 'Updated just now';
  static String updatedMinutes(int n) => 'Updated $n min ago';
  static String updatedHours(int n) => 'Updated $n h ago';
  static String updatedDays(int n) => 'Updated $n d ago';

  static const dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const dayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const logoLabel = 'SafeScreen logo';
  static const online = 'Online';
  static const seen = 'Seen';

  static const navHome = 'Home';
  static const navApps = 'Apps';
  static const navLocation = 'Location';
  static const navChat = 'Chat';
  static const navSettings = 'Settings';

  // Auth strings
  static const tabSignUp = 'Sign up';
  static const tabLogIn = 'Log in';
  static const labelFullName = 'Full name';
  static const labelEmail = 'Email';
  static const labelPassword = 'Password';
  static const hintFullName = 'Enter your full name';
  static const hintEmail = 'name@example.com';
  static const hintPassword = 'At least 8 characters';
  static const btnSignUp = 'Create account';
  static const btnLogIn = 'Log in';
  static const btnBackToLogin = 'Back to log in';

  static const roleParent = 'Parent';
  static const roleParentDesc = 'Monitor and set daily limits';
  static const roleChild = 'Child';
  static const roleChildDesc = 'Share usage with your parent';

  static const checkEmailTitle = 'Check your email';
  static const checkEmailBody =
      'We sent a confirmation link to your email address. Please open it to verify your account and then log in.';

  // Validation errors
  static const valEmailRequired = 'Email is required';
  static const valEmailInvalid = 'Enter a valid email address';
  static const valPasswordRequired = 'Password is required';
  static const valPasswordTooShort = 'Password must be at least 8 characters';
  static const valNameRequired = 'Full name is required';
  static const valNameLength = 'Name must be between 2 and 60 characters';
  static const valRoleRequired = 'Please select a role (Parent or Child)';

  // Auth mapping errors
  static const authErrorWrongCredentials = 'Invalid email or password';
  static const authErrorEmailExists =
      'An account with this email already exists';
  static const authErrorWeakPassword = 'Password is too weak';
  static const authErrorTooManyAttempts =
      'Too many attempts. Please try again later';

  // Shell / placeholder strings
  static const sectionNotAvailableYet = 'This section is not available yet';

  // Pairing strings
  static const pairParentTitle = 'Add child';
  static const pairParentSubtitle =
      'Show this code or QR on the child device to link accounts.';
  static String pairExpiresIn(String mmss) => 'Expires in $mmss';
  static const pairExpiredTitle = 'Code expired';
  static const pairExpiredBody =
      'This pairing code has expired. Generate a new one to continue.';
  static const pairGenerateNew = 'Generate new code';

  static const pairChildTitle = 'Link with your parent';
  static const pairChildSubtitle =
      'Enter the 6-character code from your parent\'s phone or scan their QR code.';
  static const pairCodeLabel = 'Pairing code';
  static const pairCodeHint = 'ABCDEF';
  static const pairLinkButton = 'Link';
  static const pairScanQrButton = 'Scan QR code';
  static const pairCodeInvalidInput = 'Enter the 6-character code';

  static const qrScanTitle = 'Scan QR code';
  static const qrScanHint =
      'Point the camera at the QR code on the parent device.';
  static const qrScanInvalid = 'Not a valid SafeScreen QR code.';
  static const qrPermissionTitle = 'Camera access needed';
  static const qrPermissionBody =
      'Allow camera permission in app settings to scan the pairing QR code.';
  static const qrOpenSettings = 'Open app settings';
  static const qrCameraError =
      'Could not start the camera. Try entering the code instead.';

  static String linkedWith(String name) => 'Linked with $name';
  static const linkedSubtitle = 'These two devices are now connected.';
  static const btnContinue = 'Continue';

  static const parentEmptyTitle = 'No linked children yet';
  static const parentEmptyBody =
      'Add your child\'s phone to view screen time and set limits.';
  static const parentAddChild = 'Add child';
  static const parentAddAnotherChild = 'Add another child';
  static const parentLinkedChildren = 'Linked children';
  static const childHomeSubtitle =
      'This phone is linked and ready for supervision setup.';

  // Pairing errors
  static const pairErrorInvalid =
      'That code is not valid. Check it and try again.';
  static const pairErrorExpired =
      'That code has expired. Ask your parent for a new one.';
  static const pairErrorUsed = 'That code has already been used.';
  static const pairErrorAlreadyLinked =
      'This account is already linked to a parent.';
  static const pairErrorTooManyAttempts =
      'Too many attempts. Please wait and try again.';
  static const pairErrorNotChild =
      'Only a child account can claim a pairing code.';
  static const pairErrorNotParent =
      'Only a parent account can create a pairing code.';

  // Permission onboarding strings
  static String stepOf(int step, int total) => 'Step $step of $total';
  static const notNow = 'Not now';
  static const openAppSettings = 'Open app settings';
  static const permissionPermanentlyDenied =
      'Permission was permanently denied. Open app settings to turn it on.';

  static const consentTitle = 'Before monitoring starts';
  static const consentSubtitle =
      'SafeScreen only shares what you agree to. Nothing is hidden on your phone.';
  static const consentCanSeeTitle = 'What your parent can see';
  static const consentCanSee1 = 'Apps you use and how long you spend in each';
  static const consentCanSee2 = 'Which app is open on your screen right now';
  static const consentCanSee3 = 'The list of apps installed on this phone';
  static const consentCanSee4 =
      'Your device location (when enabled in later setup)';
  static const consentCannotSeeTitle = 'What your parent cannot see';
  static const consentCannotSee1 = 'Messages or chats inside other apps';
  static const consentCannotSee2 = 'Photos, videos, or personal files';
  static const consentCannotSee3 = 'Passwords or typed text';
  static const consentCannotSee4 = 'Camera or microphone';
  static const consentCannotSee5 = 'Screenshots or screen recordings';
  static const consentAgreeButton = 'I understand and agree';

  static const usageAccessTitle = 'Allow usage access';
  static const usageAccessBody =
      'SafeScreen needs Usage Access to count how long each app is open today and detect when a limit is reached.';
  static const usageAccessButton = 'Open Usage Access settings';

  static const overlayTitle = 'Display over other apps';
  static const overlayBody =
      'SafeScreen needs Display over other apps to show the lock screen on top of another app when its daily time limit runs out.';
  static const overlayButton = 'Allow display over apps';

  static const locationTitle = 'Allow location access';
  static const locationWhenInUseBody =
      'First, allow SafeScreen to access your location while using the app so your parent can check where your phone is.';
  static const locationWhenInUseButton = 'Allow while using app';
  static const locationAlwaysBody =
      'Next, choose "Allow all the time" in system settings so your parent can see your location even when the screen is off.';
  static const locationAlwaysButton = 'Allow all the time';

  static const notificationTitle = 'Allow notifications';
  static const notificationBody =
      'SafeScreen must show a persistent notification whenever monitoring is active, and notify you when your parent sends a message.';
  static const notificationButton = 'Allow notifications';

  static const batteryTitle = 'Keep monitoring reliable';
  static const batteryBody =
      'Allow SafeScreen to run without battery restrictions so Android does not stop monitoring in the background.';
  static const batteryAutostartNote =
      'On Xiaomi, Oppo, Vivo, and similar phones, also turn on Autostart for SafeScreen in phone settings so monitoring restarts after reboot.';
  static const batteryButton = 'Allow unrestricted battery';

  // Monitoring & service strings
  static const serviceChannelName = 'SafeScreen Monitoring';
  static const serviceChannelDesc =
      'Shows when parental monitoring is active on this device.';
  static const serviceNotifTitle = 'SafeScreen is active';
  static const serviceNotifBody =
      'Your parent can see your app usage and location.';

  static const monitoringTitle = 'Monitoring';
  static const monitoringActive = 'Active';
  static const monitoringStopped = 'Stopped';
  static const monitoringStart = 'Start monitoring';
  static const monitoringNeverSynced = 'Not synced yet';
  static const todaysScreenTime = 'Today\'s screen time';
  static const mostUsedToday = 'Most used today';
  static const noUsageRecorded = 'No app usage recorded yet today.';
  static const setupIncompleteTitle = 'Setup incomplete';
  static String setupIncompleteBody(String missing) =>
      'Optional setup remaining: $missing';
  static const fixNow = 'Fix';
  static const missingOverlay = 'Display over apps';
  static const missingLocation = 'Background location';
  static const missingBattery = 'Battery exemption';

  // Dashboard strings
  static const monitoringHeader = 'Monitoring';
  static const addChildTooltip = 'Add child';
  static const seeAll = 'See all';
  static const openRightNow = 'Open right now';
  static const onHomeScreen = 'On the home screen';
  static const phoneIsOffline = 'Phone is offline';
  static const noUsageYetToday = 'No app usage recorded yet today.';
  static const waitingFirstReportTitle = 'Waiting for first report';
  static String waitingFirstReportBody(String name) =>
      "Waiting for the first report from $name's phone. Make sure SafeScreen is set up and running on their phone.";
  static const offlineBannerTitle = 'Offline - showing last saved data';
  static String offlineBannerWithTime(String ago) => 'Offline · $ago';
  static const neverSeen = 'Not seen yet';
  static const lastSeenJustNow = 'Last seen just now';
  static String lastSeenMinutes(int n) => 'Last seen $n min ago';
  static String lastSeenHours(int n) => 'Last seen $n h ago';
  static String lastSeenDays(int n) => 'Last seen $n d ago';
  static const openForLessThanMin = 'for <1 min';
  static String openForMinutes(int n) => 'for $n min';
  static String openForDuration(String formatted) => 'for $formatted';
  static const diffSameAsYesterday = 'Same as yesterday';
  static String diffMoreYesterday(int m) => '+$m min vs yesterday';
  static String diffLessYesterday(int m) => '-$m min vs yesterday';
  static String weekChartSemantics(String summary) =>
      'Screen time over the last 7 days: $summary';
  static String batteryPercent(int p) => '$p%';

  // Location strings
  static const locationHistoryTitle = 'Location history';
  static const locationHistoryButton = 'History';
  static const locationAttribution = 'OpenStreetMap contributors';
  static const locationWaitingTitle = 'Waiting for first location';
  static String locationWaitingBody(String name) =>
      "Waiting for the first location update from $name's phone. Make sure location permission is enabled on their phone.";
  static String locationStaleMessage(String name) =>
      "Location is off or has no signal on $name's phone";
  static String locationAccuracy(int meters) => 'Accuracy about $meters m';
  static const locationRange1h = '1 hour';
  static const locationRange6h = '6 hours';
  static const locationRange24h = '24 hours';
  static const locationHistoryEmptyTitle = 'No location history';
  static const locationHistoryEmptyBody =
      'No location points were recorded in this time range.';
  static const locationRecenter = 'Recenter map';
  static const locationZoomIn = 'Zoom in';
  static const locationZoomOut = 'Zoom out';
  static const locationCardLabel = 'Location';
  static const locationCardTapHint = 'Tap to open live map';
  static const locationCardWaiting = 'Waiting for first location';
  static const locationSharingOn = 'Location sharing: on';
  static const locationSharingOff = 'Location sharing: off';
  static const locationTurnOn = 'Turn on';

  // Apps & limits strings
  static const appsSearchLabel = 'Search apps';
  static const appsSearchHint = 'Search by name';
  static const appsClearSearch = 'Clear search';
  static const appsFilterAll = 'All';
  static const appsFilterWithLimits = 'With limits';
  static const appsShowSystem = 'Show system apps';
  static const appsWaitingTitle = 'Waiting for app list';
  static String appsWaitingBody(String name) =>
      "Waiting for the app list from $name's phone. Make sure monitoring setup is complete.";
  static const appsNoMatchesTitle = 'No matching apps';
  static const appsNoMatchesBody = 'Try a different search or filter.';
  static String appUsedAndLimit(String used, String limit) =>
      'Used $used, limit $limit';
  static String appUsedBlocked(String used) => 'Used $used, blocked';
  static String appUsedNoLimit(String used) => 'Used $used, no limit';
  static String toggleLimitFor(String app) => 'Toggle time limit for $app';
  static const limitEditorTitle = 'App time limits';
  static String usedTodayLabel(String used) => 'Used today: $used';
  static const enableLimitLabel = 'Enable daily limit';
  static const dailyLimitCaption = 'daily limit';
  static const blockedLabel = 'Blocked';
  static const blockAllDay = 'Block all day';
  static const decreaseLimit = 'Decrease limit by 15 minutes';
  static const increaseLimit = 'Increase limit by 15 minutes';
  static const appliesOnLabel = 'Applies on';
  static const atLeastOneDayError = 'At least one day must stay selected.';
  static String limitInfoBanner(String app, String child) =>
      "When the limit is reached, $app locks on $child's phone and shows a Time's up screen.";
  static const saveLimitButton = 'Save limit';
  static const removeLimitButton = 'Remove limit';
  static const removeLimitTitle = 'Remove limit?';
  static String removeLimitBody(String app) =>
      'This will remove the daily time limit for $app.';
  static const discardChangesTitle = 'Discard changes?';
  static const discardChangesBody = 'You have unsaved changes to this limit.';
  static const discardAction = 'Discard';
  static const keepEditingAction = 'Keep editing';
  static const cancelAction = 'Cancel';
  static const removeAction = 'Remove';
  static const exemptAppLimitError = 'This system app cannot be limited.';
  static const invalidLimitError = 'Choose at least one day and a valid limit.';
  static const yourLimitsTitle = 'Your limits';
  static String limitUsageOf(String used, String limit) => '$used of $limit';
  static const blockedToday = 'Blocked today';
  static const notActiveToday = 'Not active today';

  // Lock screen & enforcement strings
  static const lockTitle = "Time's up!";
  static String lockMessageTimeUp(String app) =>
      'You have used your daily time for $app.';
  static String lockMessageBlocked(String app) => '$app is blocked today.';
  static const lockOkButton = 'OK';
  static const lockAskMoreTime = 'Ask for more time';
  static const timesUpShort = "Time's up";
  static const overlayMissingChannelName = 'SafeScreen Alerts';
  static const overlayMissingChannelDesc =
      'Important reminders when a required permission is missing.';
  static const overlayMissingNotifTitle = 'Permission needed';
  static const overlayMissingNotifBody =
      'Overlay permission is needed so limits can work';

  // Dev strings
  static const devPreviewButton = 'Theme preview';
  static const devTitle = 'Theme preview';
  static const devColors = 'Colors';
  static const devTypography = 'Typography';
  static const devButtons = 'Buttons';
  static const devFields = 'Text fields';
  static const devControls = 'Controls';
  static const devCards = 'Cards and rows';
  static const devChat = 'Chat';
  static const devStates = 'States';
  static const devNav = 'Navigation';
  static const devNormal = 'Normal';
  static const devDisabled = 'Disabled';
  static const devLoading = 'Loading';
  static const devFocused = 'Focused (tap the field)';
  static const devError = 'Error';
  static const devLabel = 'Label';
  static const devHint = 'Placeholder';
  static const devErrorText = 'This field is required';
  static const devSample = 'The quick brown fox';
  static const devPrimary = 'Primary button';
  static const devSecondary = 'Secondary button';
  static const devDanger = 'Danger button';
  static const devTextButton = 'Text button';
  static const devToggleOn = 'Toggle on';
  static const devToggleOff = 'Toggle off';
  static const devSegA = 'Sign up';
  static const devSegB = 'Log in';
  static const devRoleParent = 'Parent';
  static const devRoleParentInfo = 'Monitor and set limits';
  static const devRoleChild = 'Child';
  static const devRoleChildInfo = 'Share usage with parent';
  static const devHeroLabel = 'Hero card';
  static const devHeroValue = '3h 12m';
  static const devAppName = 'Sample app';
  static const devAppPkg = 'sample.package.one';
  static const devAppNameTwo = 'Another sample';
  static const devAppPkgTwo = 'sample.package.two';
  static const devAppNameThree = 'Third sample';
  static const devAppPkgThree = 'sample.package.three';
  static const devAppNameFour = 'Fourth sample';
  static const devAppPkgFour = 'sample.package.four';
  static const devAppNameFive = 'Fifth sample';
  static const devAppPkgFive = 'sample.package.five';
  static const devTimeA = '1h 46m';
  static const devTimeB = '38m';
  static const devTimeC = '2h 0m';
  static const devBubbleOther = 'Can I get ten more minutes?';
  static const devBubbleOwn = 'Okay, until 8 pm.';
  static const devBubbleTime = '9:41 AM';
  static const devEmptyTitle = 'Nothing here yet';
  static const devEmptyMessage = 'Items will show up here when available.';
  static const devEmptyAction = 'Refresh';
  static const devUsage50 = '50 percent of limit';
  static const devUsage90 = '90 percent of limit';
  static const devUsage100 = '100 percent of limit';
}
