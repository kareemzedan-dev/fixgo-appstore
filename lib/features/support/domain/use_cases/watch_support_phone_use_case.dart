import 'package:injectable/injectable.dart';

import '../repos/support_repo.dart';

@injectable
class WatchSupportPhoneUseCase {
  final SupportRepo repository;

  WatchSupportPhoneUseCase(this.repository);

  Stream<String?> call() => repository.watchSupportPhone();
}
