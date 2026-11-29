import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../../services/firebase_service.dart';
import '../../services/healthcare_repository.dart';
import '../../services/database_notifications.dart';

class ConsultationsScreen extends StatefulWidget {
  const ConsultationsScreen({super.key});
  @override
  State<ConsultationsScreen> createState() => _ConsultationsScreenState();
}

class _ConsultationsScreenState extends State<ConsultationsScreen> {
  final _repo = HealthcareRepository();

  Future<void> _showPayment(DatabaseReference ref) async {
    dynamic paymentValue;
    try {
      paymentValue = (await FirebaseService.database
              .ref('payment_config/consultation')
              .get())
          .value;
    } catch (_) {
      paymentValue = null;
    }
    final payment = paymentValue is Map
        ? Map<dynamic, dynamic>.from(paymentValue)
        : <dynamic, dynamic>{};
    final qrUrl = '${payment['qrisImageUrl'] ?? ''}'.trim();
    var method = 'Transfer bank';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, refresh) => AlertDialog(
          title: const Text('Pembayaran konsultasi'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total yang harus dibayar'),
              const SizedBox(height: 4),
              const Text(
                'Rp 50.000',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: method,
                decoration: const InputDecoration(labelText: 'Metode'),
                items: const ['Transfer bank', 'QRIS'].map((value) {
                  return DropdownMenuItem(value: value, child: Text(value));
                }).toList(),
                onChanged: (value) {
                  if (value != null) refresh(() => method = value);
                },
              ),
              if (method == 'Transfer bank' &&
                  '${payment['accountNumber'] ?? ''}'.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text('${payment['bankName'] ?? 'Bank'}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                SelectableText('${payment['accountNumber']}'),
                Text('a.n. ${payment['accountName'] ?? '-'}'),
              ] else if (method == 'QRIS' && qrUrl.isNotEmpty) ...[
                const SizedBox(height: 12),
                Center(
                  child: Image.network(
                    qrUrl,
                    height: 200,
                    width: 200,
                    errorBuilder: (_, __, ___) => const Text('Gambar QRIS tidak dapat dimuat.'),
                  ),
                ),
              ] else ...[
                const SizedBox(height: 12),
                const Text(
                  'Instruksi metode ini belum diatur admin. Konfirmasi di bawah hanya simulasi untuk pengujian lokal.',
                  style: TextStyle(fontSize: 12, color: Colors.deepOrange),
                ),
              ],
              const SizedBox(height: 12),
              const Text(
                'Pembayaran di aplikasi ini masih simulasi. Setelah dikonfirmasi, admin akan memeriksa pembayaran.',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Kembali'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Konfirmasi pembayaran'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.update({
        'metodePembayaran': method,
        'statusPembayaran': 'menunggu_verifikasi',
        'paymentSubmittedAt': ServerValue.timestamp,
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengirim konfirmasi: $error')),
        );
      }
      return;
    }
    final uid = FirebaseService.auth.currentUser!.uid;
    try {
      await Future.wait([
        DatabaseNotifications.forUser(
          uid,
          title: 'Pembayaran dikirim',
          message: 'Konfirmasi pembayaran konsultasi menunggu pemeriksaan admin.',
          type: 'consultation',
          recordId: ref.key,
        ),
        DatabaseNotifications.forAdmin(
          senderUid: uid,
          title: 'Pembayaran konsultasi menunggu verifikasi',
          message: 'Ada pembayaran konsultasi yang perlu diperiksa.',
          type: 'consultation',
          recordId: ref.key,
        ),
      ]);
    } catch (_) {}
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Konfirmasi terkirim ke admin.')),
      );
    }
  }

  Future<void> _newConsultation() async {
    final user = FirebaseService.auth.currentUser!;
    final profileValue =
        (await _repo.db.child('users/${user.uid}').get()).value;
    final profile = profileValue is Map
        ? Map<dynamic, dynamic>.from(profileValue)
        : <dynamic, dynamic>{};
    final complaint = TextEditingController();
    var doctor = 'Dr. Budi Santoso';
    var chosenDate = DateTime.now().add(const Duration(days: 1));
    final agreed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, refresh) => AlertDialog(
          title: const Text('Buat konsultasi'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: doctor,
                decoration: const InputDecoration(labelText: 'Dokter / poli'),
                items:
                    const [
                          'Dr. Budi Santoso',
                          'Dr. Sarah Amalia',
                          'Poli Umum',
                          'Poli Anak',
                        ]
                        .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                        .toList(),
                onChanged: (v) => refresh(() => doctor = v!),
              ),
              TextField(
                controller: complaint,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Keluhan'),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: dialogContext,
                    initialDate: chosenDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 90)),
                  );
                  if (picked != null) refresh(() => chosenDate = picked);
                },
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  'Jadwal: ${chosenDate.day.toString().padLeft(2, '0')}-${chosenDate.month.toString().padLeft(2, '0')}-${chosenDate.year}',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Kirim'),
            ),
          ],
        ),
      ),
    );
    final dateText =
        '${chosenDate.day.toString().padLeft(2, '0')}-${chosenDate.month.toString().padLeft(2, '0')}-${chosenDate.year}';
    if (agreed == true && complaint.text.trim().isNotEmpty) {
      try {
        await _repo.createConsultation({
          'userId': user.uid,
          'userName': profile['nama'] ?? user.displayName ?? '',
          'userEmail': user.email ?? '',
          'userPhone': profile['nomorTelepon'] ?? '',
          'doctorName': doctor,
          'spesialisasi': doctor.startsWith('Poli') ? doctor : 'Umum',
          'keluhan': complaint.text.trim(),
          'tanggalKonsultasi': dateText,
          'biayaKonsultasi': 50000,
          'metodePembayaran': '',
          'buktiPembayaranUrl': '',
          'statusPembayaran': 'belum_bayar',
          'statusAntrian': 'menunggu_pembayaran',
          'resepObat': <Map<String, dynamic>>[],
          'catatanDokter': '',
        });
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menyimpan konsultasi: $error')),
          );
        }
      }
    } else if (agreed == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Keluhan wajib diisi.')));
    }
    complaint.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseService.auth.currentUser!;
    return Scaffold(
      appBar: AppBar(title: const Text('Konsultasi dokter')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _newConsultation,
        icon: const Icon(Icons.add),
        label: const Text('Buat konsultasi'),
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: _repo.db
            .child('consultations')
            .orderByChild('userId')
            .equalTo(user.uid)
            .onValue,
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return const Center(child: Text('Gagal memuat konsultasi.'));
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final value = snapshot.data!.snapshot.value;
          final rows = value is Map
              ? value.entries.toList().reversed.toList()
              : [];
          if (rows.isEmpty)
            return const Center(child: Text('Belum ada konsultasi.'));
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 80),
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final entry = rows[index];
              final data = Map<dynamic, dynamic>.from(entry.value as Map);
              final paid = data['statusPembayaran'] == 'lunas';
              return Card(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${data['doctorName']} • ${data['tanggalKonsultasi']}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('${data['keluhan']}'),
                      Text(
                        'Antrian ${data['nomorAntrian']} • ${data['statusAntrian']}',
                      ),
                      if (data['nomorAntrianFarmasi'] != null)
                        Text('Antrean obat: ${data['nomorAntrianFarmasi']}'),
                      Text('Pembayaran: ${data['statusPembayaran']}'),
                      if (data['catatanDokter']?.toString().isNotEmpty == true)
                        Text('Catatan dokter: ${data['catatanDokter']}'),
                      if (data['resepObat'] is List &&
                          (data['resepObat'] as List).isNotEmpty)
                        Text(
                          'Resep: ${(data['resepObat'] as List).map((e) => e['namaObat']).join(', ')}',
                        ),
                      if (!paid && data['statusPembayaran'] == 'belum_bayar')
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.icon(
                            onPressed: () => _showPayment(
                              _repo.db.child('consultations/${entry.key}'),
                            ),
                            icon: const Icon(Icons.payment),
                            label: const Text('Lihat pembayaran'),
                          ),
                        ),
                      if (data['statusPembayaran'] == 'menunggu_verifikasi')
                        const Align(
                          alignment: Alignment.centerRight,
                          child: Chip(label: Text('Menunggu verifikasi admin')),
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
}
