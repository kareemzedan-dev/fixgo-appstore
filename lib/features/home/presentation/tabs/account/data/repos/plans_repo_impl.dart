import 'package:injectable/injectable.dart';

import '../../domain/entities/package_entity.dart';
import '../../domain/repos/package_repo.dart';
import '../data_sources/plans_remote_data_source.dart';

@Injectable(as: PlansRepo)
class PlansRepoImpl implements PlansRepo {
  final PlansRemoteDataSource remoteDataSource;

  PlansRepoImpl(this.remoteDataSource);

  @override
  Future<PackageEntity> getPackage() async {
    final package = await remoteDataSource.getPackage();
    return package.toEntity();
  }
}
