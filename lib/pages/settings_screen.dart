import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import '../services/prefs_service.dart';
import '../utils/constants.dart';
import '../widgets/drill_down_menu.dart';
import '../widgets/morphing_button.dart';
import '../widgets/sticky_header.dart';
import 'admin_screen.dart';
import 'aktivitas_screen.dart';
import 'pesanan_screen.dart';

/// Halaman Pengaturan: akun bisa diedit (nama, telepon, alamat),
/// menu memakai drill-down animasi, dan kartu profil sticky.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _snack(BuildContext context, String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _bukaEditProfil(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _ProfilFormSheet(),
    );
  }

  Future<void> _konfirmasiLogout(BuildContext context) async {
    final user = context.read<UserProvider>();
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: Text(
          user.isGoogleLoggedIn
              ? 'Sesi ${user.email ?? user.nama} akan diakhiri.'
              : 'Anda akan kembali ke halaman masuk.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout', style: TextStyle(color: kDanger)),
          ),
        ],
      ),
    );
    if (yakin != true || !context.mounted) return;
    await user.logout();
  }

  Future<void> _resetNama(BuildContext context) async {
    await context.read<UserProvider>().resetNama();
    if (!context.mounted) return;
    _snack(context, 'Nama dikembalikan ke nama akun');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAppBackground,
      appBar: AppBar(
        title: const Text('Pengaturan'),
        actions: [
          IconButton(
            tooltip: 'Panel Admin',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminScreen()),
            ),
            icon: const Icon(Icons.admin_panel_settings_outlined),
          ),
        ],
      ),
      body: Consumer<UserProvider>(
        builder: (context, user, _) {
          return CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: 12)),
              StickyCard(
                height: 132,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [kAutoBlueDark, kAutoBlueMid],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(kRadiusCard),
                      boxShadow: kCardShadows,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 34,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          backgroundImage: user.photoUrl != null
                              ? NetworkImage(user.photoUrl!)
                              : null,
                          child: user.photoUrl == null
                              ? const Icon(Icons.person,
                                  size: 34, color: Colors.white)
                              : null,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                user.nama,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                user.email ?? 'Mode Tamu',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  user.isAuthenticated
                                      ? 'Akun aktif'
                                      : 'Belum masuk',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Edit profil',
                          onPressed: () => _bukaEditProfil(context),
                          icon: const Icon(Icons.edit_note, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DrillDownGroup(
                        title: 'Akun',
                        icon: Icons.manage_accounts_outlined,
                        items: [
                          DrillDownItem(
                            label: 'Edit profil',
                            icon: Icons.edit_outlined,
                            subtitle: 'Nama, nomor telepon, alamat layanan',
                            value: user.telepon.isEmpty ? null : user.telepon,
                            onTap: () => _bukaEditProfil(context),
                          ),
                          DrillDownItem(
                            label: 'Nama tampilan',
                            icon: Icons.badge_outlined,
                            subtitle: 'Digunakan di beranda & notifikasi',
                            value: user.nama,
                            children: [
                              DrillDownItem(
                                label: 'Ubah nama',
                                icon: Icons.drive_file_rename_outline,
                                onTap: () => _bukaEditProfil(context),
                              ),
                              DrillDownItem(
                                label: 'Kembalikan ke nama akun',
                                icon: Icons.restart_alt,
                                onTap: () => _resetNama(context),
                              ),
                            ],
                          ),
                          DrillDownItem(
                            label: 'Alamat layanan',
                            icon: Icons.home_outlined,
                            subtitle: user.alamat.isEmpty
                                ? 'Belum diisi'
                                : user.alamat,
                            onTap: () => _bukaEditProfil(context),
                          ),
                          DrillDownItem(
                            label: 'Keluar akun',
                            icon: Icons.logout,
                            onTap: () => _konfirmasiLogout(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const DrillDownGroup(
                        title: 'Preferensi',
                        icon: Icons.tune,
                        items: [
                          DrillDownItem(
                            label: 'Notifikasi pesanan',
                            icon: Icons.notifications_active_outlined,
                            subtitle:
                                'Status montir dikirim lewat push notification',
                            value: 'Aktif',
                            children: [
                              DrillDownItem(
                                label: 'Notifikasi status pesanan',
                                icon: Icons.check_circle_outline,
                                subtitle: 'Diproses • OTW • Selesai',
                              ),
                              DrillDownItem(
                                label: 'Notifikasi perubahan paket',
                                icon: Icons.sync,
                                subtitle: 'Dari perangkat lain (realtime)',
                              ),
                            ],
                          ),
                          DrillDownItem(
                            label: 'Tampilan aplikasi',
                            icon: Icons.palette_outlined,
                            subtitle: 'Material 3 • bubble tab bar animasi',
                            value: 'Modern',
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      DrillDownGroup(
                        title: 'Admin & data',
                        icon: Icons.admin_panel_settings_outlined,
                        items: [
                          DrillDownItem(
                            label: 'Panel admin',
                            icon: Icons.dashboard_outlined,
                            subtitle: 'Kelola paket & status pesanan',
                            children: [
                              DrillDownItem(
                                label: 'Kelola paket servis',
                                icon: Icons.inventory_2_outlined,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const AdminScreen(),
                                  ),
                                ),
                              ),
                              DrillDownItem(
                                label: 'Lihat pesanan',
                                icon: Icons.receipt_long_outlined,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const PesananScreen(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          DrillDownItem(
                            label: 'Aktivitas realtime',
                            icon: Icons.bolt_outlined,
                            subtitle: 'Riwayat perubahan paket',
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
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(kRadiusCard),
                          border: Border.all(color: kDivider),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tentang AutoHome',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 15),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Versi 1.0.0 • Layanan servis mobil & montir panggilan. '
                              'Data profil tersimpan di perangkat ini.',
                              style: TextStyle(
                                  fontSize: 12, color: kTextSecondary),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: kBubbleNavSpace),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProfilFormSheet extends StatefulWidget {
  const _ProfilFormSheet();

  @override
  State<_ProfilFormSheet> createState() => _ProfilFormSheetState();
}

class _ProfilFormSheetState extends State<_ProfilFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _telepon;
  late final TextEditingController _alamat;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<UserProvider>();
    _nama = TextEditingController(text: user.nama);
    _telepon = TextEditingController(text: user.telepon);
    _alamat = TextEditingController(text: user.alamat);
  }

  @override
  void dispose() {
    _nama.dispose();
    _telepon.dispose();
    _alamat.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    await context.read<UserProvider>().simpanProfil(
          nama: _nama.text,
          telepon: _telepon.text,
          alamat: _alamat.text,
        );
    if (!mounted) return;
    setState(() => _menyimpan = false);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil berhasil disimpan')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: kDivider,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Edit Profil',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Perubahan disimpan di perangkat dan langsung dipakai '
                  'saat memesan montir.',
                  style: TextStyle(fontSize: 12, color: kTextSecondary),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _nama,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 24,
                  decoration: const InputDecoration(
                    labelText: 'Nama tampilan',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _telepon,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Nomor telepon',
                    prefixIcon: Icon(Icons.phone_outlined),
                    hintText: '08xxxxxxxxxx',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _alamat,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Alamat layanan',
                    prefixIcon: Icon(Icons.location_on_outlined),
                    hintText: 'Jalan, nomor rumah, kota',
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Default nama: ${PrefsService.namaDefault}',
                  style: TextStyle(fontSize: 11, color: kTextSecondary),
                ),
                const SizedBox(height: 18),
                MorphingButton(
                  label: 'Simpan Perubahan',
                  icon: Icons.save_outlined,
                  isLoading: _menyimpan,
                  onPressed: _simpan,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
