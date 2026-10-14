import '../models/package.dart';

abstract class PackageRemoteDataSource {
  Future<Package> getPackage();

  Future<Subscription?> getSubscription(String userId);
  Future<void> renewSubscription(Subscription subscription);
}
