/// presentation/manager/auth_cubit/auth_state.dart
library;

import '../../../domain/entities/user_entity.dart';

abstract class AuthState {}

/// الحالة الابتدائية
class AuthInitial extends AuthState {}

/// حالة اللودينج أثناء أي عملية Auth
class AuthLoading extends AuthState {}

/// عند إرسال OTP بنجاح
class OtpSent extends AuthState {
  final String verificationId;
  final int waitTimeSeconds;
  final String purpose;

  OtpSent(
    this.verificationId, {
    this.waitTimeSeconds = 60,
    this.purpose = 'register',
  });
}

/// تم تجاوز الحد المسموح به للإرسال (Rate Limited)
class AuthRateLimited extends AuthState {
  final int waitTimeSeconds;
  final String message;

  AuthRateLimited({
    required this.waitTimeSeconds,
    this.message = 'rate_limited',
  });
}

/// كود التحقق غير صحيح
class AuthInvalidCode extends AuthState {
  final String message;

  AuthInvalidCode([this.message = 'invalid_code']);
}

/// انتهت صلاحية كود التحقق
class AuthCodeExpired extends AuthState {
  final String message;

  AuthCodeExpired([this.message = 'code_expired']);
}

/// نجاح العملية (Login / Register / Verify)
class AuthSuccess extends AuthState {
  final String message;

  AuthSuccess(this.message);
}

/// فشل العملية
class AuthFailure extends AuthState {
  final String message;
  final String? code;

  AuthFailure(this.message, {this.code});
}

/// المستخدم غير موجود أثناء تسجيل الدخول
class AuthUserNotFound extends AuthState {}

/// رقم الهاتف مستخدم بالفعل أثناء إنشاء حساب جديد
class AuthPhoneAlreadyRegistered extends AuthState {}

/// تسجيل الخروج
class AuthLoggedOut extends AuthState {}

class AuthUserUpdated extends AuthState {
  final UserEntity user;

  AuthUserUpdated(this.user);
}
