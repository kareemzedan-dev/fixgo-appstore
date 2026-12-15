import 'package:injectable/injectable.dart';

import '../entities/package_entity.dart';
import '../repos/package_repo.dart';

@injectable
class RenewSubscriptionUsecase {
  final PackageRepo repository;

  RenewSubscriptionUsecase(this.repository);

  Future<void> call(SubscriptionEntity subscription) {
    return repository.renewSubscription(subscription);
  }
}
