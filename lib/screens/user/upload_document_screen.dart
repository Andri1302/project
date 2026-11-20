import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_routes.dart';
import '../../data/data.dart';
import '../../services/pharmacy_queue_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_icon_button.dart';

class UploadDocumentScreen extends StatefulWidget {
  const UploadDocumentScreen({super.key});

  @override
  State<UploadDocumentScreen> createState() => _UploadDocumentScreenState();
}

class _UploadDocumentScreenState extends State<UploadDocumentScreen> {
  String? _selectedFileName;
  String? _selectedFileSize;
  bool _isValidFile = false;
  String? _validationError;
  bool _isUploading = false;

  static const Color _primaryPinkRed = Color(0xFFE52557);
  static const Color _darkText = Color(0xFF1E293B);
  static const Color _greySub = Color(0xFF64748B);

  // Simulated File Picker options
  void _pickSimulatedFile(String name, String size, bool isAllowed) {
    setState(() {
      if (!isAllowed) {
        _selectedFileName = name;
        _selectedFileSize = size;
        _isValidFile = false;
        _validationError =
            'Format berkas tidak didukung atau ukuran melebihi 5 MB. Gunakan JPG, PNG, atau PDF.';
      } else {
        _selectedFileName = name;
        _selectedFileSize = size;
        _isValidFile = true;
        _validationError = null;
      }
    });
  }

  void _submitAndProceed() async {
    if (!_isValidFile || _selectedFileName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih berkas resep dokter yang valid terlebih dahulu.'),
          backgroundColor: AppTheme.statusRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isUploading = true);
    await Future.delayed(const Duration(milliseconds: 600));

    final newSub = PharmacyQueueService().submitPrescription(
      patientName: AppData.currentUser.name,
      fileName: _selectedFileName!,
      fileSize: _selectedFileSize!,
    );

    if (mounted) {
      setState(() => _isUploading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Resep #${newSub.id} berhasil diajukan! Silakan lanjut ke pembayaran simulasi.',
          ),
          backgroundColor: AppTheme.statusGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );

      // Navigate to checkout/payment screen
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.pharmacyCheckout,
        arguments: newSub,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AppData.currentUser;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Tebus Resep Dokter',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: _primaryPinkRed,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: AppIconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            size: 40,
            iconSize: 18,
            backgroundColor: Colors.grey.shade100,
            iconColor: _darkText,
            onPressed: () => Navigator.pop(context),
            tooltip: 'Kembali',
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Patient Info Summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFEDF2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: _primaryPinkRed,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: _darkText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'No. HP: ${user.phone} • Tgl Lahir: ${user.dateOfBirth}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: _greySub,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Unggah Foto / Berkas Resep Dokter',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: _darkText,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Mendukung format JPG, PNG, atau PDF (maks. 5 MB).',
              style: TextStyle(fontSize: 12, color: _greySub),
            ),
            const SizedBox(height: 12),

            // Upload Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _isValidFile
                      ? AppTheme.statusGreen
                      : (_validationError != null
                          ? AppTheme.statusRed
                          : const Color(0xFFCBD5E1)),
                  width: 1.5,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: _isValidFile
                          ? const Color(0xFFE6F9EE)
                          : const Color(0xFFFFEDF2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isValidFile
                          ? Icons.check_circle_rounded
                          : Icons.cloud_upload_outlined,
                      size: 32,
                      color: _isValidFile
                          ? const Color(0xFF16A34A)
                          : _primaryPinkRed,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _selectedFileName ?? 'Pilih Foto / Dokumen Resep',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _isValidFile ? const Color(0xFF16A34A) : _darkText,
                    ),
                  ),
                  if (_selectedFileSize != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Ukuran: $_selectedFileSize',
                      style: const TextStyle(fontSize: 12, color: _greySub),
                    ),
                  ],
                  if (_validationError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _validationError!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppTheme.statusRed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),

                  // Simulation options
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        icon: const Icon(Icons.picture_as_pdf_rounded, size: 16),
                        label: const Text('Pilih PDF Resep (1.8 MB)'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _primaryPinkRed,
                          side: const BorderSide(color: _primaryPinkRed),
                        ),
                        onPressed: () => _pickSimulatedFile(
                          'resep_dr_budi_santoso.pdf',
                          '1.8 MB',
                          true,
                        ),
                      ),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.image_rounded, size: 16),
                        label: const Text('Foto Resep (2.4 MB)'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.indigo,
                          side: const BorderSide(color: Colors.indigo),
                        ),
                        onPressed: () => _pickSimulatedFile(
                          'foto_resep_obat.jpg',
                          '2.4 MB',
                          true,
                        ),
                      ),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.warning_amber_rounded, size: 16),
                        label: const Text('Berkas Ditolak (>5 MB / Salah Format)'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.statusRed,
                          side: const BorderSide(color: AppTheme.statusRed),
                        ),
                        onPressed: () => _pickSimulatedFile(
                          'file_dokumen_besar.exe',
                          '8.5 MB',
                          false,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Security & Medical Note
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8F2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFEE8D6)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: Color(0xFFDE781E),
                    size: 20,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Resep yang diunggah tidak otomatis dianggap benar. Tenaga kefarmasian dan admin akan memvalidasi keabsahan resep dan ketersediaan obat sebelum persetujuan akhir.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF9A3412),
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Proceed Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isUploading ? null : _submitAndProceed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryPinkRed,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isUploading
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
                          Icon(Icons.payment_rounded, size: 20, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            'Lanjut ke Pembayaran Resep',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.white),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
