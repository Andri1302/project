import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../../services/firebase_service.dart';
import '../../services/healthcare_repository.dart';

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
                              onPressed: () => ref.update({
                                'statusPembayaran': 'lunas',
                                'statusAntrian': 'dalam_antrian',
                              }),
                              child: const Text('Setujui pembayaran'),
                            ),
                            TextButton(
                              onPressed: () =>
                                  ref.update({'statusPembayaran': 'ditolak'}),
                              child: const Text('Tolak pembayaran'),
                            ),
                          ],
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

  Future<void> _doctorNote(
    BuildContext context,
    DatabaseReference ref,
    String current,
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
    var selectedId = catalog.isEmpty ? null : catalog.first.key;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, refresh) => AlertDialog(
          title: const Text('Catatan dokter dan resep'),
          content: Column(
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
                  onChanged: (value) => refresh(() => selectedId = value),
                ),
                TextField(
                  controller: quantity,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Jumlah'),
                ),
              ],
            ],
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
                      'catatan': '',
                    },
                  ];
                }
                await ref.update(update);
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
  }
}
