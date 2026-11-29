import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';
import '../services/firebase_service.dart';

void showNotificationModal(BuildContext context, {required String role}) {
  final user = FirebaseService.auth.currentUser!;
  final admin = role == 'admin';
  final path = admin
      ? 'admin_notifications'
      : 'users/${user.uid}/notifications';
  final navigator = Navigator.of(context);
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => SafeArea(
      child: SizedBox(
        height: MediaQuery.of(sheetContext).size.height * .72,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                admin ? 'Notifikasi Admin' : 'Notifikasi Saya',
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: StreamBuilder<DatabaseEvent>(
                stream: FirebaseService.database.ref(path).onValue,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Gagal memuat notifikasi: ${snapshot.error}'));
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final raw = snapshot.data!.snapshot.value;
                  final items = <({String owner, String id, Map<dynamic, dynamic> data})>[];
                  if (raw is Map) {
                    if (admin) {
                      for (final owner in raw.entries) {
                        if (owner.value is! Map) continue;
                        for (final notice in (owner.value as Map).entries) {
                          if (notice.value is Map) {
                            items.add((owner: '${owner.key}', id: '${notice.key}', data: Map<dynamic, dynamic>.from(notice.value as Map)));
                          }
                        }
                      }
                    } else {
                      for (final notice in raw.entries) {
                        if (notice.value is Map) {
                          items.add((owner: user.uid, id: '${notice.key}', data: Map<dynamic, dynamic>.from(notice.value as Map)));
                        }
                      }
                    }
                  }
                  items.sort((a, b) =>
                      ((b.data['createdAt'] as num?)?.toInt() ?? 0)
                          .compareTo((a.data['createdAt'] as num?)?.toInt() ?? 0));
                  if (items.isEmpty) {
                    return const Center(child: Text('Belum ada notifikasi.'));
                  }
                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final read = item.data['isRead'] == true;
                      return ListTile(
                        leading: Icon(
                          item.data['type'] == 'queue'
                              ? Icons.local_pharmacy_outlined
                              : Icons.notifications_outlined,
                        ),
                        title: Text('${item.data['title'] ?? 'Notifikasi'}'),
                        subtitle: Text('${item.data['message'] ?? ''}'),
                        tileColor: read ? null : Colors.red.withOpacity(.04),
                        onTap: () async {
                          final notificationPath = admin
                              ? '$path/${item.owner}/${item.id}'
                              : '$path/${item.id}';
                          await FirebaseService.database
                              .ref(notificationPath)
                              .update({'isRead': true});
                          if (!sheetContext.mounted) return;
                          navigator.pop();
                          final type = '${item.data['type'] ?? ''}';
                          if (admin) {
                            navigator.pushNamed(
                              type == 'consultation'
                                  ? AppRoutes.adminConsultations
                                  : (type == 'queue'
                                        ? AppRoutes.adminPharmacyQueue
                                        : AppRoutes.adminPrescriptions),
                            );
                          } else if (type == 'queue') {
                            navigator.pushNamed(AppRoutes.pharmacyQueueStatus);
                          } else if (type == 'consultation') {
                            navigator.pushNamed(AppRoutes.consultations);
                          } else {
                            navigator.pushNamed(AppRoutes.submissionHistory);
                          }
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
