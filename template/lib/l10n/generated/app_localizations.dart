import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// 应用名称
  ///
  /// In zh, this message translates to:
  /// **'Flutter 模板'**
  String get appTitle;

  /// No description provided for @btnOk.
  ///
  /// In zh, this message translates to:
  /// **'确定'**
  String get btnOk;

  /// No description provided for @btnCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get btnCancel;

  /// No description provided for @btnRetry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get btnRetry;

  /// No description provided for @btnSave.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get btnSave;

  /// No description provided for @btnEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑'**
  String get btnEdit;

  /// No description provided for @btnDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get btnDelete;

  /// No description provided for @btnLogout.
  ///
  /// In zh, this message translates to:
  /// **'退出登录'**
  String get btnLogout;

  /// No description provided for @btnConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确认'**
  String get btnConfirm;

  /// No description provided for @btnClose.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get btnClose;

  /// No description provided for @btnSubmit.
  ///
  /// In zh, this message translates to:
  /// **'提交'**
  String get btnSubmit;

  /// No description provided for @titleSuccess.
  ///
  /// In zh, this message translates to:
  /// **'成功'**
  String get titleSuccess;

  /// No description provided for @titleFailure.
  ///
  /// In zh, this message translates to:
  /// **'失败'**
  String get titleFailure;

  /// No description provided for @titleWarning.
  ///
  /// In zh, this message translates to:
  /// **'警告'**
  String get titleWarning;

  /// No description provided for @titleInfo.
  ///
  /// In zh, this message translates to:
  /// **'提示'**
  String get titleInfo;

  /// No description provided for @titleError.
  ///
  /// In zh, this message translates to:
  /// **'错误'**
  String get titleError;

  /// No description provided for @errorNetwork.
  ///
  /// In zh, this message translates to:
  /// **'网络错误，请检查网络后重试'**
  String get errorNetwork;

  /// No description provided for @errorServer.
  ///
  /// In zh, this message translates to:
  /// **'服务器开小差了，请稍后再试'**
  String get errorServer;

  /// No description provided for @errorTimeout.
  ///
  /// In zh, this message translates to:
  /// **'请求超时'**
  String get errorTimeout;

  /// No description provided for @errorUnknown.
  ///
  /// In zh, this message translates to:
  /// **'未知错误'**
  String get errorUnknown;

  /// No description provided for @errorNoNetwork.
  ///
  /// In zh, this message translates to:
  /// **'无网络连接'**
  String get errorNoNetwork;

  /// No description provided for @errorUnauthorized.
  ///
  /// In zh, this message translates to:
  /// **'登录已过期，请重新登录'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In zh, this message translates to:
  /// **'无权访问'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In zh, this message translates to:
  /// **'资源不存在'**
  String get errorNotFound;

  /// No description provided for @validationRequired.
  ///
  /// In zh, this message translates to:
  /// **'此项必填'**
  String get validationRequired;

  /// No description provided for @validationInvalidFormat.
  ///
  /// In zh, this message translates to:
  /// **'格式不正确'**
  String get validationInvalidFormat;

  /// No description provided for @validationInvalidEmail.
  ///
  /// In zh, this message translates to:
  /// **'邮箱格式不正确'**
  String get validationInvalidEmail;

  /// No description provided for @validationInvalidPhone.
  ///
  /// In zh, this message translates to:
  /// **'手机号格式不正确'**
  String get validationInvalidPhone;

  /// No description provided for @validationLengthLimit.
  ///
  /// In zh, this message translates to:
  /// **'长度需在 {min} 到 {max} 之间'**
  String validationLengthLimit(int min, int max);

  /// No description provided for @validationMinLength.
  ///
  /// In zh, this message translates to:
  /// **'至少需要 {min} 个字符'**
  String validationMinLength(int min);

  /// No description provided for @validationMaxLength.
  ///
  /// In zh, this message translates to:
  /// **'最多 {max} 个字符'**
  String validationMaxLength(int max);

  /// No description provided for @validationPasswordMismatch.
  ///
  /// In zh, this message translates to:
  /// **'两次输入的密码不一致'**
  String get validationPasswordMismatch;

  /// No description provided for @loginTitle.
  ///
  /// In zh, this message translates to:
  /// **'登录'**
  String get loginTitle;

  /// No description provided for @loginWelcome.
  ///
  /// In zh, this message translates to:
  /// **'欢迎回来'**
  String get loginWelcome;

  /// No description provided for @loginPhoneLabel.
  ///
  /// In zh, this message translates to:
  /// **'手机号'**
  String get loginPhoneLabel;

  /// No description provided for @loginPhoneHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入手机号'**
  String get loginPhoneHint;

  /// No description provided for @loginCodeLabel.
  ///
  /// In zh, this message translates to:
  /// **'验证码'**
  String get loginCodeLabel;

  /// No description provided for @loginCodeHint.
  ///
  /// In zh, this message translates to:
  /// **'请输入验证码'**
  String get loginCodeHint;

  /// No description provided for @loginSendCode.
  ///
  /// In zh, this message translates to:
  /// **'获取验证码'**
  String get loginSendCode;

  /// No description provided for @loginResendIn.
  ///
  /// In zh, this message translates to:
  /// **'{seconds} 秒后重试'**
  String loginResendIn(int seconds);

  /// No description provided for @loginCodeSent.
  ///
  /// In zh, this message translates to:
  /// **'验证码已发送，请查看'**
  String get loginCodeSent;

  /// No description provided for @loginSubmit.
  ///
  /// In zh, this message translates to:
  /// **'登录 / 注册'**
  String get loginSubmit;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
