/// core/session/app_session_cubit.dart
library;

import 'package:fixgo/features/auth/domain/use_cases/check_user_state_usecase.dart';
import 'package:fixgo/features/home/presentation/tabs/account/domain/entities/package_entity.dart';
import 'package:fixgo/features/home/presentation/tabs/account/domain/use_cases/get_subscription_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../features/auth/data/models/user_model.dart';
import 'app_session_state.dart';
import 'session_local_data_source.dart';

@lazySingleton // one session for the whole app: cubits that inject it must see the logged-in user
class AppSessionCubit extends Cubit<AppSessionState> {
  final SessionLocalDataSource local;
  final CheckUserStateUsecase checkUserStateUsecase;
  final GetSubscriptionUseCase getSubscriptionUseCase;

  AppSessionCubit(
    this.local,
    this.checkUserStateUsecase,
    this.getSubscriptionUseCase,
  ) : super(AppSessionInitial());

  UserModel? get currentUser {
    if (state is AppSessionAuthenticated) {
      return (state as AppSessionAuthenticated).user;
    }
    return null;
  }

  SubscriptionEntity? get currentSubscription {
    if (state is AppSessionAuthenticated) {
      return (state as AppSessionAuthenticated).subscription;
    }
    return null;
  }

  /// Load user on app start
  Future<void> loadUser() async {
    emit(AppSessionLoading());

    try {
      final user = await local.getUser();
      if (user != null) {
        if (await checkUserStateUsecase.call(user.uid)) {
          await logout();
          emit(AppSessionUnauthenticated());
        } else {
          final subscription = await _getSubscription(user);
          emit(AppSessionAuthenticated(user, subscription: subscription));
        }
      } else {
        emit(AppSessionUnauthenticated());
      }
    } catch (e) {
      emit(AppSessionFailure(e.toString()));
    }
  }

  /// Save current user after login/register
  Future<void> saveUser(UserModel user) async {
    try {
      await local.saveUser(user);

      final subscription = await _getSubscription(user);
      emit(AppSessionAuthenticated(user, subscription: subscription));
    } catch (e) {
      emit(AppSessionFailure(e.toString()));
    }
  }

  Future<void> refreshSubscription() async {
    final authenticatedState = state;
    if (authenticatedState is! AppSessionAuthenticated) return;

    final subscription = await _getSubscription(authenticatedState.user);
    if (isClosed) return;

    final latestState = state;
    if (latestState is AppSessionAuthenticated &&
        latestState.user.uid == authenticatedState.user.uid) {
      emit(
        AppSessionAuthenticated(latestState.user, subscription: subscription),
      );
    }
  }

  Future<SubscriptionEntity?> _getSubscription(UserModel user) {
    if (user.type == 'user') {
      return Future.value(null);
    }

    return getSubscriptionUseCase(user.uid);
  }

  /// Logout
  Future<void> logout() async {
    try {
      await local.clearUser();

      emit(AppSessionUnauthenticated());
    } catch (e) {
      emit(AppSessionFailure(e.toString()));
    }
  }
}
