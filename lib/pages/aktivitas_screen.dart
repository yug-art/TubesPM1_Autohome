import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/realtime_provider.dart';
import '../utils/constants.dart';
import '../widgets/drill_down_menu.dart';
import '../widgets/sticky_header.dart';

/// Aktivitas Realtime: status WebSocket + riwayat perubahan paket.
class AktivitasScreen extends StatefulWidget {
  const AktivitasScreen({super.key});

  @override
  State<AktivitasScreen> createState() => _AktivitasScreenState();
}

class _AktivitasScreenState extends State<AktivitasScreen> {
  String _filter = 'semua';

  IconData _ikon(String aksi) {
    switch (aksi) {
      case 'tambah':
        return Icons.add_circle_outlined;
      case 'hapus':
        return Icons.delete_outline;
      default:
        return Icons.edit_outlined;
    }
  }

  String _label(String aksi) {
    switch (aksi) {
      case 'tambah':
        return 'Ditambahkan';
      case 'hapus':
        return 'Dihapus';
      default:
        return 'Diubah';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAppBackground,
      appBar: AppBar(
        title: const Text('Aktivitas Realtime'),
      ),
      body: Consumer<RealtimeProvider>(
        builder: (context, rt, _) {
          final daftar = rt.aktivitas.where((a) {
            if (_filter == 'semua') return true;
            if (_filter == 'saya') return a.dariSaya;
            return a.action == _filter;
          }).toList();

          return CustomScrollView(
            slivers: [
              StickyCard(
                height: 110,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: rt.connected
                          ? kSuccess.withValues(alpha: 0.1)
                          : kDanger.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(kRadiusCard),
                      border: Border.all(
                        color: rt.connected
                            ? kSuccess.withValues(alpha: 0.3)
                            : kDanger.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          rt.connected ? Icons.cloud_done : Icons.cloud_off,
                          color: rt.connected ? kSuccess : kDanger,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                rt.connected
                                    ? 'Terhubung ke server realtime'
                                    : 'Tidak terhubung ke server realtime',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 14),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Perubahan paket muncul di sini secara langsung.',
                                style: TextStyle(
                                    fontSize: 12, color: kTextSecondary),
                              ),
                            ],
                          ),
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
                      DrillDownMenu(
                        item: DrillDownItem(
                          label: 'Filter aktivitas',
                          icon: Icons.filter_list_outlined,
                          subtitle: 'Saring riwayat perubahan paket',
                          value: _labelFilter(_filter),
                          children: [
                            for (final f in [
                              'semua',
                              'saya',
                              'tambah',
                              'ubah',
                              'hapus',
                            ])
                              DrillDownItem(
                                label: _labelFilter(f),
                                icon: _filter == f
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_unchecked,
                                onTap: () => setState(() => _filter = f),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text('Riwayat (${daftar.length})',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      if (daftar.isEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 36),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(kRadiusCard),
                          ),
                          child: const Column(
                            children: [
                              Icon(Icons.history, size: 38, color: kDivider),
                              SizedBox(height: 8),
                              Text(
                                'Belum ada aktivitas yang cocok.',
                                style: TextStyle(
                                    fontSize: 13, color: kTextSecondary),
                              ),
                            ],
                          ),
                        )
                      else
                        for (final a in daftar)
                          Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: kAutoBlueLight,
                                child: Icon(_ikon(a.action),
                                    color: kAutoBlue, size: 19),
                              ),
                              title: Text(a.deskripsi,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14)),
                              subtitle: Text(
                                '${_label(a.action)} • ${a.dariSaya ? "Anda" : "Perangkat lain"} • ${a.jam}',
                                style: const TextStyle(fontSize: 11),
                              ),
                            ),
                          ),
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

  String _labelFilter(String f) {
    switch (f) {
      case 'saya':
        return 'Dari saya';
      case 'tambah':
        return 'Penambahan';
      case 'ubah':
        return 'Perubahan';
      case 'hapus':
        return 'Penghapusan';
      default:
        return 'Semua aktivitas';
    }
  }
}
