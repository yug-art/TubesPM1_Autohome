import 'package:flutter/material.dart';

import '../utils/constants.dart';
import '../widgets/bubble_tab_bar.dart';
import '../widgets/skeleton_loader.dart';
import 'aktivitas_screen.dart';
import 'diagnosa_screen.dart';
import 'home_screen.dart';
import 'pesanan_screen.dart';
import 'settings_screen.dart';

/// Kerangka utama aplikasi: menggantikan navigasi tersembunyi dengan
/// bubble tab bar animasi. State tiap halaman tetap terjaga (IndexedStack).
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  bool _switching = false;

  static const List<BubbleTabItem> _tabs = [
    BubbleTabItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Beranda'),
    BubbleTabItem(
        icon: Icons.medical_information_outlined,
        activeIcon: Icons.medical_information,
        label: 'Diagnosa'),
    BubbleTabItem(
        icon: Icons.receipt_long_outlined,
        activeIcon: Icons.receipt_long,
        label: 'Pesanan'),
    BubbleTabItem(
        icon: Icons.bolt_outlined, activeIcon: Icons.bolt, label: 'Aktivitas'),
    BubbleTabItem(
        icon: Icons.person_outline, activeIcon: Icons.person, label: 'Akun'),
  ];

  static const List<Widget> _pages = [
    AutoHomeHomeScreen(),
    DiagnosaScreen(),
    PesananScreen(),
    AktivitasScreen(),
    SettingsScreen(),
  ];

  void _pilih(int i) {
    if (i == _index) return;
    setState(() {
      _index = i;
      _switching = true;
    });
    Future<void>.delayed(const Duration(milliseconds: 240), () {
      if (!mounted) return;
      setState(() => _switching = false);
    });
  }

  Widget _skeletonHalaman(int index) {
    switch (index) {
      case 1:
        return const DiagnosaSkeleton(count: 5);
      case 2:
        return const OrderListSkeleton(count: 3);
      case 3:
        return const PackageListSkeleton(count: 3);
      case 4:
        return const SettingsSkeleton();
      default:
        return const PackageListSkeleton(count: 4);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAppBackground,
      body: Stack(
        children: [
          Positioned.fill(
            child: IndexedStack(index: _index, children: _pages),
          ),
          // Skeleton singkat saat berpindah halaman.
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: _switching
                  ? Container(
                      key: ValueKey<int>(_index),
                      color: kAppBackground,
                      padding: const EdgeInsets.fromLTRB(16, 90, 16, 110),
                      child: _skeletonHalaman(_index),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BubbleTabBar(
        items: _tabs,
        currentIndex: _index,
        onTap: _pilih,
      ),
    );
  }
}
