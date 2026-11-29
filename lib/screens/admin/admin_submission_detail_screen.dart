import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/submission_model.dart';
import '../../services/firebase_service.dart';
import '../../widgets/app_icon_button.dart';
import 'admin_medicine_schema_form_screen.dart';

class AdminSubmissionDetailScreen extends StatefulWidget {
  final SubmissionModel? submission;
  const AdminSubmissionDetailScreen({super.key, this.submission});

  @override
  State<AdminSubmissionDetailScreen> createState() =>
      _AdminSubmissionDetailScreenState();
}

class _AdminSubmissionDetailScreenState
    extends State<AdminSubmissionDetailScreen> {
  final TextEditingController _rejectionController = TextEditingController();

  @override
  void dispose() {
    _rejectionController.dispose();
    super.dispose();
  }

  void _showRejectDialog(SubmissionModel sub) {
    _rejectionController.clear();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: const [
              Icon(Icons.warning_amber_rounded, color: AppTheme.statusRed),
              SizedBox(width: 8),
              Text(
                'Tolak Pengajuan Resep',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Masukkan alasan penolakan untuk pengajuan #${sub.id}:',
                style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _rejectionController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText:
                      'Contoh: Foto resep buram / dosis perlu konfirmasi...',
                  hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
              ),
              if (sub.paymentStatus == 'Lunas') ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: Colors.blue.shade700,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Pembayaran pasien telah lunas. Pengembalian dana akan diproses secara simulasi.',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.blue.shade800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.statusRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () async {
                final reason = _rejectionController.text.trim().isEmpty
                    ? 'Resep tidak memenuhi persyaratan verifikasi medis.'
                    : _rejectionController.text.trim();
                await FirebaseService.database
                    .ref('uploaded_prescriptions/${sub.id}')
                    .update({
                      'statusResep': 'ditolak',
                      'rejectionReason': reason,
                    });
                Navigator.pop(context); // close dialog
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Pengajuan #${sub.id} berhasil DITOLAK. Notifikasi telah dikirimkan ke pasien.',
                    ),
                    backgroundColor: AppTheme.statusRed,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                setState(() {});
              },
              child: const Text('Konfirmasi Tolak'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _approveSubmission(SubmissionModel sub) async {
    await FirebaseService.database
        .ref('uploaded_prescriptions/${sub.id}')
        .update({'statusResep': 'disetujui'});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Pengajuan #${sub.id} berhasil DISETUJUI. Pasien dapat melanjutkan pengambilan obat di apotek.',
        ),
        backgroundColor: AppTheme.statusGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final routeArg =
        ModalRoute.of(context)?.settings.arguments as SubmissionModel?;
    final submission = widget.submission ?? routeArg;
    if (submission == null) {
      return const Scaffold(
        body: Center(child: Text('Data pengajuan tidak tersedia.')),
      );
    }

    final isDecided =
        submission.status == 'Aman' ||
        submission.status == 'Disetujui' ||
        submission.status == 'Resep Disetujui' ||
        submission.status == 'Ditolak';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Detail Pengajuan #${submission.id}'),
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
            // Status Banner
            _buildStatusHeader(submission),
            const SizedBox(height: 16),

            _buildSectionTitle('Informasi Pasien'),
            const SizedBox(height: 10),
            _buildInfoCard(submission),
            const SizedBox(height: 18),

            _buildSectionTitle('Dokumen Resep'),
            const SizedBox(height: 10),
            _buildDocumentCard(
              'Berkas Resep Dokter',
              submission.fileName ?? 'resep_pasien.pdf',
              submission.fileSize ?? '2.1 MB',
            ),
            const SizedBox(height: 20),

            _buildSectionTitle('Aksi Keputusan Admin'),
            const SizedBox(height: 8),

            if (isDecided)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    Icon(
                      submission.status == 'Ditolak'
                          ? Icons.cancel_rounded
                          : Icons.check_circle_rounded,
                      color: submission.status == 'Ditolak'
                          ? AppTheme.statusRed
                          : AppTheme.statusGreen,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Pengajuan ini telah diputuskan (${submission.status}). Keputusan telah terkunci untuk mencegah duplikasi.',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check_circle_rounded, size: 18),
                      label: const Text('Setujui Resep'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.statusGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => _approveSubmission(submission),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.cancel_rounded, size: 18),
                      label: const Text('Tolak Resep'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.statusRed,
                        side: const BorderSide(
                          color: AppTheme.statusRed,
                          width: 1.5,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => _showRejectDialog(submission),
                    ),
                  ),
                ],
              ),
            if (submission.paymentStatus == 'Lunas') ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.edit_note_rounded, size: 20),
                  label: const Text(
                    'Input / Atur Skema Obat Pasien',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AdminMedicineSchemaFormScreen(
                          resepId: submission.id,
                          userId: submission.userId,
                          patientName: submission.userName,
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
    );
  }

  Widget _buildStatusHeader(SubmissionModel sub) {
    Color bg;
    Color fg;
    String text;

    if (sub.status == 'Aman' || sub.status == 'Disetujui') {
      bg = Colors.green.shade50;
      fg = AppTheme.statusGreen;
      text = 'Resep Disetujui (Aman)';
    } else if (sub.status == 'Perlu Revisi') {
      bg = Colors.orange.shade50;
      fg = const Color(0xFFD97706);
      text = 'Resep Perlu Revisi / Konfirmasi';
    } else if (sub.status == 'Ditolak') {
      bg = Colors.red.shade50;
      fg = AppTheme.statusRed;
      text = 'Resep Ditolak: ${sub.rejectionReason ?? ""}';
    } else {
      bg = Colors.amber.shade50;
      fg = const Color(0xFFD97706);
      text = 'Menunggu Validasi Admin (${sub.paymentStatus})';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: fg.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.shield_outlined, color: fg, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
          if (sub.status == 'Perlu Revisi') ...[
            const SizedBox(height: 6),
            Text(
              'Alasan Perlu Revisi: ${sub.doctorNote ?? sub.rejectionReason ?? "Dokumen resep kurang jelas atau dosis memerlukan konfirmasi dokter."}',
              style: TextStyle(
                fontSize: 12,
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (sub.refundStatus != null) ...[
            const SizedBox(height: 6),
            Text(
              'Status Refund: ${sub.refundStatus}',
              style: TextStyle(
                fontSize: 12,
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ] else if (sub.status != 'Aman' &&
              sub.status != 'Disetujui' &&
              sub.status != 'Ditolak') ...[
            const SizedBox(height: 6),
            Text(
              'Status Refund akan diproses jika pengajuan ditolak',
              style: TextStyle(
                fontSize: 12,
                color: fg.withOpacity(0.7),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (sub.rejectionReason != null &&
              sub.rejectionReason!.isNotEmpty &&
              sub.status == 'Ditolak') ...[
            const SizedBox(height: 4),
            Text(
              'Alasan Penolakan: ${sub.rejectionReason}',
              style: TextStyle(
                fontSize: 12,
                color: fg,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1E293B),
      ),
    );
  }

  Widget _buildInfoCard(SubmissionModel submission) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          _buildInfoRow('ID Pengajuan', '#${submission.id}'),
          _buildInfoRow('Nama Pasien', submission.userName),
          _buildInfoRow('Email', submission.userEmail),
          _buildInfoRow('Nomor HP', submission.userPhone),
          _buildInfoRow('Tanggal Lahir', submission.userDateOfBirth),
          _buildInfoRow('Status Pembayaran', submission.paymentStatus),
          _buildInfoRow(
            'Total Tagihan',
            'Rp ${submission.totalAmount.toStringAsFixed(0)}',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentCard(String title, String name, String size) {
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
              Icons.picture_as_pdf_rounded,
              color: AppTheme.primaryRed,
              size: 24,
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
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Ukuran: $size • Format Terverifikasi',
                  style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Membuka pratinjau dokumen resep dokter...'),
                  duration: Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Lihat'),
          ),
        ],
      ),
    );
  }
}
