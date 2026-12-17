import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:fixgo/features/offers/domain/use_cases/get_provider_data_usecase.dart';
import 'package:fixgo/features/offers/presentation/manager/provider_cubit/provider_states.dart';
import 'package:fixgo/features/offers/domain/use_cases/get_provider_services_usecase.dart';

@injectable
class ProviderCubit extends Cubit<ProviderState> {
  final GetProviderServicesUseCase getProviderServicesUseCase;
  final GetProviderDataUseCase getProviderDataUseCase;

  ProviderCubit(this.getProviderServicesUseCase, this.getProviderDataUseCase)
    : super(const ProviderState());

  /// The profile currently being shown. One cubit serves every profile page
  /// (it is provided app-wide), so a response for a profile the user has
  /// already left must not overwrite the one on screen.
  String? _requestedUserId;

  Future<void> getProviderData(String userId) async {
    _requestedUserId = userId;

    // Start clean: otherwise the previous provider's name, phone and services
    // are shown (and callable) until the new ones arrive.
    emit(const ProviderState(isLoading: true));

    try {
      final (services, provider) = await (
        getProviderServicesUseCase(userId),
        getProviderDataUseCase(userId),
      ).wait;
      if (isClosed || _requestedUserId != userId) return;

      emit(
        ProviderState(isLoading: false, services: services, provider: provider),
      );
    } catch (e) {
      if (isClosed || _requestedUserId != userId) return;
      emit(ProviderState(isLoading: false, error: e.toString()));
    }
  }
}
