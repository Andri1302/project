import 'package:flutter/material.dart';

import 'firebase_service.dart';
import '../models/submission_model.dart';
import '../models/pharmacy_model.dart';
import '../models/notification_model.dart';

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
  final String kegunaan;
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
    String? kegunaan,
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
       frekuensiPerHari = frekuensiPerHari ?? 0,
       jamMinum = jamMinum ?? const [],
       tanggalMulai = tanggalMulai ?? '',
       tanggalSelesai = tanggalSelesai ?? '',
       tanggalKadaluwarsa = tanggalKadaluwarsa ?? '',
       kegunaan = kegunaan ?? '',
       detail = detail ?? rule ?? '',
       harga = harga ?? price ?? 0.0;
}

class PharmacyQueueItem {
  final String id;
  final String userId;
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
    this.userId = '',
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
      userId: userId,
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
    // Shared pharmacy choices are catalog data, not patient records.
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
  }

  // --- STATE LISTS ---
  final List<PharmacyQueueItem> _queueItems = [];
  final List<SubmissionModel> _submissions = [];
  final List<PharmacyModel> _pharmacies = [];
  final List<NotificationItem> _notifications = [];
  final Map<String, bool> _medicineScheduleActivated = {};

  // --- GETTERS ---
  List<PharmacyQueueItem> get queueItems => List.unmodifiable(
    FirebaseService.isAdmin
        ? _queueItems
        : _queueItems.where(
            (item) => item.userId == FirebaseService.auth.currentUser?.uid,
          ),
  );
  List<SubmissionModel> get submissions => List.unmodifiable(
    FirebaseService.isAdmin
        ? _submissions
        : _submissions.where(
            (item) => item.userId == FirebaseService.auth.currentUser?.uid,
          ),
  );
  List<PharmacyModel> get pharmacies => List.unmodifiable(_pharmacies);
  List<NotificationItem> get notifications => List.unmodifiable(_notifications);
  bool get isMedicineScheduleActivated =>
      _medicineScheduleActivated[FirebaseService.auth.currentUser?.uid] ??
      false;

  SubmissionModel? getSubmissionById(String id) {
    for (final submission in _submissions) {
      if (submission.id == id) return submission;
    }
    return null;
  }

  PharmacyQueueItem? get currentActiveQueue {
    if (queueItems.isEmpty) return null;
    return queueItems.first;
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
      userId: FirebaseService.auth.currentUser?.uid ?? '',
      userName: patientName,
      userEmail: FirebaseService.auth.currentUser?.email ?? '',
      userPhone: '',
      userDateOfBirth: '',
      userGender: '',
      prescriptionUrl: fileName,
      status: 'Menunggu Pembayaran',
      submissionDate: DateTime.now().toIso8601String(),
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
  void updateQueueStatus(String id, String newStatus) {
    final index = _queueItems.indexWhere((item) => item.id == id);
    if (index != -1) {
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
    _medicineScheduleActivated[queue.userId] = true;
    addNotification(
      recipientRole: 'user',
      title: 'Pengingat Minum Obat Aktif',
      message: 'Pengambilan obat terkonfirmasi. Jadwal pengingat minum obat Anda telah aktif.',
      type: 'medicine',
    );
  }

  void toggleActiveUserStatus() {
    final ownQueue = queueItems;
    if (ownQueue.isNotEmpty) {
      final queue = ownQueue.first;
      if (queue.status == 'Menunggu') {
        queue.status = 'Sudah Siap';
      } else if (queue.status == 'Sudah Siap') {
        queue.status = 'Sudah Diambil';
        _activateMedicineRemindersForQueue(queue);
      } else {
        queue.status = 'Menunggu';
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
    String submissionId = '',
  }) {
    final count = _queueItems.length + 43;
    final newId = 'PHA-2026-00$count';
    final newQueueNum = 'A-0$count';
    final token =
        'TKN-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    final newItem = PharmacyQueueItem(
      id: newId,
      userId: FirebaseService.auth.currentUser?.uid ?? '',
      queueNumber: newQueueNum,
      submissionId: submissionId,
      patientName: patientName,
      patientPhone: patientPhone,
      doctorName: '',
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
      recipientId: recipientRole == 'user'
          ? FirebaseService.auth.currentUser?.uid
          : null,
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
    final uid = FirebaseService.auth.currentUser?.uid;
    return _notifications
        .where((n) => n.recipientRole == 'user' && n.recipientId == uid)
        .toList();
  }

  List<NotificationItem> getAdminNotifications() {
    return _notifications.where((n) => n.recipientRole == 'admin').toList();
  }

  int getUserUnreadCount() {
    return getUserNotifications().where((n) => !n.isRead).length;
  }

  int getAdminUnreadCount() {
    return _notifications
        .where((n) => n.recipientRole == 'admin' && !n.isRead)
        .length;
  }

  void markAllAsRead(String role) {
    final list = role == 'admin'
        ? getAdminNotifications()
        : getUserNotifications();
    for (final n in list) {
      n.isRead = true;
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
