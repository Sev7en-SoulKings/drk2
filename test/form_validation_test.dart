import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Email Validation', () {
    test('should reject empty email', () {
      expect(_validateEmail(''), isFalse);
    });

    test('should reject email without @', () {
      expect(_validateEmail('invalidemail.com'), isFalse);
    });

    test('should accept valid email', () {
      expect(_validateEmail('test@example.com'), isTrue);
    });
  });

  group('Password Validation', () {
    test('should reject empty password', () {
      expect(_validatePassword(''), isFalse);
    });

    test('should reject password shorter than 6 characters', () {
      expect(_validatePassword('12345'), isFalse);
    });

    test('should accept password with 6 or more characters', () {
      expect(_validatePassword('123456'), isTrue);
    });
  });

  group('Report Title Validation', () {
    test('should reject empty title', () {
      expect(_validateReportTitle(''), isFalse);
    });

    test('should reject title shorter than 3 characters', () {
      expect(_validateReportTitle('ab'), isFalse);
    });

    test('should accept title with 3 or more characters', () {
      expect(_validateReportTitle('abc'), isTrue);
    });
  });

  group('Report Description Validation', () {
    test('should reject empty description', () {
      expect(_validateReportDescription(''), isFalse);
    });

    test('should reject description shorter than 10 characters', () {
      expect(_validateReportDescription('short'), isFalse);
    });

    test('should accept description with 10 or more characters', () {
      expect(_validateReportDescription('This is a valid description'), isTrue);
    });
  });
}

// Helper validation functions (matching the form validators)
bool _validateEmail(String value) {
  if (value.isEmpty) return false;
  if (!value.contains('@')) return false;
  return true;
}

bool _validatePassword(String value) {
  if (value.isEmpty) return false;
  if (value.length < 6) return false;
  return true;
}

bool _validateReportTitle(String value) {
  if (value.isEmpty) return false;
  if (value.length < 3) return false;
  return true;
}

bool _validateReportDescription(String value) {
  if (value.isEmpty) return false;
  if (value.length < 10) return false;
  return true;
}

