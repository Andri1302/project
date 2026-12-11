class MedicineModel {
  final String id;
  final String? resepId;
  final String? userId;
  final String namaObat;
  final bool isRacikan;
  final String dosis;
  final String jumlah;
  final int frekuensiPerHari;
  final List<String> jamMinum;
  final String tanggalMulai;
  final String tanggalSelesai;
  final String tanggalKadaluwarsa;
  final String kegunaan;
  final String aturanMinum;
  // Legacy combined field retained for older callers/data.
  final String detail;
  final double harga;
  final bool isActive;
  final String? sideEffects;
  final List<String>? composition;

  // Backwards compatibility getters
  String get name => namaObat;
  String get dosage => dosis;
  String get consumptionRule => aturanMinum;
  String get usage => kegunaan;
  int get frequency => frekuensiPerHari;
  List<String> get times => jamMinum;
  String get startDate => tanggalMulai;
  String get endDate => tanggalSelesai;
  String get expiryDate => tanggalKadaluwarsa;
  bool get isCompound => isRacikan;
  String get type => isRacikan ? 'Racikan' : 'Paten';
  int get duration {
    try {
      final start = DateTime.parse(tanggalMulai);
      final end = DateTime.parse(tanggalSelesai);
      final days = end.difference(start).inDays;
      return days < 0 ? 0 : days + 1;
    } catch (_) {
      return 0;
    }
  }

  MedicineModel({
    String? id,
    this.resepId,
    this.userId,
    String? namaObat,
    bool? isRacikan,
    String? dosis,
    this.jumlah = '10 Tablet',
    int? frekuensiPerHari,
    List<String>? jamMinum,
    String? tanggalMulai,
    String? tanggalSelesai,
    String? tanggalKadaluwarsa,
    String? detail,
    String? kegunaan,
    String? aturanMinum,
    this.harga = 0.0,
    this.isActive = true,
    this.sideEffects,
    this.composition,
    // Aliases for legacy parameters
    String? name,
    String? type,
    String? dosage,
    String? usage,
    String? consumptionRule,
    int? frequency,
    List<String>? times,
    int? duration,
    String? startDate,
    String? endDate,
    String? expiryDate,
    bool? isCompound,
  })  : id = id ?? 'med_${DateTime.now().millisecondsSinceEpoch}',
        namaObat = namaObat ?? name ?? '',
        isRacikan = isRacikan ?? isCompound ?? (type == 'Racikan'),
        dosis = dosis ?? dosage ?? '',
        kegunaan = kegunaan ?? usage ?? detail ?? '',
        aturanMinum = aturanMinum ?? consumptionRule ?? detail ?? '',
        detail = detail ?? consumptionRule ?? usage ?? '',
        frekuensiPerHari = frekuensiPerHari ?? frequency ?? (times?.length ?? 3),
        jamMinum = jamMinum ?? times ?? const ['07:00', '13:00', '19:00'],
        tanggalMulai = tanggalMulai ?? startDate ?? '2026-10-29',
        tanggalSelesai = tanggalSelesai ?? endDate ?? '2026-11-05',
        tanggalKadaluwarsa = tanggalKadaluwarsa ?? expiryDate ?? '2028-12-31';

  MedicineModel copyWith({
    String? id,
    String? resepId,
    String? userId,
    String? namaObat,
    bool? isRacikan,
    String? dosis,
    String? jumlah,
    int? frekuensiPerHari,
    List<String>? jamMinum,
    String? tanggalMulai,
    String? tanggalSelesai,
    String? tanggalKadaluwarsa,
    String? detail,
    String? kegunaan,
    String? aturanMinum,
    double? harga,
    bool? isActive,
    String? sideEffects,
    List<String>? composition,
  }) {
    return MedicineModel(
      id: id ?? this.id,
      resepId: resepId ?? this.resepId,
      userId: userId ?? this.userId,
      namaObat: namaObat ?? this.namaObat,
      isRacikan: isRacikan ?? this.isRacikan,
      dosis: dosis ?? this.dosis,
      jumlah: jumlah ?? this.jumlah,
      frekuensiPerHari: frekuensiPerHari ?? this.frekuensiPerHari,
      jamMinum: jamMinum ?? this.jamMinum,
      tanggalMulai: tanggalMulai ?? this.tanggalMulai,
      tanggalSelesai: tanggalSelesai ?? this.tanggalSelesai,
      tanggalKadaluwarsa: tanggalKadaluwarsa ?? this.tanggalKadaluwarsa,
      detail: detail ?? this.detail,
      kegunaan: kegunaan ?? this.kegunaan,
      aturanMinum: aturanMinum ?? this.aturanMinum,
      harga: harga ?? this.harga,
      isActive: isActive ?? this.isActive,
      sideEffects: sideEffects ?? this.sideEffects,
      composition: composition ?? this.composition,
    );
  }
}
