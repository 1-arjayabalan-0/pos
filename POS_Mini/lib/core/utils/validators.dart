import '../constants/app_constants.dart';

/// Form validators. Use directly in `TextFormField.validator`:
/// `validator: Validators.email`
/// `validator: (v) => Validators.required(v, field: 'Name')`
abstract final class Validators {
  static final RegExp _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
  static final RegExp _phoneRegex = RegExp(r'^\+?[0-9]{7,15}$');

  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? email(String? value) {
    final requiredError = required(value, field: 'Email');
    if (requiredError != null) return requiredError;
    if (!_emailRegex.hasMatch(value!.trim())) return 'Enter a valid email';
    return null;
  }

  static String? password(String? value) {
    final requiredError = required(value, field: 'Password');
    if (requiredError != null) return requiredError;
    if (value!.length < AppConstants.minPasswordLength) {
      return 'Password must be at least ${AppConstants.minPasswordLength} characters';
    }
    return null;
  }

  /// Login mobile number: exactly 10 digits.
  static String? mobile(String? value) {
    final requiredError = required(value, field: 'Mobile number');
    if (requiredError != null) return requiredError;
    final mobileRegex = RegExp('^[0-9]{${AppConstants.mobileLength}}\$');
    if (!mobileRegex.hasMatch(value!)) {
      return 'Enter a valid ${AppConstants.mobileLength}-digit mobile number';
    }
    return null;
  }

  /// Login PIN: digits only, 4 to 6 long.
  static String? pin(String? value) {
    final requiredError = required(value, field: 'PIN');
    if (requiredError != null) return requiredError;
    final pinRegex = RegExp(
      '^[0-9]{${AppConstants.pinMinLength},${AppConstants.pinMaxLength}}\$',
    );
    if (!pinRegex.hasMatch(value!)) {
      return 'PIN must be ${AppConstants.pinMinLength} to ${AppConstants.pinMaxLength} digits';
    }
    return null;
  }

  static String? phone(String? value) {
    final requiredError = required(value, field: 'Phone number');
    if (requiredError != null) return requiredError;
    if (!_phoneRegex.hasMatch(value!.replaceAll(' ', ''))) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  static String? number(String? value, {String field = 'Value', bool allowZero = true}) {
    final requiredError = required(value, field: field);
    if (requiredError != null) return requiredError;
    final parsed = num.tryParse(value!.trim());
    if (parsed == null) return 'Enter a valid number';
    if (parsed < 0 || (!allowZero && parsed == 0)) return '$field must be greater than 0';
    return null;
  }
}
