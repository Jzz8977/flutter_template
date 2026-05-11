enum FormFieldStatus { idle, focused, error, disabled }

typedef AppFieldValidator<T> = String? Function(T? value);

class Validators {
  Validators._();

  static AppFieldValidator<T> required<T>(String message) {
    return (value) {
      if (value == null) return message;
      if (value is String && value.isEmpty) return message;
      if (value is Iterable && value.isEmpty) return message;
      return null;
    };
  }

  static AppFieldValidator<String> minLength(int min, String message) {
    return (value) {
      if (value == null || value.isEmpty) return null;
      return value.length < min ? message : null;
    };
  }

  static AppFieldValidator<String> maxLength(int max, String message) {
    return (value) {
      if (value == null || value.isEmpty) return null;
      return value.length > max ? message : null;
    };
  }

  static AppFieldValidator<String> pattern(RegExp regex, String message) {
    return (value) {
      if (value == null || value.isEmpty) return null;
      return regex.hasMatch(value) ? null : message;
    };
  }

  static AppFieldValidator<T> compose<T>(List<AppFieldValidator<T>> validators) {
    return (value) {
      for (final v in validators) {
        final result = v(value);
        if (result != null) return result;
      }
      return null;
    };
  }
}
