import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/package_entity.dart';

class Package {
  final String companyPrice;
  final String freelancerPrice;

  const Package({required this.companyPrice, required this.freelancerPrice});

  factory Package.fromMap(Map<String, dynamic> map) {
    return Package(
      companyPrice: map['companyPrice']?.toString() ?? '',
      freelancerPrice: map['freelancerPrice']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'companyPrice': companyPrice, 'freelancerPrice': freelancerPrice};
  }

  PackageEntity toEntity() {
    return PackageEntity(
      companyPrice: companyPrice,
      freelancerPrice: freelancerPrice,
    );
  }
}

class Subscription {
  final String id;
  final String userId;
  final String username;
  final DateTime startDate;
  final DateTime endDate;
  final SubscriptionStatus status;
  final double price;
  final double totalPaid;
  final DateTime createdAt;

  const Subscription({
    required this.id,
    required this.userId,
    required this.username,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.price,
    required this.totalPaid,
    required this.createdAt,
  });

  bool get isActiveNow =>
      (status == SubscriptionStatus.active ||
          status == SubscriptionStatus.trial) &&
      endDate.isAfter(DateTime.now());

  factory Subscription.fromMap(String id, Map<String, dynamic> map) {
    return Subscription(
      id: id,
      userId: map['userId'] as String,
      username: map['username'] as String,
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: (map['endDate'] as Timestamp).toDate(),
      status: SubscriptionStatusX.fromString(map['status'] as String),
      price: (map['price'] as num).toDouble(),
      totalPaid: (map['totalPaid'] as num?)?.toDouble() ?? 0,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'username': username,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'status': status.value,
      'price': price,
      'totalPaid': totalPaid,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  SubscriptionEntity toEntity() {
    return SubscriptionEntity(
      id: id,
      userId: userId,
      username: username,
      startDate: startDate,
      endDate: endDate,
      status: status,
      price: price,
      totalPaid: totalPaid,
      createdAt: createdAt,
    );
  }
}
