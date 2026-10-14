import 'package:injectable/injectable.dart';

import '../../domain/entities/package_entity.dart';
import '../../domain/repos/package_repo.dart';
import '../data_sources/package_remote_data_source.dart';

@Injectable(as: PackageRepo)
class PackageRepoImpl implements PackageRepo {
  final PackageRemoteDataSource remoteDataSource;

  PackageRepoImpl(this.remoteDataSource);

  @override
  Future<PackageEntity> getPackage() async {
    final package = await remoteDataSource.getPackage();
    return package.toEntity();
  }

  @override
  Future<SubscriptionEntity?> getSubscription(String userId) async {
    final subscription = await remoteDataSource.getSubscription(userId);
    return subscription?.toEntity();
  }

  @override
  Future<void> renewSubscription(SubscriptionEntity subscription) async {
    return await remoteDataSource.renewSubscription(subscription.toModel());
  }
}
