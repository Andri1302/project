import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../data/data.dart';
import '../../models/submission_model.dart';
import '../../widgets/submission_card.dart';

class SubmissionDetailScreen extends StatelessWidget {
  final SubmissionModel? submission;
  const SubmissionDetailScreen({super.key, this.submission});

  static const Color _primaryPinkRed = Color(0xFFE52557);
  static const Color _darkText = Color(0xFF1E293B);
  static const Color _greySub = Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    // If passed via arguments in route, retrieve it; otherwise use default data
    final currentSubmission =
        submission ??
        (ModalRoute.of(context)?.settings.arguments as SubmissionModel?) ??
        AppData.submissions.first;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Top-right soft pink background blob
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE4EC).withOpacity(0.55),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Bottom-left soft pink curved blob
          Positioned(
            bottom: -50,
            left: -40,
            child: Container(
              width: 180,
              height: 160,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE4EC).withOpacity(0.45),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(120),
                  bottomRight: Radius.circular(80),
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                _buildHeader(context, currentSubmission),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top Submission Overview Card
                        SubmissionCard(
                          submission: currentSubmission,
                          showChevron: false,
                          onTap: () {},
                        ),
                        const SizedBox(height: 20),

                        // Section 1: Informasi Pasien
                        _buildSectionHeader(
                          icon: Icons.person_outline_rounded,
                          title: 'Informasi Pasien',
                        ),
                        const SizedBox(height: 10),
                        _buildPatientInfoCard(currentSubmission),
                        const SizedBox(height: 20),

                        // Section 2: Dokumen Validasi
                        _buildSectionHeader(
                          icon: Icons.description_outlined,
                          title: 'Dokumen Validasi',
                        ),
                        const SizedBox(height: 10),
                        _buildDocumentCard(context, currentSubmission),
                        const SizedBox(height: 24),

                        // Action Button
                        _buildActionButton(context, currentSubmission),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, SubmissionModel submission) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
      child: Row(
        children: [
          Material(
            color: const Color(0xFFFFEDF2),
            borderRadius: BorderRadius.circular(13),
            child: InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(13),
              child: const SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 20,
                  color: _primaryPinkRed,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Detail Pengajuan',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: _primaryPinkRed,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'ID Pengajuan • ${submission.id}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: _greySub,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({required IconData icon, required String title}) {
    return Row(
      children: [
        Icon(icon, size: 19, color: _primaryPinkRed),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            color: _darkText,
          ),
        ),
      ],
    );
  }

  Widget _buildPatientInfoCard(SubmissionModel sub) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildInfoRow('Nama Pasien', sub.userName),
          const SizedBox(height: 12),
          _buildInfoRow('Email', sub.userEmail),
          const SizedBox(height: 12),
          _buildInfoRow('Nomor HP', sub.userPhone),
          const SizedBox(height: 12),
          _buildInfoRow('Tanggal Lahir', sub.userDateOfBirth),
          const SizedBox(height: 12),
          _buildInfoRow('Jenis Kelamin', sub.userGender),
          const SizedBox(height: 12),
          _buildInfoRow(
            'Dokter Pemeriksa',
            sub.assignedDoctor ?? 'Dr. Budi Santoso',
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            'Catatan Dokter',
            sub.doctorNote ?? 'Resep aman, dapat diproses',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 125,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: _greySub,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: _darkText,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentCard(BuildContext context, SubmissionModel sub) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Membuka lampiran dokumen...'),
                duration: Duration(seconds: 1),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                      Icons.description_rounded,
                      color: _primaryPinkRed,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Lihat Lampiran Dokumen',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _darkText,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF94A3B8),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, SubmissionModel sub) {
    if (sub.status == 'Ditolak') {
      return Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(
                      Icons.cancel_rounded,
                      color: Color(0xFFDC2626),
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Pengajuan Resep Ditolak',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Alasan: ${sub.rejectionReason ?? "Resep belum memenuhi kriteria validasi."}',
                  style: TextStyle(fontSize: 12, color: Colors.red.shade800),
                ),
                if (sub.refundStatus != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Status Pengembalian Dana: ${sub.refundStatus}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Unggah Resep Perbaikan'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _primaryPinkRed,
                side: const BorderSide(color: _primaryPinkRed, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.uploadDocument);
              },
            ),
          ),
        ],
      );
    }

    if (sub.paymentStatus == 'Menunggu Pembayaran') {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: () {
            Navigator.pushNamed(
              context,
              AppRoutes.pharmacyCheckout,
              arguments: sub,
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: _primaryPinkRed,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.payment_rounded, size: 18, color: Colors.white),
              SizedBox(width: 8),
              Text(
                'Lanjut ke Pembayaran Resep',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: () {
          Navigator.pushNamed(
            context,
            AppRoutes.pharmacyCheckout,
            arguments: sub,
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryPinkRed,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_bag_rounded, size: 18, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'Lanjut Beli Obat di Farmasi',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
