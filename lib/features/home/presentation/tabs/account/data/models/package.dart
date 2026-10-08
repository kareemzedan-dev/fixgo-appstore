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
  final DateTime startDate;
  final DateTime endDate;
  final SubscriptionStatus status;
  final double price;
  final DateTime createdAt;

  const Subscription({
    required this.id,
    required this.userId,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.price,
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
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: (map['endDate'] as Timestamp).toDate(),
      status: SubscriptionStatusX.fromString(map['status'] as String),
      price: (map['price'] as num).toDouble(),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'status': status.value,
      'price': price,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  SubscriptionEntity toEntity() {
    return SubscriptionEntity(
      id: id,
      userId: userId,
      startDate: startDate,
      endDate: endDate,
      status: status,
      price: price,
      createdAt: createdAt,
    );
  }
}
