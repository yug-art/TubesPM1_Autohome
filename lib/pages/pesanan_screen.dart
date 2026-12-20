import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pesanan.dart';
import '../providers/pesanan_provider.dart';
import '../utils/constants.dart';
import '../utils/format.dart';
import '../widgets/drill_down_menu.dart';
import '../widgets/order_status_tracker.dart';
import '../widgets/skeleton_loader.dart';
import '../widgets/sticky_header.dart';

/// Pesanan Saya: data MySQL + status push FCM.
/// Tombol simulasi admin lama tetap ada, ditambah filter drill-down &
/// skeleton loader saat data dimuat.
class PesananScreen extends StatefulWidget {
  const PesananScreen({super.key});

  @override
  State<PesananScreen> createState() => _PesananScreenState();
}

class _PesananScreenState extends State<PesananScreen> {
  String _filter = 'semua';

  String _labelFilter(String status) =>
      status == 'semua' ? 'Semua Status' : Pesanan.labelStatus(status);

  Color _warna(String status) {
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
    return Scaffold(
      backgroundColor: kAppBackground,
      appBar: AppBar(
        title: const Text('Pesanan Saya'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () => context.read<PesananProvider>().muat(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Consumer<PesananProvider>(
        builder: (context, prov, _) {
          final daftar = prov.pesanan.where((p) {
            return _filter == 'semua' || p.status == _filter;
          }).toList();

          return RefreshIndicator(
            onRefresh: prov.muat,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                StickyCard(
                  height: 126,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: _StatusFcmCard(prov: prov),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                        16, 12, 16, kBubbleNavSpace + 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text('Daftar Pesanan',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                            ),
                            Text('${daftar.length} pesanan',
                                style: const TextStyle(
                                    fontSize: 12, color: kTextSecondary)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        DrillDownMenu(
                          item: DrillDownItem(
                            label: 'Filter status pesanan',
                            icon: Icons.filter_list_outlined,
                            subtitle: 'Lihat pesanan berdasarkan tahap',
                            value: _labelFilter(_filter),
                            children: [
                              for (final s in ['semua', ...Pesanan.semuaStatus])
                                DrillDownItem(
                                  label: _labelFilter(s),
                                  icon: _filter == s
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_unchecked,
                                  onTap: () =>
                                      setState(() => _filter = s),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (prov.loading && prov.pesanan.isEmpty)
                          const OrderListSkeleton(count: 3)
                        else if (prov.error != null && prov.pesanan.isEmpty)
                          _PesanKosong(
                            ikon: Icons.cloud_off_outlined,
                            pesan: prov.error!,
                          )
                        else if (daftar.isEmpty)
                          _PesanKosong(
                            ikon: Icons.receipt_long_outlined,
                            pesan: prov.pesanan.isEmpty
                                ? 'Belum ada pesanan.\nPesan montir dari halaman detail paket.'
                                : 'Tidak ada pesanan dengan status ini.',
                          )
                        else
                          for (final p in daftar)
                            _OrderCard(
                              pesanan: p,
                              warna: _warna(p.status),
                            ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatefulWidget {
  final Pesanan pesanan;
  final Color warna;

  const _OrderCard({required this.pesanan, required this.warna});

  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  String? _loadingStatus;

  Future<void> _ubahStatus(String status) async {
    setState(() => _loadingStatus = status);
    final pesan =
        await context.read<PesananProvider>().ubahStatus(widget.pesanan.id, status);
    if (!mounted) return;
    setState(() => _loadingStatus = null);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(pesan)));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pesanan;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(p.namaPaket,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: widget.warna.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    p.statusLabel,
                    style: TextStyle(
                      color: widget.warna,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text('#${p.id} • ${formatRupiah(p.total)}',
                style: const TextStyle(fontSize: 12, color: kTextSecondary)),
            OrderStatusTracker(currentStatus: p.status),
            if (p.status != 'selesai') ...[
              const Text('Simulasi admin:',
                  style: TextStyle(fontSize: 11, color: kTextSecondary)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final s in Pesanan.semuaStatus)
                    if (s != 'menunggu' && s != p.status)
                      OutlinedButton(
                        onPressed: _loadingStatus != null
                            ? null
                            : () => _ubahStatus(s),
                        child: _loadingStatus == s
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2),
                              )
                            : Text(Pesanan.labelStatus(s)),
                      ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusFcmCard extends StatelessWidget {
  final PesananProvider prov;

  const _StatusFcmCard({required this.prov});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(kRadiusCard),
        boxShadow: kCardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(
                prov.fcmSiap ? Icons.check_circle : Icons.info_outline,
                color: prov.fcmSiap ? kSuccess : kWarning,
                size: 19,
              ),
              const SizedBox(width: 8),
              const Text('Status Push (FCM)',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            prov.statusFcm,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: kTextSecondary),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: prov.daftarkanUlang,
              icon: const Icon(Icons.sync, size: 16),
              label: const Text('Daftarkan ulang token',
                  style: TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }
}

class _PesanKosong extends StatelessWidget {
  final IconData ikon;
  final String pesan;

  const _PesanKosong({required this.ikon, required this.pesan});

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
              style: const TextStyle(fontSize: 13, color: kTextSecondary)),
        ],
      ),
    );
  }
}
