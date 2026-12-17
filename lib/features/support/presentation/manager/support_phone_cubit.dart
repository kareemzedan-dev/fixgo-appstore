import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/use_cases/watch_support_phone_use_case.dart';
import 'support_phone_state.dart';

@injectable
class SupportPhoneCubit extends Cubit<SupportPhoneState> {
  final WatchSupportPhoneUseCase watchSupportPhoneUseCase;

  StreamSubscription<String?>? _subscription;

  SupportPhoneCubit(this.watchSupportPhoneUseCase)
    : super(const SupportPhoneLoading());

  /// Starts listening; the phone updates live when the dashboard changes it.
  void listen() {
    _subscription?.cancel();
    _subscription = watchSupportPhoneUseCase().listen(
      (phone) => emit(
        phone == null
            ? const SupportPhoneUnavailable()
            : SupportPhoneAvailable(phone),
      ),
      onError: (Object error) {
        log('Failed to read support phone: $error');
        emit(const SupportPhoneUnavailable());
      },
    );
  }

  /// Returns the current state, waiting (up to [timeout]) for the first
  /// Firestore value if it is still loading. Never returns [SupportPhoneLoading].
  Future<SupportPhoneState> resolvedState({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    if (_subscription == null) listen();
    if (state is! SupportPhoneLoading) return state;
    try {
      return await stream
          .firstWhere((s) => s is! SupportPhoneLoading)
          .timeout(timeout);
    } catch (_) {
      return const SupportPhoneUnavailable();
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
