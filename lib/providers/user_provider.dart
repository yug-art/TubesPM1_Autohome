import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';
import '../services/prefs_service.dart';

/// State global pengguna & autentikasi.
/// Menggabungkan sesi Firebase Authentication dengan SharedPreferences agar
/// profil pengguna tetap sinkron. Opsi Google & Tamu yang lama tetap dipertahankan,
/// ditambah masuk/daftar dengan email & kata sandi.
class UserProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final PrefsService _prefs = PrefsService();

  User? _firebaseUser;
  String _nama = PrefsService.namaDefault;
  String _telepon = '';
  String _alamat = '';
  bool _modeTamu = false;
  bool _sedangLogin = false;
  String? _errorAuth;
  String? _infoAuth;

  User? get firebaseUser => _firebaseUser;
  String get nama => _nama;
  String? get email => _firebaseUser?.email;
  String? get photoUrl => _firebaseUser?.photoURL;
  String? get uid => _firebaseUser?.uid;
  String get telepon => _telepon;
  String get alamat => _alamat;
  bool get isGoogleLoggedIn => _firebaseUser != null;
  bool get isEmailLoggedIn => _firebaseUser?.providerData
          .any((p) => p.providerId == 'password') ??
      false;
  bool get isAuthenticated => _firebaseUser != null || _modeTamu;
  bool get sedangLogin => _sedangLogin;
  String? get errorAuth => _errorAuth;
  String? get infoAuth => _infoAuth;

  /// Dipanggil saat aplikasi dimulai untuk memeriksa sesi login
  /// maupun profil tersimpan di SharedPreferences.
  Future<void> muat() async {
    _firebaseUser = _authService.currentUser;
    final hasil = await Future.wait([
      _prefs.ambilNama(),
      _prefs.ambilTelepon(),
      _prefs.ambilAlamat(),
    ]);

    final namaTersimpan = hasil[0];
    _telepon = hasil[1];
    _alamat = hasil[2];

    if (_firebaseUser != null) {
      final displayName = _firebaseUser!.displayName?.trim();
      if (namaTersimpan != PrefsService.namaDefault) {
        _nama = namaTersimpan;
      } else if (displayName != null && displayName.isNotEmpty) {
        _nama = displayName;
        await _prefs.simpanNama(displayName);
      } else {
        _nama = _namaDariEmail(_firebaseUser!.email);
      }
    } else {
      _nama = namaTersimpan;
    }

    _authService.authStateChanges.listen((user) {
      _firebaseUser = user;
      if (user == null) _modeTamu = false;
      notifyListeners();
    });

    notifyListeners();
  }

  String _namaDariEmail(String? email) {
    if (email == null || !email.contains('@')) return PrefsService.namaDefault;
    return email.split('@').first;
  }

  /// Dipakai semua metode login agar perilakunya konsisten.
  Future<void> _selesaiLogin(User user, {String? namaOverride}) async {
    _firebaseUser = user;
    _modeTamu = false;
    _errorAuth = null;
    _infoAuth = null;

    final kandidat = namaOverride?.trim().isNotEmpty == true
        ? namaOverride!.trim()
        : (user.displayName?.trim().isNotEmpty == true
            ? user.displayName!.trim()
            : _namaDariEmail(user.email));

    _nama = kandidat.isNotEmpty ? kandidat : PrefsService.namaDefault;
    await _prefs.simpanNama(_nama);
    _sedangLogin = false;
    notifyListeners();
  }

  /// Login Google (fitur lama, tetap ada).
  Future<bool> loginDenganGoogle() async {
    _sedangLogin = true;
    _errorAuth = null;
    _infoAuth = null;
    notifyListeners();

    try {
      final user = await _authService.signInWithGoogle();
      if (user == null) {
        _sedangLogin = false;
        notifyListeners();
        return false; // dibatalkan pengguna
      }
      await _selesaiLogin(user);
      return true;
    } catch (e) {
      _sedangLogin = false;
      _errorAuth = _authService.pesanError(e);
      notifyListeners();
      return false;
    }
  }

  /// Login dengan email & kata sandi (fitur baru).
  Future<bool> loginDenganEmail({
    required String email,
    required String password,
  }) async {
    _sedangLogin = true;
    _errorAuth = null;
    _infoAuth = null;
    notifyListeners();

    try {
      final user = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      if (user == null) {
        _sedangLogin = false;
        _errorAuth = 'Akun tidak ditemukan.';
        notifyListeners();
        return false;
      }
      await _selesaiLogin(user);
      return true;
    } catch (e) {
      _sedangLogin = false;
      _errorAuth = _authService.pesanError(e);
      notifyListeners();
      return false;
    }
  }

  /// Daftar akun baru dengan email & kata sandi (fitur baru).
  Future<bool> daftarDenganEmail({
    required String nama,
    required String email,
    required String password,
  }) async {
    _sedangLogin = true;
    _errorAuth = null;
    _infoAuth = null;
    notifyListeners();

    try {
      final user = await _authService.registerWithEmail(
        nama: nama,
        email: email,
        password: password,
      );
      if (user == null) {
        _sedangLogin = false;
        _errorAuth = 'Pendaftaran gagal. Coba lagi.';
        notifyListeners();
        return false;
      }
      await _selesaiLogin(user, namaOverride: nama);
      return true;
    } catch (e) {
      _sedangLogin = false;
      _errorAuth = _authService.pesanError(e);
      notifyListeners();
      return false;
    }
  }

  /// Kirim tautan atur ulang kata sandi (fitur baru).
  Future<bool> kirimResetPassword(String email) async {
    _errorAuth = null;
    _infoAuth = null;
    notifyListeners();
    try {
      await _authService.sendPasswordReset(email);
      _infoAuth = 'Tautan atur ulang kata sandi dikirim ke $email.';
      notifyListeners();
      return true;
    } catch (e) {
      _errorAuth = _authService.pesanError(e);
      notifyListeners();
      return false;
    }
  }

  /// Masuk tanpa akun Google (cadangan offline, fitur lama).
  void masukSebagaiTamu() {
    _modeTamu = true;
    _errorAuth = null;
    _infoAuth = null;
    notifyListeners();
  }

  /// Logout dari semua sesi.
  Future<void> logout() async {
    await _authService.signOut();
    await _prefs.hapusNama();
    await _prefs.hapusProfilLanjutan();
    _firebaseUser = null;
    _modeTamu = false;
    _nama = PrefsService.namaDefault;
    _telepon = '';
    _alamat = '';
    _errorAuth = null;
    _infoAuth = null;
    notifyListeners();
  }

  Future<void> simpanNama(String namaBaru) async {
    await _prefs.simpanNama(namaBaru);
    _nama = namaBaru;
    notifyListeners();
  }

  Future<void> resetNama() async {
    await _prefs.hapusNama();
    final googleName = _firebaseUser?.displayName?.trim();
    _nama = (googleName != null && googleName.isNotEmpty)
        ? googleName
        : _namaDariEmail(_firebaseUser?.email);
    notifyListeners();
  }

  /// Simpan seluruh profil yang diedit di halaman Pengaturan.
  Future<void> simpanProfil({
    required String nama,
    required String telepon,
    required String alamat,
  }) async {
    await _prefs.simpanNama(nama.trim());
    await _prefs.simpanTelepon(telepon);
    await _prefs.simpanAlamat(alamat);
    _nama = nama.trim().isEmpty ? PrefsService.namaDefault : nama.trim();
    _telepon = telepon.trim();
    _alamat = alamat.trim();
    notifyListeners();
  }
}
