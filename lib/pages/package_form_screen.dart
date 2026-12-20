import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../utils/constants.dart';
import '../widgets/morphing_button.dart';
import '../providers/package_provider.dart';
import '../models/service_package.dart';

/// Layar form untuk Tambah (package == null) atau Ubah (package != null).
class PackageFormScreen extends StatefulWidget {
  final ServicePackage? package;

  const PackageFormScreen({super.key, this.package});

  @override
  State<PackageFormScreen> createState() => _PackageFormScreenState();
}

class _PackageFormScreenState extends State<PackageFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  bool _freeAdmin = false;
  bool _menyimpan = false;

  bool get _isEdit => widget.package != null;

  @override
  void initState() {
    super.initState();
    final p = widget.package;
    if (p != null) {
      _nameCtrl.text = p.name;
      _descCtrl.text = p.description;
      _priceCtrl.text = p.price.toString();
      _freeAdmin = p.freeAdmin;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    // Ambil dulu sebelum await supaya aman dipakai setelah proses async.
    final provider = context.read<PackageProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _menyimpan = true);

    final name = _nameCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    final price = int.parse(_priceCtrl.text);

    final berhasil = _isEdit
        ? await provider.ubah(
            id: widget.package!.id,
            name: name,
            description: desc,
            price: price,
            freeAdmin: _freeAdmin)
        : await provider.tambah(
            name: name,
            description: desc,
            price: price,
            freeAdmin: _freeAdmin);

    if (!mounted) return;
    setState(() => _menyimpan = false);

    final aksi = _isEdit ? 'diubah' : 'ditambah';
    messenger.showSnackBar(SnackBar(
      content: Text(berhasil ? 'Paket berhasil $aksi!' : 'Paket gagal $aksi!'),
    ));
    if (berhasil) navigator.pop(true); // true => beranda memuat ulang data
  }

  InputDecoration _dekor(String label, {String? prefix}) => InputDecoration(
        labelText: label,
        prefixText: prefix,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kAutoBlue,
        foregroundColor: Colors.white,
        title: Text(_isEdit ? 'Ubah Paket' : 'Tambah Paket'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: _dekor('Nama Paket'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Nama paket tidak boleh kosong!'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: _dekor('Deskripsi'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Deskripsi tidak boleh kosong!'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priceCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: _dekor('Harga Paket', prefix: 'Rp '),
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return 'Harga paket tidak boleh kosong!';
                  }
                  if (int.parse(v) <= 0) return 'Harga harus lebih dari 0!';
                  return null;
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Gratis biaya admin'),
                value: _freeAdmin,
                onChanged: (v) => setState(() => _freeAdmin = v),
              ),
              const SizedBox(height: 8),
              MorphingButton(
                label: _isEdit ? 'Simpan Perubahan' : 'Tambah Paket',
                icon: Icons.save_outlined,
                isLoading: _menyimpan,
                onPressed: _simpan,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
