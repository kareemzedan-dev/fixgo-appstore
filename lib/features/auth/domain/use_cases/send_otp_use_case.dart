import 'package:injectable/injectable.dart';

import '../entities/send_otp_result.dart';
import '../repos/auth_repo.dart';

@injectable
class SendOtpUseCase {
  final AuthRepo authRepo;

  SendOtpUseCase(this.authRepo);

  Future<SendOtpResult> call(String phone, {String purpose = 'register'}) async {
    return await authRepo.sendOtp(phone, purpose: purpose);
  }
}