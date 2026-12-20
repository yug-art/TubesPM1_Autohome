import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pesanan.dart';
import '../models/service_package.dart';
import '../providers/package_provider.dart';
import '../providers/pesanan_provider.dart';
import '../providers/realtime_provider.dart';
import '../utils/constants.dart';
import '../utils/format.dart';
import '../widgets/drill_down_menu.dart';
import '../widgets/order_status_tracker.dart';
import '../widgets/skeleton_loader.dart';
import '../widgets/sticky_header.dart';
import 'aktivitas_screen.dart';
import 'package_form_screen.dart';

/// Panel admin: mengelola paket, memantau pesanan, dan status realtime.
/// Memakai provider yang sudah ada -- tidak mengubah logika API.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  int _tab = 0;
  int? _hapusId;
  int? _statusId;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _snack(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _bukaForm([ServicePackage? paket]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PackageFormScreen(package: paket)),
    );
  }

  Future<void> _hapus(ServicePackage paket) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus paket?'),
        content: Text('"${paket.name}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: kDanger)),
          ),
        ],
      ),
    );
    if (yakin != true || !mounted) return;

    setState(() => _hapusId = paket.id);
    final ok = await context.read<PackageProvider>().hapus(paket.id, nama: paket.name);
    if (!mounted) return;
    setState(() => _hapusId = null);
    _snack(ok ? 'Paket berhasil dihapus' : 'Paket gagal dihapus');
  }

  Future<void> _ubahStatus(Pesanan p, String status) async {
    setState(() => _statusId = p.id);
    final pesan =
        await context.read<PesananProvider>().ubahStatus(p.id, status);
    if (!mounted) return;
    setState(() => _statusId = null);
    _snack(pesan);
  }

  Color _warnaStatus(String status) {
    switch (status) {
      case 'diproses':
        return kWarning;
      case 'dalam_perjalanan':
        return kAutoBlueMid;
      case 'selesai':
        return kSuccess;
      default:
        return kTextSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final paketProv = context.watch<PackageProvider>();
    final pesananProv = context.watch<PesananProvider>();
    final realtime = context.watch<RealtimeProvider>();

    final daftar = paketProv.packages.where((p) {
      final q = _query.toLowerCase();
      return q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: kAppBackground,
      appBar: AppBar(
        title: const Text('Panel Admin'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang data',
            onPressed: () {
              paketProv.load(showLoader: false);
              pesananProv.muat();
              _snack('Memuat ulang data...');
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: _tab == 0
          ? FloatingActionButton.extended(
              backgroundColor: kAutoBlue,
              foregroundColor: Colors.white,
              onPressed: () => _bukaForm(),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Paket'),
            )
          : null,
      body: CustomScrollView(
        slivers: [
          StickyCard(
            height: 126,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                children: [
                  _StatCard(
                    label: 'Paket aktif',
                    nilai: '${paketProv.packages.length}',
                    ikon: Icons.inventory_2_outlined,
                    warna: kAutoBlue,
                  ),
                  const SizedBox(width: 10),
                  _StatCard(
                    label: 'Pesanan',
                    nilai: '${pesananProv.pesanan.length}',
                    ikon: Icons.receipt_long_outlined,
                    warna: kAutoAccent,
                  ),
                  const SizedBox(width: 10),
                  _StatCard(
                    label: 'Realtime',
                    nilai: realtime.connected ? 'Online' : 'Offline',
                    ikon: realtime.connected ? Icons.cloud_done : Icons.cloud_off,
                    warna: realtime.connected ? kSuccess : kDanger,
                    kecil: true,
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DrillDownGroup(
                    title: 'Aksi cepat',
                    icon: Icons.flash_on_outlined,
                    items: [
                      DrillDownItem(
                        label: 'Kelola paket servis',
                        icon: Icons.inventory_2_outlined,
                        subtitle: 'Tambah, ubah, hapus paket',
                        children: [
                          DrillDownItem(
                            label: 'Tambah paket baru',
                            icon: Icons.add_circle_outline,
                            onTap: () => _bukaForm(),
                          ),
                          DrillDownItem(
                            label: 'Muat ulang daftar paket',
                            icon: Icons.refresh,
                            onTap: () {
                              paketProv.load(showLoader: false);
                              _snack('Daftar paket dimuat ulang');
                            },
                          ),
                        ],
                      ),
                      DrillDownItem(
                        label: 'Status pesanan',
                        icon: Icons.local_shipping_outlined,
                        subtitle: 'Simulasi Diproses → OTW → Selesai',
                        onTap: () => setState(() => _tab = 1),
                      ),
                      DrillDownItem(
                        label: 'Aktivitas realtime',
                        icon: Icons.bolt_outlined,
                        subtitle: 'Riwayat perubahan antar perangkat',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AktivitasScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _TabAdmin(tab: _tab, onTap: (i) => setState(() => _tab = i)),
                  const SizedBox(height: 12),
                  if (_tab == 0) ...[
                    TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _query = v.trim()),
                      decoration: const InputDecoration(
                        hintText: 'Cari paket...',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (paketProv.loading && paketProv.packages.isEmpty)
                      const PackageListSkeleton(count: 4)
                    else if (daftar.isEmpty)
                      _Kosong(
                        ikon: Icons.inventory_2_outlined,
                        pesan: _query.isEmpty
                            ? 'Belum ada paket. Tambahkan paket pertama.'
                            : 'Tidak ada paket yang cocok.',
                      )
                    else
                      for (final p in daftar)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: kAutoBlueLight,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(Icons.build_circle,
                                      color: kAutoBlue),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${formatRupiah(p.price)}${p.freeAdmin ? ' • Gratis admin' : ''}',
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: kTextSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                _hapusId == p.id
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2.5),
                                      )
                                    : IconButton(
                                        tooltip: 'Hapus paket',
                                        onPressed: () => _hapus(p),
                                        icon: const Icon(Icons.delete_outline,
                                            color: kDanger),
                                      ),
                                IconButton(
                                  tooltip: 'Ubah paket',
                                  onPressed: () => _bukaForm(p),
                                  icon: const Icon(Icons.edit_outlined,
                                      color: kAutoBlue),
                                ),
                              ],
                            ),
                          ),
                        ),
                  ] else ...[
                    if (pesananProv.loading && pesananProv.pesanan.isEmpty)
                      const OrderListSkeleton(count: 3)
                    else if (pesananProv.pesanan.isEmpty)
                      const _Kosong(
                        ikon: Icons.receipt_long_outlined,
                        pesan: 'Belum ada pesanan masuk.',
                      )
                    else
                      for (final p in pesananProv.pesanan)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        p.namaPaket,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: _warnaStatus(p.status)
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        p.statusLabel,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: _warnaStatus(p.status),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text('#${p.id} • ${formatRupiah(p.total)}',
                                    style: const TextStyle(
                                        fontSize: 12, color: kTextSecondary)),
                                OrderStatusTracker(currentStatus: p.status),
                                if (p.status != 'selesai')
                                  DrillDownMenu(
                                    item: DrillDownItem(
                                      label: _statusId == p.id
                                          ? 'Mengubah status...'
                                          : 'Ubah status pesanan',
                                      icon: Icons.swap_horiz,
                                      subtitle: 'Pilih tahap berikutnya',
                                      trailing: _statusId == p.id
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                  strokeWidth: 2),
                                            )
                                          : null,
                                      children: [
                                        for (final s in Pesanan.semuaStatus)
                                          if (s != p.status)
                                            DrillDownItem(
                                              label: Pesanan.labelStatus(s),
                                              icon: Icons.arrow_forward_ios,
                                              onTap: () => _ubahStatus(p, s),
                                            ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                  ],
                  const SizedBox(height: kBubbleNavSpace + 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String nilai;
  final IconData ikon;
  final Color warna;
  final bool kecil;

  const _StatCard({
    required this.label,
    required this.nilai,
    required this.ikon,
    required this.warna,
    this.kecil = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 102,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(kRadiusCard),
          boxShadow: kCardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(ikon, color: warna, size: 22),
            Text(
              nilai,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: kecil ? 16 : 21,
                fontWeight: FontWeight.w800,
                color: kTextPrimary,
              ),
            ),
            Text(label,
                style: const TextStyle(fontSize: 11, color: kTextSecondary)),
          ],
        ),
      ),
    );
  }
}

class _TabAdmin extends StatelessWidget {
  final int tab;
  final ValueChanged<int> onTap;

  const _TabAdmin({required this.tab, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kDivider),
      ),
      child: Row(
        children: [
          _TombolTab(
            label: 'Paket Servis',
            ikon: Icons.inventory_2_outlined,
            aktif: tab == 0,
            onTap: () => onTap(0),
          ),
          _TombolTab(
            label: 'Pesanan',
            ikon: Icons.receipt_long_outlined,
            aktif: tab == 1,
            onTap: () => onTap(1),
          ),
        ],
      ),
    );
  }
}

class _TombolTab extends StatelessWidget {
  final String label;
  final IconData ikon;
  final bool aktif;
  final VoidCallback onTap;

  const _TombolTab({
    required this.label,
    required this.ikon,
    required this.aktif,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: aktif ? kAutoBlue : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(ikon, size: 17,
                    color: aktif ? Colors.white : kTextSecondary),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
                    color: aktif ? Colors.white : kTextSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Kosong extends StatelessWidget {
  final IconData ikon;
  final String pesan;

  const _Kosong({required this.ikon, required this.pesan});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 34),
      child: Column(
        children: [
          Icon(ikon, size: 40, color: kDivider),
          const SizedBox(height: 8),
          Text(pesan,
              textAlign: TextAlign.center,
              style: const TextStyle(color: kTextSecondary, fontSize: 13)),
        ],
      ),
    );
  }
}
