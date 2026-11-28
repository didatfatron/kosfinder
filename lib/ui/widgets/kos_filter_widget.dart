import 'package:flutter/material.dart';

import '../../core/constants/kos_constants.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/kos_filter_model.dart';

class KosFilterWidget extends StatefulWidget {
  const KosFilterWidget({
    super.key,
    required this.initialFilter,
    required this.onApply,
    required this.onReset,
  });

  final KosFilterModel initialFilter;
  final Future<void> Function(KosFilterModel filter) onApply;
  final Future<void> Function() onReset;

  @override
  State<KosFilterWidget> createState() => _KosFilterWidgetState();
}

class _KosFilterWidgetState extends State<KosFilterWidget> {
  late final TextEditingController _minPriceController;
  late final TextEditingController _maxPriceController;

  late Set<String> _selectedFacilities;
  String? _validationMessage;

  @override
  void initState() {
    super.initState();

    _minPriceController = TextEditingController(
      text: widget.initialFilter.minPrice?.toString() ?? '',
    );
    _maxPriceController = TextEditingController(
      text: widget.initialFilter.maxPrice?.toString() ?? '',
    );

    _selectedFacilities = Set<String>.from(widget.initialFilter.facilities);
  }

  @override
  void didUpdateWidget(covariant KosFilterWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialFilter != widget.initialFilter) {
      _minPriceController.text =
          widget.initialFilter.minPrice?.toString() ?? '';
      _maxPriceController.text =
          widget.initialFilter.maxPrice?.toString() ?? '';

      _selectedFacilities = Set<String>.from(widget.initialFilter.facilities);
    }
  }

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  Future<void> _applyFilter() async {
    final minText = _minPriceController.text.trim();
    final maxText = _maxPriceController.text.trim();

    final minPrice = minText.isEmpty ? null : int.tryParse(minText);
    final maxPrice = maxText.isEmpty ? null : int.tryParse(maxText);

    if ((minText.isNotEmpty && minPrice == null) ||
        (maxText.isNotEmpty && maxPrice == null)) {
      setState(() {
        _validationMessage = 'Masukkan harga dalam angka yang valid.';
      });
      return;
    }

    if (minPrice != null && maxPrice != null && minPrice > maxPrice) {
      setState(() {
        _validationMessage =
            'Harga minimum tidak boleh melebihi harga maksimum.';
      });
      return;
    }

    setState(() {
      _validationMessage = null;
    });

    await widget.onApply(
      KosFilterModel(
        minPrice: minPrice,
        maxPrice: maxPrice,
        facilities: _selectedFacilities.toList(),
      ),
    );
  }

  Future<void> _resetFilter() async {
    _minPriceController.clear();
    _maxPriceController.clear();

    setState(() {
      _selectedFacilities.clear();
      _validationMessage = null;
    });

    await widget.onReset();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: ExpansionTile(
        key: const ValueKey('kos-filter-expansion'),
        leading: const Icon(Icons.tune),
        title: const Text(
          'Filter Harga & Fasilitas',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Harga per bulan (Rupiah)',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const ValueKey('min-price-field'),
                  controller: _minPriceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga minimum',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  key: const ValueKey('max-price-field'),
                  controller: _maxPriceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga maksimum',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          if (_minPriceController.text.isNotEmpty ||
              _maxPriceController.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Contoh format: ${CurrencyFormatter.formatRupiah(750000)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
          const SizedBox(height: 16),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Fasilitas',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          ...KosConstants.facilities.map((facility) {
            return CheckboxListTile(
              key: ValueKey('facility-$facility'),
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(KosConstants.formatFacilityLabel(facility)),
              value: _selectedFacilities.contains(facility),
              onChanged: (selected) {
                setState(() {
                  if (selected == true) {
                    _selectedFacilities.add(facility);
                  } else {
                    _selectedFacilities.remove(facility);
                  }
                });
              },
            );
          }),
          if (_validationMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _validationMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('reset-filter-button'),
                  onPressed: _resetFilter,
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: const ValueKey('apply-filter-button'),
                  onPressed: _applyFilter,
                  child: const Text('Terapkan Filter'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
