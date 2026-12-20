import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/service_package.dart';
import '../providers/package_provider.dart';
import '../services/prefs_service.dart';
import '../utils/constants.dart';
import '../utils/format.dart';
import '../widgets/drill_down_menu.dart';
import '../widgets/morphing_button.dart';
import '../widgets/skeleton_loader.dart';
import '../widgets/sticky_header.dart';
import 'package_detail_screen.dart';

/// Gejala kerusakan + kata kunci yang dicocokkan dengan nama paket servis.
class _Gejala {
  final String label;
  final String kataKunci;

  const _Gejala(this.label, this.kataKunci);
}

const List<_Gejala> _kGejala = [
  _Gejala('Mesin sulit dihidupkan', 'aki'),
  _Gejala('Lampu dan klakson terasa melemah', 'aki'),
  _Gejala('Rem berdecit atau kurang pakem', 'rem'),
  _Gejala('Pedal rem terasa dalam', 'rem'),
  _Gejala('Oli sudah lama tidak diganti', 'oli'),
  _Gejala('Suara mesin kasar atau tarikan berat', 'oli'),
];

/// Grup gejala membuat pilihan lebih mudah dipahami (drill-down).
const List<_GrupGejala> _kGrup = [
  _GrupGejala('Kelistrikan & Aki', Icons.bolt_outlined, [0, 1]),
  _GrupGejala('Sistem Rem', Icons.speed_outlined, [2, 3]),
  _GrupGejala('Mesin & Oli', Icons.build_outlined, [4, 5]),
];

class _GrupGejala {
  const _GrupGejala(this.judul, this.ikon, this.indeks);

  final String judul;
  final IconData ikon;
  final List<int> indeks;
}

/// Diagnosa awal: pengguna memilih gejala, lalu aplikasi menyarankan paket.
/// Pilihan terakhir disimpan di SharedPreferences dan dipulihkan kembali.
class DiagnosaScreen extends StatefulWidget {
  const DiagnosaScreen({super.key});

  @override
  State<DiagnosaScreen> createState() => _DiagnosaScreenState();
}

class _DiagnosaScreenState extends State<DiagnosaScreen> {
  final ScrollController _scroll = ScrollController();
  final PrefsService _prefs = PrefsService();
  final Set<int> _dipilih = {};
  bool _tampilkanHasil = false;
  bool _dipulihkan = false;
  bool _menganalisis = false;

  @override
  void initState() {
    super.initState();
    _pulihkanGejala();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _pulihkanGejala() async {
    final tersimpan = await _prefs.ambilGejala();
    final valid = tersimpan.where((i) => i >= 0 && i < _kGejala.length).toSet();
    if (!mounted || valid.isEmpty) return;
    setState(() {
      _dipilih.addAll(valid);
      _dipulihkan = true;
    });
  }

  void _gulir({required bool keBawah}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        keBawah ? _scroll.position.maxScrollExtent : 0,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOut,
      );
    });
  }

  List<ServicePackage> _cocokkanPaket(List<ServicePackage> semuaPaket) {
    final kunci = _dipilih.map((i) => _kGejala[i].kataKunci).toSet();
    return semuaPaket.where((p) {
      final nama = p.name.toLowerCase();
      return kunci.any((k) => RegExp('\\b$k\\b').hasMatch(nama));
    }).toList();
  }

  void _toggle(int i) {
    setState(() {
      if (_dipilih.contains(i)) {
        _dipilih.remove(i);
      } else {
        _dipilih.add(i);
      }
      _tampilkanHasil = false;
      _dipulihkan = false;
    });
  }

  Future<void> _diagnosa() async {
    if (_dipilih.isEmpty || _menganalisis) return;
    _prefs.simpanGejala({..._dipilih});
    setState(() => _menganalisis = true);

    // Beri jeda singkat agar skeleton & morphing button terlihat.
    await Future<void>.delayed(const Duration(milliseconds: 620));
    if (!mounted) return;
    setState(() {
      _menganalisis = false;
      _tampilkanHasil = true;
      _dipulihkan = false;
    });
    _gulir(keBawah: true);
  }

  void _ulangi() {
    _prefs.hapusGejala();
    setState(() {
      _dipilih.clear();
      _tampilkanHasil = false;
      _dipulihkan = false;
    });
    _gulir(keBawah: false);
  }

  @override
  Widget build(BuildContext context) {
    final semuaPaket = context.watch<PackageProvider>().packages;
    final hasil = _tampilkanHasil ? _cocokkanPaket(semuaPaket) : null;

    return Scaffold(
      backgroundColor: kAppBackground,
      appBar: AppBar(
        title: const Text('Diagnosa Awal'),
        actions: [
          IconButton(
            tooltip: 'Ulangi diagnosa',
            onPressed: _ulangi,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: CustomScrollView(
        controller: _scroll,
        slivers: [
          StickyCard(
            height: 96,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [kAutoBlueDark, kAutoBlueMid],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(kRadiusCard),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Pilih gejala yang dialami mobil Anda',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _dipulihkan
                          ? 'Pilihan diagnosa terakhir dipulihkan • ${_dipilih.length} gejala'
                          : 'Boleh memilih lebih dari satu (${_dipilih.length} dipilih)',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                  16, 12, 16, kBubbleNavSpace + 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final grup in _kGrup) ...[
                    DrillDownGroup(
                      title: grup.judul,
                      icon: grup.ikon,
                      items: [
                        for (final i in grup.indeks)
                          DrillDownItem(
                            label: _kGejala[i].label,
                            icon: _dipilih.contains(i)
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            subtitle: _dipilih.contains(i)
                                ? 'Terpilih'
                                : 'Ketuk untuk memilih',
                            trailing: _dipilih.contains(i)
                                ? const Icon(Icons.check,
                                    color: kSuccess, size: 18)
                                : null,
                            onTap: () => _toggle(i),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  MorphingButton(
                    label: _menganalisis
                        ? 'Menganalisis gejala...'
                        : 'Lihat Rekomendasi (${_dipilih.length})',
                    icon: Icons.search,
                    isLoading: _menganalisis,
                    onPressed: _dipilih.isEmpty ? null : _diagnosa,
                  ),
                  if (_menganalisis) ...[
                    const SizedBox(height: 22),
                    const Text('Mencocokkan paket servis...',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: kTextPrimary)),
                    const SizedBox(height: 10),
                    const DiagnosaSkeleton(count: 3),
                  ],
                  if (hasil != null && !_menganalisis) ...[
                    const SizedBox(height: 24),
                    const Text('Paket yang Disarankan',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                      'Berdasarkan ${_dipilih.length} gejala yang Anda pilih',
                      style: const TextStyle(
                          fontSize: 12, color: kTextSecondary),
                    ),
                    const SizedBox(height: 10),
                    if (hasil.isEmpty)
                      const _KosongHasil()
                    else
                      for (final p in hasil)
                        Card(
                          child: ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(kRadiusCard),
                            ),
                            leading: const Icon(Icons.build_circle,
                                color: kAutoBlue, size: 34),
                            title: Text(p.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            subtitle: Text(formatRupiah(p.price)),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PackageDetailScreen(package: p),
                                ),
                              );
                            },
                          ),
                        ),
                    TextButton.icon(
                      onPressed: _ulangi,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Ulangi diagnosa'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KosongHasil extends StatelessWidget {
  const _KosongHasil();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(kRadiusCard),
        border: Border.all(color: kDivider),
      ),
      child: const Column(
        children: [
          Icon(Icons.search_off, size: 36, color: kTextSecondary),
          SizedBox(height: 8),
          Text(
            'Belum ada paket yang cocok dengan gejala tersebut.\n'
            'Coba pilih gejala lain atau hubungi admin.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: kTextSecondary),
          ),
        ],
      ),
    );
  }
}
