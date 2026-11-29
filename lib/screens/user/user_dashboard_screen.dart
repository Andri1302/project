import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../services/pharmacy_queue_service.dart';
import '../../widgets/notification_modal.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../services/firebase_service.dart';
// Embedded views for persistent bottom navigation
import 'medicine_list_screen.dart';
import 'medicine_calendar_screen.dart';
import 'submission_history_screen.dart';
import 'profile_screen.dart';

class UserDashboardScreen extends StatefulWidget {
  final int initialIndex;
  const UserDashboardScreen({super.key, this.initialIndex = 0});

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  late int _currentIndex;
  final PharmacyQueueService _pharmacyService = PharmacyQueueService();

  static const Color _primaryPinkRed = Color(0xFFE52557);
  static const Color _warmOrange = Color(0xFFDE781E);
  static const Color _darkText = Color(0xFF1E293B);
  static const Color _greySub = Color(0xFF64748B);

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pharmacyService.addListener(_onQueueChanged);
  }

  void _onQueueChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _pharmacyService.removeListener(_onQueueChanged);
    super.dispose();
  }

  String _getAppBarTitle() {
    switch (_currentIndex) {
      case 0:
        return AppConstants.appName;
      case 1:
        return 'Obat Saya';
      case 2:
        return 'Kalender & Jadwal Obat';
      case 3:
        return 'Riwayat Pengajuan';
      case 4:
        return 'Profil Pengguna';
      default:
        return AppConstants.appName;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _currentIndex == 0
          ? AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              automaticallyImplyLeading: false,
              titleSpacing: 20,
              title: const Text(
                'MediTrack',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: _primaryPinkRed,
                ),
              ),
              actions: [
                // Notification bell icon with unread badge
                InkWell(
                  onTap: () => showNotificationModal(context, role: 'user'),
                  borderRadius: BorderRadius.circular(10),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        margin: const EdgeInsets.only(right: 18),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: const Icon(
                          Icons.notifications_none_rounded,
                          color: _darkText,
                          size: 20,
                        ),
                      ),
                      StreamBuilder<DatabaseEvent>(
                        stream: FirebaseService.database
                            .ref('users/${FirebaseService.auth.currentUser!.uid}/notifications')
                            .onValue,
                        builder: (context, snapshot) {
                          final value = snapshot.data?.snapshot.value;
                          final unread = value is Map
                              ? value.values.where((item) => item is Map && item['isRead'] != true).length
                              : 0;
                          if (unread == 0) return const SizedBox.shrink();
                          return Positioned(
                            top: -2,
                            right: 14,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(color: _primaryPinkRed, shape: BoxShape.circle),
                              child: Text('$unread', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            )
          : (_currentIndex == 1 || _currentIndex == 2 || _currentIndex == 3
                ? null
                : AppBar(
                    title: Text(
                      _getAppBarTitle(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    backgroundColor: Colors.white,
                    foregroundColor: _primaryPinkRed,
                    elevation: 0,
                    automaticallyImplyLeading: false,
                  )),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildHomeContent(),
          const MedicineListScreen(showAppBar: false),
          const MedicineCalendarScreen(showAppBar: false),
          const SubmissionHistoryScreen(showAppBar: false),
          const ProfileScreen(showAppBar: false),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildHomeContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildGreeting(),
          const SizedBox(height: 18),

          // Card 1: Konsultasi Dokter Selesai
          _buildPostConsultationCard(),
          const SizedBox(height: 16),

          _buildLatestConsultationCard(),
          _buildLatestPrescriptionCard(),

          _buildRealtimeQueueCard(),

          // Section 1: Pengingat
          const Text(
            'Pengingat Minum Obat',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 12),
          _buildReminderBanner(),
          const SizedBox(height: 22),

          // Section 2: Jadwal Obat Hari Ini
          _buildSectionHeader(
            'Jadwal Obat Hari Ini',
            onTap: () => setState(() => _currentIndex = 1),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text(
              'Belum ada jadwal obat. Jadwal akan muncul setelah obat ditambahkan untuk akun ini.',
              style: TextStyle(fontSize: 12, color: _greySub),
            ),
          ),
          const SizedBox(height: 18),

          // Disclaimer box
          _buildDisclaimer(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildRealtimeQueueCard() {
    final uid = FirebaseService.auth.currentUser!.uid;
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseService.database
          .ref('pharmacy_queue')
          .orderByChild('userId')
          .equalTo(uid)
          .onValue,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.snapshot.value is! Map) {
          return const SizedBox.shrink();
        }
        final entries = (snapshot.data!.snapshot.value as Map).entries.toList();
        final rows = entries
            .map((entry) => Map<dynamic, dynamic>.from(entry.value as Map))
            .where((item) => item['status'] != 'Selesai')
            .toList()
          ..sort((a, b) =>
              ((b['createdAt'] as num?)?.toInt() ?? 0)
                  .compareTo((a['createdAt'] as num?)?.toInt() ?? 0));
        if (rows.isEmpty) return const SizedBox.shrink();
        final item = rows.first;
        return Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Card(
            child: ListTile(
              leading: const Icon(Icons.local_pharmacy_outlined),
              title: Text('Antrean obat ${item['nomorAntrian'] ?? '-'}'),
              subtitle: Text('Status: ${item['status'] ?? 'Menunggu'}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(context, AppRoutes.pharmacyQueueStatus),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLatestConsultationCard() {
    final uid = FirebaseService.auth.currentUser!.uid;
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseService.database
          .ref('consultations')
          .orderByChild('userId')
          .equalTo(uid)
          .onValue,
      builder: (context, snapshot) {
        final value = snapshot.data?.snapshot.value;
        if (value is! Map || value.isEmpty) return const SizedBox.shrink();
        final rows = value.entries.toList()
          ..sort((a, b) {
            final aData = Map<dynamic, dynamic>.from(a.value as Map);
            final bData = Map<dynamic, dynamic>.from(b.value as Map);
            return ((bData['createdAt'] as num?)?.toInt() ?? 0)
                .compareTo((aData['createdAt'] as num?)?.toInt() ?? 0);
          });
        final item = Map<dynamic, dynamic>.from(rows.first.value as Map);
        return Card(
          child: ListTile(
            leading: const Icon(Icons.medical_services_outlined),
            title: Text('Konsultasi ${item['doctorName'] ?? ''}'),
            subtitle: Text('Pembayaran: ${item['statusPembayaran'] ?? '-'} • Antrean ${item['nomorAntrian'] ?? '-'}'),
            onTap: () => Navigator.pushNamed(context, AppRoutes.consultations),
          ),
        );
      },
    );
  }

  Widget _buildLatestPrescriptionCard() {
    final uid = FirebaseService.auth.currentUser!.uid;
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseService.database
          .ref('uploaded_prescriptions')
          .orderByChild('userId')
          .equalTo(uid)
          .onValue,
      builder: (context, snapshot) {
        final value = snapshot.data?.snapshot.value;
        if (value is! Map || value.isEmpty) return const SizedBox.shrink();
        final rows = value.entries.toList()
          ..sort((a, b) {
            final aData = Map<dynamic, dynamic>.from(a.value as Map);
            final bData = Map<dynamic, dynamic>.from(b.value as Map);
            return ((bData['createdAt'] as num?)?.toInt() ?? 0)
                .compareTo((aData['createdAt'] as num?)?.toInt() ?? 0);
          });
        final item = Map<dynamic, dynamic>.from(rows.first.value as Map);
        return Card(
          child: ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: const Text('Pengajuan resep terbaru'),
            subtitle: Text('Resep: ${item['statusResep'] ?? '-'} • Pembayaran: ${item['statusPembayaran'] ?? '-'}'),
            onTap: () => setState(() => _currentIndex = 3),
          ),
        );
      },
    );
  }

  Widget _buildGreeting() {
    final userName =
        (FirebaseService.auth.currentUser?.displayName ??
                FirebaseService.auth.currentUser?.email ??
                'Pengguna')
            .split(' ')
            .first;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Custom Avatar matching female user with dark hair and pink collar
        Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: Color(0xFFFFEDF2),
            shape: BoxShape.circle,
          ),
          child: ClipOval(
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Head
                Positioned(
                  top: 10,
                  child: Container(
                    width: 20,
                    height: 22,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFDFD3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                // Hair
                Positioned(
                  top: 6,
                  child: Container(
                    width: 24,
                    height: 14,
                    decoration: const BoxDecoration(
                      color: Color(0xFF1E293B),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                        bottomLeft: Radius.circular(6),
                        bottomRight: Radius.circular(6),
                      ),
                    ),
                  ),
                ),
                // Long hair sides
                Positioned(
                  top: 14,
                  left: 10,
                  child: Container(
                    width: 6,
                    height: 16,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                Positioned(
                  top: 14,
                  right: 10,
                  child: Container(
                    width: 6,
                    height: 16,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                // Pink shirt / collar
                Positioned(
                  bottom: -2,
                  child: Container(
                    width: 28,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: _primaryPinkRed,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, $userName 👋',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: _darkText,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'Semoga hari kamu selalu sehat dan teratur\nminum obat.',
                style: TextStyle(fontSize: 11.5, color: _greySub, height: 1.35),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Card 1: Konsultasi Dokter Selesai
  Widget _buildPostConsultationCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFE4EC), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _primaryPinkRed.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Soft pink rounded square with red/pink prescription icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEDF2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Icon(
                    Icons.description_rounded,
                    color: _primaryPinkRed,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Konsultasi Dokter',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: _darkText,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Lihat konsultasi atau unggah resep Anda.',
                      style: TextStyle(
                        fontSize: 11,
                        color: _greySub,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
              // "Siap Tebus" green pill badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F9EE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Realtime',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF16A34A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Pink-red button
          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.consultations);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryPinkRed,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Buat atau lihat konsultasi',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 6),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Punya resep dokter lain? ',
                style: TextStyle(fontSize: 11.5, color: _greySub),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.uploadDocument);
                },
                child: const Text(
                  'Upload Berkas Resep',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: _primaryPinkRed,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Current user's active pharmacy queue card.
  Widget _buildPharmacyQueueCard(PharmacyQueueItem? activeQueue) {
    if (activeQueue == null) return const SizedBox.shrink();
    final queueNumber = activeQueue.queueNumber;
    final pharmacyName =
        '${activeQueue.pharmacyName} (${activeQueue.paymentStatus})';
    final queueStatus = activeQueue.status;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFEE8D6), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _warmOrange.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Soft orange rounded square with hourglass icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Icon(
                    Icons.hourglass_empty_rounded,
                    color: _warmOrange,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Antrian Farmasi: $queueNumber',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: _darkText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pharmacyName,
                      style: const TextStyle(
                        fontSize: 11,
                        color: _greySub,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
              // "Menunggu" orange pill badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1DC),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  queueStatus,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _warmOrange,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Orange button
          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.pharmacyQueueStatus);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _warmOrange,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.qr_code_2_rounded, size: 18, color: Colors.white),
                  SizedBox(width: 6),
                  Text(
                    'Pantau Status Antrian',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 6),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, {VoidCallback? onTap}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: _darkText,
          ),
        ),
        GestureDetector(
          onTap: onTap,
          child: const Text(
            'Lihat Semua',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _primaryPinkRed,
            ),
          ),
        ),
      ],
    );
  }

  /// Jadwal Obat Hari Ini Card (under Riwayat & Pengingat)
  Widget _buildCalendarScheduleCard() {
    return InkWell(
      onTap: () => setState(() => _currentIndex = 2),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFFFEDF2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: _primaryPinkRed,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Jadwal Obat Hari Ini',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _darkText,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    '2 obat • 07:00 & 19:00',
                    style: TextStyle(fontSize: 11, color: _greySub),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: _primaryPinkRed,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  /// Pink Banner: Minum obat tepat waktu
  Widget _buildReminderBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEEF3),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          // Capsule Pill Icon in circle
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(
                Icons.medication_rounded,
                color: _primaryPinkRed,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Minum obat tepat waktu',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _darkText,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Jaga kesehatan, jaga masa depan',
                  style: TextStyle(fontSize: 11, color: _greySub),
                ),
              ],
            ),
          ),
          // Heart with heartbeat ECG pulse illustration - removed
        ],
      ),
    );
  }

  /// Carousel Dots
  Widget _buildCarouselDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 16,
          height: 3.5,
          decoration: BoxDecoration(
            color: const Color(0xFFF472B6),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Container(
          width: 4,
          height: 4,
          decoration: const BoxDecoration(
            color: Color(0xFFF8D2DD),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Container(
          width: 4,
          height: 4,
          decoration: const BoxDecoration(
            color: Color(0xFFF8D2DD),
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }

  /// Medicine Item Card
  Widget _buildMedicineCard({
    required String name,
    required String dosage,
    required String time,
    required String status,
  }) {
    final isTaken = status == 'Sudah Diminum';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFFFEDF2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Icon(
                Icons.medical_services_rounded,
                color: _primaryPinkRed,
                size: 19,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: _darkText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$dosage • $time',
                  style: const TextStyle(fontSize: 11.5, color: _greySub),
                ),
              ],
            ),
          ),
          // Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isTaken
                  ? const Color(0xFFE6F9EE)
                  : const Color(0xFFFFF3DB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isTaken ? const Color(0xFF16A34A) : _warmOrange,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Bottom Disclaimer Note
  Widget _buildDisclaimer() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFEE8D6)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: _warmOrange, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'MediTrack hanya membantu administrasi resep, pencatatan obat, dan pengingat waktu minum obat. Aplikasi ini bukan pengganti diagnosis, konsultasi, atau saran medis dari tenaga kesehatan.',
              style: TextStyle(
                fontSize: 10.5,
                color: Color(0xFF9A3412),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Bottom Navigation matching the 5 items and active red indicator
  Widget _buildBottomNavigation() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1.2)),
      ),
      padding: const EdgeInsets.only(top: 8, bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(0, Icons.home_outlined, Icons.home_rounded, 'Beranda'),
          _buildNavItem(
            1,
            Icons.healing_outlined,
            Icons.add_box_rounded,
            'Obat',
          ),
          _buildNavItem(
            2,
            Icons.calendar_today_outlined,
            Icons.calendar_today_rounded,
            'Kalender',
          ),
          _buildNavItem(
            3,
            Icons.history_rounded,
            Icons.history_rounded,
            'Riwayat',
          ),
          _buildNavItem(
            4,
            Icons.person_outline_rounded,
            Icons.person_rounded,
            'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData unselectedIcon,
    IconData selectedIcon,
    String label,
  ) {
    final bool isSelected = _currentIndex == index;
    final Color color = isSelected ? _primaryPinkRed : const Color(0xFF64748B);

    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isSelected ? selectedIcon : unselectedIcon,
            size: 22,
            color: color,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: color,
            ),
          ),
          const SizedBox(height: 3),
          if (isSelected)
            Container(
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                color: _primaryPinkRed,
                shape: BoxShape.circle,
              ),
            )
          else
            const SizedBox(height: 4),
        ],
      ),
    );
  }
}
