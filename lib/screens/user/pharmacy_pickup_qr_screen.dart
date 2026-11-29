import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../services/pharmacy_queue_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_icon_button.dart';
import '../../widgets/barcode_qr_widget.dart';

class PharmacyPickupQrScreen extends StatefulWidget {
  const PharmacyPickupQrScreen({super.key});

  @override
  State<PharmacyPickupQrScreen> createState() => _PharmacyPickupQrScreenState();
}

class _PharmacyPickupQrScreenState extends State<PharmacyPickupQrScreen> {
  final PharmacyQueueService _service = PharmacyQueueService();
  bool _showBarcode = false;

  @override
  Widget build(BuildContext context) {
    final activeQueue = _service.currentActiveQueue;
    if (activeQueue == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tiket Pengambilan Obat')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('Belum ada tiket pengambilan untuk akun ini.'),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Premium dark ticket backdrop
      appBar: AppBar(
        title: const Text('Tiket Pengambilan Obat'),
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: AppIconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            size: 40,
            iconSize: 18,
            backgroundColor: Colors.white.withOpacity(0.12),
            iconColor: Colors.white,
            onPressed: () => Navigator.pop(context),
            tooltip: 'Kembali',
          ),
        ),
        actions: [
          // Icon-only action to toggle between QR Code & 1D Barcode
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: AppIconButton(
              icon: _showBarcode
                  ? Icons.qr_code_2_rounded
                  : Icons.barcode_reader,
              size: 40,
              iconSize: 22,
              backgroundColor: Colors.white.withOpacity(0.12),
              iconColor: Colors.white,
              onPressed: () {
                setState(() {
                  _showBarcode = !_showBarcode;
                });
              },
              tooltip: _showBarcode ? 'Tampilkan QR Code' : 'Tampilkan Barcode',
            ),
          ),
          // Icon-only share action
          Padding(
            padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
            child: AppIconButton(
              icon: Icons.share_rounded,
              size: 40,
              iconSize: 20,
              backgroundColor: Colors.white.withOpacity(0.12),
              iconColor: Colors.white,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Tiket & Invoice berhasil dibagikan!'),
                    backgroundColor: AppTheme.statusGreen,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              tooltip: 'Bagikan Tiket',
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildMainTicketCard(activeQueue),
            const SizedBox(height: 16),
            _buildActionButtonsRow(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildMainTicketCard(PharmacyQueueItem queue) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header Apotek & Status
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.primaryRed.withOpacity(0.08),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryRed,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.local_pharmacy_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        queue.pharmacyName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        queue.pharmacyAddress,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.statusGreen,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check, size: 14, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        'LUNAS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Nomor Antrian Besar
          Text(
            'NOMOR ANTRIAN PENGAMBILAN',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            queue.queueNumber,
            style: const TextStyle(
              fontSize: 44,
              fontWeight: FontWeight.w900,
              color: AppTheme.primaryRed,
              letterSpacing: 2,
            ),
          ),
          Text(
            queue.patientName,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),

          const SizedBox(height: 18),

          // Visual Barcode / QR Code Widget
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 300),
            crossFadeState: _showBarcode
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: Center(
              child: CustomQrCodeWidget(
                data: queue.qrData,
                size: 210,
                showScanEffect: true,
              ),
            ),
            secondChild: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: CustomBarcodeWidget(code: queue.barcodeData, height: 90),
              ),
            ),
          ),

          const SizedBox(height: 10),
          Text(
            'Tunjukkan kode ini ke kasir apotek untuk dipindai',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
              fontStyle: FontStyle.italic,
            ),
          ),

          const SizedBox(height: 16),

          // Ticket Perforation Divider
          _buildTicketDivider(),

          // Rincian Obat
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.medication_rounded,
                      size: 18,
                      color: AppTheme.primaryRed,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Rincian Obat dalam Paket',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...queue.medicines.map(
                  (m) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${m.name} ${m.dosage}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryRed.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            m.quantity,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryRed,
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

          // Ticket Perforation Divider
          _buildTicketDivider(),

          // Invoice & Bukti Pembayaran
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.receipt_long_rounded,
                      size: 18,
                      color: AppTheme.primaryRed,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Invoice & Bukti Pembayaran',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildInfoRow('No. Invoice', queue.invoiceNumber),
                _buildInfoRow('Waktu Bayar', queue.paymentTime),
                _buildInfoRow('Metode Bayar', queue.paymentMethod),
                _buildInfoRow('Dokter Penulis Resep', queue.doctorName),
                const Divider(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Dibayar',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Rp ${queue.totalAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.primaryRed,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketDivider() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Row(
          children: List.generate(
            30,
            (i) => Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                height: 1.5,
                color: Colors.grey.shade300,
              ),
            ),
          ),
        ),
        Positioned(
          left: -12,
          child: Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: Color(0xFF0F172A),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          right: -12,
          child: Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: Color(0xFF0F172A),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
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
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtonsRow() {
    return Row(
      children: [
        Expanded(
          child: AppButton(
            text: 'Simpan Invoice',
            icon: Icons.file_download_outlined,
            backgroundColor: Colors.white.withOpacity(0.18),
            textColor: Colors.white,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Invoice & QR Code tersimpan ke Galeri!'),
                  backgroundColor: AppTheme.statusGreen,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppButton(
            text: 'Selesai',
            icon: Icons.check_circle_rounded,
            backgroundColor: AppTheme.statusGreen,
            textColor: Colors.white,
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
      ],
    );
  }
}
