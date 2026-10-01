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
