import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/utils/currency_formatter.dart';
import '../../models/kos_model.dart';
import '../../providers/owner_kos_provider.dart';

class OwnerKosFormScreen extends StatefulWidget {
  const OwnerKosFormScreen({super.key, this.kos});

  final KosModel? kos;

  @override
  State<OwnerKosFormScreen> createState() => _OwnerKosFormScreenState();
}

class _OwnerKosFormScreenState extends State<OwnerKosFormScreen> {
  static const _facilities = [
    'Wi-Fi',
    'AC',
    'kamar mandi dalam',
    'parkir',
    'dapur',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _alamatController;
  late final TextEditingController _areaController;
  late final TextEditingController _hargaController;
  late final TextEditingController _deskripsiController;
  late final TextEditingController _kamarController;

  final Set<String> _selectedFacilities = {};
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _isEdit => widget.kos != null;

  @override
  void initState() {
    super.initState();
    final kos = widget.kos;
    _namaController = TextEditingController(text: kos?.nama ?? '');
    _alamatController = TextEditingController(text: kos?.alamat ?? '');
    _areaController = TextEditingController(text: kos?.area ?? '');
    _hargaController = TextEditingController(
      text: kos?.hargaBulanan.toString() ?? '',
    );
    _deskripsiController = TextEditingController(text: kos?.deskripsi ?? '');
    _kamarController = TextEditingController(
      text: kos?.jumlahKamarTersedia.toString() ?? '',
    );
    _selectedFacilities.addAll(kos?.fasilitas ?? []);
  }

  @override
  void dispose() {
    _namaController.dispose();
    _alamatController.dispose();
    _areaController.dispose();
    _hargaController.dispose();
    _deskripsiController.dispose();
    _kamarController.dispose();
    super.dispose();
  }

  int? _parseNumber(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits);
  }

  String? _requiredText(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    final harga = _parseNumber(_hargaController.text);
    final kamar = _parseNumber(_kamarController.text);
    if (harga == null || kamar == null) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final data = <String, dynamic>{
      'nama': _namaController.text.trim(),
      'alamat': _alamatController.text.trim(),
      'area': _areaController.text.trim(),
      'harga_bulanan': harga,
      'fasilitas': _selectedFacilities.toList(),
      'deskripsi': _deskripsiController.text.trim(),
      'jumlah_kamar_tersedia': kamar,
    };

    final provider = context.read<OwnerKosProvider>();
    final success = _isEdit
        ? await provider.updateKos(widget.kos!.id, data)
        : await provider.addKos(data);

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
      _errorMessage = success
          ? null
          : provider.errorMessage ?? 'Gagal menyimpan data kos.';
    });

    if (success) Navigator.of(context).pop(true);
  }

  Widget _textField({
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    List<TextInputFormatter>? inputFormatters,
    String? prefixText,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        inputFormatters: inputFormatters,
        decoration: InputDecoration(
          labelText: label,
          prefixText: prefixText,
          border: const OutlineInputBorder(),
          alignLabelWithHint: maxLines > 1,
        ),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final harga = _parseNumber(_hargaController.text);

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Data Kos' : 'Tambah Kos')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _textField(
                label: 'Nama Kos',
                controller: _namaController,
                validator: (value) => _requiredText(value, 'Nama kos'),
              ),
              _textField(
                label: 'Alamat Lengkap',
                controller: _alamatController,
                validator: (value) => _requiredText(value, 'Alamat'),
                maxLines: 2,
              ),
              _textField(
                label: 'Area / Wilayah',
                controller: _areaController,
                validator: (value) => _requiredText(value, 'Area'),
              ),
              _textField(
                label: 'Harga Bulanan',
                controller: _hargaController,
                keyboardType: TextInputType.number,
                prefixText: 'Rp ',
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  final amount = _parseNumber(value ?? '');
                  if (amount == null || amount <= 0) {
                    return 'Harga harus lebih dari Rp0.';
                  }
                  return null;
                },
              ),
              if (harga != null && harga > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    'Nominal: ${CurrencyFormatter.formatRupiah(harga)}',
                    key: const ValueKey('formatted-kos-price'),
                  ),
                ),
              Text('Fasilitas', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ..._facilities.map(
                (facility) => CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(facility),
                  value: _selectedFacilities.contains(facility),
                  onChanged: _isSubmitting
                      ? null
                      : (selected) {
                          setState(() {
                            if (selected == true) {
                              _selectedFacilities.add(facility);
                            } else {
                              _selectedFacilities.remove(facility);
                            }
                          });
                        },
                ),
              ),
              const SizedBox(height: 12),
              _textField(
                label: 'Deskripsi',
                controller: _deskripsiController,
                validator: (_) => null,
                maxLines: 4,
              ),
              _textField(
                label: 'Jumlah Kamar Tersedia',
                controller: _kamarController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  if (_parseNumber(value ?? '') == null) {
                    return 'Jumlah kamar wajib diisi.';
                  }
                  return null;
                },
              ),
              if (_errorMessage != null) ...[
                Text(
                  _errorMessage!,
                  key: const ValueKey('kos-form-error'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  key: const ValueKey('kos-form-retry-button'),
                  onPressed: _isSubmitting ? null : _submit,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba Lagi'),
                ),
                const SizedBox(height: 8),
              ],
              FilledButton(
                key: const ValueKey('kos-form-submit-button'),
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Kos'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
