import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kesehatan/core/routes/app_routes.dart';
import 'package:kesehatan/screens/user/submission_detail_screen.dart';
import 'package:kesehatan/widgets/notification_modal.dart';

void main() {
  testWidgets('consultation completion opens its linked submission detail', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        routes: {
          AppRoutes.submissionDetail: (_) => const SubmissionDetailScreen(),
          AppRoutes.submissionHistory: (_) =>
              const Scaffold(body: Text('Riwayat pengajuan')),
        },
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showNotificationModal(context, role: 'user'),
              child: const Text('Open notifications'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open notifications'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Konsultasi Dokter Selesai'));
    await tester.pumpAndSettle();

    expect(find.text('Detail Pengajuan'), findsOneWidget);
    expect(find.text('ID Pengajuan • MT-001'), findsOneWidget);
    expect(find.text('Riwayat pengajuan'), findsNothing);
  });
}
