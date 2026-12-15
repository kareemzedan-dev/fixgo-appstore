class SendOtpResult {
  final bool success;
  final String verificationId;
  final int waitTimeSeconds;
  final String? message;

  const SendOtpResult({
    required this.success,
    required this.verificationId,
    required this.waitTimeSeconds,
    this.message,
  });

  @override
  String toString() => verificationId;
}
