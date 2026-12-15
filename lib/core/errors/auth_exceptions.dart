class AuthException implements Exception {
  final String message;
  final String? code;

  const AuthException(this.message, {this.code});

  @override
  String toString() => message;
}

class UserNotFoundException extends AuthException {
  const UserNotFoundException([super.message = 'User not found'])
      : super(code: 'user-not-found');
}

class RateLimitedException extends AuthException {
  final int waitTimeSeconds;

  const RateLimitedException({
    required this.waitTimeSeconds,
    String message = 'Rate limit exceeded. Please wait.',
  }) : super(message, code: 'rate-limited');
}

class InvalidCodeException extends AuthException {
  const InvalidCodeException([super.message = 'Invalid verification code'])
      : super(code: 'invalid-code');
}

class CodeExpiredException extends AuthException {
  const CodeExpiredException([super.message = 'Verification code has expired'])
      : super(code: 'code-expired');
}

class MaxAttemptsExceededException extends AuthException {
  const MaxAttemptsExceededException([super.message = 'Too many attempts. Request a new code.'])
      : super(code: 'max-attempts-exceeded');
}
