import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/routes/app_routes.dart';
import '../services/pharmacy_queue_service.dart';

void showNotificationModal(BuildContext context, {required String role}) {
  final service = PharmacyQueueService();
  final navigator = Navigator.of(context);

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          final liveList = role == 'admin'
              ? service.getAdminNotifications()
              : service.getUserNotifications();

          return Container(
            height: MediaQuery.of(context).size.height * 0.75,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.notifications_active_rounded,
                          color: AppTheme.primaryRed,
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          role == 'admin'
                              ? 'Notifikasi Admin'
                              : 'Notifikasi Pasien',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () {
                        service.markAllAsRead(role);
                        setModalState(() {});
                      },
                      child: const Text('Tandai Dibaca'),
                    ),
                  ],
                ),
                const Divider(),
                Expanded(
                  child: liveList.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.notifications_none_rounded,
                                size: 48,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'Belum ada notifikasi.',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: liveList.length,
                          itemBuilder: (context, index) {
                            final item = liveList[index];
                            final timeStr =
                                '${item.timestamp.hour.toString().padLeft(2, '0')}:${item.timestamp.minute.toString().padLeft(2, '0')}';

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: item.isRead
                                    ? Colors.white
                                    : const Color(0xFFFFEDF2).withOpacity(0.4),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: item.isRead
                                      ? Colors.grey.shade200
                                      : const Color(0xFFFFC0D0),
                                ),
                              ),
                              child: InkWell(
                                onTap: () {
                                  service.markNotificationRead(item.id);
                                  setModalState(() {});
                                  navigator.pop();

                                  // Route navigation based on notification type
                                  if (role == 'admin') {
                                    if (item.type == 'queue') {
                                      navigator.pushNamed(
                                        AppRoutes.adminPharmacyQueue,
                                      );
                                    } else {
                                      navigator.pushNamed(
                                        AppRoutes.adminSubmissionList,
                                      );
                                    }
                                  } else {
                                    if (item.type == 'queue') {
                                      navigator.pushNamed(
                                        AppRoutes.pharmacyQueueStatus,
                                      );
                                    } else if (item.type == 'medicine') {
                                      navigator.pushNamed(
                                        AppRoutes.medicineCalendar,
                                      );
                                    } else if (item.submissionId != null) {
                                      final submission = service
                                          .getSubmissionById(
                                            item.submissionId!,
                                          );
                                      if (submission != null) {
                                        navigator.pushNamed(
                                          AppRoutes.submissionDetail,
                                          arguments: submission,
                                        );
                                      } else {
                                        navigator.pushNamed(
                                          AppRoutes.submissionHistory,
                                        );
                                      }
                                    } else {
                                      navigator.pushNamed(
                                        AppRoutes.submissionHistory,
                                      );
                                    }
                                  }
                                },
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: item.type == 'medicine'
                                            ? Colors.green.shade50
                                            : const Color(0xFFFFEDF2),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        item.type == 'medicine'
                                            ? Icons.medication_rounded
                                            : (item.type == 'queue'
                                                  ? Icons.qr_code_2_rounded
                                                  : Icons.receipt_long_rounded),
                                        size: 18,
                                        color: item.type == 'medicine'
                                            ? Colors.green.shade700
                                            : AppTheme.primaryRed,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  item.title,
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: item.isRead
                                                        ? FontWeight.w600
                                                        : FontWeight.bold,
                                                    color: const Color(
                                                      0xFF1E293B,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                timeStr,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            item.message,
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: Colors.grey.shade700,
                                              height: 1.3,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (!item.isRead) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AppTheme.primaryRed,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
