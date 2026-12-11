import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_database/firebase_database.dart';

import 'firebase_service.dart';
import 'database_notifications.dart';

class HealthcareRepository {
  final DatabaseReference db = FirebaseService.database.ref();

  Stream<DatabaseEvent> watch(String path) => db.child(path).onValue;

  Stream<DatabaseEvent> watchUserMedicines(String userId) =>
      db.child('users/$userId/medicines').onValue;

  Future<void> saveUserMedicines({
    required String userId,
    required String prescriptionId,
    required List<Map<String, dynamic>> medicines,
  }) async {
    final ref = db.child('users/$userId/medicines');
    final updates = <String, Object?>{};
    for (var index = 0; index < medicines.length; index++) {
      final medicine = medicines[index];
      final id = '${prescriptionId}_$index';
      updates[id] = {
        ...medicine,
        'medicineId': id,
        'resepId': prescriptionId,
        'userId': userId,
        'isActive': true,
        'createdAt': ServerValue.timestamp,
      };
    }
    if (updates.isNotEmpty) await ref.update(updates);
  }

  Future<void> deliverPrescriptionMedicines({
    required String userId,
    required String prescriptionId,
    required List<Map<String, dynamic>> medicines,
  }) async {
    final ref = db.child('users/$userId/medicines');
    final now = DateTime.now();
    final start = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final updates = <String, Object?>{};
    for (var i = 0; i < medicines.length; i++) {
      final medicine = medicines[i];
      final id = '${prescriptionId}_$i';
      updates[id] = {
        ...medicine,
        'medicineId': id,
        'resepId': prescriptionId,
        'userId': userId,
        'tanggalMulai': medicine['tanggalMulai'] ?? start,
        'tanggalSelesai': medicine['tanggalSelesai'] ?? '',
        'isActive': true,
        'createdAt': ServerValue.timestamp,
      };
    }
    if (updates.isNotEmpty) await ref.update(updates);
  }

  Future<int> nextDailyQueueNumber() async {
    final now = DateTime.now();
    final key =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final result = await db
        .child('daily_queue/$key')
        .runTransaction(
          (value) => Transaction.success((value as int? ?? 0) + 1),
        );
    return (result.snapshot.value as int?) ?? 1;
  }

  Future<String> createConsultation(Map<String, dynamic> consultation) async {
    final ref = db.child('consultations').push();
    await ref.set({
      ...consultation,
      'consultationId': ref.key,
      'nomorAntrian': await nextDailyQueueNumber(),
      'createdAt': ServerValue.timestamp,
    });
    final uid = '${consultation['userId']}';
    try {
      await Future.wait([
        DatabaseNotifications.forUser(
          uid,
          title: 'Konsultasi berhasil dibuat',
          message: 'Pengajuan konsultasi masuk dan menunggu pembayaran.',
          type: 'consultation',
          recordId: ref.key,
        ),
        DatabaseNotifications.forAdmin(
          senderUid: uid,
          title: 'Konsultasi baru',
          message: '${consultation['userName'] ?? 'User'} mengajukan konsultasi.',
          type: 'consultation',
          recordId: ref.key,
        ),
      ]);
    } catch (_) {}
    return ref.key!;
  }

  Future<String> uploadPrescription({
    required Uint8List bytes,
    required Map<String, dynamic> fields,
  }) async {
    final ref = db.child('uploaded_prescriptions').push();
    final userId = FirebaseService.auth.currentUser!.uid;
    await ref.set({
      ...fields,
      'prescriptionId': ref.key,
      'userId': userId,
      'imageBase64': base64Encode(bytes),
      'imageContentType': 'image/jpeg',
      'statusPembayaran': 'menunggu_rincian',
      'statusResep': 'menunggu_tinjauan',
      'createdAt': ServerValue.timestamp,
    });
    try {
      await Future.wait([
        DatabaseNotifications.forUser(
          userId,
          title: 'Resep berhasil dikirim',
          message: 'Resep Anda menunggu tinjauan admin.',
          type: 'prescription',
          recordId: ref.key,
        ),
        DatabaseNotifications.forAdmin(
          senderUid: userId,
          title: 'Resep baru masuk',
          message: '${fields['userName'] ?? 'User'} mengunggah resep.',
          type: 'prescription',
          recordId: ref.key,
        ),
      ]);
    } catch (_) {}
    return ref.key!;
  }

  Future<void> seedMedicinesIfEmpty() async {
    final ref = db.child('medicines');
    final snapshot = await ref.get();
    if (snapshot.exists) return;
    final names = <List<Object>>[
      [
        'Paracetamol 500 mg',
        'Analgesik & Antipiretik',
        'Sesuai petunjuk kemasan/dokter',
        'Paracetamol; hindari dosis berlebih.',
        8000,
        'Strip',
        100,
      ],
      [
        'Ibuprofen 200 mg',
        'Analgesik & Antipiretik',
        'Sesuai petunjuk dokter',
        'Ibuprofen; hindari bila alergi NSAID atau ada gangguan lambung.',
        12000,
        'Strip',
        60,
      ],
      [
        'CTM 4 mg',
        'Antihistamin',
        'Sesuai petunjuk dokter',
        'Chlorpheniramine; dapat menyebabkan kantuk.',
        5000,
        'Strip',
        50,
      ],
      [
        'Cetirizine 10 mg',
        'Antihistamin',
        'Sesuai petunjuk dokter',
        'Cetirizine; dapat menyebabkan kantuk.',
        10000,
        'Strip',
        70,
      ],
      [
        'Antasida Doen',
        'Lambung',
        'Sesuai petunjuk kemasan',
        'Aluminium hydroxide dan magnesium hydroxide.',
        5000,
        'Strip',
        80,
      ],
      [
        'Omeprazole 20 mg',
        'Lambung',
        'Sesuai resep dokter',
        'Omeprazole; gunakan sesuai anjuran tenaga kesehatan.',
        18000,
        'Strip',
        40,
      ],
      [
        'Oralit',
        'Rehidrasi',
        'Larutkan sesuai petunjuk kemasan',
        'Glukosa dan elektrolit untuk membantu mengganti cairan.',
        3000,
        'Sachet',
        100,
      ],
      [
        'Vitamin C 500 mg',
        'Vitamin',
        'Sesuai petunjuk kemasan',
        'Asam askorbat; suplemen vitamin C.',
        12000,
        'Strip',
        70,
      ],
      [
        'Vitamin B Complex',
        'Vitamin',
        'Sesuai petunjuk kemasan',
        'Vitamin B kompleks; periksa komposisi bila memiliki alergi.',
        15000,
        'Strip',
        60,
      ],
      [
        'Zinc 20 mg',
        'Suplemen',
        'Sesuai petunjuk dokter',
        'Zinc; terutama gunakan sesuai anjuran tenaga kesehatan.',
        10000,
        'Strip',
        60,
      ],
      [
        'Dextromethorphan 15 mg',
        'Batuk',
        'Sesuai petunjuk kemasan',
        'Dextromethorphan; tidak untuk semua jenis batuk.',
        9000,
        'Strip',
        40,
      ],
      [
        'Ambroxol 30 mg',
        'Batuk',
        'Sesuai petunjuk dokter',
        'Ambroxol; konsultasikan bila gejala menetap.',
        11000,
        'Strip',
        45,
      ],
      [
        'Loratadine 10 mg',
        'Antihistamin',
        'Sesuai petunjuk kemasan',
        'Loratadine; hentikan dan konsultasikan bila ada reaksi alergi.',
        14000,
        'Strip',
        50,
      ],
      [
        'Salep Hydrocortisone 1%',
        'Kulit',
        'Oles tipis sesuai petunjuk dokter',
        'Hydrocortisone; hindari area mata dan luka terbuka.',
        18000,
        'Tube',
        30,
      ],
      [
        'Povidone-Iodine 10%',
        'Antiseptik',
        'Gunakan pada kulit sesuai petunjuk kemasan',
        'Povidone-iodine; penggunaan luar, hentikan bila iritasi.',
        16000,
        'Botol',
        35,
      ],
    ];
    final seed = <String, Object>{};
    for (final row in names) {
      final id = ref.push().key!;
      seed[id] = {
        'medicineId': id,
        'namaObat': row[0],
        'kategori': row[1],
        'dosis': row[2],
        'detail': row[3],
        'harga': row[4],
        'satuan': row[5],
        'stok': row[6],
        'updatedAt': ServerValue.timestamp,
      };
    }
    await ref.update(seed);
  }
}
