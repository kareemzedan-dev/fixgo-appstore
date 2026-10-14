import 'package:fixgo/features/home/presentation/tabs/account/domain/entities/package_entity.dart';

abstract class SubscriptionState {}

class SubscriptionInitial extends SubscriptionState {}

class SubscriptionLoading extends SubscriptionState {}

class SubscriptionLoaded extends SubscriptionState {
  final PackageEntity package;

  SubscriptionLoaded(this.package);
}

class SubscriptionError extends SubscriptionState {
  final String message;

  SubscriptionError(this.message);
}

class RenewSubscriptionLoading extends SubscriptionState {}

class RenewSubscriptionSuccess extends SubscriptionState {
  RenewSubscriptionSuccess();
}

class RenewSubscriptionError extends SubscriptionState {
  final String message;

  RenewSubscriptionError(this.message);
}
