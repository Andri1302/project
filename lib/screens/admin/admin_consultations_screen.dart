import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../../services/firebase_service.dart';
import '../../services/healthcare_repository.dart';
import '../../services/database_notifications.dart';

class AdminConsultationsScreen extends StatelessWidget {
  const AdminConsultationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final repo = HealthcareRepository();
    if (!FirebaseService.isAdmin)
      return const Scaffold(body: Center(child: Text('Akses khusus admin.')));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Konsultasi masuk'),
        actions: [
          IconButton(
            tooltip: 'Atur pembayaran',
            onPressed: () => _editPaymentConfig(context),
            icon: const Icon(Icons.payments_outlined),
          ),
        ],
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: repo.watch('consultations'),
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Gagal memuat konsultasi dari Firebase Realtime Database. '
                  'Pastikan akun admin memakai email ${FirebaseService.adminEmail} '
                  'dan Rules sudah dipublikasikan.\n\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final value = snapshot.data!.snapshot.value;
          final rows = value is Map
              ? value.entries.toList().reversed.toList()
              : [];
          rows.sort((a, b) {
            final aData = Map<dynamic, dynamic>.from(a.value as Map);
            final bData = Map<dynamic, dynamic>.from(b.value as Map);
            final aWaiting = aData['statusPembayaran'] == 'menunggu_verifikasi' ? 0 : 1;
            final bWaiting = bData['statusPembayaran'] == 'menunggu_verifikasi' ? 0 : 1;
            return aWaiting.compareTo(bWaiting);
          });
          if (rows.isEmpty)
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Belum ada konsultasi di /consultations. Pengajuan user akan muncul di sini setelah tersimpan ke Realtime Database.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          return ListView.builder(
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final row = rows[index];
              final item = Map<dynamic, dynamic>.from(row.value as Map);
              final ref = repo.db.child('consultations/${row.key}');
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
                      Text('Nama pasien: ${item['userName'] ?? item['nama'] ?? 'Belum diisi'}'),
                      Text('Nomor telepon: ${item['userPhone'] ?? item['nomorTelepon'] ?? '-'}'),
                      if (item['nomorAntrianFarmasi'] != null)
                        Text('Antrean obat: ${item['nomorAntrianFarmasi']}'),
                      Text(
                        '${item['doctorName']} | ${item['tanggalKonsultasi']} | Antrian ${item['nomorAntrian']}',
                      ),
                      Text('Email: ${item['userEmail'] ?? '-'}'),
                      Text('Keluhan: ${item['keluhan']}'),
                      Text('Biaya konsultasi: Rp ${item['biayaKonsultasi'] ?? 50000}'),
                      Text(
                        'Pembayaran: ${item['statusPembayaran']} | Antrian: ${item['statusAntrian']}',
                      ),
                      if (item['statusPembayaran'] == 'menunggu_verifikasi')
                        Wrap(
                          children: [
                            TextButton(
                              onPressed: () => _setConsultationPayment(
                                context,
                                ref,
                                item,
                                approved: true,
                              ),
                              child: const Text('Setujui pembayaran'),
                            ),
                            TextButton(
                              onPressed: () => _setConsultationPayment(
                                context,
                                ref,
                                item,
                                approved: false,
                              ),
                              child: const Text('Tolak pembayaran'),
                            ),
                          ],
                        ),
                      if (item['statusPembayaran'] == 'lunas' &&
                          item['resepObat'] is List &&
                          (item['resepObat'] as List).isNotEmpty &&
                          item['pharmacyQueueId'] == null)
                        TextButton.icon(
                          onPressed: () => _setConsultationPayment(
                            context,
                            ref,
                            item,
                            approved: true,
                          ),
                          icon: const Icon(Icons.local_pharmacy_outlined),
                          label: const Text('Kirim obat ke antrean farmasi'),
                        ),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final status in [
                            'dalam_antrian',
                            'sedang_konsultasi',
                            'selesai',
                          ])
                            OutlinedButton(
                              onPressed: () =>
                                  ref.update({'statusAntrian': status}),
                              child: Text(status.replaceAll('_', ' ')),
                            ),
                          TextButton(
                            onPressed: () => _doctorNote(
                              context,
                              ref,
                              '${item['catatanDokter'] ?? ''}',
                              item,
                            ),
                            child: const Text('Catatan / resep'),
                          ),
                        ],
                      ),
                      if (item['catatanDokter']?.toString().isNotEmpty == true)
                        Text('Catatan dokter: ${item['catatanDokter']}'),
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

  Future<void> _editPaymentConfig(BuildContext context) async {
    final ref = FirebaseService.database.ref('payment_config/consultation');
    final value = (await ref.get()).value;
    final current = value is Map
        ? Map<dynamic, dynamic>.from(value)
        : <dynamic, dynamic>{};
    final bank = TextEditingController(text: '${current['bankName'] ?? ''}');
    final account = TextEditingController(text: '${current['accountNumber'] ?? ''}');
    final holder = TextEditingController(text: '${current['accountName'] ?? ''}');
    final qrUrl = TextEditingController(text: '${current['qrisImageUrl'] ?? ''}');
    final save = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Instruksi pembayaran konsultasi'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: bank, decoration: const InputDecoration(labelText: 'Nama bank')),
              TextField(controller: account, decoration: const InputDecoration(labelText: 'Nomor rekening')),
              TextField(controller: holder, decoration: const InputDecoration(labelText: 'Nama pemilik rekening')),
              TextField(
                controller: qrUrl,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(labelText: 'URL gambar QRIS asli (opsional)'),
              ),
              const SizedBox(height: 8),
              const Text('Isi dengan rekening tujuan dan URL gambar QRIS resmi penerima. QR simulasi aplikasi tidak bisa dipindai untuk membayar.', style: TextStyle(fontSize: 12)),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Simpan')),
        ],
      ),
    );
    if (save == true) {
      await ref.set({
        'bankName': bank.text.trim(),
        'accountNumber': account.text.trim(),
        'accountName': holder.text.trim(),
        'qrisImageUrl': qrUrl.text.trim(),
      });
    }
    bank.dispose();
    account.dispose();
    holder.dispose();
    qrUrl.dispose();
  }

  Future<void> _setConsultationPayment(
    BuildContext context,
    DatabaseReference ref,
    Map<dynamic, dynamic> item, {
    required bool approved,
  }) async {
    try {
      await ref.update({
        'statusPembayaran': approved ? 'lunas' : 'ditolak',
        if (approved) 'statusAntrian': 'dalam_antrian',
      });
      var queueNumber = item['nomorAntrianFarmasi'];
      if (approved &&
          item['resepObat'] is List &&
          (item['resepObat'] as List).isNotEmpty &&
          item['pharmacyQueueId'] == null) {
        final uid = '${item['userId']}';
        queueNumber = await HealthcareRepository().nextDailyQueueNumber();
        final queueId = 'consult_${ref.key}';
        await FirebaseService.database.ref().update({
          'consultations/${ref.key}/pharmacyQueueId': queueId,
          'consultations/${ref.key}/nomorAntrianFarmasi': queueNumber,
          'pharmacy_queue/$queueId': {
            'sourceType': 'consultation',
            'sourceId': ref.key,
            'userId': uid,
            'userName': item['userName'] ?? '',
            'userEmail': item['userEmail'] ?? '',
            'userPhone': item['userPhone'] ?? '',
            'nomorAntrian': queueNumber,
            'rincianObat': item['resepObat'],
            'status': 'Menunggu',
            'createdAt': ServerValue.timestamp,
          },
        });
      }
      try {
        await DatabaseNotifications.forUser(
          '${item['userId']}',
          title: approved ? 'Pembayaran konsultasi disetujui' : 'Pembayaran konsultasi ditolak',
          message: approved
              ? 'Pembayaran disetujui. Nomor antrean konsultasi Anda ${item['nomorAntrian'] ?? '-'}${queueNumber == null ? '' : ' dan antrean obat $queueNumber'}.'
              : 'Silakan periksa pembayaran dan hubungi admin.',
          type: 'consultation',
          recordId: ref.key,
        );
      } catch (_) {}
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui pembayaran: $error')),
        );
      }
    }
  }

  Future<void> _doctorNote(
    BuildContext context,
    DatabaseReference ref,
    String current,
    Map<dynamic, dynamic> consultation,
  ) async {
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
    final controller = TextEditingController(text: current);
    final quantity = TextEditingController(text: '1');
    String? selectedId;
    final expiry = TextEditingController();
    final medicineDetail = TextEditingController();
    final medicineUsage = TextEditingController();
    final times = TextEditingController();
    final startDate = TextEditingController();
    final endDate = TextEditingController();
    var frequency = 0;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, refresh) => AlertDialog(
          title: const Text('Catatan dokter dan resep'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
              TextField(
                controller: controller,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Catatan dokter',
                  border: OutlineInputBorder(),
                ),
              ),
              if (catalog.isNotEmpty) ...[
                DropdownButtonFormField<String>(
                  initialValue: selectedId,
                  decoration: const InputDecoration(
                    labelText: 'Obat dari katalog',
                  ),
                  items: catalog
                      .map(
                        (entry) => DropdownMenuItem(
                          value: entry.key,
                          child: Text('${entry.value['namaObat']}'),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => refresh(() {
                    selectedId = value;
                    expiry.text = '${catalog.firstWhere((entry) => entry.key == value).value['tanggalKadaluwarsa'] ?? ''}';
                  }),
                ),
                if (selectedId != null) ...[
                  TextField(
                    controller: quantity,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Jumlah'),
                  ),
                  TextField(
                    controller: medicineUsage,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Kegunaan obat',
                    ),
                  ),
                  TextField(
                    controller: medicineDetail,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Aturan minum sesuai resep',
                    ),
                  ),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Jam contoh akan terisi otomatis; sesuaikan dengan instruksi dokter.',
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
                      labelText: 'Kedaluwarsa obat (YYYY-MM-DD)',
                    ),
                  ),
                ],
              ],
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
                final update = <String, dynamic>{
                  'catatanDokter': controller.text.trim(),
                };
                if (selectedId != null) {
                  final count = int.tryParse(quantity.text);
                  if (count == null || count <= 0) return;
                  final schedule = times.text
                      .split(',')
                      .map((time) => time.trim())
                      .where((time) => time.isNotEmpty)
                      .toList();
                  final start = DateTime.tryParse(startDate.text.trim());
                  final end = DateTime.tryParse(endDate.text.trim());
                  if (medicineUsage.text.trim().isEmpty ||
                      medicineDetail.text.trim().isEmpty ||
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
                      const SnackBar(content: Text('Isi tanggal kedaluwarsa obat dengan format YYYY-MM-DD.')),
                    );
                    return;
                  }
                  final medicine = catalog
                      .firstWhere((entry) => entry.key == selectedId)
                      .value;
                  update['resepObat'] = [
                    {
                      'medicineId': selectedId,
                      'namaObat': medicine['namaObat'],
                      'dosis': medicine['dosis'],
                      'jumlah': count,
                      'hargaSatuan': medicine['harga'],
                      'kegunaan': medicineUsage.text.trim(),
                      'aturanMinum': medicineDetail.text.trim(),
                      'catatan': medicineDetail.text.trim(),
                      'detail': medicineDetail.text.trim(),
                      'frekuensiPerHari': frequency,
                      'jamMinum': schedule,
                      'tanggalMulai': startDate.text.trim(),
                      'tanggalSelesai': endDate.text.trim(),
                      'tanggalKadaluwarsa': expiry.text.trim(),
                    },
                  ];
                }
                await ref.update(update);
                if (selectedId != null &&
                    consultation['statusPembayaran'] == 'lunas' &&
                    consultation['pharmacyQueueId'] == null) {
                  final uid = '${consultation['userId']}';
                  final queueNumber =
                      await HealthcareRepository().nextDailyQueueNumber();
                  final queueId = 'consult_${ref.key}';
                  await FirebaseService.database.ref().update({
                    'consultations/${ref.key}/pharmacyQueueId': queueId,
                    'consultations/${ref.key}/nomorAntrianFarmasi': queueNumber,
                    'pharmacy_queue/$queueId': {
                      'sourceType': 'consultation',
                      'sourceId': ref.key,
                      'userId': uid,
                      'userName': consultation['userName'] ?? '',
                      'userEmail': consultation['userEmail'] ?? '',
                      'userPhone': consultation['userPhone'] ?? '',
                      'nomorAntrian': queueNumber,
                      'rincianObat': update['resepObat'],
                      'status': 'Menunggu',
                      'createdAt': ServerValue.timestamp,
                    },
                  });
                  try {
                    await DatabaseNotifications.forUser(
                      uid,
                      title: 'Resep dan antrean obat tersedia',
                      message: 'Nomor antrean farmasi Anda: $queueNumber.',
                      type: 'queue',
                      recordId: queueId,
                    );
                  } catch (_) {}
                }
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    quantity.dispose();
    expiry.dispose();
    medicineUsage.dispose();
    medicineDetail.dispose();
    times.dispose();
    startDate.dispose();
    endDate.dispose();
  }
}
