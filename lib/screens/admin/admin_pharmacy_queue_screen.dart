import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../services/pharmacy_queue_service.dart';
import '../../widgets/app_icon_button.dart';
import 'admin_medicine_schema_form_screen.dart';

class AdminPharmacyQueueScreen extends StatefulWidget {
  const AdminPharmacyQueueScreen({super.key});

  @override
  State<AdminPharmacyQueueScreen> createState() =>
      _AdminPharmacyQueueScreenState();
}

class _AdminPharmacyQueueScreenState extends State<AdminPharmacyQueueScreen> {
  final PharmacyQueueService _service = PharmacyQueueService();
  String _selectedFilter = 'Semua';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _service.addListener(_onServiceUpdate);
  }

  void _onServiceUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _service.removeListener(_onServiceUpdate);
    _searchController.dispose();
    super.dispose();
  }

  List<PharmacyQueueItem> get _filteredQueues {
    return _service.queueItems.where((item) {
      if (_selectedFilter != 'Semua' && item.status != _selectedFilter) {
        return false;
      }
      final query = _searchController.text.toLowerCase();
      if (query.isNotEmpty) {
        return item.patientName.toLowerCase().contains(query) ||
            item.queueNumber.toLowerCase().contains(query) ||
            item.invoiceNumber.toLowerCase().contains(query);
      }
      return true;
    }).toList();
  }

  void _showTokenVerificationModal(BuildContext context) {
    final tokenController = TextEditingController();
    Map<String, dynamic>? verificationResult;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 18,
                right: 18,
                top: 18,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(
                              Icons.qr_code_scanner_rounded,
                              color: AppTheme.primaryRed,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Verifikasi Token Pengambilan Obat',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const Text(
                      'Masukkan token barcode pengambilan obat pasien untuk verifikasi kelayakan serah terima.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: tokenController,
                            decoration: InputDecoration(
                              hintText: 'Masukkan token dari pengguna',
                              isDense: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryRed,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            setModalState(() {
                              verificationResult = _service.verifyBarcodeToken(
                                tokenController.text,
                              );
                            });
                          },
                          child: const Text('Periksa'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Quick test tokens chips
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        ActionChip(
                          label: const Text(
                            'Token Palsu / Tidak Valid',
                            style: TextStyle(fontSize: 11),
                          ),
                          onPressed: () {
                            tokenController.text = 'TKN-INVALID-999';
                            setModalState(() {
                              verificationResult = _service.verifyBarcodeToken(
                                tokenController.text,
                              );
                            });
                          },
                        ),
                      ],
                    ),
                    if (verificationResult != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: verificationResult!['isValid'] == true
                              ? Colors.green.shade50
                              : Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: verificationResult!['isValid'] == true
                                ? AppTheme.statusGreen
                                : AppTheme.statusRed,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              verificationResult!['message'],
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: verificationResult!['isValid'] == true
                                    ? Colors.green.shade800
                                    : AppTheme.statusRed,
                              ),
                            ),
                            if (verificationResult!['isValid'] == true) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Pasien: ${verificationResult!['item'].patientName}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Apotek: ${verificationResult!['item'].pharmacyName}',
                                style: const TextStyle(fontSize: 11.5),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  icon: const Icon(
                                    Icons.check_circle_rounded,
                                    size: 18,
                                  ),
                                  label: const Text(
                                    'Konfirmasi Obat Sudah Diserahkan (Selesai)',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.statusGreen,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  onPressed: () {
                                    _service.updateQueueStatus(
                                      verificationResult!['item'].id,
                                      'Sudah Diambil',
                                    );
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Obat berhasil diserahkan! Pengingat minum obat pasien telah diaktifkan.',
                                        ),
                                        backgroundColor: AppTheme.statusGreen,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                    setState(() {});
                                  },
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _updateStatus(PharmacyQueueItem item, String newStatus) {
    _service.updateQueueStatus(item.id, newStatus);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Antrian ${item.queueNumber} diperbarui menjadi "$newStatus". Notifikasi dikirimkan ke pasien.',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: newStatus == 'Sudah Siap'
            ? AppTheme.statusGreen
            : (newStatus == 'Menunggu'
                  ? const Color(0xFFD97706)
                  : AppTheme.primaryRed),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final waitingCount = _service.queueItems
        .where((i) => i.status == 'Menunggu')
        .length;
    final readyCount = _service.queueItems
        .where((i) => i.status == 'Sudah Siap')
        .length;
    final completedCount = _service.queueItems
        .where((i) => i.status == 'Selesai')
        .length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Kelola Antrian Farmasi',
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
            tooltip: 'Kembali ke Dashboard',
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: AppIconButton(
              icon: Icons.qr_code_scanner_rounded,
              size: 40,
              iconSize: 20,
              backgroundColor: AppTheme.primaryRed.withOpacity(0.1),
              iconColor: AppTheme.primaryRed,
              onPressed: () => _showTokenVerificationModal(context),
              tooltip: 'Verifikasi Token Barcode',
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: AppIconButton(
              icon: Icons.refresh_rounded,
              size: 40,
              iconSize: 20,
              backgroundColor: Colors.grey.shade100,
              iconColor: AppTheme.textDark,
              onPressed: () => setState(() {}),
              tooltip: 'Segarkan Antrian',
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Stat overview cards
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              children: [
                _buildSearchInput(),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        'Total Masuk',
                        '${_service.queueItems.length}',
                        Icons.receipt_long_rounded,
                        AppTheme.primaryRed,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildMetricCard(
                        'Menunggu',
                        '$waitingCount',
                        Icons.hourglass_top_rounded,
                        const Color(0xFFD97706),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildMetricCard(
                        'Sudah Siap',
                        '$readyCount',
                        Icons.check_circle_rounded,
                        AppTheme.statusGreen,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildMetricCard(
                        'Selesai',
                        '$completedCount',
                        Icons.inventory_rounded,
                        Colors.blueGrey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Filter bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterTab('Semua'),
                  _buildFilterTab('Menunggu'),
                  _buildFilterTab('Sudah Siap'),
                  _buildFilterTab('Selesai'),
                ],
              ),
            ),
          ),

          const Divider(height: 1, thickness: 1),

          // Queue Items List
          Expanded(
            child: _filteredQueues.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredQueues.length,
                    itemBuilder: (context, index) {
                      final item = _filteredQueues[index];
                      return _buildQueueCard(item);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchInput() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 20, color: Color(0xFF64748B)),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Cari no. antrian, nama pasien, invoice...',
                hintStyle: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              style: const TextStyle(fontSize: 13),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                _searchController.clear();
                setState(() {});
              },
              child: const Icon(
                Icons.clear,
                size: 18,
                color: Color(0xFF64748B),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
    String title,
    String count,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 4),
          Text(
            count,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTab(String label) {
    final isSelected = _selectedFilter == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) {
            setState(() {
              _selectedFilter = label;
            });
          }
        },
        selectedColor: AppTheme.primaryRed,
        backgroundColor: const Color(0xFFF1F5F9),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : const Color(0xFF475569),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          fontSize: 12,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
    );
  }

  Widget _buildQueueCard(PharmacyQueueItem item) {
    final isReady = item.status == 'Sudah Siap';
    final isWaiting = item.status == 'Menunggu';
    final isCompleted = item.status == 'Selesai';

    final statusColor = isReady
        ? AppTheme.statusGreen
        : (isWaiting ? const Color(0xFFD97706) : Colors.blueGrey);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: Queue Number & Badges
            Row(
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
                    item.queueNumber,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.primaryRed,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Spacer(),
                // Queue Notification Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: statusColor.withOpacity(0.3)),
                  ),
                  child: Text(
                    item.status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Patient Info & Doctor
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppTheme.primaryRed.withOpacity(0.1),
                  child: Text(
                    item.patientName[0],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryRed,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.patientName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        '${item.patientPhone} • Resep: ${item.submissionId}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Text(
                        'Dokter: ${item.doctorName}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Rp ${item.totalAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textDark,
                      ),
                    ),
                    Text(
                      '${item.medicines.length} Item Obat',
                      style: TextStyle(fontSize: 11, color: AppTheme.textLight),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),

            // Medicines preview chips
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: item.medicines.map((m) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${m.name} (${m.quantity})',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF334155),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 14),

            // STRICT RULE: ACTION BUTTONS MUST BE 100% ICON/LOGO ONLY (NO REDUNDANT TEXT LABELS)
            Row(
              children: [
                Text(
                  'Aksi Pengelolaan:',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade500,
                  ),
                ),
                const Spacer(),
                // 1. Mark as "Menunggu" action icon
                AppIconButton(
                  icon: Icons.hourglass_top_rounded,
                  size: 38,
                  iconSize: 18,
                  backgroundColor: isWaiting
                      ? const Color(0xFFD97706)
                      : Colors.grey.shade100,
                  iconColor: isWaiting ? Colors.white : Colors.grey.shade700,
                  onPressed: () => _updateStatus(item, 'Menunggu'),
                  tooltip: 'Ubah Status ke "Menunggu"',
                ),
                const SizedBox(width: 8),
                // 2. Mark as "Sudah Siap" action icon (Core requirement)
                AppIconButton(
                  icon: Icons.check_circle_rounded,
                  size: 38,
                  iconSize: 20,
                  backgroundColor: isReady
                      ? AppTheme.statusGreen
                      : Colors.grey.shade100,
                  iconColor: isReady ? Colors.white : AppTheme.statusGreen,
                  onPressed: () => _updateStatus(item, 'Sudah Siap'),
                  tooltip: 'Ubah Status ke "Sudah Siap"',
                ),
                const SizedBox(width: 8),
                // 3. Mark as "Selesai" action icon
                AppIconButton(
                  icon: Icons.done_all_rounded,
                  size: 38,
                  iconSize: 20,
                  backgroundColor: isCompleted
                      ? Colors.blueGrey
                      : Colors.grey.shade100,
                  iconColor: isCompleted ? Colors.white : Colors.blueGrey,
                  onPressed: () => _updateStatus(item, 'Selesai'),
                  tooltip: 'Tandai Selesai Diambil',
                ),
                const SizedBox(width: 8),
                // 4. View Detail dialog/screen action icon
                AppIconButton(
                  icon: Icons.visibility_rounded,
                  size: 38,
                  iconSize: 18,
                  backgroundColor: AppTheme.primaryRed.withOpacity(0.1),
                  iconColor: AppTheme.primaryRed,
                  onPressed: () => _showDetailModal(context, item),
                  tooltip: 'Lihat Detail & Invoice',
                ),
                // 5. Input Skema Obat Pasien (diisi setelah user melakukan pembayaran)
                if (item.paymentStatus == 'Lunas') ...[
                  const SizedBox(width: 8),
                  AppIconButton(
                    icon: Icons.edit_note_rounded,
                    size: 38,
                    iconSize: 22,
                    backgroundColor: Colors.indigo.shade50,
                    iconColor: Colors.indigo.shade700,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AdminMedicineSchemaFormScreen(
                            resepId: item.submissionId,
                            userId: item.userId,
                            patientName: item.patientName,
                            initialMedicines: item.medicines,
                          ),
                        ),
                      );
                    },
                    tooltip: 'Input Skema Obat (Setelah Bayar)',
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDetailModal(BuildContext context, PharmacyQueueItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryRed.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.receipt_long_rounded,
                        color: AppTheme.primaryRed,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Detail Antrian ${item.queueNumber}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Invoice: ${item.invoiceNumber}',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppIconButton(
                      icon: Icons.close_rounded,
                      size: 36,
                      iconSize: 18,
                      backgroundColor: Colors.grey.shade100,
                      iconColor: AppTheme.textDark,
                      onPressed: () => Navigator.pop(context),
                      tooltip: 'Tutup',
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status control buttons
                      const Text(
                        'Pembaruan Status Notifikasi',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          AppIconButton(
                            icon: Icons.hourglass_top_rounded,
                            size: 50,
                            iconSize: 24,
                            backgroundColor: item.status == 'Menunggu'
                                ? const Color(0xFFD97706)
                                : Colors.grey.shade100,
                            iconColor: item.status == 'Menunggu'
                                ? Colors.white
                                : Colors.grey.shade700,
                            onPressed: () {
                              _updateStatus(item, 'Menunggu');
                              Navigator.pop(context);
                            },
                            tooltip: 'Status: Menunggu',
                          ),
                          AppIconButton(
                            icon: Icons.check_circle_rounded,
                            size: 50,
                            iconSize: 26,
                            backgroundColor: item.status == 'Sudah Siap'
                                ? AppTheme.statusGreen
                                : Colors.grey.shade100,
                            iconColor: item.status == 'Sudah Siap'
                                ? Colors.white
                                : AppTheme.statusGreen,
                            onPressed: () {
                              _updateStatus(item, 'Sudah Siap');
                              Navigator.pop(context);
                            },
                            tooltip: 'Status: Sudah Siap Diambil',
                          ),
                          AppIconButton(
                            icon: Icons.done_all_rounded,
                            size: 50,
                            iconSize: 26,
                            backgroundColor: item.status == 'Selesai'
                                ? Colors.blueGrey
                                : Colors.grey.shade100,
                            iconColor: item.status == 'Selesai'
                                ? Colors.white
                                : Colors.blueGrey,
                            onPressed: () {
                              _updateStatus(item, 'Selesai');
                              Navigator.pop(context);
                            },
                            tooltip: 'Status: Selesai',
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Daftar Obat Yang Disiapkan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...item.medicines.map(
                        (m) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.medication_rounded,
                                color: AppTheme.primaryRed,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${m.name} ${m.dosage}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      m.rule,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                m.quantity,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: AppTheme.primaryRed,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Informasi Pembayaran Pasien',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildModalInfoRow('Nomor Tagihan', item.invoiceNumber),
                      _buildModalInfoRow(
                        'Metode Pembayaran',
                        item.paymentMethod,
                      ),
                      _buildModalInfoRow('Status Bayar', item.paymentStatus),
                      _buildModalInfoRow('Waktu Transaksi', item.paymentTime),
                      _buildModalInfoRow(
                        'Total Transaksi',
                        'Rp ${item.totalAmount.toStringAsFixed(0)}',
                      ),
                      if (item.paymentStatus == 'Lunas') ...[
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.edit_note_rounded, size: 20),
                            label: const Text('Input / Atur Skema Obat Pasien'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.indigo,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      AdminMedicineSchemaFormScreen(
                                        resepId: item.submissionId,
                                        userId: item.userId,
                                        patientName: item.patientName,
                                        initialMedicines: item.medicines,
                                      ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildModalInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_rounded, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            'Tidak ada antrian dengan filter "$_selectedFilter"',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
