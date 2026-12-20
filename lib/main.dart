import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/login_screen.dart';
import 'pages/main_shell.dart';
import 'providers/package_provider.dart';
import 'providers/pesanan_provider.dart';
import 'providers/realtime_provider.dart';
import 'providers/user_provider.dart';
import 'services/notification_service.dart';
import 'services/push_service.dart';
import 'utils/constants.dart';
import 'widgets/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Splash tampil lebih dulu, inisialisasi berjalan di baliknya.
  runApp(const AutoHomeApp());
}

/// Entry point baru: menampilkan splash spinner saat aplikasi masuk,
/// lalu membangun provider & masuk ke login/beranda.
class AutoHomeApp extends StatefulWidget {
  const AutoHomeApp({super.key});

  @override
  State<AutoHomeApp> createState() => _AutoHomeAppState();
}

class _AutoHomeAppState extends State<AutoHomeApp> {
  UserProvider? _user;
  PackageProvider? _paket;
  RealtimeProvider? _realtime;
  PesananProvider? _pesanan;

  String _status = 'Menyiapkan aplikasi...';
  double _progress = 0.04;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  void _tahap(String pesan, double progres) {
    if (!mounted) return;
    setState(() {
      _status = pesan;
      _progress = progres;
    });
  }

  Future<void> _bootstrap() async {
    // Notifikasi lokal: WebSocket & FCM foreground.
    _tahap('Menyiapkan notifikasi...', 0.18);
    try {
      await NotificationService().init();
      await NotificationService().requestPermission();
    } catch (e) {
      debugPrint('Notifikasi tidak siap: $e');
    }

    _tahap('Menghubungkan layanan Firebase...', 0.4);
    try {
      await PushService.siapkanFirebase();
    } catch (e) {
      debugPrint('Firebase tidak siap: $e');
    }

    _tahap('Memulihkan sesi akun...', 0.62);
    final user = UserProvider();
    try {
      await user.muat();
    } catch (e) {
      debugPrint('Sesi tidak dipulihkan: $e');
    }

    _tahap('Memuat paket servis...', 0.82);
    late final RealtimeProvider realtime;
    final paket = PackageProvider(
      onChanged: (aksi, nama) => realtime.kirimPerubahan(aksi, nama),
    );
    paket.load();

    realtime = RealtimeProvider(
      namaPengguna: () => user.nama,
      onRemoteChange: () => paket.load(showLoader: false),
    );
    realtime.connect();

    final pesanan = PesananProvider();
    try {
      await pesanan.init();
    } catch (e) {
      debugPrint('Pesanan tidak dimuat: $e');
    }

    // Beri waktu animasi splash terlihat, bukan kilat.
    await Future<void>.delayed(const Duration(milliseconds: 650));
    _tahap('Siap digunakan', 1);

    if (!mounted) return;
    setState(() {
      _user = user;
      _paket = paket;
      _realtime = realtime;
      _pesanan = pesanan;
      _ready = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready || _user == null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: _theme(),
        home: SplashScreen(status: _status, progress: _progress),
      );
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<UserProvider>.value(value: _user!),
        ChangeNotifierProvider<PackageProvider>.value(value: _paket!),
        ChangeNotifierProvider<RealtimeProvider>.value(value: _realtime!),
        ChangeNotifierProvider<PesananProvider>.value(value: _pesanan!),
      ],
      child: MaterialApp(
        title: 'AutoHome',
        debugShowCheckedModeBanner: false,
        theme: _theme(),
        home: Consumer<UserProvider>(
          builder: (context, user, _) => user.isAuthenticated
              ? const MainShell()
              : const LoginScreen(),
        ),
      ),
    );
  }
}

ThemeData _theme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: kAutoBlue,
    primary: kAutoBlue,
    secondary: kAutoAccent,
    surface: kSurface,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: kAppBackground,
    appBarTheme: const AppBarTheme(
      backgroundColor: kAutoBlue,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    ),
    cardTheme: CardThemeData(
      color: kSurface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kRadiusCard),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kAutoBlue,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: kAutoBlue,
        side: const BorderSide(color: kAutoBlue),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kDivider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kAutoBlue, width: 2),
      ),
    ),
    chipTheme: ThemeData().chipTheme.copyWith(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kRadiusChip),
          ),
        ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: kSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    ),
  );
}
