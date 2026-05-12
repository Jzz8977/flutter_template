// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Flutter Template';

  @override
  String get btnOk => 'OK';

  @override
  String get btnCancel => 'Cancel';

  @override
  String get btnRetry => 'Retry';

  @override
  String get btnSave => 'Save';

  @override
  String get btnEdit => 'Edit';

  @override
  String get btnDelete => 'Delete';

  @override
  String get btnLogout => 'Log out';

  @override
  String get btnConfirm => 'Confirm';

  @override
  String get btnClose => 'Close';

  @override
  String get btnSubmit => 'Submit';

  @override
  String get titleSuccess => 'Success';

  @override
  String get titleFailure => 'Failure';

  @override
  String get titleWarning => 'Warning';

  @override
  String get titleInfo => 'Info';

  @override
  String get titleError => 'Error';

  @override
  String get errorNetwork =>
      'Network error. Please check your connection and try again.';

  @override
  String get errorServer => 'Server error. Please try again later.';

  @override
  String get errorTimeout => 'Request timed out';

  @override
  String get errorUnknown => 'Unknown error';

  @override
  String get errorNoNetwork => 'No network connection';

  @override
  String get errorUnauthorized =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorForbidden => 'Access denied';

  @override
  String get errorNotFound => 'Resource not found';

  @override
  String get validationRequired => 'This field is required';

  @override
  String get validationInvalidFormat => 'Invalid format';

  @override
  String get validationInvalidEmail => 'Invalid email address';

  @override
  String get validationInvalidPhone => 'Invalid phone number';

  @override
  String validationLengthLimit(int min, int max) {
    return 'Length must be between $min and $max';
  }

  @override
  String validationMinLength(int min) {
    return 'At least $min characters required';
  }

  @override
  String validationMaxLength(int max) {
    return 'At most $max characters';
  }

  @override
  String get validationPasswordMismatch => 'Passwords do not match';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginWelcome => 'Welcome back';

  @override
  String get loginPhoneLabel => 'Phone';

  @override
  String get loginPhoneHint => 'Enter your phone number';

  @override
  String get loginCodeLabel => 'Code';

  @override
  String get loginCodeHint => 'Enter the verification code';

  @override
  String get loginSendCode => 'Send code';

  @override
  String loginResendIn(int seconds) {
    return 'Retry in ${seconds}s';
  }

  @override
  String get loginCodeSent => 'Code sent. Please check your messages.';

  @override
  String get loginSubmit => 'Sign in / Sign up';
}
