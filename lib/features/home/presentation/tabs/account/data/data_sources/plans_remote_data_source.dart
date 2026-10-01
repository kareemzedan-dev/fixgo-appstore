import '../models/package.dart';

abstract class PlansRemoteDataSource {
  Future<Package> getPackage();
}
