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
