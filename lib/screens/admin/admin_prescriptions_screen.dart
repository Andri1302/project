import 'dart:convert';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../../services/firebase_service.dart';
import '../../services/healthcare_repository.dart';
import '../../core/utils/formatters.dart';
import '../../services/database_notifications.dart';

class AdminPrescriptionsScreen extends StatelessWidget {
  const AdminPrescriptionsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final repo = HealthcareRepository();
    if (!FirebaseService.isAdmin)
      return const Scaffold(body: Center(child: Text('Akses khusus admin.')));
    return Scaffold(
      appBar: AppBar(title: const Text('Resep yang diunggah')),
      body: StreamBuilder<DatabaseEvent>(
        stream: repo.watch('uploaded_prescriptions'),
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return const Center(child: Text('Gagal memuat resep.'));
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final value = snapshot.data!.snapshot.value;
          final rows = value is Map
              ? value.entries.toList().reversed.toList()
              : [];
          if (rows.isEmpty)
            return const Center(child: Text('Belum ada resep masuk.'));
          return ListView.builder(
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final row = rows[index];
              final item = Map<dynamic, dynamic>.from(row.value as Map);
              final ref = repo.db.child('uploaded_prescriptions/${row.key}');
              return Card(
                margin: const EdgeInsets.all(12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${item['userName']} • ${item['userPhone']}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${item['alamatPengiriman']}\n${item['catatanUser']}',
                      ),
                      if (item['imageBase64'] != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Image.memory(
                            base64Decode('${item['imageBase64']}'),
                            height: 200,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) =>
                                const Text('Gambar tidak dapat dimuat.'),
                          ),
                        ),
                      Text(
                        'Resep: ${item['statusResep']} • Pembayaran: ${item['statusPembayaran']} • Total: ${formatRupiah((item['totalTagihan'] as num?) ?? 0)}',
                      ),
                      Wrap(
                        spacing: 8,
                        children: [
                          if (item['statusResep'] == 'menunggu_tinjauan')
                            OutlinedButton(
                              onPressed: () => _price(context, ref),
                              child: const Text('Tinjau dan tetapkan tagihan'),
                            ),
                          if (item['statusPembayaran'] == 'menunggu_verifikasi')
                            Wrap(
                              children: [
                                OutlinedButton(
                                  onPressed: () => _approvePayment(context, ref, item),
                                  child: const Text('Setujui pembayaran'),
                                ),
                                OutlinedButton(
                                  onPressed: () => ref.update({
                                    'statusPembayaran': 'ditolak',
                                  }),
                                  child: const Text('Tolak pembayaran'),
                                ),
                              ],
                            ),
                          if (item['statusPembayaran'] == 'lunas' &&
                              (int.tryParse('${item['nomorAntrian'] ?? 0}') ?? 0) == 0)
                            OutlinedButton(
                              onPressed: () => _approvePayment(context, ref, item),
                              child: const Text('Buat antrean obat'),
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

  Future<void> _approvePayment(
    BuildContext context,
    DatabaseReference ref,
    Map<dynamic, dynamic> item,
  ) async {
    try {
      final queueNumber = await HealthcareRepository().nextDailyQueueNumber();
      final id = ref.key!;
      final uid = '${item['userId']}';
      final status = 'Menunggu';
      final updates = <String, Object?>{
        'uploaded_prescriptions/$id/statusPembayaran': 'lunas',
        'uploaded_prescriptions/$id/statusResep': 'diproses_apotek',
        'uploaded_prescriptions/$id/nomorAntrian': queueNumber,
        'uploaded_prescriptions/$id/statusAntrian': status,
        'uploaded_prescriptions/$id/paymentVerifiedAt': ServerValue.timestamp,
        'pharmacy_queue/$id': {
          'sourceType': 'prescription',
          'sourceId': id,
          'prescriptionId': id,
          'userId': uid,
          'userName': item['userName'] ?? '',
          'userEmail': item['userEmail'] ?? '',
          'userPhone': item['userPhone'] ?? '',
          'alamatPengiriman': item['alamatPengiriman'] ?? '',
          'pharmacyName': item['pharmacyName'] ?? '',
          'pharmacyAddress': item['pharmacyAddress'] ?? '',
          'nomorAntrian': queueNumber,
          'rincianObat': item['rincianObat'] ?? [],
          'status': status,
          'createdAt': ServerValue.timestamp,
          'updatedAt': ServerValue.timestamp,
        },
      };
      await FirebaseService.database.ref().update(updates);
      try {
        await DatabaseNotifications.forUser(
          uid,
          title: 'Pembayaran disetujui, antrean dibuat',
          message: 'Nomor antrean pengambilan obat Anda: $queueNumber.',
          type: 'queue',
          recordId: id,
        );
      } catch (_) {}
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyetujui dan membuat antrean: $error')),
        );
      }
    }
  }

  Future<void> _price(BuildContext context, DatabaseReference ref) async {
    final catalogValue =
        (await FirebaseService.database.ref('medicines').get()).value;
    final catalog = catalogValue is Map
        ? catalogValue.entries
              .map(
                (entry) => MapEntry(
                  '${entry.key}',
                  Map<dynamic, dynamic>.from(entry.value as Map),
                ),
              )
              .toList()
        : <MapEntry<String, Map<dynamic, dynamic>>>[];
    if (catalog.isEmpty || !context.mounted) return;
    var selectedId = catalog.first.key;
    final quantity = TextEditingController(text: '1');
    final expiry = TextEditingController(
      text: '${catalog.first.value['tanggalKadaluwarsa'] ?? ''}',
    );
    final detail = TextEditingController();
    final usage = TextEditingController();
    final times = TextEditingController();
    final startDate = TextEditingController();
    final endDate = TextEditingController();
    var frequency = 0;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Rincian tagihan'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
              DropdownButtonFormField<String>(
                value: selectedId,
                decoration: const InputDecoration(
                  labelText: 'Obat dari katalog',
                ),
                items: catalog
                    .map(
                      (entry) => DropdownMenuItem(
                        value: entry.key,
                        child: Text(
                          '${entry.value['namaObat']} • ${formatRupiah(entry.value['harga'] as num)}',
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) => refresh(() {
                  selectedId = value!;
                  expiry.text = '${catalog.firstWhere((entry) => entry.key == value).value['tanggalKadaluwarsa'] ?? ''}';
                }),
              ),
              TextField(
                controller: quantity,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Jumlah'),
              ),
              TextField(
                controller: usage,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Kegunaan obat',
                ),
              ),
              TextField(
                controller: detail,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Aturan minum sesuai resep',
                ),
              ),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Jam contoh akan terisi otomatis; sesuaikan dengan instruksi pada resep.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
              DropdownButtonFormField<int>(
                value: frequency,
                decoration: const InputDecoration(labelText: 'Frekuensi per hari'),
                items: [0, 1, 2, 3, 4]
                    .map((count) => DropdownMenuItem(
                          value: count,
                          child: Text(count == 0 ? 'Pilih frekuensi' : '$count kali sehari'),
                        ))
                    .toList(),
                onChanged: (value) => refresh(() {
                  frequency = value ?? 0;
                  times.text = switch (frequency) {
                    1 => '08:00',
                    2 => '08:00, 20:00',
                    3 => '07:00, 13:00, 19:00',
                    4 => '06:00, 12:00, 18:00, 22:00',
                    _ => '',
                  };
                }),
              ),
              TextField(
                controller: times,
                decoration: const InputDecoration(
                  labelText: 'Jam minum (pisahkan koma)',
                  hintText: 'Contoh: 08:00, 20:00',
                ),
              ),
              TextField(
                controller: startDate,
                decoration: const InputDecoration(labelText: 'Tanggal mulai (YYYY-MM-DD)'),
              ),
              TextField(
                controller: endDate,
                decoration: const InputDecoration(labelText: 'Tanggal selesai (YYYY-MM-DD)'),
              ),
              TextField(
                controller: expiry,
                decoration: const InputDecoration(
                  labelText: 'Tanggal kedaluwarsa (YYYY-MM-DD)',
                ),
              ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                final count = int.tryParse(quantity.text);
                if (count == null || count <= 0) return;
                final schedule = times.text
                    .split(',')
                    .map((time) => time.trim())
                    .where((time) => time.isNotEmpty)
                    .toList();
                final start = DateTime.tryParse(startDate.text.trim());
                final end = DateTime.tryParse(endDate.text.trim());
                if (usage.text.trim().isEmpty ||
                    detail.text.trim().isEmpty ||
                    frequency == 0 ||
                    schedule.length != frequency ||
                    schedule.any((time) =>
                        !RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d$').hasMatch(time)) ||
                    start == null ||
                    end == null ||
                    end.isBefore(start)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Lengkapi aturan minum, frekuensi dan jam yang sesuai, serta tanggal mulai dan selesai.'),
                    ),
                  );
                  return;
                }
                if (DateTime.tryParse(expiry.text.trim()) == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Isi tanggal kedaluwarsa dengan format YYYY-MM-DD.'),
                    ),
                  );
                  return;
                }
                final medicine = catalog
                    .firstWhere((entry) => entry.key == selectedId)
                    .value;
                final unitPrice = (medicine['harga'] as num).toInt();
                await ref.update({
                  'totalTagihan': unitPrice * count,
                  'rincianObat': [
                    {
                      'medicineId': selectedId,
                      'namaObat': medicine['namaObat'],
                      'dosis': medicine['dosis'],
                      'jumlah': count,
                      'hargaSatuan': unitPrice,
                      'kegunaan': usage.text.trim(),
                      'aturanMinum': detail.text.trim(),
                      'catatan': detail.text.trim(),
                      'detail': detail.text.trim(),
                      'frekuensiPerHari': frequency,
                      'jamMinum': schedule,
                      'tanggalMulai': startDate.text.trim(),
                      'tanggalSelesai': endDate.text.trim(),
                      'tanggalKadaluwarsa': expiry.text.trim(),
                    },
                  ],
                  'statusResep': 'siap_dibayar',
                  'statusPembayaran': 'belum_bayar',
                });
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    quantity.dispose();
    expiry.dispose();
    detail.dispose();
    usage.dispose();
    times.dispose();
    startDate.dispose();
    endDate.dispose();
  }
}
