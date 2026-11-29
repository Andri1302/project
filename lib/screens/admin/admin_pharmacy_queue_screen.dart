import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../../services/database_notifications.dart';
import '../../services/firebase_service.dart';
import '../../services/healthcare_repository.dart';

class AdminPharmacyQueueScreen extends StatelessWidget {
  const AdminPharmacyQueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!FirebaseService.isAdmin) {
      return const Scaffold(body: Center(child: Text('Akses khusus admin.')));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Antrian Farmasi')),
      body: StreamBuilder<DatabaseEvent>(
        stream: FirebaseService.database.ref('pharmacy_queue').onValue,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Gagal memuat antrean: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final value = snapshot.data!.snapshot.value;
          final rows = value is Map ? value.entries.toList() : [];
          rows.sort((a, b) {
            final aData = Map<dynamic, dynamic>.from(a.value as Map);
            final bData = Map<dynamic, dynamic>.from(b.value as Map);
            final aTime = (aData['createdAt'] as num?)?.toInt() ?? 0;
            final bTime = (bData['createdAt'] as num?)?.toInt() ?? 0;
            return bTime.compareTo(aTime);
          });
          if (rows.isEmpty) {
            return const Center(
              child: Text('Antrean akan muncul setelah admin menyetujui pembayaran resep.'),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final row = rows[index];
              final item = Map<dynamic, dynamic>.from(row.value as Map);
              final medicines = item['rincianObat'] is List
                  ? (item['rincianObat'] as List)
                  : const [];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Antrean ${item['nomorAntrian'] ?? '-'} • ${item['userName'] ?? 'User'}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text('Telepon: ${item['userPhone'] ?? '-'}'),
                      Text('Alamat: ${item['alamatPengiriman'] ?? '-'}'),
                      Text('Status: ${item['status'] ?? 'Menunggu'}'),
                      const SizedBox(height: 8),
                      for (final medicine in medicines)
                        if (medicine is Map)
                          Text(
                            '${medicine['namaObat'] ?? 'Obat'} × ${medicine['jumlah'] ?? '-'} • Kedaluwarsa: ${medicine['tanggalKadaluwarsa'] ?? 'Belum dicatat'}',
                          ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          if (item['status'] == 'Menunggu')
                            FilledButton(
                              onPressed: () => _setReady(context, '${row.key}', item),
                              child: const Text('Siap diambil'),
                            ),
                          if (item['status'] == 'Siap diambil')
                            OutlinedButton(
                              onPressed: () => _setCompleted(context, '${row.key}', item),
                              child: const Text('Sudah diserahkan'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _setReady(
    BuildContext context,
    String id,
    Map<dynamic, dynamic> item,
  ) async {
    try {
      final uid = '${item['userId']}';
      final medicines = item['rincianObat'] is List
          ? (item['rincianObat'] as List)
                .whereType<Map>()
                .map((medicine) => Map<String, dynamic>.from(medicine))
                .toList()
          : <Map<String, dynamic>>[];
      await HealthcareRepository().deliverPrescriptionMedicines(
        userId: uid,
        prescriptionId: id,
        medicines: medicines,
      );
      final updates = <String, Object?>{
        'pharmacy_queue/$id/status': 'Siap diambil',
        'pharmacy_queue/$id/updatedAt': ServerValue.timestamp,
      };
      if (item['sourceType'] == 'consultation') {
        updates['consultations/${item['sourceId']}/statusAntrian'] = 'obat_siap_diambil';
      } else {
        updates['uploaded_prescriptions/${item['sourceId'] ?? id}/statusResep'] = 'siap_diambil_atau_dikirim';
        updates['uploaded_prescriptions/${item['sourceId'] ?? id}/statusAntrian'] = 'Siap diambil';
      }
      await FirebaseService.database.ref().update(updates);
      await DatabaseNotifications.forUser(
        uid,
        title: 'Obat siap diambil',
        message: 'Antrean ${item['nomorAntrian']}: obat siap diserahkan.',
        type: 'queue',
        recordId: id,
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyiapkan obat: $error')),
        );
      }
    }
  }

  Future<void> _setCompleted(
    BuildContext context,
    String id,
    Map<dynamic, dynamic> item,
  ) async {
    try {
      final updates = <String, Object?>{
        'pharmacy_queue/$id/status': 'Selesai',
        'pharmacy_queue/$id/updatedAt': ServerValue.timestamp,
      };
      if (item['sourceType'] == 'consultation') {
        updates['consultations/${item['sourceId']}/statusAntrian'] = 'selesai';
      } else {
        updates['uploaded_prescriptions/${item['sourceId'] ?? id}/statusResep'] = 'selesai';
        updates['uploaded_prescriptions/${item['sourceId'] ?? id}/statusAntrian'] = 'Selesai';
      }
      await FirebaseService.database.ref().update(updates);
      await DatabaseNotifications.forUser(
        '${item['userId']}',
        title: 'Obat telah diserahkan',
        message: 'Antrean ${item['nomorAntrian']} telah selesai.',
        type: 'queue',
        recordId: id,
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui antrean: $error')),
        );
      }
    }
  }
}
