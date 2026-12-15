import '../entities/package_entity.dart';

abstract class PackageRepo {
  Future<PackageEntity> getPackage();
  Future<SubscriptionEntity?> getSubscription(String userId);
  Future<void> renewSubscription(SubscriptionEntity subscription);
}
