class Validators {
  Validators._();

  static String? requiredField(String? value, [String fieldName = 'This field']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? positiveNumber(String? value, [String fieldName = 'Value']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed <= 0) {
      return 'Enter a valid positive number';
    }
    return null;
  }

  static String? nonNegativeInt(String? value, [String fieldName = 'Value']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed < 0) {
      return 'Enter a valid whole number';
    }
    return null;
  }

  static String? pinValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'PIN is required';
    }
    if (value.trim().length != 4 || int.tryParse(value.trim()) == null) {
      return 'Enter a 4-digit numeric PIN';
    }
    return null;
  }

  static String? upiIdValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'UPI ID is required';
    }
    final trimmed = value.trim();
    if (!trimmed.contains('@') || trimmed.length < 5) {
      return 'Enter a valid UPI ID (e.g. cafe@upi)';
    }
    return null;
  }
}
