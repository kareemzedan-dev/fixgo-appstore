import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

import '../data_sources/support_remote_data_source.dart';

@Injectable(as: SupportRemoteDataSource)
class SupportRemoteDataSourceImpl implements SupportRemoteDataSource {
  final FirebaseFirestore _firestore;

  SupportRemoteDataSourceImpl(this._firestore);

  static const String _collection = 'app_settings';
  static const String _document = 'general';
  static const String _phoneField = 'supportPhone';

  @override
  Stream<String?> watchSupportPhone() {
    return _firestore.collection(_collection).doc(_document).snapshots().map((
      snapshot,
    ) {
      final value = snapshot.data()?[_phoneField];
      if (value is! String) return null;
      final phone = value.trim();
      print(phone);

      return phone.isEmpty ? null : phone;
    });
  }
}
