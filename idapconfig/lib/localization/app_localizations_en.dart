// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'IDAP Configurator';

  @override
  String get login_failed => 'Sign In Failed';

  @override
  String get login => 'Sign In';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get login_sso => 'Continue with SSO';

  @override
  String get logout => 'Logout';

  @override
  String get session_expired => 'Session Expired';

  @override
  String get logout_successful => 'Logout Successful';

  @override
  String get select_plant => 'Select Plant';

  @override
  String get search_plant => 'Search Plant';

  @override
  String refresh_list_hint(Object device_count) {
    return '$device_count Device(s) Found, Pull To Refresh List';
  }

  @override
  String get search_devices => 'Search Devices';
}
