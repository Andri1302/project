import 'dart:convert';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../../services/firebase_service.dart';
import '../../services/healthcare_repository.dart';
import '../../core/utils/formatters.dart';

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
                                  onPressed: () =>
                                      ref.update({'statusPembayaran': 'lunas'}),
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
                          if (item['statusPembayaran'] == 'lunas')
                            OutlinedButton(
                              onPressed: () => ref.update({
                                'statusResep': 'diproses_apotek',
                              }),
                              child: const Text('Proses di apotek'),
                            ),
                          if (item['statusResep'] == 'diproses_apotek')
                            OutlinedButton(
                              onPressed: () => ref.update({
                                'statusResep': 'siap_diambil_atau_dikirim',
                              }),
                              child: const Text('Siap diambil / dikirim'),
                            ),
                          if (item['statusResep'] ==
                              'siap_diambil_atau_dikirim')
                            OutlinedButton(
                              onPressed: () =>
                                  ref.update({'statusResep': 'selesai'}),
                              child: const Text('Tandai selesai'),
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
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Rincian tagihan'),
          content: Column(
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
                onChanged: (value) => refresh(() => selectedId = value!),
              ),
              TextField(
                controller: quantity,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Jumlah'),
              ),
            ],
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
                      'catatan': '',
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
  }
}
