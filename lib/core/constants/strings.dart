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
