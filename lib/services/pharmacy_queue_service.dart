import 'package:flutter/material.dart';

import '../models/submission_model.dart';
import '../models/pharmacy_model.dart';
import '../models/notification_model.dart';
import '../models/medicine_model.dart';
import '../data/data.dart';

class PharmacyMedicineItem {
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
  final String detail;
  final double harga;

  // Compatibility getters
  String get name => namaObat;
  String get dosage => dosis;
  String get type => isRacikan ? 'Racikan' : 'Paten';
  String get quantity => jumlah;
  String get rule => detail;
  double get price => harga;

  const PharmacyMedicineItem({
    this.resepId,
    this.userId,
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
    double? harga,
    // Legacy aliases
    String? name,
    String? dosage,
    String? type,
    String? quantity,
    String? rule,
    double? price,
  }) : namaObat = namaObat ?? name ?? '',
       isRacikan = isRacikan ?? (type == 'Racikan'),
       dosis = dosis ?? dosage ?? '',
       jumlah = jumlah ?? quantity ?? '10 Tablet',
       frekuensiPerHari = frekuensiPerHari ?? 3,
       jamMinum = jamMinum ?? const ['07:00', '13:00', '19:00'],
       tanggalMulai = tanggalMulai ?? '2026-10-29',
       tanggalSelesai = tanggalSelesai ?? '2026-11-05',
       tanggalKadaluwarsa = tanggalKadaluwarsa ?? '2028-12-31',
       detail = detail ?? rule ?? '',
       harga = harga ?? price ?? 0.0;
}

class PharmacyQueueItem {
  final String id;
  final String queueNumber;
  final String submissionId;
  final String patientName;
  final String patientPhone;
  final String doctorName;
  final String pharmacyName;
  final String pharmacyAddress;
  final List<PharmacyMedicineItem> medicines;
  final double consultationFee;
  final double serviceFee;
  final double totalAmount;
  final String paymentMethod;
  final String paymentStatus; // 'Lunas', 'Menunggu Pembayaran', 'Gagal'
  final String invoiceNumber;
  final String paymentTime;
  String status; // 'Menunggu', 'Sudah Siap', 'Sudah Diambil' / 'Selesai'
  final String barcodeData;
  final String qrData;
  final String pickupToken;
  final DateTime createdAt;
  DateTime? pickedUpAt;

  PharmacyQueueItem({
    required this.id,
    required this.queueNumber,
    required this.submissionId,
    required this.patientName,
    required this.patientPhone,
    required this.doctorName,
    required this.pharmacyName,
    required this.pharmacyAddress,
    required this.medicines,
    required this.consultationFee,
    required this.serviceFee,
    required this.totalAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.invoiceNumber,
    required this.paymentTime,
    required this.status,
    required this.barcodeData,
    required this.qrData,
    required this.pickupToken,
    required this.createdAt,
    this.pickedUpAt,
  });

  PharmacyQueueItem copyWith({
    String? status,
    String? paymentStatus,
    DateTime? pickedUpAt,
  }) {
    return PharmacyQueueItem(
      id: id,
      queueNumber: queueNumber,
      submissionId: submissionId,
      patientName: patientName,
      patientPhone: patientPhone,
      doctorName: doctorName,
      pharmacyName: pharmacyName,
      pharmacyAddress: pharmacyAddress,
      medicines: medicines,
      consultationFee: consultationFee,
      serviceFee: serviceFee,
      totalAmount: totalAmount,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      invoiceNumber: invoiceNumber,
      paymentTime: paymentTime,
      status: status ?? this.status,
      barcodeData: barcodeData,
      qrData: qrData,
      pickupToken: pickupToken,
      createdAt: createdAt,
      pickedUpAt: pickedUpAt ?? this.pickedUpAt,
    );
  }
}

/// In-Memory Central Service for Simulation Mode
/// Handles Submissions, Payments, Queue & Barcodes, Notifications, and Medicine Activation
class PharmacyQueueService extends ChangeNotifier {
  static final PharmacyQueueService _instance =
      PharmacyQueueService._internal();
  factory PharmacyQueueService() => _instance;

  PharmacyQueueService._internal() {
    _initSampleData();
  }

  // --- STATE LISTS ---
  final List<PharmacyQueueItem> _queueItems = [];
  final List<SubmissionModel> _submissions = [];
  final List<PharmacyModel> _pharmacies = [];
  final List<NotificationItem> _notifications = [];
  bool _isMedicineScheduleActivated = false;

  // --- GETTERS ---
  List<PharmacyQueueItem> get queueItems => List.unmodifiable(_queueItems);
  List<SubmissionModel> get submissions => List.unmodifiable(_submissions);
  List<PharmacyModel> get pharmacies => List.unmodifiable(_pharmacies);
  List<NotificationItem> get notifications => List.unmodifiable(_notifications);
  bool get isMedicineScheduleActivated => _isMedicineScheduleActivated;

  SubmissionModel? getSubmissionById(String id) {
    for (final submission in _submissions) {
      if (submission.id == id) return submission;
    }
    return null;
  }

  PharmacyQueueItem? get currentActiveQueue {
    if (_queueItems.isEmpty) return null;
    return _queueItems.first;
  }

  void _initSampleData() {
    // 1. Initial Submissions
    _submissions.addAll([
      SubmissionModel(
        id: 'MT-001',
        userId: 'user001',
        userName: 'Epsilona Katiga Capricorna',
        userEmail: 'epsilona@example.com',
        userPhone: '081234567890',
        userDateOfBirth: '1995-05-15',
        userGender: 'Perempuan',
        prescriptionUrl: 'sample_prescription.jpg',
        consultationUrl: 'sample_consultation.jpg',
        status: 'Menunggu Validasi Admin',
        submissionDate: '2026-10-07',
        paymentStatus: 'Lunas',
        totalAmount: 85000,
        fileName: 'resep_dr_budi_santoso.pdf',
        fileSize: '1.8 MB',
      ),
      SubmissionModel(
        id: 'MT-002',
        userId: 'user001',
        userName: 'Epsilona Katiga Capricorna',
        userEmail: 'epsilona@example.com',
        userPhone: '081234567890',
        userDateOfBirth: '1995-05-15',
        userGender: 'Perempuan',
        prescriptionUrl: 'sample_prescription2.jpg',
        consultationUrl: null,
        status: 'Aman',
        submissionDate: '2026-09-25',
        assignedDoctor: 'Dr. Budi Santoso',
        doctorNote: 'Resep aman, dapat diproses',
        paymentStatus: 'Lunas',
        totalAmount: 85000,
        queueId: 'PHA-2026-0042',
        fileName: 'resep_kontrol_rutin.jpg',
        fileSize: '2.4 MB',
      ),
      SubmissionModel(
        id: 'MT-003',
        userId: 'user002',
        userName: 'John Doe',
        userEmail: 'john@example.com',
        userPhone: '081234567891',
        userDateOfBirth: '1990-08-20',
        userGender: 'Laki-laki',
        prescriptionUrl: 'sample_prescription3.jpg',
        consultationUrl: 'sample_consultation3.jpg',
        status: 'Perlu Revisi',
        submissionDate: '2026-09-20',
        assignedDoctor: 'Dr. Budi Santoso',
        doctorNote: 'Mohon lengkapi bukti konsultasi',
        paymentStatus: 'Lunas',
        rejectionReason: 'Dosis perlu dikonfirmasi ulang dengan dokter',
        refundStatus: 'Pengembalian Dana Diproses',
        totalAmount: 55000,
        fileName: 'resep_spesialis.pdf',
        fileSize: '3.1 MB',
      ),
    ]);

    // 2. Initial Pharmacies
    _pharmacies.addAll(const [
      PharmacyModel(
        id: 'pha_01',
        name: 'Apotek Kimia Farma Diponegoro',
        address: 'Jl. Diponegoro No. 45, Surabaya',
        distance: '850 m',
        distanceMeters: 850,
        operatingHours: 'Buka 24 Jam',
        stockStatus: 'Stok Lengkap',
        hasAvailableStock: true,
        phone: '031-5678901',
      ),
      PharmacyModel(
        id: 'pha_02',
        name: 'Apotek K-24 Dharmahusada',
        address: 'Jl. Dharmahusada No. 112, Surabaya',
        distance: '1.4 km',
        distanceMeters: 1400,
        operatingHours: 'Buka 24 Jam',
        stockStatus: 'Stok Lengkap',
        hasAvailableStock: true,
        phone: '031-5942311',
      ),
      PharmacyModel(
        id: 'pha_03',
        name: 'Apotek Sehat Farma Gubeng',
        address: 'Jl. Raya Gubeng No. 28, Surabaya',
        distance: '2.1 km',
        distanceMeters: 2100,
        operatingHours: '08:00 - 22:00',
        stockStatus: 'Stok Terbatas',
        hasAvailableStock: true,
        phone: '031-5034120',
      ),
      PharmacyModel(
        id: 'pha_04',
        name: 'Apotek Mitra Medika Rungkut',
        address: 'Jl. Rungkut Madya No. 80, Surabaya',
        distance: '3.8 km',
        distanceMeters: 3800,
        operatingHours: '08:00 - 21:00',
        stockStatus: 'Habis',
        hasAvailableStock: false,
        phone: '031-8712390',
      ),
    ]);

    // 3. Initial Queue Items
    _queueItems.addAll([
      PharmacyQueueItem(
        id: 'PHA-2026-0042',
        queueNumber: 'A-042',
        submissionId: 'MT-002',
        patientName: 'Epsilona Katiga Capricorna',
        patientPhone: '0812-3456-7890',
        doctorName: 'Dr. Budi Santoso, Sp.PD',
        pharmacyName: 'Apotek Kimia Farma Diponegoro',
        pharmacyAddress: 'Jl. Diponegoro No. 45, Surabaya (850 m)',
        medicines: const [
          PharmacyMedicineItem(
            name: 'Paracetamol',
            dosage: '500 mg',
            type: 'Tablet',
            quantity: '10 Tablet',
            rule: '3x1 Sehari (Sesudah Makan)',
            price: 15000,
          ),
          PharmacyMedicineItem(
            name: 'Amoxicillin',
            dosage: '500 mg',
            type: 'Kapsul',
            quantity: '10 Kapsul',
            rule: '3x1 Sehari (Sebelum Makan)',
            price: 35000,
          ),
          PharmacyMedicineItem(
            name: 'Vitamin C',
            dosage: '500 mg',
            type: 'Tablet',
            quantity: '10 Tablet',
            rule: '1x1 Sehari (Sesudah Makan)',
            price: 25000,
          ),
        ],
        consultationFee: 0,
        serviceFee: 10000,
        totalAmount: 85000,
        paymentMethod: 'QRIS',
        paymentStatus: 'Lunas',
        invoiceNumber: 'INV/PHA/20261027/0042',
        paymentTime: '27 Okt 2026, 19:15 WIB',
        status: 'Menunggu',
        pickupToken: 'TKN-8F92A1',
        barcodeData: 'MT-TKN-8F92A1',
        qrData: 'https://meditrack.id/verify/TKN-8F92A1',
        createdAt: DateTime.now().subtract(const Duration(minutes: 12)),
      ),
      PharmacyQueueItem(
        id: 'PHA-2026-0041',
        queueNumber: 'A-041',
        submissionId: 'MT-003',
        patientName: 'John Doe',
        patientPhone: '0812-3456-7891',
        doctorName: 'Dr. Budi Santoso, Sp.PD',
        pharmacyName: 'Apotek Kimia Farma Diponegoro',
        pharmacyAddress: 'Jl. Diponegoro No. 45, Surabaya (850 m)',
        medicines: const [
          PharmacyMedicineItem(
            name: 'Obat Batuk Racikan',
            dosage: '1 sendok makan',
            type: 'Racikan',
            quantity: '1 Botol (100 ml)',
            rule: '3x1 Sehari (Sesudah Makan)',
            price: 45000,
          ),
        ],
        consultationFee: 0,
        serviceFee: 10000,
        totalAmount: 55000,
        paymentMethod: 'Virtual Account BCA',
        paymentStatus: 'Lunas',
        invoiceNumber: 'INV/PHA/20261027/0041',
        paymentTime: '27 Okt 2026, 18:45 WIB',
        status: 'Sudah Siap',
        pickupToken: 'TKN-41B9C2',
        barcodeData: 'MT-TKN-41B9C2',
        qrData: 'https://meditrack.id/verify/TKN-41B9C2',
        createdAt: DateTime.now().subtract(const Duration(minutes: 35)),
      ),
      PharmacyQueueItem(
        id: 'PHA-2026-0040',
        queueNumber: 'A-040',
        submissionId: 'MT-001',
        patientName: 'Siti Aminah',
        patientPhone: '0813-9876-5432',
        doctorName: 'Dr. Sarah Amalia, Sp.A',
        pharmacyName: 'Apotek Kimia Farma Diponegoro',
        pharmacyAddress: 'Jl. Diponegoro No. 45, Surabaya (850 m)',
        medicines: const [
          PharmacyMedicineItem(
            name: 'Cefixime 100 mg',
            dosage: '100 mg',
            type: 'Kapsul',
            quantity: '10 Kapsul',
            rule: '2x1 Sehari (Sesudah Makan)',
            price: 60000,
          ),
        ],
        consultationFee: 0,
        serviceFee: 10000,
        totalAmount: 70000,
        paymentMethod: 'GoPay',
        paymentStatus: 'Lunas',
        invoiceNumber: 'INV/PHA/20261027/0040',
        paymentTime: '27 Okt 2026, 18:00 WIB',
        status: 'Sudah Diambil',
        pickupToken: 'TKN-40A7D3',
        barcodeData: 'MT-TKN-40A7D3',
        qrData: 'https://meditrack.id/verify/TKN-40A7D3',
        createdAt: DateTime.now().subtract(const Duration(minutes: 80)),
        pickedUpAt: DateTime.now().subtract(const Duration(minutes: 20)),
      ),
    ]);

    // 4. Initial Notifications
    _notifications.addAll([
      NotificationItem(
        id: 'notif_01',
        recipientRole: 'user',
        title: 'Konsultasi Dokter Selesai',
        message: 'Dr. Budi Santoso telah menyelesaikan validasi resep Anda. Siap ditebus di apotek.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
        submissionId: 'MT-001',
        type: 'submission',
      ),
      NotificationItem(
        id: 'notif_02',
        recipientRole: 'user',
        title: 'Antrian Farmasi Dibuat',
        message: 'Nomor antrian A-042 telah diterbitkan di Apotek Kimia Farma Diponegoro.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
        type: 'queue',
      ),
      NotificationItem(
        id: 'notif_03',
        recipientRole: 'admin',
        title: 'Pengajuan Resep Baru #MT-001',
        message: 'Pasien Epsilona telah mengajukan resep baru dan menyelesaikan pembayaran.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
        type: 'submission',
      ),
    ]);
  }

  // --- SUBMISSION ACTIONS ---
  SubmissionModel submitPrescription({
    required String patientName,
    required String fileName,
    required String fileSize,
  }) {
    final newId = 'MT-00${_submissions.length + 1}';
    final newSubmission = SubmissionModel(
      id: newId,
      userId: 'user001',
      userName: patientName,
      userEmail: 'epsilona@example.com',
      userPhone: '081234567890',
      userDateOfBirth: '1995-05-15',
      userGender: 'Perempuan',
      prescriptionUrl: fileName,
      status: 'Menunggu Pembayaran',
      submissionDate: '2026-10-28',
      paymentStatus: 'Menunggu Pembayaran',
      fileName: fileName,
      fileSize: fileSize,
    );

    _submissions.insert(0, newSubmission);

    // Trigger in-app notifications
    addNotification(
      recipientRole: 'user',
      title: 'Resep Berhasil Diajukan',
      message:
          'Resep #$newId berhasil diunggah. Silakan selesaikan pembayaran simulasi.',
      submissionId: newId,
      type: 'submission',
    );
    addNotification(
      recipientRole: 'admin',
      title: 'Pengajuan Resep Baru #$newId',
      message: 'Pasien $patientName mengunggah resep baru.',
      submissionId: newId,
      type: 'submission',
    );

    notifyListeners();
    return newSubmission;
  }

  void processSubmissionPayment({
    required String submissionId,
    required bool isSuccess,
    required String paymentMethod,
  }) {
    final idx = _submissions.indexWhere((s) => s.id == submissionId);
    if (idx != -1) {
      if (isSuccess) {
        _submissions[idx] = _submissions[idx].copyWith(
          paymentStatus: 'Lunas',
          status: 'Menunggu Persetujuan Admin',
        );
        addNotification(
          recipientRole: 'user',
          title: 'Pembayaran Berhasil',
          message:
              'Pembayaran resep #$submissionId berhasil. Resep Anda sedang menunggu pemeriksaan dan persetujuan admin.',
          submissionId: submissionId,
          type: 'payment',
        );
        addNotification(
          recipientRole: 'admin',
          title: 'Pembayaran Diterima #$submissionId',
          message:
              'Pembayaran untuk pengajuan #$submissionId telah lunas. Resep menunggu persetujuan Anda.',
          submissionId: submissionId,
          type: 'payment',
        );
      } else {
        _submissions[idx] = _submissions[idx].copyWith(paymentStatus: 'Gagal');
        addNotification(
          recipientRole: 'user',
          title: 'Pembayaran Gagal',
          message:
              'Pembayaran simulasi untuk resep #$submissionId tidak berhasil. Silakan coba kembali.',
          submissionId: submissionId,
          type: 'payment',
        );
      }
      notifyListeners();
    }
  }

  void approveSubmission(String submissionId) {
    final idx = _submissions.indexWhere((s) => s.id == submissionId);
    if (idx != -1) {
      _submissions[idx] = _submissions[idx].copyWith(
        status: 'Aman',
        adminNote: 'Disetujui oleh Admin MediTrack',
      );
      addNotification(
        recipientRole: 'user',
        title: 'Resep Anda Telah Disetujui',
        message:
            'Resep #$submissionId telah disetujui. Silakan pilih apotek tujuan dan pantau antrean obat Anda.',
        submissionId: submissionId,
        type: 'submission',
      );
      notifyListeners();
    }
  }

  void rejectSubmission(String submissionId, String reason) {
    final idx = _submissions.indexWhere((s) => s.id == submissionId);
    if (idx != -1) {
      final wasPaid = _submissions[idx].paymentStatus == 'Lunas';
      _submissions[idx] = _submissions[idx].copyWith(
        status: 'Ditolak',
        rejectionReason: reason,
        refundStatus: wasPaid ? 'Pengembalian Dana Diproses (Simulasi)' : null,
      );
      addNotification(
        recipientRole: 'user',
        title: 'Resep Belum Dapat Disetujui',
        message:
            'Resep #$submissionId belum dapat disetujui. Alasan: "$reason". ${wasPaid ? "Pengembalian dana sedang diproses secara simulasi." : ""}',
        submissionId: submissionId,
        type: 'submission',
      );
      notifyListeners();
    }
  }

  // --- QUEUE & BARCODE TOKEN ACTIONS ---
  void savePrescriptionMedicineSchema({
    required String resepId,
    required String userId,
    required List<PharmacyMedicineItem> medicines,
  }) {
    for (int i = 0; i < _queueItems.length; i++) {
      if (_queueItems[i].submissionId == resepId) {
        _queueItems[i] = PharmacyQueueItem(
          id: _queueItems[i].id,
          queueNumber: _queueItems[i].queueNumber,
          submissionId: _queueItems[i].submissionId,
          patientName: _queueItems[i].patientName,
          patientPhone: _queueItems[i].patientPhone,
          doctorName: _queueItems[i].doctorName,
          pharmacyName: _queueItems[i].pharmacyName,
          pharmacyAddress: _queueItems[i].pharmacyAddress,
          medicines: medicines,
          consultationFee: _queueItems[i].consultationFee,
          serviceFee: _queueItems[i].serviceFee,
          totalAmount: _queueItems[i].totalAmount,
          paymentMethod: _queueItems[i].paymentMethod,
          paymentStatus: _queueItems[i].paymentStatus,
          invoiceNumber: _queueItems[i].invoiceNumber,
          paymentTime: _queueItems[i].paymentTime,
          status: _queueItems[i].status,
          barcodeData: _queueItems[i].barcodeData,
          qrData: _queueItems[i].qrData,
          pickupToken: _queueItems[i].pickupToken,
          createdAt: _queueItems[i].createdAt,
          pickedUpAt: _queueItems[i].pickedUpAt,
        );
      }
    }

    for (final med in medicines) {
      final existingIndex = AppData.medicines.indexWhere(
        (m) => m.namaObat.toLowerCase() == med.namaObat.toLowerCase(),
      );
      final newModel = MedicineModel(
        resepId: resepId,
        userId: userId,
        namaObat: med.namaObat,
        isRacikan: med.isRacikan,
        dosis: med.dosis,
        jumlah: med.jumlah,
        frekuensiPerHari: med.frekuensiPerHari,
        jamMinum: med.jamMinum,
        tanggalMulai: med.tanggalMulai,
        tanggalSelesai: med.tanggalSelesai,
        tanggalKadaluwarsa: med.tanggalKadaluwarsa,
        detail: med.detail,
        harga: med.harga,
      );
      if (existingIndex != -1) {
        AppData.medicines[existingIndex] = newModel;
      } else {
        AppData.medicines.add(newModel);
      }
    }

    addNotification(
      recipientRole: 'user',
      title: 'Skema Obat Disiapkan Farmasi',
      message:
          'Admin telah menginput jadwal dan skema aturan konsumsi untuk Resep #$resepId.',
      type: 'medicine',
    );

    notifyListeners();
  }

  void updateQueueStatus(String id, String newStatus) {
    final index = _queueItems.indexWhere((item) => item.id == id);
    if (index != -1) {
      final oldStatus = _queueItems[index].status;
      _queueItems[index].status = newStatus;
      if (newStatus == 'Sudah Diambil' || newStatus == 'Selesai') {
        _queueItems[index].pickedUpAt = DateTime.now();
        // Activate medicine reminder and calendar schedule!
        _activateMedicineRemindersForQueue(_queueItems[index]);
      }
      addNotification(
        recipientRole: 'user',
        title: 'Update Status Antrian',
        message:
            'Status antrian ${_queueItems[index].queueNumber} kini: "$newStatus".',
        type: 'queue',
      );
      notifyListeners();
    }
  }

  void _activateMedicineRemindersForQueue(PharmacyQueueItem queue) {
    _isMedicineScheduleActivated = true;
    addNotification(
      recipientRole: 'user',
      title: 'Pengingat Minum Obat Aktif',
      message: 'Pengambilan obat terkonfirmasi. Jadwal pengingat minum obat Anda untuk Paracetamol, Amoxicillin, dan Vitamin C telah aktif.',
      type: 'medicine',
    );
  }

  void toggleActiveUserStatus() {
    if (_queueItems.isNotEmpty) {
      if (_queueItems[0].status == 'Menunggu') {
        _queueItems[0].status = 'Sudah Siap';
      } else if (_queueItems[0].status == 'Sudah Siap') {
        _queueItems[0].status = 'Sudah Diambil';
        _activateMedicineRemindersForQueue(_queueItems[0]);
      } else {
        _queueItems[0].status = 'Menunggu';
      }
      notifyListeners();
    }
  }

  PharmacyQueueItem createOrder({
    required String patientName,
    required String patientPhone,
    required String pharmacyName,
    required String pharmacyAddress,
    required List<PharmacyMedicineItem> medicines,
    required String paymentMethod,
    required double totalAmount,
    String submissionId = 'MT-002',
  }) {
    final count = _queueItems.length + 43;
    final newId = 'PHA-2026-00$count';
    final newQueueNum = 'A-0$count';
    final token =
        'TKN-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    final newItem = PharmacyQueueItem(
      id: newId,
      queueNumber: newQueueNum,
      submissionId: submissionId,
      patientName: patientName,
      patientPhone: patientPhone,
      doctorName: 'Dr. Budi Santoso, Sp.PD',
      pharmacyName: pharmacyName,
      pharmacyAddress: pharmacyAddress,
      medicines: medicines,
      consultationFee: 0,
      serviceFee: 10000,
      totalAmount: totalAmount,
      paymentMethod: paymentMethod,
      paymentStatus: 'Lunas',
      invoiceNumber: 'INV/PHA/20261028/00$count',
      paymentTime: '28 Okt 2026, 19:30 WIB',
      status: 'Menunggu',
      pickupToken: token,
      barcodeData: 'MT-$token',
      qrData: 'https://meditrack.id/verify/$token',
      createdAt: DateTime.now(),
    );

    _queueItems.insert(0, newItem);

    addNotification(
      recipientRole: 'user',
      title: 'Nomor Antrian Diterbitkan',
      message:
          'Apotek tujuan: $pharmacyName. Nomor antrean $newQueueNum tersedia. Tunjukkan barcode saat obat sudah siap.',
      type: 'queue',
    );
    addNotification(
      recipientRole: 'admin',
      title: 'Antrian Farmasi Baru $newQueueNum',
      message: 'Pasien $patientName memesan resep di $pharmacyName.',
      type: 'queue',
    );

    notifyListeners();
    return newItem;
  }

  /// Verifies a pickup barcode token safely (does not leak sensitive health data)
  Map<String, dynamic> verifyBarcodeToken(String rawToken) {
    final clean = rawToken.replaceAll('MT-', '').trim();
    final item = _queueItems.firstWhere(
      (q) =>
          q.pickupToken.toLowerCase() == clean.toLowerCase() ||
          q.barcodeData.toLowerCase() == rawToken.toLowerCase(),
      orElse: () => PharmacyQueueItem(
        id: '',
        queueNumber: '',
        submissionId: '',
        patientName: '',
        patientPhone: '',
        doctorName: '',
        pharmacyName: '',
        pharmacyAddress: '',
        medicines: const [],
        consultationFee: 0,
        serviceFee: 0,
        totalAmount: 0,
        paymentMethod: '',
        paymentStatus: '',
        invoiceNumber: '',
        paymentTime: '',
        status: '',
        barcodeData: '',
        qrData: '',
        pickupToken: '',
        createdAt: DateTime.now(),
      ),
    );

    if (item.id.isEmpty) {
      return {
        'isValid': false,
        'message': 'Token barcode tidak valid atau tidak ditemukan.',
      };
    }

    if (item.status == 'Sudah Diambil' || item.status == 'Selesai') {
      return {
        'isValid': false,
        'isAlreadyUsed': true,
        'item': item,
        'message':
            'Barcode ini SUDAH PERNAH DIGUNAKAN untuk pengambilan obat pada antrian ${item.queueNumber}.',
      };
    }

    return {
      'isValid': true,
      'isAlreadyUsed': false,
      'item': item,
      'message':
          'Token valid. Pasien berhak mengambil obat di antrian ${item.queueNumber}.',
    };
  }

  // --- NOTIFICATION ACTIONS ---
  void addNotification({
    required String recipientRole,
    required String title,
    required String message,
    String? submissionId,
    String type = 'general',
  }) {
    final newNotif = NotificationItem(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      recipientRole: recipientRole,
      title: title,
      message: message,
      timestamp: DateTime.now(),
      submissionId: submissionId,
      type: type,
    );
    _notifications.insert(0, newNotif);
    notifyListeners();
  }

  List<NotificationItem> getUserNotifications() {
    return _notifications.where((n) => n.recipientRole == 'user').toList();
  }

  List<NotificationItem> getAdminNotifications() {
    return _notifications.where((n) => n.recipientRole == 'admin').toList();
  }

  int getUserUnreadCount() {
    return _notifications
        .where((n) => n.recipientRole == 'user' && !n.isRead)
        .length;
  }

  int getAdminUnreadCount() {
    return _notifications
        .where((n) => n.recipientRole == 'admin' && !n.isRead)
        .length;
  }

  void markAllAsRead(String role) {
    for (var n in _notifications) {
      if (n.recipientRole == role) {
        n.isRead = true;
      }
    }
    notifyListeners();
  }

  void markNotificationRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _notifications[idx].isRead = true;
      notifyListeners();
    }
  }
}
