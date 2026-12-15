import 'dart:developer';
import 'package:fixgo/features/home/presentation/tabs/account/domain/entities/package_entity.dart';
import 'package:fixgo/features/home/presentation/tabs/account/domain/use_cases/renew_subscription_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:fixgo/features/home/presentation/tabs/account/domain/use_cases/get_package_use_case.dart';
import 'subscription_state.dart';

@injectable
class SubscriptionCubit extends Cubit<SubscriptionState> {
  final GetPackageUseCase getPlansUseCase;
  final RenewSubscriptionUsecase renewSubscriptionUsecase;
  late PackageEntity package;

  SubscriptionCubit(this.getPlansUseCase, this.renewSubscriptionUsecase)
    : super(SubscriptionInitial());
  Future<void> fetchSubscription() async {
    emit(SubscriptionLoading());

    try {
      final package = await getPlansUseCase();
      this.package = package;
      emit(SubscriptionLoaded(package));
      log("Fetched package pricing from Firestore");
    } catch (e) {
      emit(SubscriptionError('Error fetching plans: $e'));
      log("Error fetching plans: $e");
    }
  }

  Future<void> renewSubscription(SubscriptionEntity subs) async {
    emit(RenewSubscriptionLoading());

    try {
      await renewSubscriptionUsecase.call(subs);
      print("success");
      emit(RenewSubscriptionSuccess());
    } catch (e) {
      print(e.toString());
      emit(RenewSubscriptionError(e.toString()));
    }
  }
}
