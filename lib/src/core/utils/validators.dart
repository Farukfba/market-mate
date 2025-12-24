/// Validator utility class for form validation
class Validators {
  Validators._();

  /// Validates email format
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    
    return null;
  }

  // Aliases for shorter usage
  static String? email(String? value) => validateEmail(value);
  static String? name(String? value) => validateName(value);

  /// Validates password strength
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }
    
    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain at least one lowercase letter';
    }
    
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }
    
    return null;
  }

  // Alias for shorter usage
  static String? password(String? value) => validatePassword(value);

  /// Validates password confirmation
  static String? validatePasswordConfirmation(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    
    if (value != password) {
      return 'Passwords do not match';
    }
    
    return null;
  }

  /// Validates phone number (Nigerian format)
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    
    // Remove spaces and dashes
    final cleanedValue = value.replaceAll(RegExp(r'[\s-]'), '');
    
    // Nigerian phone number format: 0XXXXXXXXXX (11 digits starting with 0)
    final phoneRegex = RegExp(r'^0[789][01]\d{8}$');
    
    if (!phoneRegex.hasMatch(cleanedValue)) {
      return 'Please enter a valid Nigerian phone number';
    }
    
    return null;
  }

  // Alias for shorter usage
  static String? phone(String? value) => validatePhone(value);

  /// Validates name (first name, last name, etc.)
  static String? validateName(String? value, {String fieldName = 'Name'}) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    
    if (value.length < 2) {
      return '$fieldName must be at least 2 characters';
    }
    
    if (value.length > 50) {
      return '$fieldName must not exceed 50 characters';
    }
    
    // Only letters, spaces, hyphens, and apostrophes
    final nameRegex = RegExp(r"^[a-zA-Z\s\-']+$");
    
    if (!nameRegex.hasMatch(value)) {
      return '$fieldName can only contain letters';
    }
    
    return null;
  }

  /// Validates NIN (Nigerian National Identification Number)
  static String? validateNIN(String? value) {
    if (value == null || value.isEmpty) {
      return 'NIN is required';
    }
    
    final cleanedValue = value.replaceAll(RegExp(r'\s'), '');
    
    if (cleanedValue.length != 11) {
      return 'NIN must be 11 digits';
    }
    
    if (!RegExp(r'^\d{11}$').hasMatch(cleanedValue)) {
      return 'NIN must contain only numbers';
    }
    
    return null;
  }

  /// Validates bank account number
  static String? validateAccountNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Account number is required';
    }
    
    final cleanedValue = value.replaceAll(RegExp(r'\s'), '');
    
    if (cleanedValue.length != 10) {
      return 'Account number must be 10 digits';
    }
    
    if (!RegExp(r'^\d{10}$').hasMatch(cleanedValue)) {
      return 'Account number must contain only numbers';
    }
    
    return null;
  }

  /// Validates required field
  static String? validateRequired(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  // Alias for shorter usage
  static String? required(String? value) => validateRequired(value);

  /// Validates address
  static String? validateAddress(String? value) {
    if (value == null || value.isEmpty) {
      return 'Address is required';
    }
    
    if (value.length < 10) {
      return 'Please enter a more detailed address';
    }
    
    if (value.length > 200) {
      return 'Address is too long';
    }
    
    return null;
  }

  /// Validates item description
  static String? validateDescription(String? value) {
    if (value == null || value.isEmpty) {
      return 'Description is required';
    }
    
    if (value.length < 5) {
      return 'Description must be at least 5 characters';
    }
    
    if (value.length > 500) {
      return 'Description must not exceed 500 characters';
    }
    
    return null;
  }

  /// Validates rating comment
  static String? validateComment(String? value) {
    if (value != null && value.isNotEmpty && value.length > 500) {
      return 'Comment must not exceed 500 characters';
    }
    return null;
  }

  /// Validates numeric value
  static String? validateNumeric(String? value, {String fieldName = 'Value'}) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    
    if (double.tryParse(value) == null) {
      return '$fieldName must be a valid number';
    }
    
    return null;
  }

  /// Validates amount
  static String? validateAmount(String? value, {double minAmount = 0}) {
    if (value == null || value.isEmpty) {
      return 'Amount is required';
    }
    
    final amount = double.tryParse(value);
    
    if (amount == null) {
      return 'Please enter a valid amount';
    }
    
    if (amount < minAmount) {
      return 'Amount must be at least ₦${minAmount.toStringAsFixed(2)}';
    }
    
    return null;
  }
}
