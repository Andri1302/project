import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../../services/healthcare_repository.dart';
import '../../services/firebase_service.dart';
import '../../core/utils/formatters.dart';

class AdminMedicinesScreen extends StatefulWidget {
  const AdminMedicinesScreen({super.key});
  @override
  State<AdminMedicinesScreen> createState() => _AdminMedicinesScreenState();
}

class _AdminMedicinesScreenState extends State<AdminMedicinesScreen> {
  final _repo = HealthcareRepository();
  final _search = TextEditingController();
  @override
  void initState() {
    super.initState();
    _repo.seedMedicinesIfEmpty();
  }

  Future<void> _edit({String? id, Map<dynamic, dynamic>? medicine}) async {
    final fields = [
      'namaObat',
      'kategori',
      'dosis',
      'detail',
      'harga',
      'satuan',
      'stok',
      'tanggalKadaluwarsa',
    ];
    final controllers = {
      for (final key in fields)
        key: TextEditingController(text: '${medicine?[key] ?? ''}'),
    };
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(id == null ? 'Tambah obat' : 'Edit obat'),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final key in fields)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TextField(
                      controller: controllers[key],
                      maxLines: key == 'detail' ? 3 : 1,
                      keyboardType: ['harga', 'stok'].contains(key)
                          ? TextInputType.number
                          : TextInputType.text,
                      decoration: InputDecoration(
                        labelText: key,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              if (fields
                      .take(4)
                      .any((key) => controllers[key]!.text.trim().isEmpty) ||
                  int.tryParse(controllers['harga']!.text) == null ||
                  int.tryParse(controllers['stok']!.text) == null)
                return;
              final ref = _repo.db
                  .child('medicines')
                  .child(id ?? _repo.db.child('medicines').push().key!);
              await ref.set({
                'medicineId': ref.key,
                for (final key in fields)
                  key: ['harga', 'stok'].contains(key)
                      ? int.parse(controllers[key]!.text)
                      : controllers[key]!.text.trim(),
                'updatedAt': ServerValue.timestamp,
              });
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    for (final controller in controllers.values) {
      controller.dispose();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Katalog Obat')),
    floatingActionButton: FirebaseService.isAdmin
        ? FloatingActionButton.extended(
            onPressed: () => _edit(),
            icon: const Icon(Icons.add),
            label: const Text('Tambah obat'),
          )
        : null,
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              labelText: 'Cari nama atau kategori',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<DatabaseEvent>(
            stream: _repo.watch('medicines'),
            builder: (context, snapshot) {
              if (snapshot.hasError)
                return const Center(child: Text('Gagal memuat katalog obat.'));
              if (!snapshot.hasData)
                return const Center(child: CircularProgressIndicator());
              final value = snapshot.data!.snapshot.value;
              final rows = value is Map
                  ? value.entries.where((e) => e.value is Map).toList()
                  : [];
              final filtered = rows
                  .where(
                    (e) => '${e.value['namaObat']} ${e.value['kategori']}'
                        .toLowerCase()
                        .contains(_search.text.toLowerCase()),
                  )
                  .toList();
              if (filtered.isEmpty)
                return const Center(child: Text('Obat tidak ditemukan.'));
              return ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final row = filtered[index];
                  final data = Map<dynamic, dynamic>.from(row.value as Map);
                  return ListTile(
                    title: Text('${data['namaObat']}'),
                    subtitle: Text(
                      'Kategori: ${data['kategori']} â€¢ Harga: ${formatRupiah(data['harga'] as num)} â€¢ Stok: ${data['stok']} â€¢ Kedaluwarsa: ${data['tanggalKadaluwarsa'] ?? '-'}',
                    ),
                    trailing: FirebaseService.isAdmin
                        ? Wrap(
                            children: [
                              IconButton(
                                onPressed: () =>
                                    _edit(id: '${row.key}', medicine: data),
                                icon: const Icon(Icons.edit),
                              ),
                              IconButton(
                                onPressed: () => _repo.db
                                    .child('medicines/${row.key}')
                                    .remove(),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          )
                        : null,
                  );
                },
              );
            },
          ),
        ),
      ],
    ),
  );
}
