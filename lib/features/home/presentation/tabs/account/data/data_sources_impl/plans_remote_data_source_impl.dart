import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

import '../data_sources/plans_remote_data_source.dart';
import '../models/package.dart';

@Injectable(as: PlansRemoteDataSource)
class PlansRemoteDataSourceImpl implements PlansRemoteDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String docId = "current";

  @override
  Future<Package> getPackage() async {
    final snapshot = await _firestore
        .collection('subscription_prices')
        .doc(docId)
        .get();
    final data = snapshot.data();

    if (!snapshot.exists || data == null) {
      throw StateError('Package pricing document "$docId" was not found.');
    }

    return Package.fromMap(data);
  }
}
