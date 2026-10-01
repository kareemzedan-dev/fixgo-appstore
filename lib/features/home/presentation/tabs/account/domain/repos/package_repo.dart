import '../entities/package_entity.dart';

abstract class PlansRepo {
  Future<PackageEntity> getPackage();
}
