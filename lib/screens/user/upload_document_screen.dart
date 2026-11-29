import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../../services/firebase_service.dart';
import '../../services/healthcare_repository.dart';
import '../../core/utils/formatters.dart';
import '../../core/routes/app_routes.dart';
import '../../models/submission_model.dart';

class UploadDocumentScreen extends StatefulWidget {
  const UploadDocumentScreen({super.key});
  @override
  State<UploadDocumentScreen> createState() => _UploadDocumentScreenState();
}

class _UploadDocumentScreenState extends State<UploadDocumentScreen> {
  final _address = TextEditingController();
  final _note = TextEditingController();
  final _repo = HealthcareRepository();
  Uint8List? _bytes;
  bool _loading = false;

  Future<void> _pick() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg'],
    );
    if (file != null) {
      final bytes = await file.readAsBytes();
      if (bytes.length > 1024 * 1024) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Ukuran foto maksimal 1 MB agar tetap sesuai kuota gratis.',
              ),
            ),
          );
        }
        return;
      }
      if (mounted) setState(() => _bytes = bytes);
    }
  }

  Future<void> _submit() async {
    if (_bytes == null || _address.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih foto resep dan isi alamat pengiriman.'),
        ),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final user = FirebaseService.auth.currentUser!;
      final value = (await _repo.db.child('users/${user.uid}').get()).value;
      final profile = value is Map
          ? Map<dynamic, dynamic>.from(value)
          : <dynamic, dynamic>{};
      await _repo.uploadPrescription(
        bytes: _bytes!,
        fields: {
          'userName': profile['nama'] ?? user.displayName ?? '',
          'userEmail': user.email ?? '',
          'userPhone': profile['nomorTelepon'] ?? '',
          'userDateOfBirth': profile['tanggalLahir'] ?? '',
          'userGender': profile['jenisKelamin'] ?? '',
          'alamatPengiriman': _address.text.trim(),
          'catatanUser': _note.text.trim(),
          'nomorAntrian': 0,
          'rincianObat': <Map<String, dynamic>>[],
          'totalTagihan': 0,
          'buktiPembayaranUrl': '',
        },
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Resep berhasil dikirim untuk ditinjau.'),
          ),
        );
        Navigator.pop(context);
      }
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengunggah resep: $error')),
        );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Unggah resep')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        OutlinedButton.icon(
          onPressed: _pick,
          icon: const Icon(Icons.upload_file),
          label: Text(
            _bytes == null ? 'Pilih foto resep' : 'Foto resep dipilih',
          ),
        ),
        if (_bytes != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Image.memory(_bytes!, height: 220, fit: BoxFit.contain),
          ),
        TextField(
          controller: _address,
          decoration: const InputDecoration(
            labelText: 'Alamat pengiriman',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _note,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Catatan untuk apoteker',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const CircularProgressIndicator()
              : const Text('Kirim resep'),
        ),
        const SizedBox(height: 28),
        const Text(
          'Riwayat resep',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        StreamBuilder<DatabaseEvent>(
          stream: _repo.db
              .child('uploaded_prescriptions')
              .orderByChild('userId')
              .equalTo(FirebaseService.auth.currentUser!.uid)
              .onValue,
          builder: (context, snapshot) {
            if (snapshot.hasError)
              return const Text('Gagal memuat riwayat resep.');
            if (!snapshot.hasData)
              return const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              );
            final value = snapshot.data!.snapshot.value;
            final rows = value is Map
                ? value.entries.toList().reversed.toList()
                : [];
            if (rows.isEmpty)
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Belum ada resep yang diunggah.'),
              );
            return Column(
              children: [
                for (final row in rows)
                  Builder(
                    builder: (context) {
                      final item = Map<dynamic, dynamic>.from(row.value as Map);
                      return Card(
                        child: ListTile(
                          title: Text('Status: ${item['statusResep']}'),
                          subtitle: Text(
                            'Pembayaran: ${item['statusPembayaran']} • ${formatRupiah((item['totalTagihan'] as num?) ?? 0)}',
                          ),
                          trailing:
                              item['statusResep'] == 'siap_dibayar' &&
                                  item['statusPembayaran'] == 'belum_bayar'
                              ? TextButton(
                                  onPressed: () => Navigator.pushNamed(
                                    context,
                                    AppRoutes.pharmacyCheckout,
                                    arguments: SubmissionModel.fromDatabase(
                                      '${row.key}',
                                      item,
                                    ),
                                  ),
                                  child: const Text('Konfirmasi bayar'),
                                )
                              : null,
                        ),
                      );
                    },
                  ),
              ],
            );
          },
        ),
      ],
    ),
  );
}
