class PharmacyModel {
  final String id;
  final String name;
  final String address;
  final String distance;
  final int distanceMeters;
  final String operatingHours;
  final String stockStatus; // 'Stok Lengkap', 'Stok Terbatas', 'Habis'
  final bool hasAvailableStock;
  final String phone;

  const PharmacyModel({
    required this.id,
    required this.name,
    required this.address,
    required this.distance,
    required this.distanceMeters,
    required this.operatingHours,
    required this.stockStatus,
    required this.hasAvailableStock,
    required this.phone,
  });
}
