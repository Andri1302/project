import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../services/firebase_service.dart';

class ProfileScreen extends StatefulWidget {
  final bool showAppBar;
  const ProfileScreen({super.key, this.showAppBar = true});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _fields = {
    for (final key in [
      'nama',
      'nomorTelepon',
      'tanggalLahir',
      'jenisKelamin',
      'alamat',
    ])
      key: TextEditingController(),
  };
  bool _saving = false;
  bool _editing = false;
  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final user = FirebaseService.auth.currentUser!;
    if (_fields['nama']!.text.trim().isEmpty ||
        !_fields['nomorTelepon']!.text.trim().contains(RegExp(r'^\d+$'))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Nama wajib diisi dan nomor telepon harus berupa angka.',
          ),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await FirebaseService.database.ref('users/${user.uid}').update({
        for (final entry in _fields.entries) entry.key: entry.value.text.trim(),
      });
      if (mounted) {
        setState(() => _editing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil berhasil diperbarui.')),
        );
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menyimpan profil: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseService.auth.currentUser!;
    final content = StreamBuilder<DatabaseEvent>(
      stream: FirebaseService.database.ref('users/${user.uid}').onValue,
      builder: (context, snapshot) {
        if (snapshot.hasError)
          return const Center(child: Text('Gagal memuat profil.'));
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final value = snapshot.data!.snapshot.value;
        final profile = value is Map
            ? Map<dynamic, dynamic>.from(value)
            : <dynamic, dynamic>{};
        for (final entry in _fields.entries) {
          if (!_editing && entry.value.text != '${profile[entry.key] ?? ''}')
            entry.value.text = '${profile[entry.key] ?? ''}';
        }
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            CircleAvatar(
              radius: 42,
              child: Text(
                (profile['nama'] ?? user.email ?? 'U')
                    .toString()
                    .substring(0, 1)
                    .toUpperCase(),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                '${user.email}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 20),
            for (final entry in _fields.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextField(
                  controller: entry.value,
                  readOnly: !_editing,
                  keyboardType: entry.key == 'nomorTelepon'
                      ? TextInputType.phone
                      : TextInputType.text,
                  decoration: InputDecoration(
                    labelText: entry.key,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
            if (_editing)
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const CircularProgressIndicator()
                    : const Text('Simpan profil'),
              )
            else
              OutlinedButton(
                onPressed: () => setState(() => _editing = true),
                child: const Text('Edit profil'),
              ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                await FirebaseService.auth.signOut();
                if (context.mounted)
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.login,
                    (_) => false,
                  );
              },
              icon: const Icon(Icons.logout),
              label: const Text('Keluar'),
            ),
          ],
        );
      },
    );
    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(title: const Text('Profil pengguna'))
          : null,
      body: content,
    );
  }
}
