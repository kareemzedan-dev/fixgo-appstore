import 'package:injectable/injectable.dart';

import '../../domain/repos/support_repo.dart';
import '../data_sources/support_remote_data_source.dart';

@Injectable(as: SupportRepo)
class SupportRepoImpl implements SupportRepo {
  final SupportRemoteDataSource remoteDataSource;

  SupportRepoImpl(this.remoteDataSource);

  @override
  Stream<String?> watchSupportPhone() => remoteDataSource.watchSupportPhone();
}
