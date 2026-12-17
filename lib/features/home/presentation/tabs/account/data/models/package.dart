import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/package_entity.dart';

class Package {
  /// Trial length used when `subscription_prices` has no valid `trialDays`.
  static const int defaultTrialDays = 7;

  /// Prices are in OMR with 3 decimals (1 OMR = 1000 baisa), e.g. "5.500".
  final String companyPrice;
  final String freelancerPrice;
  final int trialDays;

  const Package({
    required this.companyPrice,
    required this.freelancerPrice,
    required this.trialDays,
  });

  factory Package.fromMap(Map<String, dynamic> map) {
    return Package(
      companyPrice: formatPrice(map['companyPrice']),
      freelancerPrice: formatPrice(map['freelancerPrice']),
      trialDays: parseTrialDays(map['trialDays']),
    );
  }

  /// Formats a price with exactly 3 decimal places (baisa precision).
  /// Returns an empty string when the value is missing or not a number.
  static String formatPrice(dynamic value) {
    final number = value is num
        ? value
        : num.tryParse(value?.toString().trim() ?? '');
    if (number == null) return '';
    return number.toStringAsFixed(3);
  }

  static int parseTrialDays(dynamic value) {
    final days = value is num
        ? value.toInt()
        : int.tryParse(value?.toString().trim() ?? '');
    if (days == null || days < 0) return defaultTrialDays;
    return days;
  }

  Map<String, dynamic> toMap() {
    return {
      'companyPrice': companyPrice,
      'freelancerPrice': freelancerPrice,
      'trialDays': trialDays,
    };
  }

  PackageEntity toEntity() {
    return PackageEntity(
      companyPrice: companyPrice,
      freelancerPrice: freelancerPrice,
      trialDays: trialDays,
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
