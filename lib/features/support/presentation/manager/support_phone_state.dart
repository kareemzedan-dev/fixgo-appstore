import 'package:equatable/equatable.dart';

sealed class SupportPhoneState extends Equatable {
  const SupportPhoneState();

  @override
  List<Object?> get props => [];
}

class SupportPhoneLoading extends SupportPhoneState {
  const SupportPhoneLoading();
}

class SupportPhoneAvailable extends SupportPhoneState {
  final String phone;

  const SupportPhoneAvailable(this.phone);

  @override
  List<Object?> get props => [phone];
}

/// The document or field is missing/empty, or reading it failed.
class SupportPhoneUnavailable extends SupportPhoneState {
  const SupportPhoneUnavailable();
}
