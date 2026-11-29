import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../core/theme/app_theme.dart';
import '../../core/routes/app_routes.dart';
import '../../models/submission_model.dart';
import '../../models/pharmacy_model.dart';
import '../../services/pharmacy_queue_service.dart';
import '../../services/firebase_service.dart';
import '../../services/database_notifications.dart';
import '../../widgets/app_icon_button.dart';

class PharmacyCheckoutScreen extends StatefulWidget {
  const PharmacyCheckoutScreen({super.key});

  @override
  State<PharmacyCheckoutScreen> createState() => _PharmacyCheckoutScreenState();
}

class _PharmacyCheckoutScreenState extends State<PharmacyCheckoutScreen> {
  String _selectedPaymentMethod = 'QRIS';
  late PharmacyModel _selectedPharmacy;
  final List<PharmacyModel> _pharmacies = [];
  bool _loadingPharmacies = true;
  bool _isProcessing = false;

  final List<PharmacyMedicineItem> _medicines = const [];

  @override
  void initState() {
    super.initState();
    _loadPharmacies();
  }

  Future<void> _loadPharmacies() async {
    try {
      final value =
          (await FirebaseService.database.ref('pharmacies').get()).value;
      if (value is Map) {
        for (final row in value.entries) {
          final data = Map<dynamic, dynamic>.from(row.value as Map);
          if (data['active'] == false) continue;
          _pharmacies.add(
            PharmacyModel(
              id: '${row.key}',
              name: '${data['name'] ?? 'Gerai'}',
              address: '${data['address'] ?? ''}',
              distance: '',
              distanceMeters: 0,
              operatingHours: '${data['operatingHours'] ?? ''}',
              stockStatus: 'Hubungi gerai untuk stok',
              hasAvailableStock: true,
              phone: '${data['phone'] ?? ''}',
            ),
          );
        }
      }
      if (_pharmacies.isNotEmpty) _selectedPharmacy = _pharmacies.first;
    } catch (_) {
      // Show the empty state when the catalog cannot be loaded.
    }
    if (mounted) setState(() => _loadingPharmacies = false);
  }

  void _showPharmacyPickerModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Pilih Apotek Pengambilan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Text(
                  'Diurutkan berdasarkan jarak terdekat dan konfirmasi ketersediaan stok obat (Data Simulasi).',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _pharmacies.length,
                    itemBuilder: (context, index) {
                      final item = _pharmacies[index];
                      final isSelected = _selectedPharmacy.id == item.id;
                      final isOutOfStock = !item.hasAvailableStock;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryRed.withOpacity(0.06)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryRed
                                : (isOutOfStock
                                      ? Colors.grey.shade300
                                      : Colors.grey.shade200),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: ListTile(
                          onTap: isOutOfStock
                              ? () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Stok di apotek ini sedang habis. Silakan pilih apotek alternatif di atas.',
                                      ),
                                      backgroundColor: AppTheme.statusRed,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              : () {
                                  setState(() {
                                    _selectedPharmacy = item;
                                  });
                                  Navigator.pop(context);
                                },
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isOutOfStock
                                  ? Colors.grey.shade100
                                  : AppTheme.primaryRed.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.storefront_rounded,
                              color: isOutOfStock
                                  ? Colors.grey
                                  : AppTheme.primaryRed,
                              size: 22,
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.name,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                    color: isOutOfStock
                                        ? Colors.grey
                                        : AppTheme.textDark,
                                  ),
                                ),
                              ),
                              Text(
                                item.distance,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryRed,
                                ),
                              ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${item.address} • ${item.operatingHours}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: item.stockStatus == 'Stok Lengkap'
                                      ? Colors.green.shade50
                                      : (item.stockStatus == 'Stok Terbatas'
                                            ? Colors.amber.shade50
                                            : Colors.red.shade50),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  item.stockStatus,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color: item.stockStatus == 'Stok Lengkap'
                                        ? Colors.green.shade700
                                        : (item.stockStatus == 'Stok Terbatas'
                                              ? Colors.amber.shade800
                                              : Colors.red.shade700),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _processPayment({
    required bool isSuccess,
    required SubmissionModel submission,
  }) async {
    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(milliseconds: 700));

    if (!isSuccess) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Simulasi Pembayaran GAGAL: Saldo / koneksi tidak mencukupi. Silakan pilih metode lain dan coba kembali.',
            ),
            backgroundColor: AppTheme.statusRed,
            duration: Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    try {
      await FirebaseService.database
          .ref('uploaded_prescriptions/${submission.id}')
          .update({
            'statusPembayaran': 'menunggu_verifikasi',
            'metodePembayaran': _selectedPaymentMethod,
            'paymentSubmittedAt': ServerValue.timestamp,
            'pharmacyId': _selectedPharmacy.id,
            'pharmacyName': _selectedPharmacy.name,
            'pharmacyAddress': _selectedPharmacy.address,
          });
      try {
        await DatabaseNotifications.forAdmin(
          senderUid: submission.userId,
          title: 'Pembayaran resep menunggu verifikasi',
          message: '${submission.userName} mengirim pembayaran resep.',
          type: 'prescription',
          recordId: submission.id,
        );
      } catch (_) {}
    } catch (error) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan pembayaran: $error')),
        );
      }
      return;
    }

    if (mounted) {
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pembayaran simulasi tersimpan. Menunggu verifikasi admin.',
          ),
          backgroundColor: AppTheme.statusGreen,
          duration: Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pushReplacementNamed(context, AppRoutes.submissionHistory);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sub = ModalRoute.of(context)?.settings.arguments as SubmissionModel?;
    if (sub == null) {
      return const Scaffold(
        body: Center(child: Text('Pengajuan resep tidak ditemukan.')),
      );
    }
    if (_loadingPharmacies) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_pharmacies.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tebus Resep Farmasi')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('Belum ada gerai aktif. Silakan hubungi admin.'),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Tebus Resep Farmasi'),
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
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mode Simulasi Banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.science_rounded,
                    color: Colors.amber.shade900,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Mode Simulasi Pengujian — Transaksi pembayaran ini disimulasikan dan tidak memproses uang nyata.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.amber.shade900,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Prescription reference banner
            _buildPrescriptionInfoBanner(sub),
            const SizedBox(height: 14),

            // Pharmacy Location Card
            _buildPharmacyLocationCard(),
            const SizedBox(height: 14),

            // Medicines List
            _buildPrescriptionCard(),
            const SizedBox(height: 14),

            // Payment Methods
            _buildPaymentMethodSection(),
            const SizedBox(height: 14),

            // Price Summary
            _buildPriceSummary(sub.totalAmount),
            const SizedBox(height: 20),

            // Two Simulation Action Buttons: Success & Fail
            _buildSimulationButtonsRow(sub),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPrescriptionInfoBanner(SubmissionModel sub) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primaryRed.withOpacity(0.08),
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
                  'Pengajuan Resep #${sub.id}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                Text(
                  'Pasien: ${sub.userName} • Tgl: ${sub.submissionDate}',
                  style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: sub.paymentStatus == 'Lunas'
                  ? Colors.green.shade50
                  : Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              sub.paymentStatus,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: sub.paymentStatus == 'Lunas'
                    ? AppTheme.statusGreen
                    : const Color(0xFFD97706),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPharmacyLocationCard() {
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
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.storefront_rounded,
                    color: AppTheme.primaryRed,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Lokasi Apotek Pengambilan',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.edit_location_alt_rounded, size: 16),
                  label: const Text('Ganti Apotek'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.primaryRed,
                  ),
                  onPressed: _showPharmacyPickerModal,
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  size: 20,
                  color: AppTheme.primaryRed,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedPharmacy.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_selectedPharmacy.address} (${_selectedPharmacy.distance})',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textLight,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${_selectedPharmacy.operatingHours} • ${_selectedPharmacy.stockStatus}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.green.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrescriptionCard() {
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
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.medication_liquid_rounded,
                    color: Colors.blue.shade700,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Daftar Obat Resep',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_medicines.length} Item',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            if (_medicines.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('Rincian obat menunggu admin memproses resep.'),
              ),
            ..._medicines.map(
              (m) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryRed.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.medication_rounded,
                        size: 18,
                        color: AppTheme.primaryRed,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${m.name} ${m.dosage}',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${m.quantity} • ${m.rule}',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppTheme.textLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Rp ${m.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textDark,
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

  Widget _buildPaymentMethodSection() {
    final methods = [
      {
        'name': 'QRIS',
        'icon': Icons.qr_code_scanner_rounded,
        'subtitle': 'BCA, Mandiri, GoPay, OVO, ShopeePay',
      },
      {
        'name': 'Virtual Account BCA',
        'icon': Icons.account_balance_rounded,
        'subtitle': 'Transfer otomatis diverifikasi',
      },
      {
        'name': 'GoPay / e-Wallet',
        'icon': Icons.wallet_rounded,
        'subtitle': 'Koneksi instan satu klik',
      },
    ];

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
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.payments_rounded,
                    color: Colors.amber.shade800,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Metode Pembayaran',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 20),
            ...methods.map((method) {
              final isSelected = _selectedPaymentMethod == method['name'];
              return InkWell(
                onTap: () {
                  setState(() {
                    _selectedPaymentMethod = method['name'] as String;
                  });
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryRed.withOpacity(0.06)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.primaryRed
                          : Colors.grey.shade200,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        method['icon'] as IconData,
                        color: isSelected
                            ? AppTheme.primaryRed
                            : Colors.grey.shade600,
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              method['name'] as String,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: isSelected
                                    ? AppTheme.primaryRed
                                    : AppTheme.textDark,
                              ),
                            ),
                            Text(
                              method['subtitle'] as String,
                              style: TextStyle(
                                fontSize: 11,
                                color: AppTheme.textLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        isSelected
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_off_rounded,
                        color: isSelected
                            ? AppTheme.primaryRed
                            : Colors.grey.shade400,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceSummary(double totalAmount) {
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
            const Text(
              'Rincian Biaya Pembayaran',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildCostRow(
              'Tagihan dari admin',
              'Rp ${totalAmount.toStringAsFixed(0)}',
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Tagihan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Rp ${totalAmount.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryRed,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCostRow(String label, String value, {bool isDiscount = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDiscount ? AppTheme.statusGreen : AppTheme.textDark,
          ),
        ),
      ],
    );
  }

  Widget _buildSimulationButtonsRow(SubmissionModel submission) {
    return Column(
      children: [
        // Success Button
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _isProcessing
                ? null
                : () =>
                      _processPayment(isSuccess: true, submission: submission),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryRed,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isProcessing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Simulasi Bayar Berhasil',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 10),

        // Fail Button (For testing error handling as required by prompt)
        SizedBox(
          width: double.infinity,
          height: 44,
          child: OutlinedButton(
            onPressed: _isProcessing
                ? null
                : () =>
                      _processPayment(isSuccess: false, submission: submission),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.statusRed,
              side: const BorderSide(color: AppTheme.statusRed, width: 1.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.highlight_off_rounded,
                  size: 18,
                  color: AppTheme.statusRed,
                ),
                SizedBox(width: 8),
                Text(
                  'Uji Simulasi Bayar Gagal',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.statusRed,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
