import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../../services/firebase_service.dart';

class AdminPharmaciesScreen extends StatelessWidget {
  const AdminPharmaciesScreen({super.key});

  Future<void> _editPharmacy(
    BuildContext context, {
    String? id,
    Map<dynamic, dynamic>? initial,
  }) async {
    final name = TextEditingController(text: '${initial?['name'] ?? ''}');
    final address = TextEditingController(text: '${initial?['address'] ?? ''}');
    final phone = TextEditingController(text: '${initial?['phone'] ?? ''}');
    final hours = TextEditingController(
      text: '${initial?['operatingHours'] ?? ''}',
    );
    final formKey = GlobalKey<FormState>();
    final save = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(id == null ? 'Tambah gerai' : 'Ubah gerai'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Nama gerai'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Wajib diisi' : null,
                ),
                TextFormField(
                  controller: address,
                  decoration: const InputDecoration(labelText: 'Alamat'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Wajib diisi' : null,
                ),
                TextFormField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Nomor telepon'),
                ),
                TextFormField(
                  controller: hours,
                  decoration: const InputDecoration(labelText: 'Jam operasional'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (save == true) {
      final ref = FirebaseService.database.ref('pharmacies').child(
        id ?? FirebaseService.database.ref('pharmacies').push().key!,
      );
      await ref.set({
        'name': name.text.trim(),
        'address': address.text.trim(),
        'phone': phone.text.trim(),
        'operatingHours': hours.text.trim(),
        'active': true,
        'createdAt': initial?['createdAt'] ?? ServerValue.timestamp,
        'updatedAt': ServerValue.timestamp,
      });
    }
    name.dispose();
    address.dispose();
    phone.dispose();
    hours.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!FirebaseService.isAdmin) {
      return const Scaffold(body: Center(child: Text('Akses khusus admin.')));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar gerai farmasi')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editPharmacy(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah gerai'),
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: FirebaseService.database.ref('pharmacies').onValue,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Gagal memuat daftar gerai.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final value = snapshot.data!.snapshot.value;
          final rows = value is Map ? value.entries.toList() : [];
          if (rows.isEmpty) {
            return const Center(
              child: Text('Belum ada gerai. Tambahkan gerai agar tampil saat pembayaran.'),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final row = rows[index];
              final data = Map<dynamic, dynamic>.from(row.value as Map);
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.storefront_outlined),
                  title: Text('${data['name'] ?? 'Gerai'}'),
                  subtitle: Text(
                    '${data['address'] ?? ''}\n${data['phone'] ?? ''} • ${data['operatingHours'] ?? ''}',
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) async {
                      final ref = FirebaseService.database
                          .ref('pharmacies/${row.key}');
                      if (action == 'edit') {
                        await _editPharmacy(context, id: '${row.key}', initial: data);
                      } else if (action == 'delete') {
                        await ref.remove();
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Ubah')),
                      PopupMenuItem(value: 'delete', child: Text('Hapus')),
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
