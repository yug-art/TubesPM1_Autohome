import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  /// Web Client ID (client_type 3) dari google-services.json.
  /// Jangan pakai Android Client ID (client_type 1) -- Firebase Auth butuh
  /// audience Web Client ID untuk memvalidasi idToken Google.
  static const String _serverClientId =
      '489237765729-suf1rsmomvrk8it0kbne0349ojpmbv1b.apps.googleusercontent.com';

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  bool _googleInitialized = false;

  bool get _firebaseSiap => Firebase.apps.isNotEmpty;
  FirebaseAuth? get _auth => _firebaseSiap ? FirebaseAuth.instance : null;

  User? get currentUser => _auth?.currentUser;
  Stream<User?> get authStateChanges =>
      _auth?.authStateChanges() ?? const Stream.empty();

  Future<void> _ensureGoogleInitialized() async {
    if (!_googleInitialized) {
      await _googleSignIn.initialize(
        serverClientId: _serverClientId,
      );
      _googleInitialized = true;
    }
  }

  Future<User?> signInWithGoogle() async {
    if (!_firebaseSiap) {
      throw Exception(
          'Firebase belum terkonfigurasi. Pastikan google-services.json sudah terpasang.');
    }

    await _ensureGoogleInitialized();

    try {
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate(
        scopeHint: const ['email', 'profile'],
      );
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
          await _auth!.signInWithCredential(credential);
      return userCredential.user;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      rethrow;
    }
  }

  /// Masuk dengan email & kata sandi (Firebase Authentication).
  /// Melengkapi opsi Google yang sudah ada, bukan menggantinya.
  Future<User?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (!_firebaseSiap) {
      throw Exception(
          'Firebase belum terkonfigurasi. Pastikan google-services.json sudah terpasang.');
    }
    final credential = await _auth!.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return credential.user;
  }

  /// Daftar akun baru dengan email & kata sandi.
  Future<User?> registerWithEmail({
    required String nama,
    required String email,
    required String password,
  }) async {
    if (!_firebaseSiap) {
      throw Exception(
          'Firebase belum terkonfigurasi. Pastikan google-services.json sudah terpasang.');
    }
    final credential = await _auth!.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user != null && nama.trim().isNotEmpty) {
      await user.updateDisplayName(nama.trim());
    }
    return user;
  }

  /// Kirim tautan atur ulang kata sandi ke email.
  Future<void> sendPasswordReset(String email) async {
    if (!_firebaseSiap) {
      throw Exception('Firebase belum terkonfigurasi.');
    }
    await _auth!.sendPasswordResetEmail(email: email.trim());
  }

  /// Pesan error ramah pengguna untuk FirebaseAuthException &
  /// GoogleSignInException (jangan tampilkan stack trace ke pengguna).
  String pesanError(Object error) {
    if (error is GoogleSignInException) {
      final deskripsi = (error.description ?? '').toLowerCase();
      switch (error.code) {
        case GoogleSignInExceptionCode.canceled:
          return 'Login Google dibatalkan.';
        case GoogleSignInExceptionCode.clientConfigurationError:
          return 'Konfigurasi Google di aplikasi belum tepat. Hubungi admin.';
        case GoogleSignInExceptionCode.providerConfigurationError:
          return 'Google Play Services tidak siap di perangkat ini. Coba lagi.';
        case GoogleSignInExceptionCode.uiUnavailable:
          return 'Tidak bisa menampilkan pilihan akun Google. Coba lagi.';
        case GoogleSignInExceptionCode.unknownError:
          if (deskripsi.contains('credential') ||
              deskripsi.contains('no account') ||
              deskripsi.contains('tidak ada')) {
            return 'Belum ada akun Google di perangkat ini. Tambahkan akun '
                'melalui Pengaturan → Akun Google, lalu coba lagi.';
          }
          return 'Gagal masuk dengan Google: ${error.description ?? 'coba lagi'}';
        default:
          return 'Gagal masuk dengan Google. Coba lagi.';
      }
    }
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Format email tidak valid.';
        case 'user-disabled':
          return 'Akun ini dinonaktifkan. Hubungi administrator.';
        case 'user-not-found':
          return 'Email belum terdaftar. Daftar terlebih dahulu.';
        case 'wrong-password':
          return 'Kata sandi salah. Coba lagi.';
        case 'email-already-in-use':
          return 'Email sudah digunakan. Silakan masuk.';
        case 'weak-password':
          return 'Kata sandi terlalu lemah (minimal 6 karakter).';
        case 'too-many-requests':
          return 'Terlalu banyak percobaan. Tunggu sebentar lagi.';
        case 'network-request-failed':
          return 'Tidak ada koneksi internet.';
        default:
          return error.message ?? 'Gagal memproses akun.';
      }
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<void> signOut() async {
    try {
      await _ensureGoogleInitialized();
      await _googleSignIn.signOut();
    } catch (e) {
      debugPrint('Google signOut error: $e');
    }

    if (_firebaseSiap) {
      await _auth!.signOut();
    }
  }
}
