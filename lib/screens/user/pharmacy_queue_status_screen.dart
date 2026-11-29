import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../../services/firebase_service.dart';

class PharmacyQueueStatusScreen extends StatelessWidget {
  const PharmacyQueueStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseService.auth.currentUser!.uid;
    return Scaffold(
      appBar: AppBar(title: const Text('Status Antrean Obat')),
      body: StreamBuilder<DatabaseEvent>(
        stream: FirebaseService.database
            .ref('pharmacy_queue')
            .orderByChild('userId')
            .equalTo(uid)
            .onValue,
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
            return ((bData['createdAt'] as num?)?.toInt() ?? 0)
                .compareTo((aData['createdAt'] as num?)?.toInt() ?? 0);
          });
          if (rows.isEmpty) {
            return const Center(
              child: Text('Nomor antrean obat muncul setelah pembayaran resep disetujui admin.'),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final row in rows)
                Builder(
                  builder: (context) {
                    final item = Map<dynamic, dynamic>.from(row.value as Map);
                    final medicines = item['rincianObat'] is List
                        ? item['rincianObat'] as List
                        : const [];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Nomor antrean: ${item['nomorAntrian'] ?? '-'}',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text('Status: ${item['status'] ?? 'Menunggu'}'),
                            Text('Alamat/gerai: ${item['alamatPengiriman'] ?? item['pharmacyName'] ?? '-'}'),
                            const Divider(),
                            for (final medicine in medicines)
                              if (medicine is Map)
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: const Icon(Icons.medication_outlined),
                                  title: Text('${medicine['namaObat'] ?? 'Obat'}'),
                                  subtitle: Text(
                                    'Jumlah: ${medicine['jumlah'] ?? '-'} • Kedaluwarsa: ${medicine['tanggalKadaluwarsa'] ?? 'Belum dicatat'}',
                                  ),
                                ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}
