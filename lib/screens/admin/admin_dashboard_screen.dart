import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../core/theme/app_theme.dart';
import '../../core/routes/app_routes.dart';
import '../../services/firebase_service.dart';
import '../../models/submission_model.dart';
import '../../widgets/submission_card.dart';
import '../../widgets/app_icon_button.dart';
import '../../widgets/notification_modal.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Dashboard Admin',
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        titleSpacing: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.primaryRed,
        elevation: 0,
        actions: [
          // Icon-only quick access to Pharmacy Queue management
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: AppIconButton(
              icon: Icons.local_pharmacy_rounded,
              size: 40,
              iconSize: 20,
              backgroundColor: AppTheme.primaryRed.withOpacity(0.1),
              iconColor: AppTheme.primaryRed,
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.adminPharmacyQueue);
              },
              tooltip: 'Kelola Antrian Farmasi',
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                AppIconButton(
                  icon: Icons.notifications_outlined,
                  size: 40,
                  iconSize: 22,
                  backgroundColor: Colors.grey.shade100,
                  iconColor: AppTheme.textDark,
                  onPressed: () =>
                      showNotificationModal(context, role: 'admin'),
                  tooltip: 'Notifikasi Admin',
                ),
                StreamBuilder<DatabaseEvent>(
                  stream: FirebaseService.database.ref('admin_notifications').onValue,
                  builder: (context, snapshot) {
                    final raw = snapshot.data?.snapshot.value;
                    var unread = 0;
                    if (raw is Map) {
                      for (final owner in raw.values) {
                        if (owner is Map) {
                          unread += owner.values.where((item) => item is Map && item['isRead'] != true).length;
                        }
                      }
                    }
                    if (unread == 0) return const SizedBox.shrink();
                    return Positioned(
                      top: 2,
                      right: 2,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: AppTheme.primaryRed, shape: BoxShape.circle),
                        child: Text('$unread', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: _selectedIndex == 0
          ? _buildDashboardContent()
          : _buildOtherContent(),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: AppTheme.primaryRed),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.admin_panel_settings,
                  color: Colors.white,
                  size: 48,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Admin MediTrack',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Panel Pengelolaan Layanan',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard_rounded),
            title: const Text('Dashboard'),
            selected: _selectedIndex == 0,
            onTap: () {
              setState(() {
                _selectedIndex = 0;
              });
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.medication_outlined,
              color: AppTheme.primaryRed,
            ),
            title: const Text('Katalog Obat'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.adminMedicines);
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.medical_services_outlined,
              color: AppTheme.primaryRed,
            ),
            title: const Text('Konsultasi Dokter'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.adminConsultations);
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.upload_file_outlined,
              color: AppTheme.primaryRed,
            ),
            title: const Text('Resep diunggah'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.adminPrescriptions);
            },
          ),
          // Core new route in Admin drawer: Pharmacy Queue Management
          ListTile(
            leading: const Icon(
              Icons.local_pharmacy_rounded,
              color: AppTheme.primaryRed,
            ),
            title: const Text('Antrian Farmasi (Masuk)'),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.primaryRed,
                borderRadius: BorderRadius.circular(12),
              ),
              child: StreamBuilder<DatabaseEvent>(
                stream: FirebaseService.database.ref('pharmacy_queue').onValue,
                builder: (context, snapshot) {
                  final value = snapshot.data?.snapshot.value;
                  final count = value is Map ? value.length : 0;
                  return Text(
                    '$count',
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                  );
                },
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.adminPharmacyQueue);
            },
          ),
          ListTile(
            leading: const Icon(Icons.list_alt_rounded),
            title: const Text('Pengajuan Resep'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.adminSubmissionList);
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings_rounded),
            title: const Text('Pengaturan'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.adminSettings);
            },
          ),
          ListTile(
            leading: const Icon(Icons.person_rounded),
            title: const Text('Profil'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.adminProfile);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(
              Icons.logout_rounded,
              color: AppTheme.statusRed,
            ),
            title: const Text(
              'Keluar',
              style: TextStyle(color: AppTheme.statusRed),
            ),
            onTap: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.login,
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardContent() {
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseService.database.ref('consultations').onValue,
      builder: (context, consultSnapshot) {
        if (consultSnapshot.hasError) {
          return Center(child: Text('Gagal memuat konsultasi: ${consultSnapshot.error}'));
        }
        if (!consultSnapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final consultValue = consultSnapshot.data!.snapshot.value;
        final consultRows = consultValue is Map ? consultValue.entries.toList() : [];
        final consultations = consultRows
            .map((row) => Map<dynamic, dynamic>.from(row.value as Map))
            .toList();
        return StreamBuilder<DatabaseEvent>(
          stream: FirebaseService.database.ref('uploaded_prescriptions').onValue,
          builder: (context, prescriptionSnapshot) {
            if (prescriptionSnapshot.hasError) {
              return Center(child: Text('Gagal memuat resep: ${prescriptionSnapshot.error}'));
            }
            if (!prescriptionSnapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final prescriptionValue = prescriptionSnapshot.data!.snapshot.value;
            final prescriptionRows = prescriptionValue is Map
                ? prescriptionValue.entries.toList()
                : [];
            final submissions = prescriptionRows.reversed.map((row) {
              return SubmissionModel.fromDatabase(
                '${row.key}',
                Map<dynamic, dynamic>.from(row.value as Map),
              );
            }).toList();
            return StreamBuilder<DatabaseEvent>(
              stream: FirebaseService.database.ref('pharmacy_queue').onValue,
              builder: (context, queueSnapshot) {
                if (queueSnapshot.hasError) {
                  return Center(child: Text('Gagal memuat antrean: ${queueSnapshot.error}'));
                }
                if (!queueSnapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final queueValue = queueSnapshot.data!.snapshot.value;
                final queueRows = queueValue is Map ? queueValue.values : const [];
                final queues = queueRows
                    .whereType<Map>()
                    .map((row) => Map<dynamic, dynamic>.from(row))
                    .toList();
                final waiting = consultations.where((item) =>
                    item['statusPembayaran'] == 'menunggu_verifikasi' ||
                    item['statusPembayaran'] == 'belum_bayar').length;
                final waitingQueue = queues.where((item) => item['status'] == 'Menunggu').length;
                final readyQueue = queues.where((item) => item['status'] == 'Siap diambil').length;
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPharmacyQueueManagementBanner(waitingQueue, readyQueue, queues.length),
                      const SizedBox(height: 18),
                      _buildStatsGrid(
                        total: consultations.length,
                        waiting: waiting,
                        approved: consultations.where((item) => item['statusPembayaran'] == 'lunas').length,
                        queueCount: queues.length,
                      ),
                      const SizedBox(height: 24),
                      const Text('Konsultasi terbaru', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      ...consultations.reversed.take(3).map((item) => Card(
                        child: ListTile(
                          leading: const Icon(Icons.medical_services_outlined),
                          title: Text('${item['userName'] ?? 'User belum diketahui'}'),
                          subtitle: Text('${item['doctorName'] ?? '-'} • ${item['statusPembayaran'] ?? '-'} • Antrean ${item['nomorAntrian'] ?? '-'}'),
                          onTap: () => Navigator.pushNamed(context, AppRoutes.adminConsultations),
                        ),
                      )),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Pengajuan resep terbaru', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                          AppIconButton(
                            icon: Icons.arrow_forward_rounded,
                            size: 36,
                            iconSize: 18,
                            backgroundColor: AppTheme.primaryRed.withOpacity(0.1),
                            iconColor: AppTheme.primaryRed,
                            onPressed: () => Navigator.pushNamed(context, AppRoutes.adminPrescriptions),
                            tooltip: 'Lihat semua resep',
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...submissions.take(3).map((submission) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SubmissionCard(
                          submission: submission,
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.adminSubmissionDetail,
                            arguments: submission,
                          ),
                        ),
                      )),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildPharmacyQueueManagementBanner(
    int waitingCount,
    int readyCount,
    int totalCount,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.indigo.shade800, Colors.indigo.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withOpacity(0.3),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.local_pharmacy_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Antrian Farmasi Masuk',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Kelola status penyiapan obat & notifikasi pasien',
                      style: TextStyle(fontSize: 11, color: Colors.white70),
                    ),
                  ],
                ),
              ),
              // STRICT RULE: All action buttons use LOGO/ICON ONLY
              AppIconButton(
                icon: Icons.arrow_forward_rounded,
                size: 44,
                iconSize: 22,
                backgroundColor: Colors.white,
                iconColor: Colors.indigo.shade800,
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.adminPharmacyQueue);
                },
                tooltip: 'Buka Antrian Farmasi',
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildQueuePill(
                'Menunggu',
                '$waitingCount',
                const Color(0xFFFBBF24),
              ),
              _buildQueuePill(
                'Sudah Siap',
                '$readyCount',
                const Color(0xFF34D399),
              ),
              _buildQueuePill(
                'Total Antrian',
                '$totalCount',
                Colors.white,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQueuePill(String title, String count, Color color) {
    return Column(
      children: [
        Text(
          count,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          title,
          style: const TextStyle(fontSize: 11, color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildStatsGrid({
    required int total,
    required int waiting,
    required int approved,
    required int queueCount,
  }) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.25,
      children: [
        _buildStatCard(
          'Total Konsultasi',
          '$total',
          Icons.today_rounded,
          AppTheme.primaryRed,
        ),
        _buildStatCard(
          'Menunggu Pembayaran',
          '$waiting',
          Icons.pending_actions_rounded,
          AppTheme.statusYellow,
        ),
        _buildStatCard(
          'Pembayaran Lunas',
          '$approved',
          Icons.check_circle_rounded,
          AppTheme.statusGreen,
        ),
        _buildStatCard(
          'Antrian Farmasi',
          '$queueCount',
          Icons.local_pharmacy_rounded,
          Colors.indigo,
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.textLight,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOtherContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pengaturan & Konfigurasi Sistem',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.notifications_active_rounded,
                    color: AppTheme.primaryRed,
                  ),
                  title: const Text('Notifikasi Antrian Otomatis'),
                  subtitle: const Text(
                    'Kirim pesan otomatis saat resep siap diambil',
                  ),
                  trailing: Switch(
                    value: true,
                    onChanged: (v) {},
                    activeColor: AppTheme.primaryRed,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.storefront_rounded,
                    color: Colors.indigo,
                  ),
                  title: const Text('Gerai Farmasi Rekanan'),
                  subtitle: const Text(
                    'Daftar gerai apotek aktif penerima resep',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.pushNamed(context, AppRoutes.adminPharmacies);
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.security_rounded,
                    color: AppTheme.statusGreen,
                  ),
                  title: const Text('Keamanan & Autentikasi'),
                  subtitle: const Text(
                    'Validasi ganda bukti pembayaran invoice',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
