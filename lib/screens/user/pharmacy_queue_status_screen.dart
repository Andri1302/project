import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/routes/app_routes.dart';
import '../../services/pharmacy_queue_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_icon_button.dart';

class PharmacyQueueStatusScreen extends StatefulWidget {
  const PharmacyQueueStatusScreen({super.key});

  @override
  State<PharmacyQueueStatusScreen> createState() =>
      _PharmacyQueueStatusScreenState();
}

class _PharmacyQueueStatusScreenState extends State<PharmacyQueueStatusScreen>
    with SingleTickerProviderStateMixin {
  final PharmacyQueueService _service = PharmacyQueueService();
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _service.addListener(_onServiceUpdate);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  void _onServiceUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _service.removeListener(_onServiceUpdate);
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeQueue = _service.currentActiveQueue;
    if (activeQueue == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Status Antrian Farmasi')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('Belum ada antrian farmasi untuk akun ini.'),
          ),
        ),
      );
    }
    final isReady =
        activeQueue.status == 'Sudah Siap' ||
        activeQueue.status == 'Siap Diambil';
    final isWaiting = activeQueue.status == 'Menunggu';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Status Antrian Farmasi'),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.primaryRed,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: AppIconButton(
            icon: Icons.home_rounded,
            size: 40,
            iconSize: 20,
            backgroundColor: Colors.grey.shade100,
            iconColor: AppTheme.textDark,
            onPressed: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.userDashboard,
                (route) => false,
              );
            },
            tooltip: 'Ke Beranda',
          ),
        ),
        actions: [
          // Interactive status switcher icon for testing and demoing both states
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: AppIconButton(
              icon: Icons.sync_rounded,
              size: 40,
              iconSize: 20,
              backgroundColor: AppTheme.primaryPink.withOpacity(0.2),
              iconColor: AppTheme.primaryRed,
              onPressed: () {
                _service.toggleActiveUserStatus();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Status diubah menjadi: ${_service.currentActiveQueue?.status}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    duration: const Duration(seconds: 1),
                    backgroundColor: AppTheme.textDark,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              tooltip: 'Ganti Status Simulasi',
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
            child: AppIconButton(
              icon: Icons.refresh_rounded,
              size: 40,
              iconSize: 20,
              backgroundColor: Colors.grey.shade100,
              iconColor: AppTheme.textDark,
              onPressed: () {
                setState(() {});
              },
              tooltip: 'Muat Ulang',
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildNotificationCard(activeQueue, isReady, isWaiting),
            const SizedBox(height: 18),
            _buildQueueNumberCard(activeQueue),
            const SizedBox(height: 18),
            _buildTimelineProgress(activeQueue, isReady, isWaiting),
            const SizedBox(height: 18),
            _buildPharmacyLocationCard(activeQueue),
            const SizedBox(height: 18),
            _buildMedicineSummary(activeQueue),
            const SizedBox(height: 90),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomActionBar(context, activeQueue, isReady),
    );
  }

  Widget _buildNotificationCard(
    PharmacyQueueItem queue,
    bool isReady,
    bool isWaiting,
  ) {
    final statusColor = isReady
        ? AppTheme.statusGreen
        : (isWaiting ? AppTheme.statusYellow : AppTheme.primaryRed);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: statusColor.withOpacity(0.35), width: 1.5),
      ),
      child: Column(
        children: [
          ScaleTransition(
            scale: _pulseAnimation,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.18),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isReady
                    ? Icons.check_circle_rounded
                    : (isWaiting
                          ? Icons.hourglass_top_rounded
                          : Icons.done_all_rounded),
                size: 42,
                color: statusColor,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            isReady
                ? 'Sudah / Siap Diambil'
                : (isWaiting ? 'Menunggu Penyiapan Obat' : 'Pesanan Selesai'),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isReady
                  ? AppTheme.statusGreen
                  : (isWaiting ? const Color(0xFFB45309) : AppTheme.textDark),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            isReady
                ? 'Obat Anda telah selesai disiapkan oleh apoteker. Silakan kunjungi ${queue.pharmacyName} dan tunjukkan Barcode/QR Code untuk mengambil obat.'
                : 'Resep obat Anda telah dikonfirmasi dan sedang diracik oleh tim farmasi. Mohon menunggu notifikasi penyiapan.',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade700,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQueueNumberCard(PharmacyQueueItem queue) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nomor Antrian Farmasi',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textLight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    queue.queueNumber,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                      color: AppTheme.primaryRed,
                    ),
                  ),
                  Text(
                    'ID Transaksi: ${queue.invoiceNumber}',
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'monospace',
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    color: AppTheme.statusGreen,
                    size: 24,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    queue.paymentStatus,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.statusGreen,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineProgress(
    PharmacyQueueItem queue,
    bool isReady,
    bool isWaiting,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Alur Proses Farmasi',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 18),
            _buildTimelineItem(
              title: 'Pembayaran Dikonfirmasi',
              subtitle: '${queue.paymentMethod} • ${queue.paymentTime}',
              isDone: true,
              isLast: false,
            ),
            _buildTimelineItem(
              title: 'Menunggu Penyiapan Obat',
              subtitle: 'Resep sedang diracik oleh apoteker',
              isDone: isReady || queue.status == 'Selesai',
              isActive: isWaiting,
              isLast: false,
            ),
            _buildTimelineItem(
              title: 'Sudah / Siap Diambil di Apotek',
              subtitle: 'Tunjukkan QR Code / Barcode di kasir',
              isDone: queue.status == 'Selesai',
              isActive: isReady,
              isLast: false,
            ),
            _buildTimelineItem(
              title: 'Pengambilan Selesai',
              subtitle: 'Obat telah diserahkan kepada pasien',
              isDone: queue.status == 'Selesai',
              isActive: false,
              isLast: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem({
    required String title,
    required String subtitle,
    required bool isDone,
    bool isActive = false,
    required bool isLast,
  }) {
    Color nodeColor = isDone
        ? AppTheme.statusGreen
        : (isActive ? AppTheme.statusYellow : Colors.grey.shade300);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: nodeColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  isDone
                      ? Icons.check
                      : (isActive ? Icons.more_horiz : Icons.circle),
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 38,
                color: isDone ? AppTheme.statusGreen : Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isActive || isDone
                      ? FontWeight.bold
                      : FontWeight.w500,
                  color: isActive || isDone
                      ? const Color(0xFF1E293B)
                      : Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: AppTheme.textLight),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPharmacyLocationCard(PharmacyQueueItem queue) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.local_pharmacy_rounded,
                  color: AppTheme.primaryRed,
                  size: 22,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Titik Pengambilan Obat',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
                // Icon-only phone call action
                AppIconButton(
                  icon: Icons.phone_rounded,
                  size: 38,
                  iconSize: 18,
                  backgroundColor: Colors.green.shade50,
                  iconColor: Colors.green.shade700,
                  onPressed: () {},
                  tooltip: 'Hubungi Apotek',
                ),
                const SizedBox(width: 6),
                // Icon-only navigation map action
                AppIconButton(
                  icon: Icons.navigation_rounded,
                  size: 38,
                  iconSize: 18,
                  backgroundColor: AppTheme.primaryRed.withOpacity(0.1),
                  iconColor: AppTheme.primaryRed,
                  onPressed: () {},
                  tooltip: 'Petunjuk Arah',
                ),
              ],
            ),
            const Divider(height: 20),
            Text(
              queue.pharmacyName,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              queue.pharmacyAddress,
              style: TextStyle(fontSize: 12, color: AppTheme.textLight),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicineSummary(PharmacyQueueItem queue) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Rincian Obat Ditebus',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${queue.medicines.length} Item',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textLight,
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            ...queue.medicines.map(
              (m) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 16,
                      color: AppTheme.statusGreen,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${m.name} ${m.dosage} (${m.quantity})',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActionBar(
    BuildContext context,
    PharmacyQueueItem queue,
    bool isReady,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isReady ? 'Obat Siap Diambil' : 'Status: Menunggu',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isReady
                        ? AppTheme.statusGreen
                        : const Color(0xFFB45309),
                  ),
                ),
                Text(
                  'Antrian: ${queue.queueNumber}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: AppButton(
                text: 'Tampilkan Barcode / QR',
                icon: Icons.qr_code_2_rounded,
                backgroundColor: isReady
                    ? AppTheme.statusGreen
                    : AppTheme.primaryRed,
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.pharmacyPickupQr);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
