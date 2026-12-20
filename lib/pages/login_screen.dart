import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import '../utils/constants.dart';
import '../widgets/morphing_button.dart';

/// Layar autentikasi yang diperbarui:
/// - Masuk / daftar dengan email & kata sandi (Firebase Auth)
/// - Tetap menyediakan Google Sign-In & mode Tamu lama
/// - Validasi inline, sandwih ballon error, tombol morphing saat memproses.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _sandiCtrl = TextEditingController();

  bool _daftar = false;
  bool _obscure = true;
  bool _submitting = false;
  bool _googleLoading = false;
  String? _errorLokal;

  @override
  void dispose() {
    _namaCtrl.dispose();
    _emailCtrl.dispose();
    _sandiCtrl.dispose();
    super.dispose();
  }

  void _gantiMode(bool daftar) {
    setState(() {
      _daftar = daftar;
      _errorLokal = null;
      _formKey.currentState?.reset();
    });
  }

  Future<void> _kirim() async {
    if (!_formKey.currentState!.validate()) return;
    final user = context.read<UserProvider>();
    setState(() {
      _submitting = true;
      _errorLokal = null;
    });

    final email = _emailCtrl.text.trim();
    final sandi = _sandiCtrl.text;
    final berhasil = _daftar
        ? await user.daftarDenganEmail(
            nama: _namaCtrl.text.trim(),
            email: email,
            password: sandi,
          )
        : await user.loginDenganEmail(email: email, password: sandi);

    if (!mounted) return;
    setState(() => _submitting = false);
    if (!berhasil && user.errorAuth == null) {
      setState(() => _errorLokal = 'Gagal masuk. Periksa koneksi Anda.');
    }
  }

  Future<void> _google() async {
    final user = context.read<UserProvider>();
    setState(() {
      _googleLoading = true;
      _errorLokal = null;
    });
    await user.loginDenganGoogle();
    if (!mounted) return;
    setState(() => _googleLoading = false);
  }

  Future<void> _lupaSandi() async {
    if (_emailCtrl.text.trim().isEmpty ||
        !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(_emailCtrl.text.trim())) {
      setState(() => _errorLokal = 'Isi email terlebih dahulu untuk reset sandi.');
      return;
    }
    setState(() => _errorLokal = null);
    await context.read<UserProvider>().kirimResetPassword(_emailCtrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final error = _errorLokal ?? user.errorAuth;

    return Scaffold(
      body: Stack(
        children: [
          // Latar gradient + dekorasi melengkapi identitas AutoHome.
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    kAutoBlueDark,
                    kAutoBlue,
                    kAutoBlueMid,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -120,
            right: -90,
            child: _Lingkaran(
              ukuran: 280,
              warna: Colors.white.withValues(alpha: 0.07),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -80,
            child: _Lingkaran(
              ukuran: 240,
              warna: Colors.white.withValues(alpha: 0.06),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.6, end: 1),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.easeOutBack,
                        builder: (context, value, child) => Transform.scale(
                          scale: value,
                          child: child,
                        ),
                        child: Container(
                          width: 74,
                          height: 74,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.18),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.directions_car_filled,
                            size: 40,
                            color: kAutoBlue,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'AutoHome',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Servis mobil & montir panggilan\ndirect ke lokasi Anda',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _FiturChip(
                              icon: Icons.medical_information_outlined,
                              label: 'Diagnosa cepat'),
                          _FiturChip(icon: Icons.handyman, label: 'Montir panggilan'),
                          _FiturChip(icon: Icons.local_shipping, label: 'Lacak pesanan'),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.16),
                              blurRadius: 22,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Tab Masuk / Daftar
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: kAppBackground,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    _TabPilihan(
                                      label: 'Masuk',
                                      aktif: !_daftar,
                                      onTap: () => _gantiMode(false),
                                    ),
                                    _TabPilihan(
                                      label: 'Daftar',
                                      aktif: _daftar,
                                      onTap: () => _gantiMode(true),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),
                              Text(
                                _daftar
                                    ? 'Buat akun baru'
                                    : 'Selamat datang kembali',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: kTextPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _daftar
                                    ? 'Isi data berikut untuk mulai memesan servis.'
                                    : 'Masuk untuk menyinkronkan profil & pesanan Anda.',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: kTextSecondary,
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (_daftar) ...[
                                TextFormField(
                                  controller: _namaCtrl,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: const InputDecoration(
                                    labelText: 'Nama tampilan',
                                    prefixIcon: Icon(Icons.person_outline),
                                  ),
                                  validator: (v) => (v == null || v.trim().length < 2)
                                      ? 'Nama minimal 2 karakter'
                                      : null,
                                ),
                                const SizedBox(height: 12),
                              ],
                              TextFormField(
                                controller: _emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                autocorrect: false,
                                decoration: const InputDecoration(
                                  labelText: 'Alamat email',
                                  prefixIcon: Icon(Icons.alternate_email),
                                ),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return 'Email wajib diisi';
                                  }
                                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+')
                                      .hasMatch(v.trim())) {
                                    return 'Format email tidak valid';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _sandiCtrl,
                                obscureText: _obscure,
                                decoration: InputDecoration(
                                  labelText: 'Kata sandi',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    tooltip:
                                        _obscure ? 'Tampilkan sandi' : 'Sembunyikan sandi',
                                    icon: Icon(_obscure
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined),
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                  ),
                                ),
                                validator: (v) {
                                  if (v == null || v.isEmpty) {
                                    return 'Kata sandi wajib diisi';
                                  }
                                  if (v.length < 6) {
                                    return 'Minimal 6 karakter';
                                  }
                                  return null;
                                },
                              ),
                              if (!_daftar)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: _lupaSandi,
                                    child: const Text(
                                      'Lupa kata sandi?',
                                      style: TextStyle(fontSize: 12.5),
                                    ),
                                  ),
                                ),
                              if (error != null) ...[
                                const SizedBox(height: 4),
                                _PesanBanner(
                                  teks: error,
                                  berbahaya: true,
                                  ikon: Icons.error_outline,
                                ),
                              ],
                              if (user.infoAuth != null && error == null) ...[
                                const SizedBox(height: 4),
                                _PesanBanner(
                                  teks: user.infoAuth!,
                                  berbahaya: false,
                                  ikon: Icons.mark_email_read_outlined,
                                ),
                              ],
                              const SizedBox(height: 14),
                              MorphingButton(
                                label: _daftar ? 'Buat Akun' : 'Masuk',
                                icon: _daftar ? Icons.person_add_alt_1 : Icons.login,
                                isLoading: _submitting,
                                onPressed: _kirim,
                              ),
                              const SizedBox(height: 16),
                              const Row(
                                children: [
                                  Expanded(
                                      child: Divider(color: kDivider, height: 1)),
                                  Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 10),
                                    child: Text(
                                      'atau',
                                      style: TextStyle(
                                          fontSize: 12, color: kTextSecondary),
                                    ),
                                  ),
                                  Expanded(
                                      child: Divider(color: kDivider, height: 1)),
                                ],
                              ),
                              const SizedBox(height: 14),
                              MorphingButton(
                                label: 'Lanjut dengan Google',
                                icon: Icons.g_mobiledata,
                                outlined: true,
                                foregroundColor: kTextPrimary,
                                isLoading: _googleLoading,
                                onPressed: _google,
                              ),
                              const SizedBox(height: 2),
                              TextButton(
                                onPressed: user.sedangLogin
                                    ? null
                                    : () => context.read<UserProvider>().masukSebagaiTamu(),
                                child: const Text(
                                  'Lanjutkan sebagai Tamu',
                                  style: TextStyle(color: kTextSecondary),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Dengan melanjutkan, Anda menyetujui penggunaan data '
                        'hanya untuk layanan AutoHome.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white60,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Lingkaran extends StatelessWidget {
  final double ukuran;
  final Color warna;

  const _Lingkaran({required this.ukuran, required this.warna});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
    );
  }
}

class _FiturChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FiturChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 5),
          Text(label,
              style: const TextStyle(fontSize: 11, color: Colors.white)),
        ],
      ),
    );
  }
}

class _TabPilihan extends StatelessWidget {
  final String label;
  final bool aktif;
  final VoidCallback onTap;

  const _TabPilihan({
    required this.label,
    required this.aktif,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: aktif ? kAutoBlue : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(9),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
              color: aktif ? Colors.white : kTextSecondary,
              fontSize: 14,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(label, textAlign: TextAlign.center),
            ),
          ),
        ),
      ),
    );
  }
}

class _PesanBanner extends StatelessWidget {
  final String teks;
  final bool berbahaya;
  final IconData ikon;

  const _PesanBanner({
    required this.teks,
    required this.berbahaya,
    required this.ikon,
  });

  @override
  Widget build(BuildContext context) {
    final warna = berbahaya ? kDanger : kSuccess;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: warna.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(ikon, size: 17, color: warna),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              teks,
              style: TextStyle(fontSize: 12, color: warna),
            ),
          ),
        ],
      ),
    );
  }
}
