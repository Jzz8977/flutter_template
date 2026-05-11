import 'package:flutter/foundation.dart';

/// AppForm 字段需注册的能力：validate（返回 true 表示通过）+ reset。
abstract class AppFormFieldRegistration {
  bool validate();
  void reset();
}

class AppFormController extends ChangeNotifier {
  final Set<AppFormFieldRegistration> _fields = {};
  bool _submitting = false;

  bool get submitting => _submitting;

  void register(AppFormFieldRegistration field) {
    _fields.add(field);
  }

  void unregister(AppFormFieldRegistration field) {
    _fields.remove(field);
  }

  /// 跑全部字段校验，返回是否全部通过。
  bool validate() {
    var ok = true;
    for (final f in _fields) {
      if (!f.validate()) ok = false;
    }
    return ok;
  }

  void reset() {
    for (final f in _fields) {
      f.reset();
    }
  }

  /// 校验通过则执行 action；期间 [submitting] 为 true。
  Future<T?> submit<T>(Future<T> Function() action) async {
    if (!validate() || _submitting) return null;
    _submitting = true;
    notifyListeners();
    try {
      return await action();
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }
}
