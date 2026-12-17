import 'package:fixgo/features/home/presentation/tabs/account/data/models/package.dart';

class PackageEntity {
  final String companyPrice;
  final String freelancerPrice;
  final int trialDays;

  const PackageEntity({
    required this.companyPrice,
    required this.freelancerPrice,
    required this.trialDays,
  });
}

enum SubscriptionStatus { trial, active, expired }

extension SubscriptionStatusX on SubscriptionStatus {
  String get value => name;

  static SubscriptionStatus fromString(String value) {
    return SubscriptionStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SubscriptionStatus.expired,
    );
  }
}

class SubscriptionEntity {
  final String id;
  final String userId;
  final String username;
  final DateTime startDate;
  final DateTime endDate;
  final SubscriptionStatus status;
  final double price;
  final double totalPaid;
  final DateTime createdAt;

  const SubscriptionEntity({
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

  Subscription toModel() {
    return Subscription(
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
