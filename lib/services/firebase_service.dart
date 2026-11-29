import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class FirebaseService {
  FirebaseService._();

  static final auth = FirebaseAuth.instance;
  static final database = FirebaseDatabase.instance;
  static const adminEmail = 'wteam9277@gmail.com';

  static bool get isAdmin =>
      auth.currentUser?.email?.toLowerCase() == adminEmail;

  static Future<void> syncProfile({
    required User user,
    Map<String, dynamic> details = const {},
  }) async {
    final admin = user.email?.toLowerCase() == adminEmail;
    final ref = database.ref('${admin ? 'admins' : 'users'}/${user.uid}');
    final snapshot = await ref.get();
    final existing = snapshot.value is Map
        ? Map<String, dynamic>.from(snapshot.value as Map)
        : <String, dynamic>{};
    await ref.update({
      ...existing,
      ...details,
      'uid': user.uid,
      'nama': details['nama'] ?? existing['nama'] ?? user.displayName ?? '',
      'email': user.email ?? '',
      'nomorTelepon': details['nomorTelepon'] ?? existing['nomorTelepon'] ?? '',
      'tanggalLahir': details['tanggalLahir'] ?? existing['tanggalLahir'] ?? '',
      'jenisKelamin': details['jenisKelamin'] ?? existing['jenisKelamin'] ?? '',
      'alamat': details['alamat'] ?? existing['alamat'] ?? '',
      'role': admin ? 'admin' : 'user',
      'createdAt': existing['createdAt'] ?? ServerValue.timestamp,
    });
  }
}
