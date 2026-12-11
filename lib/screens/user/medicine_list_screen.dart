import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../core/routes/app_routes.dart';
import '../../models/medicine_model.dart';
import '../../services/firebase_service.dart';
import '../../widgets/medicine_card.dart';

class MedicineListScreen extends StatefulWidget {
  final bool showAppBar;
  const MedicineListScreen({super.key, this.showAppBar = true});

  @override
  State<MedicineListScreen> createState() => _MedicineListScreenState();
}

class _MedicineListScreenState extends State<MedicineListScreen> {
  String _filter = 'Semua';
  String _searchQuery = '';

  static const Color _primaryPinkRed = Color(0xFFE52557);
  static const Color _darkText = Color(0xFF1E293B);
  static const Color _greySub = Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Top-right soft pink organic background blob
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE4EC).withOpacity(0.55),
                shape: BoxShape.circle,
              ),
            ),
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 12),
                _buildSearchBar(),
                const SizedBox(height: 14),
                _buildFilterChips(),
                const SizedBox(height: 12),
                Expanded(child: _buildMedicineList()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: const [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Obat Saya',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: _primaryPinkRed,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Kelola dan pantau obat secara rutin',
                  style: TextStyle(fontSize: 12, color: _greySub),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.search_rounded,
              color: Color(0xFF94A3B8),
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val;
                  });
                },
                style: const TextStyle(fontSize: 13.5, color: _darkText),
                decoration: const InputDecoration(
                  hintText: 'Cari obat...',
                  hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          _buildPillChip('Semua'),
          const SizedBox(width: 10),
          _buildPillChip('Aktif'),
          const SizedBox(width: 10),
          _buildPillChip('Tidak Aktif'),
        ],
      ),
    );
  }

  Widget _buildPillChip(String label) {
    final bool isSelected = _filter == label;

    return InkWell(
      onTap: () => setState(() => _filter = label),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7.5),
        decoration: BoxDecoration(
          color: isSelected ? _primaryPinkRed : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? _primaryPinkRed : const Color(0xFFE2E8F0),
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected) ...[
              const Icon(Icons.check_rounded, color: Colors.white, size: 15),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? Colors.white : _darkText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicineList() {
    final uid = FirebaseService.auth.currentUser!.uid;
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseService.database.ref('users/$uid/medicines').onValue,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Gagal memuat data obat.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final value = snapshot.data!.snapshot.value;
        final rows = value is Map
            ? value.entries.cast<MapEntry<dynamic, dynamic>>().toList()
            : const <MapEntry<dynamic, dynamic>>[];
        final medicines = rows
            .map((row) {
              final data = Map<dynamic, dynamic>.from(row.value as Map);
              final List<dynamic> times = data['jamMinum'] is List
                  ? data['jamMinum'] as List<dynamic>
                  : const [];
              return MedicineModel(
                id: '${row.key}',
                resepId: data['resepId']?.toString(),
                userId: uid,
                namaObat: '${data['namaObat'] ?? ''}',
                isRacikan: data['isRacikan'] == true,
                dosis: '${data['dosis'] ?? ''}',
                jumlah: '${data['jumlah'] ?? ''}',
                frekuensiPerHari:
                    (data['frekuensiPerHari'] as num?)?.toInt() ?? 0,
                jamMinum: times.map((time) => '$time').toList(),
                tanggalMulai: '${data['tanggalMulai'] ?? ''}',
                tanggalSelesai: '${data['tanggalSelesai'] ?? ''}',
                tanggalKadaluwarsa: '${data['tanggalKadaluwarsa'] ?? ''}',
                detail: '${data['detail'] ?? ''}',
                kegunaan: '${data['kegunaan'] ?? data['detail'] ?? ''}',
                aturanMinum:
                    '${data['aturanMinum'] ?? data['detail'] ?? data['catatan'] ?? ''}',
                harga: (data['harga'] as num?)?.toDouble() ?? 0,
                isActive: data['isActive'] != false,
              );
            })
            .where((med) {
              final matchesFilter =
                  _filter == 'Semua' ||
                  (_filter == 'Aktif' && med.isActive) ||
                  (_filter == 'Tidak Aktif' && !med.isActive);
              final matchesSearch =
                  _searchQuery.isEmpty ||
                  med.name.toLowerCase().contains(_searchQuery.toLowerCase());
              return matchesFilter && matchesSearch;
            })
            .toList();

        if (medicines.isEmpty) {
          return Center(
            child: Text(
              _searchQuery.isEmpty
                  ? 'Belum ada obat. Obat akan muncul setelah resep diproses.'
                  : 'Tidak ada obat yang cocok.',
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
          itemCount: medicines.length,
          itemBuilder: (context, index) {
            final medicine = medicines[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: MedicineCard(
                medicine: medicine,
                showHighlight: index == 0,
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.medicineDetail,
                  arguments: medicine,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
