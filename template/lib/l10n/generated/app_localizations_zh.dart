// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Flutter 模板';

  @override
  String get btnOk => '确定';

  @override
  String get btnCancel => '取消';

  @override
  String get btnRetry => '重试';

  @override
  String get btnSave => '保存';

  @override
  String get btnEdit => '编辑';

  @override
  String get btnDelete => '删除';

  @override
  String get btnLogout => '退出登录';

  @override
  String get btnConfirm => '确认';

  @override
  String get btnClose => '关闭';

  @override
  String get btnSubmit => '提交';

  @override
  String get titleSuccess => '成功';

  @override
  String get titleFailure => '失败';

  @override
  String get titleWarning => '警告';

  @override
  String get titleInfo => '提示';

  @override
  String get titleError => '错误';

  @override
  String get errorNetwork => '网络错误，请检查网络后重试';

  @override
  String get errorServer => '服务器开小差了，请稍后再试';

  @override
  String get errorTimeout => '请求超时';

  @override
  String get errorUnknown => '未知错误';

  @override
  String get errorNoNetwork => '无网络连接';

  @override
  String get errorUnauthorized => '登录已过期，请重新登录';

  @override
  String get errorForbidden => '无权访问';

  @override
  String get errorNotFound => '资源不存在';

  @override
  String get validationRequired => '此项必填';

  @override
  String get validationInvalidFormat => '格式不正确';

  @override
  String get validationInvalidEmail => '邮箱格式不正确';

  @override
  String get validationInvalidPhone => '手机号格式不正确';

  @override
  String validationLengthLimit(int min, int max) {
    return '长度需在 $min 到 $max 之间';
  }

  @override
  String validationMinLength(int min) {
    return '至少需要 $min 个字符';
  }

  @override
  String validationMaxLength(int max) {
    return '最多 $max 个字符';
  }

  @override
  String get validationPasswordMismatch => '两次输入的密码不一致';

  @override
  String get loginTitle => '登录';

  @override
  String get loginWelcome => '欢迎回来';

  @override
  String get loginPhoneLabel => '手机号';

  @override
  String get loginPhoneHint => '请输入手机号';

  @override
  String get loginCodeLabel => '验证码';

  @override
  String get loginCodeHint => '请输入验证码';

  @override
  String get loginSendCode => '获取验证码';

  @override
  String loginResendIn(int seconds) {
    return '$seconds 秒后重试';
  }

  @override
  String get loginCodeSent => '验证码已发送，请查看';

  @override
  String get loginSubmit => '登录 / 注册';
}
