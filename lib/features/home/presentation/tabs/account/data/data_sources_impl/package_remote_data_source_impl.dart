import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

import '../data_sources/package_remote_data_source.dart';
import '../models/package.dart';

@Injectable(as: PackageRemoteDataSource)
class PackageRemoteDataSourceImpl implements PackageRemoteDataSource {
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

  @override
  Future<Subscription?> getSubscription(String userId) async {
    final result = await _firestore
        .collection("subscriptions")
        .where('userId', isEqualTo: userId)
        .limit(1)
        .get();

    if (result.docs.isEmpty) {
      return null;
    }

    final document = result.docs.first;
    return Subscription.fromMap(document.id, document.data());
  }

  @override
  Future<void> renewSubscription(Subscription subscription) async {
    await _firestore
        .collection("subscriptions")
        .doc(subscription.id)
        .update(subscription.toMap());
  }
}
