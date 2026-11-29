import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../core/theme/app_theme.dart';
import '../../core/routes/app_routes.dart';
import '../../models/submission_model.dart';
import '../../services/firebase_service.dart';
import '../../widgets/submission_card.dart';
import '../../widgets/app_icon_button.dart';

class AdminSubmissionListScreen extends StatefulWidget {
  const AdminSubmissionListScreen({super.key});

  @override
  State<AdminSubmissionListScreen> createState() =>
      _AdminSubmissionListScreenState();
}

class _AdminSubmissionListScreenState extends State<AdminSubmissionListScreen> {
  @override
  Widget build(BuildContext context) {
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
      body: !FirebaseService.isAdmin
          ? const Center(child: Text('Akses khusus admin.'))
          : StreamBuilder<DatabaseEvent>(
              stream: FirebaseService.database
                  .ref('uploaded_prescriptions')
                  .onValue,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Gagal memuat pengajuan.'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final value = snapshot.data!.snapshot.value;
                final rows = value is Map ? value.entries.toList() : [];
                if (rows.isEmpty) {
                  return const Center(
                    child: Text('Belum ada pengajuan resep.'),
                  );
                }
                final submissions = rows.reversed.map((row) {
                  return SubmissionModel.fromDatabase(
                    '${row.key}',
                    Map<dynamic, dynamic>.from(row.value as Map),
                  );
                }).toList();
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: submissions.length,
                  itemBuilder: (context, index) {
                    final submission = submissions[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SubmissionCard(
                        submission: submission,
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.adminSubmissionDetail,
                          arguments: submission,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
