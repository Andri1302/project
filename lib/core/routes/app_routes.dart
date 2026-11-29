import 'package:flutter/material.dart';

import '../../screens/auth/splash_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/user/user_dashboard_screen.dart';
import '../../screens/admin/admin_dashboard_screen.dart';
import '../../screens/user/upload_document_screen.dart';
import '../../screens/user/submission_detail_screen.dart';
import '../../screens/user/medicine_list_screen.dart';
import '../../screens/user/medicine_detail_screen.dart';
import '../../screens/user/medicine_calendar_screen.dart';
import '../../screens/user/submission_history_screen.dart';
import '../../screens/user/adherence_history_screen.dart';
import '../../screens/user/profile_screen.dart';
import '../../screens/user/settings_screen.dart';
import '../../screens/admin/admin_submission_list_screen.dart';
import '../../screens/admin/admin_submission_detail_screen.dart';
import '../../screens/admin/admin_pharmacy_queue_screen.dart';
import '../../screens/admin/admin_profile_screen.dart';
import '../../screens/admin/admin_settings_screen.dart';
import '../../screens/admin/admin_medicines_screen.dart';
import '../../screens/admin/admin_consultations_screen.dart';
import '../../screens/admin/admin_pharmacies_screen.dart';
import '../../screens/admin/admin_prescriptions_screen.dart';
import '../../screens/user/pharmacy_checkout_screen.dart';
import '../../screens/user/pharmacy_queue_status_screen.dart';
import '../../screens/user/pharmacy_pickup_qr_screen.dart';
import '../../screens/user/consultations_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String userDashboard = '/user/dashboard';
  static const String adminDashboard = '/admin/dashboard';
  static const String uploadDocument = '/user/upload-document';
  static const String submissionDetail = '/user/submission-detail';
  static const String medicineList = '/user/medicine-list';
  static const String medicineDetail = '/user/medicine-detail';
  static const String medicineCalendar = '/user/medicine-calendar';
  static const String submissionHistory = '/user/submission-history';
  static const String adherenceHistory = '/user/adherence-history';
  static const String profile = '/user/profile';
  static const String settings = '/user/settings';
  static const String adminSubmissionList = '/admin/submission-list';
  static const String adminSubmissionDetail = '/admin/submission-detail';
  static const String adminPharmacyQueue = '/admin/pharmacy-queue';
  static const String adminPharmacies = '/admin/pharmacies';
  static const String adminProfile = '/admin/profile';
  static const String adminSettings = '/admin/settings';
  static const String adminMedicines = '/admin/medicines';
  static const String consultations = '/user/consultations';
  static const String adminConsultations = '/admin/consultations';
  static const String adminPrescriptions = '/admin/prescriptions';

  // Pharmacy Flow Routes for User
  static const String pharmacyCheckout = '/user/pharmacy-checkout';
  static const String pharmacyQueueStatus = '/user/pharmacy-queue-status';
  static const String pharmacyPickupQr = '/user/pharmacy-pickup-qr';

  static Map<String, WidgetBuilder> get routes => {
    splash: (context) => const SplashScreen(),
    login: (context) => const LoginScreen(),
    register: (context) => const RegisterScreen(),
    userDashboard: (context) => const UserDashboardScreen(),
    adminDashboard: (context) => const AdminDashboardScreen(),
    uploadDocument: (context) => const UploadDocumentScreen(),
    submissionDetail: (context) => const SubmissionDetailScreen(),
    medicineList: (context) => const MedicineListScreen(),
    medicineDetail: (context) => const MedicineDetailScreen(),
    medicineCalendar: (context) => const MedicineCalendarScreen(),
    submissionHistory: (context) => const SubmissionHistoryScreen(),
    adherenceHistory: (context) => const AdherenceHistoryScreen(),
    profile: (context) => const ProfileScreen(),
    settings: (context) => const SettingsScreen(),
    adminSubmissionList: (context) => const AdminSubmissionListScreen(),
    adminSubmissionDetail: (context) => const AdminSubmissionDetailScreen(),
    adminPharmacyQueue: (context) => const AdminPharmacyQueueScreen(),
    adminPharmacies: (context) => const AdminPharmaciesScreen(),
    adminProfile: (context) => const AdminProfileScreen(),
    adminSettings: (context) => const AdminSettingsScreen(),
    adminMedicines: (context) => const AdminMedicinesScreen(),
    consultations: (context) => const ConsultationsScreen(),
    adminConsultations: (context) => const AdminConsultationsScreen(),
    adminPrescriptions: (context) => const AdminPrescriptionsScreen(),

    // User Pharmacy Flow
    pharmacyCheckout: (context) => const PharmacyCheckoutScreen(),
    pharmacyQueueStatus: (context) => const PharmacyQueueStatusScreen(),
    pharmacyPickupQr: (context) => const PharmacyPickupQrScreen(),
  };
}
