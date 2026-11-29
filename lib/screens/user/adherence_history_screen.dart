import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

import '../../core/theme/app_theme.dart';
import '../../services/firebase_service.dart';
import '../../widgets/app_icon_button.dart';

class AdherenceHistoryScreen extends StatelessWidget {
  const AdherenceHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseService.auth.currentUser!.uid;
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseService.database.ref('users/$uid/doseLogs').onValue,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('Gagal memuat riwayat konsumsi.')),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final value = snapshot.data!.snapshot.value;
        final history = <String, int>{};
        var taken = 0;
        if (value is Map) {
          for (final dateEntry in value.entries) {
            if (dateEntry.value is! Map) continue;
            final dateLogs = Map<dynamic, dynamic>.from(dateEntry.value as Map);
            final count = dateLogs.values
                .where((log) => log is Map && log['status'] == 'taken')
                .length;
            if (count > 0) history['${dateEntry.key}'] = count;
            taken += count;
          }
        }
        final stats = <String, int>{
          'taken': taken,
          'missed': 0,
          'pending': 0,
          'total': taken,
          'percentage': taken == 0 ? 0 : 100,
        };

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: const Text('Riwayat Kepatuhan'),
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
                _buildPercentageCard(stats['percentage']!),
                const SizedBox(height: 24),
                _buildStatsSection(stats),
                const SizedBox(height: 24),
                _buildHistoryList(history),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPercentageCard(int percentage) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'Kepatuhan Minum Obat',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            Text(
              '$percentage%',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryRed,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Minggu Ini',
              style: TextStyle(fontSize: 14, color: AppTheme.textLight),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: percentage / 100,
              backgroundColor: AppTheme.textLight.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppTheme.primaryRed,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection(Map<String, int> stats) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Statistik',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildStatRow(
              'Sudah Diminum',
              stats['taken']!,
              AppTheme.statusGreen,
            ),
            const SizedBox(height: 12),
            _buildStatRow('Terlewat', stats['missed']!, AppTheme.statusRed),
            const SizedBox(height: 12),
            _buildStatRow('Belum', stats['pending']!, AppTheme.statusYellow),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            _buildStatRow('Total', stats['total']!, AppTheme.textDark),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, int value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14)),
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryList(Map<String, int> history) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Riwayat',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (history.isEmpty)
          const Text(
            'Belum ada catatan konsumsi untuk akun ini.',
            style: TextStyle(color: AppTheme.textLight),
          )
        else
          for (final entry in history.entries.toList().reversed)
            _buildHistoryItem(entry.key, '${entry.value} dosis'),
      ],
    );
  }

  Widget _buildHistoryItem(String date, String percentage) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              date,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            Text(
              percentage,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryRed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
