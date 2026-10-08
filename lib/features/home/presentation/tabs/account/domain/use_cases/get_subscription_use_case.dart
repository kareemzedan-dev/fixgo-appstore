import 'package:injectable/injectable.dart';

import '../entities/package_entity.dart';
import '../repos/package_repo.dart';

@injectable
class GetSubscriptionUseCase {
  final PackageRepo repository;

  GetSubscriptionUseCase(this.repository);

  Future<SubscriptionEntity?> call(String userId) {
    return repository.getSubscription(userId);
  }
}
