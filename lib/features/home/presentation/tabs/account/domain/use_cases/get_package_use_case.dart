import 'package:injectable/injectable.dart';

import '../entities/package_entity.dart';
import '../repos/package_repo.dart';

@injectable
class GetPackageUseCase {
  final PackageRepo repository;

  GetPackageUseCase(this.repository);

  Future<PackageEntity> call() => repository.getPackage();
}
