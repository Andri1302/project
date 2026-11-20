import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_routes.dart';
import '../../services/pharmacy_queue_service.dart';
import '../../widgets/submission_card.dart';
import '../../widgets/app_icon_button.dart';

class AdminSubmissionListScreen extends StatefulWidget {
  const AdminSubmissionListScreen({super.key});

  @override
  State<AdminSubmissionListScreen> createState() =>
      _AdminSubmissionListScreenState();
}

class _AdminSubmissionListScreenState extends State<AdminSubmissionListScreen> {
  final PharmacyQueueService _service = PharmacyQueueService();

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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final submissions = _service.submissions;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Daftar Pengajuan Resep'),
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
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: submissions.length,
        itemBuilder: (context, index) {
          final submission = submissions[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SubmissionCard(
              submission: submission,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.adminSubmissionDetail,
                  arguments: submission,
                );
              },
            ),
          );
        },
      ),
    );
  }
}
