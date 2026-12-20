import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/service_package.dart';
import '../providers/pesanan_provider.dart';
import '../providers/user_provider.dart';
import '../utils/constants.dart';
import '../utils/format.dart';
import '../widgets/drill_down_menu.dart';
import '../widgets/morphing_button.dart';

/// Detail paket + alur pemesanan yang jelas:
/// 1) pilih paket -> 2) atur jadwal & lokasi -> 3) konfirmasi.
class PackageDetailScreen extends StatefulWidget {
  final ServicePackage package;

  const PackageDetailScreen({super.key, required this.package});

  @override
  State<PackageDetailScreen> createState() => _PackageDetailScreenState();
}

class _PackageDetailScreenState extends State<PackageDetailScreen> {
  static const int _kBiayaAdmin = 35000;
  static const int _kCekAki = 50000;

  static const List<String> _jadwalPilihan = [
    'Hari ini • 09.00 – 11.00',
    'Hari ini • 13.00 – 15.00',
    'Hari ini • 16.00 – 18.00',
    'Besok • 09.00 – 11.00',
    'Besok • 13.00 – 15.00',
  ];

  bool _tambahCekAki = false;
  bool _memesan = false;
  String _jadwal = _jadwalPilihan.first;
  String _catatan = '';

  late final TextEditingController _alamatCtrl;
  late final TextEditingController _catatanCtrl;

  int get _adminFee => widget.package.freeAdmin ? 0 : _kBiayaAdmin;
  int get _total =>
      widget.package.price + _adminFee + (_tambahCekAki ? _kCekAki : 0);

  @override
  void initState() {
    super.initState();
    final user = context.read<UserProvider>();
    _alamatCtrl = TextEditingController(text: user.alamat);
    _catatanCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _alamatCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  /// Menyimpan pesanan ke MySQL (PesananProvider -> API PHP), seperti sebelumnya.
  Future<void> _pesan() async {
    if (_memesan) return;
    if (_alamatCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alamat layanan wajib diisi')),
      );
      return;
    }

    setState(() => _memesan = true);
    final pesanan = context.read<PesananProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final berhasil = await pesanan.buat(
      namaPaket: widget.package.name,
      total: _total,
    );
    if (!mounted) return;
    setState(() => _memesan = false);

    messenger.showSnackBar(
      SnackBar(
        content: Text(berhasil
            ? 'Pesanan dibuat • $_jadwal • Total ${formatRupiah(_total)}'
            : 'Pesanan gagal dibuat!'),
      ),
    );
    if (berhasil) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAppBackground,
      appBar: AppBar(
        title: const Text('Detail Paket'),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Color(0x141B2A4A), blurRadius: 12, offset: Offset(0, -3)),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total pembayaran',
                    style: TextStyle(fontSize: 13, color: kTextSecondary)),
                Text(
                  formatRupiah(_total),
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w800, color: kAutoBlue),
                ),
              ],
            ),
            const SizedBox(height: 10),
            MorphingButton(
              label: 'Pesan Montir ke Rumah',
              icon: Icons.handyman,
              isLoading: _memesan,
              onPressed: _pesan,
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _LangkahPemesanan(),
            const SizedBox(height: 14),
            Container(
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.build_circle,
                          color: Colors.white, size: 28),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(widget.package.name,
                            style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(widget.package.description,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.82),
                          height: 1.4,
                          fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(kRadiusCard),
                boxShadow: kCardShadows,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Jadwal & Lokasi',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  DrillDownMenu(
                    item: DrillDownItem(
                      label: 'Jadwal kunjungan montir',
                      icon: Icons.schedule_outlined,
                      subtitle: 'Pilih rentang waktu yang paling nyaman',
                      value: _jadwal,
                      children: [
                        for (final j in _jadwalPilihan)
                          DrillDownItem(
                            label: j,
                            icon: _jadwal == j
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            onTap: () => setState(() => _jadwal = j),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _alamatCtrl,
                    maxLines: 2,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Alamat layanan',
                      prefixIcon: Icon(Icons.location_on_outlined),
                      hintText: 'Jalan, nomor rumah, kota',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _catatanCtrl,
                    maxLines: 2,
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: (v) => _catatan = v.trim(),
                    decoration: const InputDecoration(
                      labelText: 'Catatan untuk montir (opsional)',
                      prefixIcon: Icon(Icons.note_alt_outlined),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(kRadiusCard),
                boxShadow: kCardShadows,
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Tambah cek aki'),
                    subtitle: Text('+ ${formatRupiah(_kCekAki)}'),
                    value: _tambahCekAki,
                    onChanged: (v) => setState(() => _tambahCekAki = v),
                  ),
                  const Divider(),
                  _CostRow(label: 'Harga paket', value: widget.package.price),
                  _CostRow(label: 'Biaya admin / panggilan', value: _adminFee),
                  if (_tambahCekAki)
                    const _CostRow(label: 'Cek aki', value: _kCekAki),
                  const Divider(),
                  _CostRow(label: 'Total', value: _total, bold: true),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _catatan.isEmpty
                  ? 'Montir akan menghubungi Anda sebelum berangkat.'
                  : 'Catatan: $_catatan',
              style: const TextStyle(fontSize: 12, color: kTextSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _LangkahPemesanan extends StatelessWidget {
  const _LangkahPemesanan();

  @override
  Widget build(BuildContext context) {
    final langkah = [
      ('1', 'Pilih paket', true),
      ('2', 'Jadwal & lokasi', true),
      ('3', 'Konfirmasi', false),
    ];
    return Row(
      children: List.generate(langkah.length * 2 - 1, (i) {
        if (i.isOdd) {
          return Expanded(
            child: Container(
              height: 3,
              color: kAutoBlue.withValues(alpha: 0.45),
            ),
          );
        }
        final index = i ~/ 2;
        final selesai = langkah[index].$3;
        return Column(
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: selesai ? kAutoBlue : kDivider,
              child: Text(
                langkah[index].$1,
                style: const TextStyle(
                    color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              langkah[index].$2,
              style: const TextStyle(fontSize: 10, color: kTextSecondary),
            ),
          ],
        );
      }),
    );
  }
}

class _CostRow extends StatelessWidget {
  final String label;
  final int value;
  final bool bold;

  const _CostRow({required this.label, required this.value, this.bold = false});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
        fontSize: bold ? 18 : 15,
        fontWeight: bold ? FontWeight.bold : FontWeight.normal);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value == 0 ? 'Gratis' : formatRupiah(value), style: style),
        ],
      ),
    );
  }
}
