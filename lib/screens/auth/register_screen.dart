import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;

import '../../core/routes/app_routes.dart';
import '../../services/firebase_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dateOfBirthController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _allergiesController = TextEditingController();
  String _gender = 'Laki-laki';
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  static const Color _primaryPinkRed = Color(0xFFE52557);
  static const Color _softPinkBadge = Color(0xFFFFEDF2);
  static const Color _darkText = Color(0xFF1E293B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Top-right soft pink background blob
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE4EC).withOpacity(0.55),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Bottom-right soft pink background wave/blob
          Positioned(
            bottom: -50,
            right: -40,
            child: Container(
              width: 200,
              height: 180,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE4EC).withOpacity(0.55),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(140),
                  topRight: Radius.circular(80),
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top App Bar
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      // Circular Back Button
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFECF0),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            size: 20,
                            color: _primaryPinkRed,
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Daftar Akun',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _primaryPinkRed,
                          ),
                        ),
                      ),
                      const SizedBox(width: 38), // Balance for back button
                    ],
                  ),
                ),

                // Form body
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 28),
                        _buildFormFields(),
                        const SizedBox(height: 28),
                        _buildRegisterButton(),
                        const SizedBox(height: 16),
                        _buildLoginLink(),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Large soft pink circular avatar with user icon
        Container(
          width: 76,
          height: 76,
          decoration: const BoxDecoration(
            color: Color(0xFFFFE2E8),
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Icon(
              Icons.person_add_rounded,
              size: 38,
              color: _primaryPinkRed,
            ),
          ),
        ),
        const SizedBox(height: 16),
        RichText(
          textAlign: TextAlign.center,
          text: const TextSpan(
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _darkText,
            ),
            children: [
              TextSpan(text: 'Lengkapi Data '),
              TextSpan(
                text: 'Akun Anda',
                style: TextStyle(color: _primaryPinkRed),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Data ini akan digunakan untuk mengakses\nlayanan MediTrack.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5,
            color: Color(0xFF64748B),
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildFormFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Nama Lengkap
        _buildFieldRow(
          icon: Icons.person_outline_rounded,
          label: 'Nama Lengkap',
          child: _buildInputContainer(
            child: TextField(
              controller: _nameController,
              style: const TextStyle(fontSize: 13.5, color: _darkText),
              decoration: _buildInputDecoration(hint: 'Masukkan nama lengkap'),
            ),
          ),
        ),
        const SizedBox(height: 18),

        // 2. Email
        _buildFieldRow(
          icon: Icons.email_outlined,
          label: 'Email',
          child: _buildInputContainer(
            child: TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              style: const TextStyle(fontSize: 13.5, color: _darkText),
              decoration: _buildInputDecoration(
                hint: 'Masukkan alamat email',
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),

        // 3. Tanggal Lahir
        _buildFieldRow(
          icon: Icons.calendar_today_outlined,
          label: 'Tanggal Lahir',
          child: _buildInputContainer(
            child: TextField(
              controller: _dateOfBirthController,
              readOnly: true,
              style: const TextStyle(fontSize: 13.5, color: _darkText),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime(2000),
                  firstDate: DateTime(1940),
                  lastDate: DateTime.now(),
                  builder: (context, child) => Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: _primaryPinkRed,
                      ),
                    ),
                    child: child!,
                  ),
                );
                if (picked != null) {
                  _dateOfBirthController.text =
                      '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
                }
              },
              decoration: _buildInputDecoration(
                hint: 'Pilih tanggal lahir',
                suffix: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF64748B),
                  size: 20,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),

        // 3. Jenis Kelamin
        _buildFieldRow(
          icon: Icons.wc_rounded,
          label: 'Jenis Kelamin',
          child: Row(
            children: [
              _buildGenderPill('Laki-laki'),
              const SizedBox(width: 14),
              _buildGenderPill('Perempuan'),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 4. Password
        _buildFieldRow(
          icon: Icons.lock_outline_rounded,
          label: 'Password',
          child: _buildInputContainer(
            child: TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              style: const TextStyle(fontSize: 13.5, color: _darkText),
              decoration: _buildInputDecoration(
                hint: 'Masukkan password',
                suffix: GestureDetector(
                  onTap: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  child: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: const Color(0xFF94A3B8),
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),

        // 5. Konfirmasi Password
        _buildFieldRow(
          icon: Icons.lock_outline_rounded,
          label: 'Konfirmasi Password',
          child: _buildInputContainer(
            child: TextField(
              controller: _confirmPasswordController,
              obscureText: _obscureConfirmPassword,
              style: const TextStyle(fontSize: 13.5, color: _darkText),
              decoration: _buildInputDecoration(
                hint: 'Ulangi password',
                suffix: GestureDetector(
                  onTap: () => setState(
                    () => _obscureConfirmPassword = !_obscureConfirmPassword,
                  ),
                  child: Icon(
                    _obscureConfirmPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: const Color(0xFF94A3B8),
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),

        // 6. No. HP / WhatsApp (Opsional)
        _buildFieldRow(
          icon: Icons.phone_outlined,
          label: 'No. HP / WhatsApp',
          optionalSuffix: ' (Opsional)',
          child: _buildInputContainer(
            child: TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              style: const TextStyle(fontSize: 13.5, color: _darkText),
              decoration: _buildInputDecoration(
                hint: 'Masukkan nomor HP (opsional)',
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFieldRow({
    required IconData icon,
    required String label,
    String? optionalSuffix,
    required Widget child,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Soft pink circle badge with pink-red icon
        Container(
          width: 38,
          height: 38,
          margin: const EdgeInsets.only(top: 2),
          decoration: const BoxDecoration(
            color: _softPinkBadge,
            shape: BoxShape.circle,
          ),
          child: Center(child: Icon(icon, size: 20, color: _primaryPinkRed)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (optionalSuffix == null)
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: _darkText,
                  ),
                )
              else
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: _darkText,
                    ),
                    children: [
                      TextSpan(text: label),
                      TextSpan(
                        text: optionalSuffix,
                        style: const TextStyle(
                          fontWeight: FontWeight.normal,
                          color: Color(0xFF94A3B8),
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 6),
              child,
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInputContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      height: 46,
      alignment: Alignment.center,
      child: child,
    );
  }

  InputDecoration _buildInputDecoration({
    required String hint,
    Widget? suffix,
  }) {
    return InputDecoration(
      isDense: true,
      contentPadding: EdgeInsets.zero,
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      suffixIcon: suffix != null
          ? Padding(padding: const EdgeInsets.only(left: 8), child: suffix)
          : null,
      suffixIconConstraints: const BoxConstraints(minWidth: 24, minHeight: 24),
    );
  }

  Widget _buildGenderPill(String label) {
    final bool isSelected = _gender == label;

    return InkWell(
      onTap: () => setState(() => _gender = label),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFEDF2) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFFFC0D0)
                : const Color(0xFFE2E8F0),
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Radio circle
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? _primaryPinkRed : const Color(0xFFCBD5E1),
                  width: 1.8,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: _primaryPinkRed,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? _darkText : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegisterButton() {
    return SizedBox(
      height: 50,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _register,
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryPinkRed,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
        ),
        child: _isLoading
            ? const Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_add_rounded, size: 20, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    'Daftar Sekarang',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.2,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 20,
                    color: Colors.white,
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _register() async {
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim().replaceAll(
      RegExp(r'[\s()-]'),
      '',
    );
    String? validationMessage;
    if (_nameController.text.trim().isEmpty) {
      validationMessage = 'Nama lengkap wajib diisi.';
    } else if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      validationMessage = 'Masukkan alamat email yang valid.';
    } else if (phone.isNotEmpty &&
        !RegExp(r'^\+?\d{8,15}$').hasMatch(phone)) {
      validationMessage = 'Nomor telepon harus berisi 8–15 angka.';
    } else if (_dateOfBirthController.text.isEmpty) {
      validationMessage = 'Tanggal lahir wajib dipilih.';
    } else if (_passwordController.text.runes.length < 6) {
      validationMessage = 'Kata sandi minimal 6 karakter.';
    } else if (_passwordController.text != _confirmPasswordController.text) {
      validationMessage = 'Konfirmasi kata sandi belum cocok.';
    }
    if (validationMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(validationMessage)),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      final credential = await FirebaseService.auth
          .createUserWithEmailAndPassword(
            email: email,
            password: _passwordController.text,
          );
      await credential.user!.updateDisplayName(_nameController.text.trim());
      try {
        await FirebaseService.syncProfile(
          user: credential.user!,
          details: {
            'nama': _nameController.text.trim(),
            'nomorTelepon': phone,
            'tanggalLahir': _dateOfBirthController.text,
            'jenisKelamin': _gender,
            'alamat': '',
          },
        );
      } on FirebaseException catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Akun sudah dibuat, tetapi profil gagal disimpan (${e.code}). Terapkan database.rules.json di Realtime Database.',
              ),
            ),
          );
          await FirebaseService.auth.signOut();
        }
        return;
      }
      if (mounted)
        Navigator.pushNamedAndRemoveUntil(
          context,
          FirebaseService.isAdmin
              ? AppRoutes.adminDashboard
              : AppRoutes.userDashboard,
          (_) => false,
        );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      final alreadyExists = e.code == 'email-already-in-use';
      final message = switch (e.code) {
        'email-already-in-use' => 'Email sudah terdaftar. Silakan masuk.',
        'operation-not-allowed' =>
          'Pendaftaran email belum aktif. Aktifkan Email/Password di Firebase Authentication.',
        'weak-password' =>
          'Firebase menolak kata sandi (${e.code}). Periksa aturan Password policy di Firebase Authentication > Settings. ${e.message ?? ''}',
        'invalid-email' => 'Masukkan alamat email yang valid.',
        'network-request-failed' =>
          'Tidak dapat terhubung. Periksa koneksi internet lalu coba lagi.',
        _ => e.message ?? 'Pendaftaran gagal (${e.code}).',
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      if (alreadyExists)
        Navigator.pushReplacementNamed(context, AppRoutes.login);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Pendaftaran gagal: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Sudah punya akun? ',
          style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
        ),
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Text(
            'Masuk',
            style: TextStyle(
              color: _primaryPinkRed,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dateOfBirthController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _allergiesController.dispose();
    super.dispose();
  }
}
