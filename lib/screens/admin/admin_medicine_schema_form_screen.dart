import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/medicine_catalog.dart';
import '../../services/pharmacy_queue_service.dart';
import '../../services/healthcare_repository.dart';
import '../../widgets/app_icon_button.dart';

class AdminMedicineSchemaFormScreen extends StatefulWidget {
  final String resepId;
  final String userId;
  final String? patientName;
  final List<PharmacyMedicineItem>? initialMedicines;

  const AdminMedicineSchemaFormScreen({
    super.key,
    required this.resepId,
    required this.userId,
    this.patientName,
    this.initialMedicines,
  });

  @override
  State<AdminMedicineSchemaFormScreen> createState() =>
      _AdminMedicineSchemaFormScreenState();
}

class _AdminMedicineSchemaFormScreenState
    extends State<AdminMedicineSchemaFormScreen> {
  late List<_MedicineEntryData> _entries;

  @override
  void initState() {
    super.initState();
    _entries = [];
    if (widget.initialMedicines != null &&
        widget.initialMedicines!.isNotEmpty) {
      for (final med in widget.initialMedicines!) {
        _entries.add(_MedicineEntryData.fromItem(med));
      }
    } else {
      // Default with first entry
      _entries.add(_MedicineEntryData.empty());
    }
  }

  void _addNewEntry() {
    setState(() {
      _entries.add(_MedicineEntryData.empty());
    });
  }

  void _removeEntry(int index) {
    if (_entries.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Minimal harus ada 1 item obat dalam resep.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() {
      _entries.removeAt(index);
    });
  }

  Future<void> _saveAll() async {
    // Validate
    for (int i = 0; i < _entries.length; i++) {
      final entry = _entries[i];
      final start = DateTime.tryParse(entry.tanggalMulai);
      final end = DateTime.tryParse(entry.tanggalSelesai);
      final expiry = DateTime.tryParse(entry.tanggalKadaluwarsa);
      final missingDetails = entry.namaObatController.text.trim().isEmpty ||
          entry.dosisController.text.trim().isEmpty ||
          entry.kegunaanController.text.trim().isEmpty ||
          entry.detailController.text.trim().isEmpty ||
          entry.frekuensiPerHari < 1 ||
          entry.jamMinum.length != entry.frekuensiPerHari ||
          start == null ||
          end == null ||
          expiry == null ||
          end.isBefore(start);
      if (missingDetails) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Lengkapi nama, dosis, kegunaan, aturan minum, frekuensi dan jam minum, serta tanggal mulai, selesai, dan kedaluwarsa pada obat #${i + 1}.',
            ),
            backgroundColor: AppTheme.statusRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
    }

    final List<PharmacyMedicineItem> finalMedicines = _entries.map((e) {
      return PharmacyMedicineItem(
        resepId: widget.resepId,
        userId: widget.userId,
        namaObat: e.namaObatController.text.trim(),
        isRacikan: e.isRacikan,
        dosis: e.dosisController.text.trim(),
        jumlah: e.jumlahController.text.trim().isEmpty
            ? '10 Tablet'
            : e.jumlahController.text.trim(),
        frekuensiPerHari: e.frekuensiPerHari,
        jamMinum: e.jamMinum,
        tanggalMulai: e.tanggalMulai,
        tanggalSelesai: e.tanggalSelesai,
        tanggalKadaluwarsa: e.tanggalKadaluwarsa,
        kegunaan: e.kegunaanController.text.trim(),
        detail: e.detailController.text.trim(),
        harga: double.tryParse(e.hargaController.text.trim()) ?? 0.0,
      );
    }).toList();

    try {
      await HealthcareRepository().saveUserMedicines(
        userId: widget.userId,
        prescriptionId: widget.resepId,
        medicines: finalMedicines
            .map(
              (medicine) => {
                'namaObat': medicine.namaObat,
                'isRacikan': medicine.isRacikan,
                'dosis': medicine.dosis,
                'jumlah': medicine.jumlah,
                'frekuensiPerHari': medicine.frekuensiPerHari,
                'jamMinum': medicine.jamMinum,
                'tanggalMulai': medicine.tanggalMulai,
                'tanggalSelesai': medicine.tanggalSelesai,
                'tanggalKadaluwarsa': medicine.tanggalKadaluwarsa,
                'kegunaan': medicine.kegunaan,
                'aturanMinum': medicine.detail,
                'detail': medicine.detail,
                'harga': medicine.harga,
              },
            )
            .toList(),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan obat ke Firebase: $error')),
        );
      }
      return;
    }

    if (!mounted) return;
    Navigator.pop(context, true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Skema ${finalMedicines.length} obat untuk Resep #${widget.resepId} berhasil disimpan!',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.statusGreen,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Input Skema Obat Pasien',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          overflow: TextOverflow.ellipsis,
        ),
        titleSpacing: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.primaryRed,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: AppIconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            size: 40,
            iconSize: 18,
            backgroundColor: Colors.grey.shade100,
            iconColor: AppTheme.textDark,
            onPressed: () => Navigator.pop(context),
            tooltip: 'Kembali',
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              icon: const Icon(Icons.save_rounded, size: 18),
              label: const Text(
                'Simpan',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: AppTheme.statusGreen,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: _saveAll,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Card: Auto-filled resepId and userId
            _buildAutoFilledHeaderCard(),
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daftar Skema Obat',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                  label: const Text(
                    'Tambah Obat',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.primaryRed,
                  ),
                  onPressed: _addNewEntry,
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Medicine Entry Cards
            for (int i = 0; i < _entries.length; i++)
              _buildMedicineEntryCard(i, _entries[i]),

            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save_rounded, size: 20),
                label: const Text(
                  'Simpan Seluruh Skema Obat',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.statusGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _saveAll,
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildAutoFilledHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.lock_rounded,
                  size: 18,
                  color: Colors.blue.shade700,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Parameter Terisi Otomatis (Sistem)',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'resepId (Otomatis)',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.resepId,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryRed,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'userId (Otomatis)',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.userId,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (widget.patientName != null) ...[
            const SizedBox(height: 8),
            Text(
              'Pasien: ${widget.patientName} • Pembayaran: Terverifikasi Lunas',
              style: TextStyle(
                fontSize: 11.5,
                color: Colors.green.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMedicineEntryCard(int index, _MedicineEntryData entry) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header of item
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryRed.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Obat #${index + 1}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryRed,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.red,
                ),
                tooltip: 'Hapus Item Obat',
                onPressed: () => _removeEntry(index),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 1. namaObat with Auto-suggest from 107 Catalog items
          const Text(
            'namaObat (Pilih dari 107 Katalog atau Ketik)',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 6),
          Autocomplete<CatalogMedicine>(
            initialValue: TextEditingValue(text: entry.namaObatController.text),
            displayStringForOption: (item) => item.namaObat,
            optionsBuilder: (textEditingValue) {
              if (textEditingValue.text.isEmpty) {
                return MedicineCatalog.items.take(8);
              }
              return MedicineCatalog.items.where(
                (item) => item.namaObat.toLowerCase().contains(
                  textEditingValue.text.toLowerCase(),
                ),
              );
            },
            onSelected: (selection) {
              setState(() {
                entry.namaObatController.text = selection.namaObat;
                entry.dosisController.text = selection.dosis;
                entry.detailController.text = selection.detail;
                entry.hargaController.text = selection.harga.toStringAsFixed(0);
              });
            },
            fieldViewBuilder:
                (context, controller, focusNode, onFieldSubmitted) {
                  // Sync text controller
                  entry.namaObatController = controller;
                  return TextField(
                    controller: controller,
                    focusNode: focusNode,
                    decoration: InputDecoration(
                      hintText: 'Cari atau ketik nama obat...',
                      isDense: true,
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                },
          ),
          const SizedBox(height: 14),

          // 2. isRacikan (Toggle switch)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'isRacikan (Obat Racikan)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      entry.isRacikan
                          ? 'Ya (Racikan Farmasi)'
                          : 'Tidak (Obat Paten)',
                      style: TextStyle(
                        fontSize: 11,
                        color: entry.isRacikan
                            ? Colors.orange.shade800
                            : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                Switch(
                  value: entry.isRacikan,
                  activeColor: AppTheme.primaryRed,
                  onChanged: (val) {
                    setState(() {
                      entry.isRacikan = val;
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 3. dosis & jumlah
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'dosis',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: entry.dosisController,
                      decoration: InputDecoration(
                        hintText: 'Contoh: 3x1 tablet',
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'jumlah',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: entry.jumlahController,
                      decoration: InputDecoration(
                        hintText: '10 Tablet',
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 4. frekuensiPerHari & jamMinum
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'frekuensiPerHari',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<int>(
                      value: entry.frekuensiPerHari,
                      decoration: InputDecoration(
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(value: 1, child: Text('1x Sehari')),
                        DropdownMenuItem(value: 2, child: Text('2x Sehari')),
                        DropdownMenuItem(value: 3, child: Text('3x Sehari')),
                        DropdownMenuItem(value: 4, child: Text('4x Sehari')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            entry.frekuensiPerHari = val;
                            if (val == 1) entry.jamMinum = ['08:00'];
                            if (val == 2) entry.jamMinum = ['08:00', '20:00'];
                            if (val == 3)
                              entry.jamMinum = ['07:00', '13:00', '19:00'];
                            if (val == 4)
                              entry.jamMinum = [
                                '06:00',
                                '12:00',
                                '18:00',
                                '22:00',
                              ];
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'harga (Rp)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: entry.hargaController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: '0',
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // jamMinum chips
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'jamMinum (Jadwal Pengingat Pasien)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF475569),
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: entry.jamMinum.map((time) {
                  return Chip(
                    label: Text(
                      time,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    backgroundColor: const Color(0xFFFFEDF2),
                    labelStyle: const TextStyle(color: AppTheme.primaryRed),
                    avatar: const Icon(
                      Icons.access_time_rounded,
                      size: 16,
                      color: AppTheme.primaryRed,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 5. tanggalMulai, tanggalSelesai, tanggalKadaluwarsa
          const Text(
            'Periode Pengobatan & Masa Berlaku',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _buildDatePickerField(
                  label: 'tanggalMulai',
                  value: entry.tanggalMulai,
                  onPick: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2025),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) {
                      setState(() {
                        entry.tanggalMulai =
                            "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                      });
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildDatePickerField(
                  label: 'tanggalSelesai',
                  value: entry.tanggalSelesai,
                  onPick: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().add(const Duration(days: 7)),
                      firstDate: DateTime(2025),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) {
                      setState(() {
                        entry.tanggalSelesai =
                            "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                      });
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildDatePickerField(
                  label: 'tanggalKadaluwarsa',
                  value: entry.tanggalKadaluwarsa,
                  onPick: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime(2028, 12, 31),
                      firstDate: DateTime(2025),
                      lastDate: DateTime(2040),
                    );
                    if (picked != null) {
                      setState(() {
                        entry.tanggalKadaluwarsa =
                            "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                      });
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 6. Kegunaan and aturan pakai
          const Text(
            'Kegunaan obat',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: entry.kegunaanController,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'Contoh: Membantu meredakan nyeri atau demam',
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Aturan minum',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: entry.detailController,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'Masukkan aturan sesuai resep dokter',
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePickerField({
    required String label,
    required String value,
    required VoidCallback onPick,
  }) {
    return InkWell(
      onTap: onPick,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 12,
                  color: AppTheme.primaryRed,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MedicineEntryData {
  late TextEditingController namaObatController;
  late TextEditingController dosisController;
  late TextEditingController jumlahController;
  late TextEditingController detailController;
  late TextEditingController kegunaanController;
  late TextEditingController hargaController;
  bool isRacikan;
  int frekuensiPerHari;
  List<String> jamMinum;
  String tanggalMulai;
  String tanggalSelesai;
  String tanggalKadaluwarsa;

  _MedicineEntryData({
    required this.namaObatController,
    required this.dosisController,
    required this.jumlahController,
    required this.detailController,
    required this.kegunaanController,
    required this.hargaController,
    required this.isRacikan,
    required this.frekuensiPerHari,
    required this.jamMinum,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    required this.tanggalKadaluwarsa,
  });

  factory _MedicineEntryData.empty() {
    return _MedicineEntryData(
      namaObatController: TextEditingController(),
      dosisController: TextEditingController(),
      jumlahController: TextEditingController(),
      detailController: TextEditingController(),
      kegunaanController: TextEditingController(),
      hargaController: TextEditingController(),
      isRacikan: false,
      frekuensiPerHari: 0,
      jamMinum: [],
      tanggalMulai: '',
      tanggalSelesai: '',
      tanggalKadaluwarsa: '',
    );
  }

  factory _MedicineEntryData.fromItem(PharmacyMedicineItem item) {
    return _MedicineEntryData(
      namaObatController: TextEditingController(text: item.namaObat),
      dosisController: TextEditingController(text: item.dosis),
      jumlahController: TextEditingController(text: item.jumlah),
      detailController: TextEditingController(text: item.detail),
      kegunaanController: TextEditingController(text: item.kegunaan),
      hargaController: TextEditingController(
        text: item.harga.toStringAsFixed(0),
      ),
      isRacikan: item.isRacikan,
      frekuensiPerHari: item.frekuensiPerHari,
      jamMinum: List<String>.from(item.jamMinum),
      tanggalMulai: item.tanggalMulai,
      tanggalSelesai: item.tanggalSelesai,
      tanggalKadaluwarsa: item.tanggalKadaluwarsa,
    );
  }
}
