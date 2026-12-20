import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'aktivitas_screen.dart';
import 'diagnosa_screen.dart';
import '../widgets/loading_dialog.dart';
import '../widgets/drill_down_menu.dart';
import '../widgets/skeleton_loader.dart';
import '../widgets/sticky_header.dart';
import 'admin_screen.dart';
import 'package_detail_screen.dart';
import 'package_form_screen.dart';
import 'pesanan_screen.dart';
import 'settings_screen.dart';
import '../providers/package_provider.dart';
import '../providers/realtime_provider.dart';
import '../models/service_package.dart';
import '../utils/constants.dart';
import '../utils/format.dart';
import '../providers/user_provider.dart';

/// Layar 1: Beranda AutoHome.
/// Mendukung pencarian paket secara instan dan penyaringan paket gratis biaya admin.
class AutoHomeHomeScreen extends StatefulWidget {
  const AutoHomeHomeScreen({super.key});

  @override
  State<AutoHomeHomeScreen> createState() => _AutoHomeHomeScreenState();
}

class _AutoHomeHomeScreenState extends State<AutoHomeHomeScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  bool _hanyaGratisAdmin = false;

  /// 'default' | 'murah' | 'mahal' | 'nama'
  String _urutan = 'default';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _snack(BuildContext context, String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  String _labelUrutan(String value) {
    switch (value) {
      case 'murah':
        return 'Termurah';
      case 'mahal':
        return 'Termahal';
      case 'nama':
        return 'A–Z';
      default:
        return 'Bawaan';
    }
  }

  Future<void> _ubahNama(BuildContext context) async {
    final user = context.read<UserProvider>();
    final hasil = await showDialog<String>(
      context: context,
      builder: (_) => _NamaDialog(namaAwal: user.nama),
    );
    if (hasil == null || !context.mounted) return; // dibatalkan

    if (hasil.isEmpty) {
      await user.resetNama();
      if (!context.mounted) return;
      _snack(context, 'Nama dikembalikan ke default');
    } else {
      await user.simpanNama(hasil);
      if (!context.mounted) return;
      _snack(context, 'Nama berhasil disimpan');
    }
  }

  Future<void> _konfirmasiLogout(BuildContext context) async {
    final user = context.read<UserProvider>();
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari Akun?'),
        content: Text(user.isGoogleLoggedIn
            ? 'Anda akan keluar dari akun Google (${user.email ?? user.nama}).'
            : 'Anda akan keluar ke halaman login.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (yakin != true || !context.mounted) return;

    await user.logout();
    if (!context.mounted) return;
    _snack(context, 'Berhasil logout');
  }

  void _bukaMenuAkun(BuildContext context) {
    final user = context.read<UserProvider>();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.blue[100],
              backgroundImage:
                  user.photoUrl != null ? NetworkImage(user.photoUrl!) : null,
              child: user.photoUrl == null
                  ? const Icon(Icons.person, size: 32, color: kAutoBlue)
                  : null,
            ),
            const SizedBox(height: 12),
            Text(
              user.nama,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              user.email ?? 'Mode Tamu (Belum terhubung Google)',
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 16),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.edit, color: kAutoBlue),
              title: const Text('Ubah Nama Tampilan'),
              onTap: () {
                Navigator.pop(sheetCtx);
                _ubahNama(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined, color: kAutoBlue),
              title: const Text('Buka Pengaturan Akun'),
              onTap: () {
                Navigator.pop(sheetCtx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout Akun',
                  style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(sheetCtx);
                _konfirmasiLogout(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _bukaForm(BuildContext context, [ServicePackage? paket]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PackageFormScreen(package: paket)),
    );
  }

  Future<void> _konfirmasiHapus(
      BuildContext context, ServicePackage paket) async {
    final provider = context.read<PackageProvider>();

    final yakin = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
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
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (yakin != true || !context.mounted) return;

    LoadingDialog.show(context, message: 'Menghapus paket...');
    final berhasil = await provider.hapus(paket.id, nama: paket.name);
    if (!context.mounted) return;
    LoadingDialog.hide(context);

    _snack(context,
        berhasil ? 'Paket berhasil dihapus!' : 'Paket gagal dihapus!');
  }

  Widget _daftarPaket(BuildContext context, PackageProvider p) {
    if (p.loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: PackageListSkeleton(count: 4),
      );
    }
    if (p.error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            Text(p.error!, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: p.load,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }
    if (p.packages.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: Text('Belum ada paket servis')),
      );
    }

    final filtered = p.packages.where((paket) {
      final cocokQuery = _query.isEmpty ||
          paket.name.toLowerCase().contains(_query.toLowerCase()) ||
          paket.description.toLowerCase().contains(_query.toLowerCase());
      final cocokAdmin = !_hanyaGratisAdmin || paket.freeAdmin;
      return cocokQuery && cocokAdmin;
    }).toList();

    switch (_urutan) {
      case 'murah':
        filtered.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'mahal':
        filtered.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'nama':
        filtered.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
    }

    if (filtered.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text('Tidak ada paket yang cocok dengan filter pencarian.'),
        ),
      );
    }

    return Column(
      children: [
        for (final paket in filtered)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _PackageTile(
              package: paket,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PackageDetailScreen(package: paket),
                  ),
                );
              },
              onEdit: () => _bukaForm(context, paket),
              onDelete: () => _konfirmasiHapus(context, paket),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kAutoBlue,
        foregroundColor: Colors.white,
        onPressed: () => _bukaForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Paket'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () =>
              context.read<PackageProvider>().load(showLoader: false),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Kartu header sticky tetap terlihat saat daftar digulir.
              StickyCard(
                height: 92,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Consumer2<UserProvider, RealtimeProvider>(
                    builder: (context, user, realtime, _) => _HomeHeader(
                      nama: user.nama,
                      photoUrl: user.photoUrl,
                      realtimeTerhubung: realtime.connected,
                      onTapAvatar: () => _bukaMenuAkun(context),
                      onTapPesanan: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PesananScreen()),
                      ),
                      onTapAktivitas: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AktivitasScreen()),
                      ),
                      onTapAdmin: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AdminScreen()),
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                      16, 12, 16, kBubbleNavSpace + 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DiagnosaCard(
                        onTap: () {
                          if (context.read<PackageProvider>().loading) {
                            _snack(context,
                                'Data paket masih dimuat, coba sebentar lagi');
                            return;
                          }
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const DiagnosaScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          const Expanded(
                            child: Text('Paket Servis Panggilan',
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold)),
                          ),
                          TextButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AdminScreen(),
                              ),
                            ),
                            icon: const Icon(Icons.admin_panel_settings_outlined,
                                size: 17),
                            label: const Text('Panel Admin',
                                style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _searchCtrl,
                        onChanged: (v) => setState(() => _query = v.trim()),
                        decoration: InputDecoration(
                          hintText: 'Cari paket servis (mis. oli, rem, aki)...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _query.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() => _query = '');
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          FilterChip(
                            label: const Text('Semua Paket'),
                            selected: !_hanyaGratisAdmin,
                            onSelected: (_) =>
                                setState(() => _hanyaGratisAdmin = false),
                          ),
                          FilterChip(
                            label: const Text('Gratis Biaya Admin'),
                            selected: _hanyaGratisAdmin,
                            onSelected: (v) =>
                                setState(() => _hanyaGratisAdmin = v),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      DrillDownMenu(
                        item: DrillDownItem(
                          label: 'Filter & urutan lanjutan',
                          icon: Icons.tune_outlined,
                          subtitle: 'Bantu cari paket lebih cepat',
                          value: _urutan == 'default'
                              ? null
                              : _labelUrutan(_urutan),
                          children: [
                            DrillDownItem(
                              label: 'Urutkan berdasarkan',
                              icon: Icons.sort,
                              children: [
                                for (final o in [
                                  ('default', 'Urutan bawaan'),
                                  ('murah', 'Harga terendah'),
                                  ('mahal', 'Harga tertinggi'),
                                  ('nama', 'Nama A–Z'),
                                ])
                                  DrillDownItem(
                                    label: o.$2,
                                    icon: _urutan == o.$1
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_unchecked,
                                    onTap: () =>
                                        setState(() => _urutan = o.$1),
                                  ),
                              ],
                            ),
                            DrillDownItem(
                              label: 'Hanya gratis biaya admin',
                              icon: Icons.card_giftcard_outlined,
                              value:
                                  _hanyaGratisAdmin ? 'Aktif' : 'Nonaktif',
                              onTap: () => setState(
                                  () => _hanyaGratisAdmin = !_hanyaGratisAdmin),
                            ),
                            DrillDownItem(
                              label: 'Atur ulang filter',
                              icon: Icons.restart_alt,
                              onTap: () {
                                _searchCtrl.clear();
                                setState(() {
                                  _query = '';
                                  _hanyaGratisAdmin = false;
                                  _urutan = 'default';
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Consumer<PackageProvider>(
                        builder: (context, p, _) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (p.dariCache) const _OfflineBanner(),
                            _daftarPaket(context, p),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NamaDialog extends StatefulWidget {
  final String namaAwal;

  const _NamaDialog({required this.namaAwal});

  @override
  State<_NamaDialog> createState() => _NamaDialogState();
}

class _NamaDialogState extends State<_NamaDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.namaAwal);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nama pengguna'),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        maxLength: 20,
        decoration: const InputDecoration(hintText: 'Nama Anda'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, ''),
          child: const Text('Reset'),
        ),
        ElevatedButton(
          onPressed: () {
            final teks = _ctrl.text.trim();
            if (teks.isNotEmpty) Navigator.pop(context, teks);
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.orange),
      ),
      child: const Row(
        children: [
          Icon(Icons.cloud_off, color: Colors.orange),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Server tidak terjangkau. Menampilkan data tersimpan terakhir. '
              'Tarik ke bawah untuk memuat ulang.',
              style: TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  final String nama;
  final String? photoUrl;
  final bool realtimeTerhubung;
  final VoidCallback onTapAvatar;
  final VoidCallback onTapPesanan;
  final VoidCallback onTapAktivitas;
  final VoidCallback onTapAdmin;

  const _HomeHeader({
    required this.nama,
    this.photoUrl,
    required this.realtimeTerhubung,
    required this.onTapAvatar,
    required this.onTapPesanan,
    required this.onTapAktivitas,
    required this.onTapAdmin,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Halo, $nama',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.grey)),
              const Text('AutoHome',
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: kAutoBlue)),
            ],
          ),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints.tightFor(width: 40, height: 40),
          tooltip: realtimeTerhubung
              ? 'Realtime terhubung'
              : 'Realtime terputus',
          onPressed: onTapAktivitas,
          icon: Icon(
            Icons.sensors,
            color: realtimeTerhubung ? kSuccess : kDanger,
          ),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints.tightFor(width: 40, height: 40),
          tooltip: 'Pesanan saya',
          onPressed: onTapPesanan,
          icon: const Icon(Icons.receipt_long, color: kAutoBlue),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints.tightFor(width: 40, height: 40),
          tooltip: 'Panel Admin',
          onPressed: onTapAdmin,
          icon: const Icon(Icons.admin_panel_settings_outlined,
              color: kAutoBlue),
        ),
        Tooltip(
          message: 'Profil & Logout',
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTapAvatar,
            child: CircleAvatar(
              radius: 19,
              backgroundColor: kAutoBlueLight,
              backgroundImage:
                  photoUrl != null ? NetworkImage(photoUrl!) : null,
              child: photoUrl == null
                  ? const Icon(Icons.directions_car,
                      color: kAutoBlue, size: 19)
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}

class _DiagnosaCard extends StatelessWidget {
  final VoidCallback onTap;

  const _DiagnosaCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kAutoBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Mobil terasa bermasalah?',
              style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 6),
          const Text('Diagnosa Kerusakan Awal',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: kAutoBlue,
            ),
            onPressed: onTap,
            icon: const Icon(Icons.search),
            label: const Text('Mulai Diagnosa'),
          ),
        ],
      ),
    );
  }
}

class _PackageTile extends StatelessWidget {
  final ServicePackage package;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PackageTile({
    required this.package,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: const Icon(Icons.build_circle, color: kAutoBlue, size: 36),
        title: Text(package.name,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(package.freeAdmin
            ? '${formatRupiah(package.price)} • Gratis biaya admin'
            : formatRupiah(package.price)),
        trailing: PopupMenuButton<String>(
          onSelected: (v) => v == 'ubah' ? onEdit() : onDelete(),
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'ubah', child: Text('Ubah')),
            PopupMenuItem(value: 'hapus', child: Text('Hapus')),
          ],
        ),
      ),
    );
  }
}
